package silo_demo_2024.booter

import cangjie_spirit.spirit.plugin.Interceptor
internal import crystal.reflection.Reflectable
internal import cangjie_spirit.spirit.logger.delegate.LogDelegate
internal import cangjie_spirit.spirit.configuration.sql.info.SqlInfo
internal import cangjie_spirit.spirit.exception.ParamResolveException
internal import cangjie_spirit.spirit.configuration.GlobalConfiguration
internal import cangjie_spirit.spirit.converter.BaseConverter
internal import cangjie_spirit.spirit.parser.script.resolveArgValue
import std.collection.*
import apm_sdk.api.trace.*
import apm_sdk.api.trace.enums.*

public class SqlInterceptor <: Interceptor {
    private static let logger = LogDelegate.getInstance()

    public override func beforeHandle(methodName: String, context: HashMap<String, Any>): Any {
        logger.info("beforeHandle, methodName : ${methodName}, context size is ${context.size}")
        var sqlInfo: SqlInfo
        if (let Some(tmpsqlInfo) <- context.get("sqlInfo")) {
            sqlInfo = (tmpsqlInfo as SqlInfo).getOrThrow()
            let paramArray = ArrayList<String>()
            for ((index, parameterMapping) in enumerate(sqlInfo.parameterMap.parameterMappings)) {
                let argName = parameterMapping.argName
                let argValue = resolveArgValue(
                    argName,
                    sqlInfo.inputParam,
                    sqlInfo.additionalParam,
                    GlobalConfiguration.DEFAULT_INSTANCE.typeConverterRegistery,
                    sqlInfo.getFormatParam(),
                    sqlInfo.getFormatAddiParam()
                )
                paramArray.add((argValue as ToString).getOrThrow().toString())
                //var className = (argValue as Reflectable).getOrThrow().getClass().getName()
            }
            logger.info("beforeHandle, paramArray : ${paramArray}")
            let sql = sqlInfo.prepareSql.trimStart("\n").trimStart(" ").trimEnd(" ").trimEnd("\n")
            let paramString = String.join(paramArray.toArray(), delimiter: ",")
            let currentSpan = TraceHolder.span.setCompent(Compent.MYSQL).setSql(sql).setFlowType(FlowType.EXIT)
            if (!paramString.isEmpty()) {
                currentSpan.setSqlParameters(paramString)
            }
        } else {
            logger.warn("sql interceptor get sqlInfo is None")
        }
    }

    public override func afterHandle(param: String, context: HashMap<String, Any>): Any {
        logger.info("afterHandle, param : ${param}, context size is ${context.size}")
    }

    public func getLogger(): LogDelegate {
        return logger
    }
}
