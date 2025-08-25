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

import std.collection.concurrent.ConcurrentHashMap
import std.regex.*
import apm_sdk.api.resource.IResource
import apm_sdk.api.trace.*
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.common.consts.Consts
import std.collection.*
import stdx.encoding.json.*
import apm_sdk.api.metric.*
import stdx.encoding.json.*
import stdx.serialization.serialization.*

public abstract class BaseExporter {
    protected let resource: IResource
    private var timeOutValue: Int64 = 3000
    private var connectorHostValue: String = "http://localhost:8900"
    private var connectorValue: ?String = None
    private var webgateValue: ?String = None
    private var printOnlyValue: Bool = false
    private var headerValue: HashMap<String, String> = HashMap<String, String>()
    private static let logger = LoggerFactory.instance(name: "exporter.BaseExporter")
    public init(resource: IResource) {
        Consts.CURRENT_RESOURCE = resource
        this.resource = resource
    }
    protected open prop name: String
    protected mut prop connectorHost: String {
        get() {
            let regex = Regex("^http[s]?://.*")
            if (!regex.matches(connectorHostValue)) {
                throw UnsupportedException("connector host [${connectorHostValue}] not valid.")
            }
            return connectorHostValue
        }
        set(value) {
            connectorHostValue = value
        }
    }
    public mut open prop timeOut: Int64 {
        get() {
            return timeOutValue
        }
        set(value) {
            timeOutValue = value
        }
    }
    public mut open prop header: HashMap<String, String> {
        get() {
            return headerValue
        }
        set(value) {
            headerValue = value
        }
    }
    public mut open prop connector: ?String {
        get() {
            return connectorValue
        }
        set(value) {
            connectorValue = value
        }
    }
    public mut open prop printOnly: Bool {
        get() {
            return printOnlyValue
        }
        set(value) {
            printOnlyValue = value
        }
    }
    public mut open prop webgate: ?String {
        get() {
            return webgateValue
        }
        set(value) {
            webgateValue = value
        }
    }
    protected func getTraceArray(traces: ArrayList<ITracer>) {
        let rootArray = JsonArray()
        for (trace in traces) {
            if (let Some(v) <- connector) {
                rootArray.add(otTrace(trace))
            } else {
                //组装wg需要trace数据
                let json = trace.toJson()
                rootArray.add(json)
            }
        }
        if (let Some(v) <- connector) {
            connectorHost = "${v}/api/v1/traces/ot"
        }
        return rootArray
    }
    protected func getMetricArray(metrics: ConcurrentHashMap<String, MetricData>) {
        let rootArray = JsonArray()
        if (let Some(c) <- connector) {
            rootArray.add(otMetric(metrics))
        } else {
            //保证该metric第一个执行
            let totalGuage = metrics.get(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key)
            if (let Some(v) <- totalGuage) {
                rootArray.add(v.toJson().asArray())
            }
            for ((k, v) in metrics) {
                if (k != MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key) {
                    //组装wg需要metric数据
                    let metric = v.toJson().asArray()
                    if (metric.size() > 0) {
                        rootArray.add(metric)
                    }
                }
            }
        }
        if (let Some(v) <- connector) {
            connectorHost = "${v}/api/v1/metrics/ot"
        }
        return rootArray
    }
    protected func otTrace(trace: ITracer) {
        //构建trace
        let root = JsonObject()
        let resourceSpans = JsonArray()
        let resourceSpan = this.resource.toJson().asObject()
        let scopeSpans = JsonArray()

        let scopeSpan = JsonObject()
        if (let Some(v) <- trace.scopeInfo().getSchemaUrl()) {
            scopeSpan.put("schemaUrl", JsonString(v))
        }
        scopeSpan.put("scope", trace.scopeInfo().serialize().toJson())
        scopeSpans.add(scopeSpan)
        let spanArray = JsonArray()
        resourceSpan.put("scopeSpans", scopeSpans)
        let spans = trace.spanList()
        for (span in spans) {
            spanArray.add(span.toSpanData().toJson())
        }
        scopeSpan.put("spans", spanArray)
        resourceSpans.add(resourceSpan);
        root.put("resourceSpans", resourceSpans)
        return root
    }
    protected func otMetric(metrics: ConcurrentHashMap<String, MetricData>) {
        //构建metric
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
        return root
    }
}
