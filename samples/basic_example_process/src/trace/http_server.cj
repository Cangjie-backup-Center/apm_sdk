package trace

from net import http.ServerBuilder
from apm_sdk import api.trace.*
from apm_sdk import api.metric.*
from apm_sdk import api.*
from apm_sdk import api.trace.enums.*
from apm_sdk import exporter.*
from apm_sdk import sdk.common.config.*
from apm_sdk import sdk.resource.SdkResource
from apm_sdk import sdk.common.log.*
from apm_sdk import api.resource.enums.ResourceAttributes
from apm_sdk import sdk.trace.*
from apm_sdk import sdk.trace.samplers.*
from apm_sdk import sdk.*
from std import log.LogLevel
from std import collection.{HashMap, ArrayList}
from std import sync.sleep
from std import time.{Duration, DurationExtension}
from net import http.HttpHeaders
from apm_sdk import sdk.metric.*
from apm_sdk import exporter.metric.*
from apm_sdk import api.resource.Attributes
from apm_sdk import sdk.common.util.HttpClient
from std import random.*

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
                httpContext.responseBuilder.body("{\"success\":true}")
            }
        )
        logger.info("http server start.")
        server.serve()
    }
    @ApmSpan["/process/${Random().nextInt64(1000)}"]
    public func start(): Unit {
        second(macrosSpan.getSpanContext())
        sleep(Random().nextInt64(526) * Duration.millisecond)
    }
    @ApmSpan["/process/${Random().nextInt64(1000)}"]
    public func second(link: SpanContext) {
        logger.info("two span start.");
        propagator()
        sleep(Random().nextInt64(152) * Duration.millisecond)
    }
    private func propagator() {
        let headers = HttpHeaders()
        telemetry.getPropagators().getTextMapPropagator().inject(
            TraceContext.current(),
            headers,
            {
                carrier, key, value => (carrier as HttpHeaders).getOrThrow().add(key, value)
            }
        )
        //headers为宏自动生成
        //HttpClient.post("http://localhost:9800/process", body: "{}", header: headers)
    }
}
