package config

from apm_sdk import api.trace.*
from apm_sdk import api.metric.*
from apm_sdk import api.*
from apm_sdk import api.trace.enums.*
from apm_sdk import exporter.*
from apm_sdk import sdk.common.config.*
from apm_sdk import sdk.resource.SdkResource
from apm_sdk import sdk.common.log.*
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
        let resouce = SdkResource.create(schemaUrl: "https://opentelemetry.io/schemas/1.27.0").attribute(
            ResourceAttributes.SERVICE, "app-instance").attribute(
            ResourceAttributes.SERVICE_INSTANCE,
            "app-instance:silo"
        )
        //声明Metric输出
        let metricExporter = MetricExporter.builder(resouce).
            build()

        let config = CommonConfig.builder().rate(true).maxDirectory(30).filePrefix("./apm").build()
        //声明Metric执行器
        let reader = MetricReader.builder(metricExporter).build()

        let meterProvider = MeterProvider.builder().setReader(reader).build()

        //声明Tracer输出
        let tracerExporter = TraceExporter.builder(resouce).setConnector(("http://localhost:8900", SdkDataformat.SW)).
            build()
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
