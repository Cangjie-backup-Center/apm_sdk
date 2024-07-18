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
import api.trace.IExporter
/*
   通过webgate http接口上报trace
 */
public class WebGateHttpExporter <: IExporter {
    private var headerValue: HashMap<String, String> = HashMap<String, String>()
    private var timeOutValue: Int64 = 3000
    private var endPointValue: String = ""
    private static let logger = ApmLogger("exporter.FileExporter")
    public override prop name: String {
        get() {
            return "webgate-http"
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
    public mut override prop endPoint: String {
        get() {
            return endPointValue
        }
        set(value) {
            endPointValue = value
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
    public override func export(traces: ArrayList<ITracer>): Bool {
        //webgate上报逻辑（二期），暂时日志输出
        for (trace in traces) {
            logger.info("wg exportor: ${trace}")
        }
        true
    }
    public override func shutdown(): Bool {
        true
    }
    public static func builder(): WebGateHttpExporterBuilder {
        return WebGateHttpExporterBuilder()
    }
}
public class WebGateHttpExporterBuilder {
    let exporter: WebGateHttpExporter
    public init() {
        exporter = WebGateHttpExporter()
    }
    public func setTimeOut(timeOut: Int64) {
        exporter.timeOut = timeOut
        return this;
    }
    public func setEndPoint(endPoint: String) {
        exporter.endPoint = endPoint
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
