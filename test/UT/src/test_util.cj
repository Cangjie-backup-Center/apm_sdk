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
package unit_test

import apm_sdk.api.trace.*
import apm_sdk.api.*
import apm_sdk.api.trace.enums.*
import apm_sdk.exporter.*
import apm_sdk.sdk.common.config.*
import apm_sdk.sdk.resource.SdkResource
import apm_sdk.sdk.trace.*
import apm_sdk.sdk.trace.samplers.*
import apm_sdk.sdk.*
import apm_sdk.sdk.metric.*
import apm_sdk.exporter.metric.*
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.common.consts.Consts

public class TestUtil {
    //保证整个应用初始化一次
    public static func openTelemetry() {
        //声明resource
        let resouce = SdkResource.create()
        //声明Metric输出
        let metricExporter = MetricExporter.builder(resouce).build()
        let config = CommonConfig.builder().rate(true).maxDirectory(30).filePrefix("./apm").build()
        //声明Metric执行器
        let meterProvider = MeterProvider.builder().setReader(MetricReader.builder(metricExporter).build()).build()
        //声明Tracer输出
        let tracerExporter = TraceExporter.builder(resouce).build()
        //声明Tracer执行器
        let tracerProvider = TracerProvider
            .builder()
            .addProcessor(BatchProcessor.builder(tracerExporter, meterProvider).build())
            .setConfig(config)
            .setSampler(GloabalRatioBasedSampler.create(0.5))
            .build()
        return OpenTelemetry.builder().tracerProvider(tracerProvider).build()
    }
}
