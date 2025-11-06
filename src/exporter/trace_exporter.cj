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

import std.collection.HashMap
import apm_sdk.api.trace.{IExporter, ITracer}
import apm_sdk.sdk.common.util.HttpClient
import stdx.encoding.json.*
import apm_sdk.sdk.common.util.*
import std.sync.*
import std.time.*
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.api.resource.IResource
import std.collection.*
/*
   trace数据上报
 */
public class TraceExporter <: BaseExporter & IExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.TraceExporter")
    var wgExporterOption: ?WgExporter = None
    protected init(resource: IResource) {
        super(resource)
    }
    public override prop name: String {
        get() {
            return "trace-http"
        }
    }
    public override func export(traces: ArrayList<ITracer>): Bool {
        let body = super.getTraceArray(traces)
        if (super.printOnly) {
            logger.info("exportor trace: ${body}")
        }
        //转发请求至 apm connector
        if (let Some(v) <- super.connector) {
            var response = HttpClient.post(super.connectorHost, body: body.toString())
            logger.debug("exportor connector trace: ${response}")
        }
        //尝试上报webgate
        try {
            if (let Some(v) <- super.webgate) {
                let wgExporter = WgExporter.getInstance(v)
                if (wgExporter.instanceId.isNone()) {
                    return false;
                }
                for (x in 0..body.size()) {
                    var json = body.get(x).getOrThrow().asObject()
                    json.put("agentId", JsonString(wgExporter.instanceId.getOrThrow()))
                }
                let response = HttpClient.post(
                    "${wgExporter.apiHost}/traces/${wgExporter.instanceId.getOrThrow()}",
                    body: body.toString()
                )
                wgExporterOption = wgExporter
                logger.info(
                    "########wg exportor trace ${response.get("status").getOrThrow().asString().getValue()}########")
                return true
            }
        } catch (e: Exception) {
            logger.error("exportor [trace] to webgate error.", e)
            return false;
        }
        //写文件
        FileUtils.rorate(
            FileType.TRACE,
            callback: {
                writter => for (trace in body.getItems()) {
                    //文件写入trace数据
                    writter.writeln(trace)
                    writter.flush()
                }
            }
        )
        return true
    }
    public override func shutdown(): Bool {
        if (let Some(v) <- wgExporterOption) {
            return v.unregister()
        }
        logger.info("trace exporter shutdown success.")
        return true
    }
    public static func builder(resource: IResource): TraceExporterBuilder {
        return TraceExporterBuilder(resource)
    }
}

public class TraceExporterBuilder {
    let exporter: TraceExporter
    public init(resource: IResource) {
        exporter = TraceExporter(resource)
    }
    public func setTimeOut(timeOut: Int64) {
        exporter.timeOut = timeOut
        return this
    }
    public func setHeader(header: HashMap<String, String>) {
        exporter.header = header
        return this
    }
    public func setConnector(connector: String) {
        exporter.connector = connector
        return this
    }
    public func setWebgate(webgate: String) {
        exporter.webgate = webgate
        return this
    }
    public func setPrintOnly(printOnly: Bool) {
        exporter.printOnly = printOnly
        return this
    }
    public func build() {
        if (let Some(v) <- exporter.connector) {
            Consts.OT_TRACE_EXPOTOR = true
        }
        return exporter
    }
}
