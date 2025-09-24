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

package apm_sdk.exporter

import std.runtime.*
import std.convert.*
import std.collection.concurrent.ConcurrentHashMap
import std.collection.HashMap
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.common.util.CommonUtils
import apm_sdk.api.metric.*
import apm_sdk.sdk.metric.aggregator.AdderUtil

public abstract class AbstractWorkerBase <: IWorker {
    protected let meter: IMeter
    public static let RPS = AdderUtil.createLongLongAdder()
    public static let TPS = AdderUtil.createLongLongAdder()
    protected static let COUNT0_2 = AdderUtil.createLongLongAdder()
    protected static let COUNT3_4 = AdderUtil.createLongLongAdder()
    protected static let COUNT5_7 = AdderUtil.createLongLongAdder()
    protected static let COUNT8_OVER = AdderUtil.createLongLongAdder()
    protected static let RPS_PER_SECOND = AdderUtil.createLongLongAdder()
    protected static let TSP_PER_SECOND = AdderUtil.createLongLongAdder()
    public init(meterProvider: AbstractMeterProvider) {
     
        this.meter = meterProvider.meterBuilder("io.opentelemetry.sdk.trace").build()

        meter.gaugeBuilder(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key).ofLongs().setUnit(
            MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.desc).
             callback(
            {
                measurement => 
                let time = CommonUtils.timestamp()
                for ((k,v) in Consts.TOTAL_ACTIVE_COUNT_MAP) {
                    let difference = time - k
                    if (difference >= 0 && difference < 3000) {
                       COUNT0_2.add(v)
                    }else if (difference >= 3000 && difference < 5000) {
                       COUNT3_4.add(v)
                    }else if (difference >= 5000 && difference < 8000) {
                       COUNT5_7.add(v)
                    }else if (difference >= 8000) {
                       COUNT8_OVER.add(v)
                    }
                }
                measurement.record(
                   COUNT0_2.sum() +COUNT3_4.sum() +COUNT5_7.sum() +COUNT8_OVER.sum(),
                    Attributes.of("active", "total")
                )
            }
        )
        
        this.meter.gaugeBuilder(MetricConst.REQUEST_ACTIVE_0_2_COUNT.key).setUnit(
            MetricConst.REQUEST_ACTIVE_0_2_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_0_2_COUNT.desc).ofLongs().
            callback(
            {
                measurement => measurement.record(
                   COUNT0_2.sumThenReset(),
                    Attributes.of("active", "0_2")
                )
            })
   
        this.meter.gaugeBuilder(MetricConst.REQUEST_ACTIVE_3_4_COUNT.key).setUnit(
            MetricConst.REQUEST_ACTIVE_3_4_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_3_4_COUNT.desc).ofLongs().
            callback(
            {
                measurement => measurement.record(
                   COUNT3_4.sumThenReset(),
                    Attributes.of("active", "3_4")
                )
            })

        this.meter.gaugeBuilder(MetricConst.REQUEST_ACTIVE_5_7_COUNT.key).setUnit(
            MetricConst.REQUEST_ACTIVE_5_7_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_5_7_COUNT.desc).ofLongs().
            callback(
            {
                measurement => measurement.record(
                   COUNT5_7.sumThenReset(),
                    Attributes.of("active", "5_7")
                )
            })
 
        this.meter.gaugeBuilder(MetricConst.REQUEST_ACTIVE_8_OVER_COUNT.key).setUnit(
            MetricConst.REQUEST_ACTIVE_8_OVER_COUNT.unit).setDescription(MetricConst.REQUEST_ACTIVE_8_OVER_COUNT.desc).ofLongs().
            callback(
            {
                measurement => measurement.record(
                   COUNT8_OVER.sumThenReset(),
                    Attributes.of("active", "8_over")
                )
            })


        this.meter.gaugeBuilder(MetricConst.REQUEST_TPS.key).ofLongs().setUnit(
            MetricConst.REQUEST_TPS.unit).setDescription(MetricConst.REQUEST_TPS.desc).callback(
            {
                measurement => measurement.record(
                   TSP_PER_SECOND.sumThenReset(),
                    Attributes.of("tps", "true")
                )
            })
        

        this.meter.gaugeBuilder(MetricConst.REQUEST_RPS.key).ofLongs().setUnit(
        MetricConst.REQUEST_RPS.unit).setDescription(MetricConst.REQUEST_RPS.desc).callback(
            {
                measurement => measurement.record(
                   RPS_PER_SECOND.sumThenReset(),
                    Attributes.of("rps", "true")
                )
            })
  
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
                    Attributes.of("from", "span")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.INTERNAL_SPAN_TIMESTAMP_SIZE.key).ofLongs().setDescription(
            MetricConst.INTERNAL_SPAN_TIMESTAMP_SIZE.desc).setUnit(MetricConst.INTERNAL_SPAN_TIMESTAMP_SIZE.unit).
            callback(
            {
                measurement => measurement.record(
                    Consts.SPAN_TIMESTAMP.size,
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
        this.meter.gaugeBuilder(MetricConst.HEAP_USED.key).ofLongs().setDescription(MetricConst.HEAP_USED.desc).setUnit(
            MetricConst.HEAP_USED.unit).callback(
            {
                measurement => measurement.record(
                    getAllocatedHeapSize(),
                    Attributes.of("from", "cnative")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.HEAP_MAX.key).ofLongs().setDescription(MetricConst.HEAP_MAX.desc).setUnit(
            MetricConst.HEAP_MAX.unit).callback(
            {
                measurement => measurement.record(
                    getMaxHeapSize(),
                    Attributes.of("from", "cnative")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.HEAP_USED_RATIO.key).setDescription(MetricConst.HEAP_USED_RATIO.desc).
            setUnit(MetricConst.HEAP_USED_RATIO.unit).callback(
            {
                measurement => measurement.record(
                    Float64.parse(
                        (Float64(getAllocatedHeapSize()) / Float64(getMaxHeapSize()) * 100.0).format("0.2")),
                    Attributes.of("from", "cnative").addInt("retainDecimals", 2)
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.THREAD_COUNT.key).ofLongs().setDescription(MetricConst.THREAD_COUNT.desc).
            setUnit(MetricConst.THREAD_COUNT.unit).callback(
            {
                measurement => measurement.record(
                    getThreadCount(),
                    Attributes.of("from", "cnative")
                )
            }
        )
        this.meter.gaugeBuilder(MetricConst.THREAD_BLOCKING_COUNT.key).ofLongs().setDescription(
            MetricConst.THREAD_BLOCKING_COUNT.desc).setUnit(MetricConst.THREAD_BLOCKING_COUNT.unit).callback(
            {
                measurement => measurement.record(
                    getBlockingThreadCount(),
                    Attributes.of("from", "cnative")
                )
            }
        )
          this.meter.gaugeBuilder(MetricConst.GC_COUNT.key).ofLongs().setDescription(MetricConst.GC_COUNT.desc).
            setUnit(MetricConst.GC_COUNT.unit).callback(
            {
                measurement => measurement.record(
                    getGCCount(),
                    Attributes.of("gc", "count")
                )
            }
        )

          this.meter.gaugeBuilder(MetricConst.GC_TIME.key).ofLongs().setDescription(MetricConst.GC_TIME.desc).
            setUnit(MetricConst.GC_TIME.unit).callback(
            {
                measurement => measurement.record(
                    getGCTime() / 1000000,
                    Attributes.of("gc", "time")
                )
            }
        )
    }
}
