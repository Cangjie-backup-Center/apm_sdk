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
import api.trace.ITracer
from std import fs.*
from std import io.{OutputStream, StringWriter}
import sdk.common.util.*
from std import convert.*
/*
   通过文件存储trace
 */
public class TraceFileExporter <: IExporter {
    private let resource: IResource
    protected init(resource: IResource) {
        this.resource = resource
    }
    public override prop name: String {
        get() {
            return "trace-file"
        }
    }
    public override func export(traces: ArrayList<ITracer>): Bool {
        FileUtils.rorate(
            FileType.TRACE,
            callback: {
                writter => for (trace in traces) {
                    //上报trace
                    let root = JsonObject()
                    let resourceSpans = JsonArray()
                    let resourceSpan = resource.toJson().asObject()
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
                    writter.writeln(root)
                    writter.flush()
                }
            }
        )
        true
    }
    public override func shutdown(): Bool {
        true
    }
    public static func builder(resource: IResource): TraceFileExporterBuilder {
        return TraceFileExporterBuilder(resource)
    }
}
public sealed class TraceFileExporterBuilder {
    let exporter: TraceFileExporter
    public init(resource: IResource) {
        exporter = TraceFileExporter(resource)
    }
    public func build() {
        return exporter
    }
}
