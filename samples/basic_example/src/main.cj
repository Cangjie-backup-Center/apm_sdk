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
package basic_example

import basic_example.trace.*
import std.sync.*
import std.collection.ArrayList
import std.time.*
import apm_sdk.sdk.trace.samplers.*
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.common.util.CommonUtils
import apm_sdk.sdk.common.util.HttpClient
import apm_sdk.sdk.common.log.ApmLogger
import apm_sdk.api.metric.*
import apm_sdk.api.resource.Attributes
import basic_example.config.TelemetryConfig
import std.random.*
import std.convert.*

main(): Unit {
    for (x in 500..700) {
        sleep(5 * Duration.second)
        spawn {
            => //默认调用宏实现，可选普通实现
            TraceMacros().start()
            let v1 = Random().nextInt64(x)
            sleep(v1 * Duration.millisecond)
            let count_0_2 = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_0_2_COUNT.key)
            count_0_2.add(v1, Attributes.of("request", "0-2"))

            let v2 = Random().nextInt64(x)
            sleep(v2 * Duration.millisecond)
            let count_3_4 = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_3_4_COUNT.key)
            count_3_4.add(v2, Attributes.of("request", "3-4"))

            let v3 = Random().nextInt64(x)
            sleep(v3 * Duration.millisecond)
            let count_5_7 = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_5_7_COUNT.key)
            count_5_7.add(v3, Attributes.of("request", "5-7"))

            let v4 = Random().nextInt64(x)
            let count_8_over = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_8_OVER_COUNT.key)
            count_8_over.add(v4, Attributes.of("request", "8-over"))

            var v = v1 + v2 + v3 + v4
            let count = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key)
            count.add(v, Attributes.of("request", "total"))

            v = Random().nextInt64(x)
            sleep(v * Duration.millisecond)
            var rps = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_PER_SECOND.key)
            rps.add(Float64(v), Attributes.of("request", "rps"), 30)

            v = Random().nextInt64(x)
            sleep(v * Duration.millisecond)
            var max = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_ACTIVE_MAX_TIME.key)
            max.calculate(Float64(v), Attributes.of("request", "max"), CalculateType.MAX)

            v = Random().nextInt64(x)
            sleep(v * Duration.millisecond)
            var avg = MetricHolder<IDoubleCounter>.get(MetricConst.RESPONSE_TIME_AVG.key)
            avg.calculate(Float64(v), Attributes.of("request", "avg"), CalculateType.AVG)

            v = Random().nextInt64(x)
            sleep(v * Duration.millisecond)
            var failed = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_FAILED.key)
            failed.add(v, Attributes.of("request.fail", true))
        }
    }
    sleep(60 * Duration.second)
    TelemetryConfig.openTelemetry.meterProvider.shutdown()
    TelemetryConfig.openTelemetry.tracerProvider.shutdown()
}
