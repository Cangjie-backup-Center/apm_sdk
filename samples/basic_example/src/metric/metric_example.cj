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

package basic_example.metric

import apm_sdk.api.metric.*
import apm_sdk.api.*
import apm_sdk.exporter.metric.*
import apm_sdk.sdk.common.config.*
import apm_sdk.sdk.resource.SdkResource
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.metric.*
import apm_sdk.sdk.*
import stdx.log.LogLevel
import std.collection.{HashMap, ArrayList}
import std.sync.*
import std.time.*
import apm_sdk.api.resource.Attributes
import basic_example.config.*
import std.random.*

/*
 * Metric采集 示例（SDK内置了一些指标）
 */
public class Metric {
    public var telemetry: OpenTelemetry
    public init() {
        telemetry = TelemetryConfig.openTelemetry
    }

    public func start() {
        let array = ArrayList<Int64>()
        let meter = telemetry.getMeter("io.open.oelemetry")
        let histogram = meter
            .histogramBuilder("test.histogram")
            .ofLongs()
            .setUnit("4")
            .setDescription("histogram test")
            .build()
        let upDownCounter = meter
            .upDownCounterBuilder("test.up.down")
            .ofDoubles()
            .setUnit("3")
            .setDescription("up down test")
            .build()
        let processCounter = meter.counterBuilder("process").setUnit("2").setDescription("process test").build()
        meter
            .gaugeBuilder("array.size")
            .ofLongs()
            .setUnit("1")
            .setDescription("array size")
            .callback({
                measurement => measurement.record(array.size, Attributes.of("array", "apm").addFloat("aa", 100.0))
            })

        let responseTimeAvg = MetricHolder<IDoubleCounter>.get(MetricConst.RESPONSE_TIME_AVG.key)
        let requestActiveMaxTime = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_ACTIVE_MAX_TIME.key)
        let requestActiveTotalCount = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key)
        let requestFailed = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_FAILED.key)
        upDownCounter.add(100.1, Attributes.of("updown", true))
        processCounter.add(1, Attributes.of("tttttt", "11111"))
        array.add(1)
        let random = Random()
        for (x in 0..10) {
            //模拟silo拦截器用开始
            requestActiveMaxTime.calculate(Float64(x * random.nextInt64(500)), CalculateType.MAX)
            responseTimeAvg.calculate(Float64(x * random.nextInt64(1000)), CalculateType.AVG)
            requestFailed.add(x * random.nextInt64(5))
            requestActiveTotalCount.add(x * random.nextInt64(200))
            //模拟silo拦截器用结束
            histogram.record(x * random.nextInt64(100), Attributes.of("random", true))
            array.add(x)
            sleep(500 * Duration.millisecond)
        }
        spawn {
            =>
            processCounter.add(1, Attributes.of("aaaa", "11111"))
            processCounter.add(2, Attributes.of("bbbb", "11111"))
            sleep(1 * Duration.second)
            array.remove(at: 0)
            array.remove(at: 1)
            upDownCounter.add(-88.2, Attributes.of("updown", true))
            processCounter.add(2, Attributes.of("cccc", "11111"))
            processCounter.add(2, Attributes.of("dddd", "11111"))
            sleep(1 * Duration.second)
            processCounter.add(3, Attributes.of("eeee", "11111"))
            processCounter.add(2, Attributes.of("ffff", "11111"))
            histogram.record(10 * random.nextInt64(100), Attributes.of("random", false))
            sleep(1 * Duration.second)
            processCounter.add(4, Attributes.of("gggg", "11111"))
            processCounter.add(2, Attributes.of("hhhh", "11111"))
            sleep(1 * Duration.second)
            processCounter.add(5, Attributes.of("iiii", "11111"))
            processCounter.add(2, Attributes.of("kkkk", "11111"))
            sleep(1 * Duration.second)

            processCounter.add(2, Attributes.of("vvvvv", "33333"))
            upDownCounter.add(20.2, Attributes.of("updown", true))
        }
        sleep(10 * Duration.second)
    }
}
