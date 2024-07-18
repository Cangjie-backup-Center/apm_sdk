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

from apm_sdk import api.trace.*
from apm_sdk import api.*
from apm_sdk import api.trace.enums.*
from apm_sdk import exporter.*
from apm_sdk import sdk.common.config.*
from apm_sdk import sdk.resource.SdkResource
from apm_sdk import sdk.trace.*
from apm_sdk import sdk.trace.samplers.*
from apm_sdk import sdk.*
from std import collection.{HashMap, ArrayList}
from std import sync.sleep
from std import time.{Duration, DurationExtension}
from net import http.HttpHeaders
from apm_sdk import sdk.metric.*
from apm_sdk import exporter.metric.*
from apm_sdk import api.resource.Attributes
from apm_sdk import sdk.common.consts.Consts

public class TestUtil {
    //保证整个应用初始化一次
    public static func openTelemetry() {
        //声明resource
        let resouce = SdkResource.create()
        //声明Metric输出
        let metricExporter = MetricExporter.create()
        //声明Metric执行器
        let meterProvider = MeterProvider.builder().setResource(resouce).setReader(
            MetricReader.builder(metricExporter).build()).setConfig(CommonConfig.builder().build()).build()
        //声明Tracer输出
        let tracerExporter = FileExporter.builder().build()
        //声明Tracer执行器
        let tracerProvider = TracerProvider.builder().setResource(resouce).addProcessor(
            BatchProcessor.builder(tracerExporter, meterProvider).build()).setConfig(
            CommonConfig.builder().rate(true).build()).setSampler(GloabalRatioBasedSampler.create(0.5)).build()
        return OpenTelemetry.builder().tracerProvider(tracerProvider).build()
    }
}
