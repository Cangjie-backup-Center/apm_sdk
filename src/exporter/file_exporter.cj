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
import sdk.common.consts.Consts
import sdk.common.util.*
from std import convert.*
/*
   通过文件存储trace
 */
public class FileExporter <: IExporter {
    public override prop name: String {
        get() {
            return "file"
        }
    }
    private static let RESOURCED = AtomicBool(false)
    public override func export(traces: ArrayList<ITracer>): Bool {
        FileUtils.rorate(
            FileType.TRACE,
            callback: {
                writter =>
                //写入resource
                if (RESOURCED.compareAndSwap(false, true)) {
                    writter.writeln(traces[0].getResource().toJson())
                }
                for (trace in traces) {
                    //上报trace
                    let spans = trace.spanList()
                    for (span in spans) {
                        writter.writeln(span.toSpanData().toJson())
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
    public static func builder(): FileExporterBuilder {
        return FileExporterBuilder()
    }
}
public sealed class FileExporterBuilder {
    let exporter: FileExporter
    public init() {
        exporter = FileExporter()
    }
    public func build() {
        return exporter
    }
}
