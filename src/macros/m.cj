macro package macros

from std import ast.*
from std import convert.*

public macro ApmSpan(attr: Tokens, input: Tokens): Tokens {
    var process: Tokens = Tokens()
    let path = attr[0]
    if (attr.size >= 3) {
        if (Bool.parse(attr[2].value)) {
            process = quote(
            var headers = HttpHeaders()
            TelemetryConfig.openTelemetry.getPropagators().getTextMapPropagator().inject(
                    TraceContext.current(),
                    headers,
                    {
                        carrier, key, value => if (let Some(v) <- carrier as HttpHeaders) {
                            v.add(key, value)
                        }
                    }
                )
            )
        }
    }

    var option_decl: ?FuncDecl = None
    //func ast
    try {
        option_decl = FuncDecl(input)
    } catch (e: Exception) {
        throw UnsupportedException("ApmSpan Can only be used on [func]")
    }
    let fun_decl = option_decl.getOrThrow()
    //public
    let modifiers = fun_decl.modifiers
    //func
    let keyword = fun_decl.keyword
    //方法名
    let identifier = fun_decl.identifier
    //参数拼接列表
    let paramList = fun_decl.funcParams
    //方法体
    let body = fun_decl.block.nodes
    //返回值
    let ret = Tokens()
    try {
        let declType = fun_decl.declType.toTokens()
        ret.append(fun_decl.colon).append(declType)
    } catch (_: ASTException) {
    }
    var contextTokens = Tokens()
    for (x in paramList) {
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "SpanContext") {
            let context = x.toTokens()[0]
            contextTokens.append(quote(.addLink($context)))
        }
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "SpanKind") {
            let kind = x.toTokens()[0]
            contextTokens.append(quote(.setSpanKind($kind)))
        }
    }
    return quote(
        $modifiers $keyword $identifier($paramList)$ret {
            let path = $path
            let macrosSpan = TraceHolder.tracer.spanBuilder(path)$contextTokens.startSpan()
            var scope:?IScope = None
            try {
                scope = macrosSpan.makeCurrent()
                $process
                $body
            } catch (ex: Exception) {
                macrosSpan.recordException(ex)
                throw ex
            } finally {
                if (let Some(v) <- scope) {
                    v.close()
                }
                macrosSpan.end()
            }
        }
    )
}

public macro ApmSpanAsync(attr: Tokens, input: Tokens): Tokens {
    var option_decl: ?FuncDecl = None
    //func ast
    try {
        option_decl = FuncDecl(input)
    } catch (e: Exception) {
        throw UnsupportedException("ApmSpanAsync Can only be used on [func]")
    }
    let fun_decl = option_decl.getOrThrow()
    //public
    let modifiers = fun_decl.modifiers
    //func
    let keyword = fun_decl.keyword
    //方法名
    let identifier = fun_decl.identifier
    //参数拼接列表
    let paramList = fun_decl.funcParams
    var optionSpan: ?FuncParam = None
    for (x in paramList) {
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "ISpan") {
            optionSpan = x
            break
        }
    }
    if (optionSpan.isNone()) {
        throw UnsupportedException("ApmSpanAsync macro function must contains [ISPan] param")
    }
    let funcParam = optionSpan.getOrThrow().toTokens()[0]
    //方法体
    let body = fun_decl.block.nodes
    //返回值
    let ret = Tokens()
    try {
        let declType = fun_decl.declType.toTokens()
        ret.append(fun_decl.colon).append(declType)
    } catch (_: ASTException) {
    }
    return quote(
        $modifiers $keyword $identifier($paramList)$ret {
            spawn {
                =>
                let macrosTrace = TelemetryConfig.openTelemetry.getTracer($funcParam)
                let macrosSpan = macrosTrace.spanBuilder($attr).startSpan()
                var scope:?IScope = None
                try {
                    scope = macrosSpan.makeCurrent()
                    $body
                } catch (ex: Exception) {
                    macrosSpan.recordException(ex)
                    throw ex
                } finally {
                    if (let Some(v) <- scope) {
                        v.close()
                    }
                    macrosSpan.end()
                }
            }
        }
    )
}
