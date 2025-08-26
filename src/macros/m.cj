/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

macro package apm_sdk.macros

import std.ast.*
import std.convert.*

public macro ApmSpan(attr: Tokens, input: Tokens): Tokens {
    var process: Tokens = Tokens()
    let path = attr[0]
    if (attr.size >= 3) {
        if (Bool.parse(attr[2].value)) {
            process = quote(
            var headers = HttpHeaders()
            macrosSpan.setCompent(Compent.HTTP_CURL).setFlowType(FlowType.EXIT)
            TelemetryConfig.openTelemetry.getPropagators().getTextMapPropagator().inject(
                    TraceContext.current(),
                    headers,
                    {
                        carrier, key, value => if (let Some(v) <- (carrier as HttpHeaders)) {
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
    var trace = quote(TraceHolder.tracer)
    for (x in paramList) {
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "SpanContext") {
            let context = x.toTokens()[0]
            contextTokens.append(quote(.addLink($context)))
        }
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "SpanKind") {
            let kind = x.toTokens()[0]
            contextTokens.append(quote(.setSpanKind($kind)))
        }
        if (x.paramType.toTokens().size == 1 && x.paramType.toTokens()[0].value == "ITracer") {
            let tracer = x.toTokens()[0]
            trace = quote($tracer)
        }
    }
    return quote(
        $modifiers $keyword $identifier($paramList)$ret {
            let path = $path
            let macrosSpan = $trace.spanBuilder(path)$contextTokens.startSpan()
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
                let macrosTrace = TelemetryConfig.openTelemetry.getTracer($funcParam).build()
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
