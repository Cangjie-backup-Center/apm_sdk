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

package apm_sdk.exporter.metric

import std.collection.HashMap
import std.collection.concurrent.*
import apm_sdk.sdk.common.util.HttpClient
import apm_sdk.sdk.common.log.LoggerFactory
import stdx.encoding.json.*
import apm_sdk.exporter.BaseExporter
import apm_sdk.api.resource.IResource
import apm_sdk.sdk.common.util.*
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.exporter.WgExporter
import apm_sdk.api.metric.IMetricExporter
import apm_sdk.api.metric.MetricData

public class MetricExporter <: BaseExporter & IMetricExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.metric.MetricExporter")
    protected init(resource: IResource) {
        super(resource)
    }
    public override prop name: String {
        get() {
            return "metric-http"
        }
    }
    public override func export(metrics: ConcurrentHashMap<String, MetricData>): Bool {
        let body = super.getMetricArray(metrics)
        if (super.printOnly) {
            for (x in 0..body.size()) {
                var array = body.get(x).getOrThrow().asArray()
                logger.info("exportor metric: ${array}")
            }
        }
        //转发请求至 apm connector
        if (let Some(v) <- super.connector) {
            var response = HttpClient.post(super.connectorHost, body: body.toString())
            logger.debug("exportor connector metric: ${response}")
        }
        //尝试上报wg
        try {
            if (let Some(v) <- super.webgate) {
                let wgExporter = WgExporter.getInstance(v)
                if (wgExporter.instanceId.isNone()) {
                    return false;
                }
                //空指标过滤
                if (body.size() > 0) {
                    for (x in 0..body.size()) {
                        var array = body.get(x).getOrThrow().asArray()
                        for (y in 0..array.size()) {
                            var json = array.get(y).getOrThrow().asObject().get("tags").getOrThrow().asObject()
                            json.put("agentId", JsonString(wgExporter.instanceId.getOrThrow()))
                        }
                        let response = HttpClient.post(
                            "${wgExporter.apiHost}/metrics/${wgExporter.instanceId.getOrThrow()}",
                            body: array.toString()
                        )
                        logger.debug(
                            "********wg exportor metric ${response.get("status").getOrThrow().asString().getValue()}********")
                    }
                }
                return true
            }
        } catch (e: Exception) {
            logger.error("exportor [metric] to webgate error.${e.message}", e)
            return false;
        }
        //写文件
        FileUtils.rorate(
            FileType.METRIC,
            callback: {
                writter => for (metric in body.getItems()) {
                    //文件写入metric数据
                    writter.writeln(metric)
                    writter.flush()
                }
            }
        )

        return true
    }
    public override func shutdown(): Bool {
        logger.info("metric exporter shutdown success.")
        return true
    }
    public static func builder(resource: IResource) {
        return MetricExporterBuilder(resource)
    }
}

public class MetricExporterBuilder {
    let exporter: MetricExporter
    protected MetricExporterBuilder(resource: IResource) {
        exporter = MetricExporter(resource)
    }
    public func setTimeOut(timeOut: Int64) {
        exporter.timeOut = timeOut
        return this;
    }
    public func setHeader(header: HashMap<String, String>) {
        exporter.header = header
        return this;
    }
    public func setConnector(connector: String) {
        exporter.connector = connector
        return this
    }
    public func setPrintOnly(printOnly: Bool) {
        exporter.printOnly = printOnly
        return this
    }
    public func setWebgate(webgate: String) {
        exporter.webgate = webgate
        return this
    }
    public func build() {
        if (let Some(v) <- exporter.connector) {
            Consts.OT_METRIC_EXPOTOR = true
        }
        return exporter
    }
}
