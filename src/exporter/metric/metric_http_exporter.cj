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

from std import collection.HashMap
import sdk.common.util.HttpClient
import sdk.common.log.LoggerFactory
from encoding import json.*
import exporter.BaseHttpExporter

public class MetricHttpExporter <: BaseHttpExporter & IMetricExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.metric.MetricHttpExporter")
    private var headerValue: HashMap<String, String> = HashMap<String, String>()
    private var timeOutValue: Int64 = 3000
    protected init(resource: IResource) {
        super(resource)
    }
    public override prop name: String {
        get() {
            return "metric-http"
        }
    }
    public mut override prop timeOut: Int64 {
        get() {
            return timeOutValue
        }
        set(value) {
            timeOutValue = value
        }
    }
    public mut override prop header: HashMap<String, String> {
        get() {
            return headerValue
        }
        set(value) {
            headerValue = value
        }
    }
    public override func export(metrics: ConcurrentHashMap<String, MetricData>): Bool {
        //webgate 数据上报逻辑（二期），/metrics/{instanceId}
        for ((k, v) in metrics) {
            //上报指标
            let metric = v.toJson().asArray()
            //空指标过滤
            if (metric.size() > 0) {
                let json = HttpClient.post("${schemaUrl}/metrics/${super.instanceId}", body: metric.toString())
                logger.debug("wg exportor metric: ${json}")
            }
        }
        true
    }
    public override func shutdown(): Bool {
        return super.unregister()
    }
    public static func builder(resource: IResource) {
        return MetricHttpExporterBuilder(resource)
    }
}
public class MetricHttpExporterBuilder {
    let exporter: MetricHttpExporter
    protected MetricHttpExporterBuilder(resource: IResource) {
        exporter = MetricHttpExporter(resource)
    }
    public func setTimeOut(timeOut: Int64) {
        exporter.timeOut = timeOut
        return this;
    }
    public func setHeader(header: HashMap<String, String>) {
        exporter.header = header
        return this;
    }
    public func build() {
        return exporter
    }
}
