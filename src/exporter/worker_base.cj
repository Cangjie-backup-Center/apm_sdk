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
 
package exporter

from std import runtime.*
from std import format.*
from std import convert.*
from std import collection.HashMap
import api.resource.Attributes
import sdk.common.consts.Consts

public abstract class AbstractWorkerBase <: IWorker {
    protected let meter: IMeter
    public init(meterProvider: AbstractMeterProvider) {
        this.meter = meterProvider.meterBuilder("io.opentelemetry.sdk.trace").build()

        let requestActiveTotalCount = meter.counterBuilder(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key).setUnit(
            MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.desc).
            build()
        MetricHolder.put(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key, requestActiveTotalCount)

        let requestActiveMaxTime = meter.counterBuilder(MetricConst.REQUEST_ACTIVE_MAX_TIME.key).ofDoubles().setUnit(
            MetricConst.REQUEST_ACTIVE_MAX_TIME.unit).setDescription(MetricConst.REQUEST_ACTIVE_MAX_TIME.desc).build()
        MetricHolder.put(MetricConst.REQUEST_ACTIVE_MAX_TIME.key, requestActiveMaxTime)

        let responseTimeAvg = meter.counterBuilder(MetricConst.RESPONSE_TIME_AVG.key).ofDoubles().setUnit(
            MetricConst.RESPONSE_TIME_AVG.unit).setDescription(MetricConst.RESPONSE_TIME_AVG.desc).build()
        MetricHolder.put(MetricConst.RESPONSE_TIME_AVG.key, responseTimeAvg)

        let requestFailed = meter.counterBuilder(MetricConst.REQUEST_FAILED.key).setUnit(
            MetricConst.REQUEST_FAILED.unit).setDescription(MetricConst.REQUEST_FAILED.desc).build()
        MetricHolder.put(MetricConst.REQUEST_FAILED.key, requestFailed)

        this.meter.gaugeBuilder(MetricConst.INTERNAL_INDENT_SIZE.key).ofLongs().setDescription(
            MetricConst.INTERNAL_INDENT_SIZE.desc).setUnit(MetricConst.INTERNAL_INDENT_SIZE.unit).callback(
            {
                measurement => measurement.record(
                    Consts.INDENT.size,
                    Attributes.of("from", "internal")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.INTERNAL_SPAN_TIMESTAP_SIZE.key).ofLongs().setDescription(
            MetricConst.INTERNAL_SPAN_TIMESTAP_SIZE.desc).setUnit(MetricConst.INTERNAL_SPAN_TIMESTAP_SIZE.unit).callback(
            {
                measurement => measurement.record(
                    Consts.SPAN_TIMESTAP.size,
                    Attributes.of("from", "internal")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.INTERNAL_SEQUENCE_SIZE.key).ofLongs().setDescription(
            MetricConst.INTERNAL_SEQUENCE_SIZE.desc).setUnit(MetricConst.INTERNAL_SEQUENCE_SIZE.unit).callback(
            {
                measurement => measurement.record(
                    Consts.SEQUENCE.size,
                    Attributes.of("from", "internal")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.INTERNAL_SPAN_TYPE_SIZE.key).ofLongs().setDescription(
            MetricConst.INTERNAL_SPAN_TYPE_SIZE.desc).setUnit(MetricConst.INTERNAL_SPAN_TYPE_SIZE.unit).callback(
            {
                measurement => measurement.record(
                    Consts.SPAN_TYPE.size,
                    Attributes.of("from", "internal")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.HEAP_USED.key).ofLongs().setDescription(MetricConst.HEAP_USED.desc).setUnit(
            MetricConst.HEAP_USED.unit).callback(
            {
                measurement => measurement.record(
                    MemoryInfo.allocatedHeapSize,
                    Attributes.of("from", "cjvm")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.HEAP_MAX.key).ofLongs().setDescription(MetricConst.HEAP_MAX.desc).setUnit(
            MetricConst.HEAP_MAX.unit).callback(
            {
                measurement => measurement.record(
                    MemoryInfo.maxHeapSize,
                    Attributes.of("from", "cjvm")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.HEAP_USED_RATIO.key).setDescription(MetricConst.HEAP_USED_RATIO.desc).
            setUnit(MetricConst.HEAP_USED_RATIO.unit).callback(
            {
                measurement => measurement.record(
                    Float64.parse(
                        (Float64(MemoryInfo.allocatedHeapSize) / Float64(MemoryInfo.maxHeapSize) * 100.0).format("0.2")),
                    Attributes.of("from", "cjvm").addInt("retainDecimals", 2)
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.THREAD_COUNT.key).ofLongs().setDescription(MetricConst.THREAD_COUNT.desc).
            setUnit(MetricConst.THREAD_COUNT.unit).callback(
            {
                measurement => measurement.record(
                    ThreadInfo.threadCount,
                    Attributes.of("from", "cjvm")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.THREAD_BLOCKING_COUNT.key).ofLongs().setDescription(
            MetricConst.THREAD_BLOCKING_COUNT.desc).setUnit(MetricConst.THREAD_BLOCKING_COUNT.unit).callback(
            {
                measurement => measurement.record(
                    ThreadInfo.blockingThreadCount,
                    Attributes.of("from", "cjvm")
                )
            }
        )
    }
}
