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

public class TelemetryConfig {
    private static let OPEN_TELEMETRY: OpenTelemetry
    static init() {
        //声明resource
        let resouce = SdkResource.create()
        //声明Metric输出
        let metricExporter = MetricExporter.create()

        let config = CommonConfig.builder().rate(true).maxStack(2).stackTimeout(500).maxDirectory(30).filePrefix("./apm").build()
        //声明Metric执行器
        let meterProvider = MeterProvider.builder().setResource(resouce).setReader(
            MetricReader.builder(metricExporter).build()).build()

        //声明Tracer输出
        let tracerExporter = FileExporter.builder().build()
        let rate = 0.6
        //声明Tracer执行器
        let tracerProvider = TracerProvider.builder().setResource(resouce).addProcessor(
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
