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

import metric.Metric
import trace.Trace
import trace.TraceMacros
from std import sync.sleep
from std import time.{Duration, DurationExtension}
from apm_sdk import sdk.trace.samplers.*
from std import os.*
from apm_sdk import sdk.common.consts.Consts
from apm_sdk import sdk.common.util.CommonUtils
from apm_sdk import sdk.common.util.HttpClient
from apm_sdk import sdk.common.log.ApmLogger
from apm_sdk import api.metric.*
from apm_sdk import api.resource.Attributes
from std import os.getEnv
from encoding import json.*
import config.TelemetryConfig
from std import random.*
from std import convert.*

main(): Unit {
    for (x in 0..5000) {
        //默认调用宏实现，可选普通实现
        TraceMacros().start()
        var num = 100
        while (num < 200) {
            var v = Random().nextInt64(num)
            sleep(v * Duration.millisecond)
            var count = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key)
            count.add(v, Attributes.of("request", "pre"))

            v = Random().nextInt64(num)
            sleep(v * Duration.millisecond)
            var max = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_ACTIVE_MAX_TIME.key)
            max.calculate(Float64.parse(v.toString()), Attributes.of("request", "max"), CalculateType.MAX)

            v = Random().nextInt64(num)
            sleep(v * Duration.millisecond)
            var avg = MetricHolder<IDoubleCounter>.get(MetricConst.RESPONSE_TIME_AVG.key)
            avg.calculate(Float64.parse(v.toString()), Attributes.of("request", "avg"), CalculateType.AVG)

            v = Random().nextInt64(num)
            sleep(v * Duration.millisecond)
            var failed = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_FAILED.key)
            failed.add(v, Attributes.of("request.fail", true))
            num++
        }
    }
    TelemetryConfig.openTelemetry.meterProvider.shutdown()
    TelemetryConfig.openTelemetry.tracerProvider.shutdown()
}
