package config

from apm_sdk import api.trace.*
from apm_sdk import api.metric.*
from apm_sdk import api.*
from apm_sdk import api.trace.enums.*
from apm_sdk import exporter.*
from apm_sdk import sdk.common.config.*
from apm_sdk import sdk.resource.SdkResource
from apm_sdk import sdk.common.log.*
from apm_sdk import sdk.common.consts.Consts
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
from apm_sdk import api.resource.enums.ResourceAttributes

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
        ).attribute(Consts.AGENT_PATH, "/A")

        //声明Metric输出
        //let metricExporter = MetricExporter.builder(resouce).setConnector("http://localhost:8900").build()
        //let metricExporter = MetricExporter.builder(resouce).setPrintOnly(true).build()
        let metricExporter = MetricExporter.builder(resouce).setWebgate("http://demo.bessystem.com:32112/wg-browser-collector/api/v1").build()

        let config = CommonConfig.builder().rate(true).maxDirectory(30).filePrefix("./apm").build()
        //声明Metric执行器
        let reader = MetricReader.builder(metricExporter).setInterval(5000).build()

        let meterProvider = MeterProvider.builder().setReader(reader).build()

        //声明Tracer输出
        //let tracerExporter = TraceExporter.builder(resouce).setConnector("http://localhost:8900").build()
        //let tracerExporter = TraceExporter.builder(resouce).setPrintOnly(true).build()
        let tracerExporter = TraceExporter.builder(resouce).setWebgate("http://demo.bessystem.com:32112/wg-browser-collector/api/v1").build()
        //手动指定采样器采样频率，默认0.1即10%采样
        let rate = 0.2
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
