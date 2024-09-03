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

import sdk.common.log.LoggerFactory
from std import fs.*
import sdk.common.util.CommonUtils
import sdk.common.util.*
import api.resource.IResource
import api.metric.state.MeterProviderSharedState

public class MetricFileExporter <: IMetricExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.metric.MetricFileExporter")
    private let resource: IResource
    protected init(resource: IResource) {
        this.resource = resource
    }
    public override prop name: String {
        get() {
            return "metric-file"
        }
    }

    public override func export(metrics: ConcurrentHashMap<String, MetricData>): Bool {
        FileUtils.rorate(
            FileType.METRIC,
            callback: {
                writter =>
                //上报指标
                let root = JsonObject()
                let scope = sharedStateGlobal.getOrThrow();
                let resourceMetrics = JsonArray()
                let resourceMetric = resource.toJson().asObject()
                let scopeMetrics = JsonArray()

                let scopeMetric = JsonObject()
                if (let Some(v) <- scope.getScopeInfo().getSchemaUrl()) {
                    scopeMetric.put("schemaUrl", JsonString(v))
                }
                scopeMetric.put("scope", scope.getScopeInfo().serialize().toJson())

                scopeMetrics.add(scopeMetric)
                let metricArray = JsonArray()
                resourceMetric.put("scopeMetrics", scopeMetrics)

                for ((k, v) in metrics) {
                    let json = v.toJson().asObject()
                    //空指标过滤
                    if (json.size() > 0) {
                        metricArray.add(json)
                    }
                }
                scopeMetric.put("metrics", metricArray)

                resourceMetrics.add(resourceMetric);

                root.put("resourceMetrics", resourceMetrics)
                writter.writeln(root)
                writter.flush()
            }
        )
        true
    }
    public override func shutdown(): Bool {
        true
    }
    public static func create(resource: IResource): MetricFileExporter {
        return MetricFileExporter(resource)
    }
}
