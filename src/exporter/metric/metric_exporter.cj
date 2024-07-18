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

package exporter.metric

import api.metric.{IMetricExporter, MetricData, Bigdecimal}
from std import collection.{HashMap}
from std import collection.concurrent.ConcurrentHashMap
from std import sync.AtomicInt64
import sdk.common.log.ApmLogger
from std import log.LogLevel
from std import fs.*
from std import io.{OutputStream, StringWriter}
import sdk.common.util.CommonUtils
import sdk.common.consts.Consts
import sdk.common.util.*

public class MetricExporter <: IMetricExporter {
    private static let logger = ApmLogger("exporter.metric.MetricExporter")

    public override prop name: String {
        get() {
            return "webgate-metric"
        }
    }

    private static let RESOURCED = AtomicBool(false)
    public override func export(metrics: ConcurrentHashMap<String, MetricData>): Bool {
        FileUtils.rorate(
            FileType.METRIC,
            callback: {
                writter =>
                //写入resource
                if (RESOURCED.compareAndSwap(false, true)) {
                    if (let Some(v) <- metrics.toArray().get(0)) {
                        writter.writeln(v[1].getResource().toJson())
                    }
                }
                writter.write('\n')
                for ((k, v) in metrics) {
                    //上报指标
                    let json = v.toJson()
                    //空指标过滤
                    if (json.size() > 0) {
                        writter.writeln(json)
                        writter.flush()
                    }
                }
            }
        )
        true
    }
    public override func shutdown(): Bool {
        true
    }
    public static func create(): MetricExporter {
        return MetricExporter()
    }
}
