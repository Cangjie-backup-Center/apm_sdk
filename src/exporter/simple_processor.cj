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

import apm_sdk.api.trace.*
import apm_sdk.api.resource.IResource
import std.collection.*


public class SimpleProcessor <: IProcessor {
    private let exporter: IExporter
    private let sampled: Bool
    public init(exporter: IExporter, sampled: Bool) {
        this.exporter = exporter
        this.sampled = sampled
    }
    public override func process(tracer: ITracer): Bool {
        //全部span执行完毕标记
        return exporter.export(ArrayList<ITracer>([tracer]))
    }
    public static func create(exporter: IExporter): IProcessor {
        return SimpleProcessor(exporter, true)
    }
    public override func shutdown(): Bool {
        return exporter.shutdown()
    }
    public override func forceFlush(): Bool {
        return true
    }
    public override func toString(): String {
        "SimpleProcessor"
    }
}
