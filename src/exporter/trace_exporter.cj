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

from std import collection.HashMap
import api.trace.{IExporter, ITracer}
import sdk.common.util.HttpClient
from encoding import json.*
import sdk.common.util.*
from std import sync.sleep
from std import time.{Duration, DurationExtension}

/*
   trace数据上报
 */
public class TraceExporter <: BaseExporter & IExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.HttpExporter")
    protected init(resource: IResource) {
        super(resource)
    }
    public override prop name: String {
        get() {
            return "trace-http"
        }
    }
    public override func export(traces: ArrayList<ITracer>): Bool {
        //转发请求至 apm connector
        if (let Some(v) <- super.connector) {
            let body = super.getTraceArray(traces).toString()
            var json = HttpClient.post(super.connectorHost, body: body)
            logger.debug("exportor connector trace: ${json}")
            /* logger.error("exportor connector trace: ${body}") */
            return true
        }
        FileUtils.rorate(
            FileType.TRACE,
            callback: {
                writter => for (trace in super.getTraceArray(traces).getItems()) {
                    //文件写入trace数据
                    writter.writeln(trace)
                    writter.flush()
                }
            }
        )
        return true
    }
    public override func shutdown(): Bool {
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
    public func setConnector(connector: (String, SdkDataformat)) {
        exporter.connector = connector
        return this
    }
    public func build() {
        if (let Some(v) <- exporter.connector) {
            CommonUtils.OT_TRACE_EXPOTOR = v[1].value() == SdkDataformat.OT.value()
        }
        return exporter
    }
}
