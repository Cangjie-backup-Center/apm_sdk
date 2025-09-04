package basic_example.config

import apm_sdk.api.trace.*
import apm_sdk.api.metric.*
import apm_sdk.api.*
import apm_sdk.api.trace.enums.*
import apm_sdk.exporter.*
import apm_sdk.sdk.common.config.*
import apm_sdk.sdk.resource.SdkResource
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.trace.*
import apm_sdk.sdk.trace.samplers.*
import apm_sdk.sdk.*
import stdx.log.LogLevel
import std.collection.{HashMap, ArrayList}
import std.sync.*
import std.time.*
import stdx.net.http.HttpHeaders
import apm_sdk.sdk.metric.*
import apm_sdk.exporter.metric.*
import apm_sdk.api.resource.Attributes
import apm_sdk.api.resource.enums.ResourceAttributes

public class TelemetryConfig {
    private static let OPEN_TELEMETRY: OpenTelemetry
    static init() {
        //声明resource
        /* let resouce = SdkResource.create(schemaUrl: "https://opentelemetry.io/schemas/1.27.0").attribute(
            ResourceAttributes.SERVICE, "cangjie-skywalking").attribute(
            ResourceAttributes.SERVICE_INSTANCE,
            "cangjie-skywalking:silo"
           ) */
        let resouce = SdkResource.create().attribute(ResourceAttributes.SERVICE, "cangjie-webgate").attribute(
            ResourceAttributes.TELEMETRY_SDK_NAME, "cangjie_silo_Service_A").attribute(
            ResourceAttributes.SERVICE_INSTANCE,
            "cangjie-webgate:silo"
        ).attribute(Consts.AGENT_PATH, "/A").attribute(Consts.VERSION, "1.0.0")

        //声明Metric输出
        //let metricExporter = MetricExporter.builder(resouce).setConnector("http://localhost:8900").build()
        let metricExporter = MetricExporter.builder(resouce).setPrintOnly(true).build()
        //let metricExporter = MetricExporter.builder(resouce).setWebgate("http://demo.bessystem.com:32112/wg-browser-collector/api/v1").build()

        //let config = CommonConfig.builder().rate(true).maxDirectory(30).filePrefix("./apm").build()
        let config = CommonConfig.builder().maxStack(3).stackTimeout(2000).build()
        //声明Metric执行器
        let reader = MetricReader.builder(metricExporter).setInterval(30000).build()

        let meterProvider = MeterProvider.builder().setReader(reader).build()

        //声明Tracer输出
        //let tracerExporter = TraceExporter.builder(resouce).setConnector("http://localhost:8900").build()
        let tracerExporter = TraceExporter.builder(resouce).setPrintOnly(false).build()
        //let tracerExporter = TraceExporter.builder(resouce).setWebgate("http://demo.bessystem.com:32112/wg-browser-collector/api/v1").build()
        //手动指定采样器采样频率，默认0.1即10%采样
        let rate = 0.6
        //声明Tracer执行器
        let tracerProvider = TracerProvider.builder().addProcessor(
            BatchProcessor.builder(tracerExporter, meterProvider).build()).setConfig(config).setSampler(
            GloabalRatioBasedSampler.create(rate)).build()

        OPEN_TELEMETRY = OpenTelemetry.builder().meterProvider(meterProvider).tracerProvider(tracerProvider).build()
    }
    public static prop openTelemetry: OpenTelemetry {
        get() {
            return OPEN_TELEMETRY
        }
    }
}
