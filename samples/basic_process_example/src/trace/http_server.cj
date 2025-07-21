package basic_process_example.trace

import stdx.net.http.ServerBuilder
import apm_sdk.api.trace.*
import apm_sdk.api.*
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.trace.*
import apm_sdk.sdk.trace.samplers.*
import stdx.log.LogLevel
import std.sync.*
import std.time.*
import stdx.net.http.HttpHeaders
import apm_sdk.sdk.metric.*
import apm_sdk.exporter.metric.*
import apm_sdk.api.resource.Attributes
import std.random.*
import basic_process_example.config.TelemetryConfig
import apm_sdk.sdk.OpenTelemetry
import apm_sdk.sdk.trace.*
import apm_sdk.api.trace.enums.*
import apm_sdk.macros.*
//避免与宏@Context冲突
import apm_sdk.api.trace.{TraceHolder, ITracer, Context as TraceContext}
/*
   模拟另一个HTTP SERVER 启动后发送trace数据
 */
public class Server {
    private let logger = ApmLogger("test.Server")
    private let telemetry: OpenTelemetry
    public init() {
        telemetry = TelemetryConfig.openTelemetry
        let server = ServerBuilder().addr("127.0.0.1").port(9300).build()
        server.distributor.register(
            "/process",
            {
                httpContext =>
                //此处赋值模拟HTTP拦截器
                telemetry.getPropagators().getTextMapPropagator().extract(
                    httpContext.request.headers,
                    {
                        carrier, key => (carrier as HttpHeaders).getOrThrow().getFirst(key)
                    }
                )
                //此处赋值模拟HTTP拦截器
                TraceHolder.set(telemetry.getTracer("io.silo").build())
                start()
                httpContext.responseBuilder.body(##"{"success":true}"##)
            }
        )
        logger.info("http server start.")
        server.serve()
    }
    @ApmSpan["/process/${Random().nextInt64(1000)}"]
    public func start(): Unit {
        macrosSpan.setCompent(Compent.WOODS)
        second(macrosSpan.getSpanContext())
        sleep(Random().nextInt64(526) * Duration.millisecond)
    }
    @ApmSpan["/process/${Random().nextInt64(1000)}"]
    public func second(link: SpanContext) {
        logger.info("two span start.");
        macrosSpan.setCompent(Compent.MYSQL).setSql("SELECT * FROM t_m_notice_record where template_id=?").
            setSqlParameters("${1}").setFlowType(FlowType.EXIT)
        sleep(Random().nextInt64(152) * Duration.millisecond)
    }
}
