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

package apm_sdk.api.trace

import apm_sdk.api.trace.enums.*
import std.collection.HashMap
import apm_sdk.api.resource.Attributes
import stdx.serialization.serialization.*

public interface ISpan <: Serializable<ISpan> & ToString {
    func setStatus(code: SpanStatus, msg: String): ISpan {
        return this
    }
    func getSpanContext(): SpanContext
    func getParentId(): String
    func makeCurrent(): IScope
    func end(): Unit
    static func current(): ISpan {
        return TraceHolder.span
    }
    func addAttribute(key: String, value: String): ISpan {
        return this
    }
    func addAttribute(key: String, value: Float64): ISpan {
        return this
    }
    func addAttribute(key: String, value: Int64): ISpan {
        return this
    }
    func addAttribute(key: String, value: Bool): ISpan {
        return this
    }
    func addAttribute(key: SemanticAttributes, value: String): ISpan {
        return this
    }
    func addEvent(name: String): ISpan {
        return this
    }
    func addEvent(name: String, tags: Attributes): ISpan {
        return this
    }
    func recordException(ex: Exception): ISpan {
        return this
    }
    func setFlowType(spanType: FlowType): ISpan {
        return this
    }
    func setSql(sql: String): ISpan {
        return this
    }
    func setSqlParameters(sqlParameters: String): ISpan {
        return this
    }
    func setCompent(compent: Compent): ISpan {
        return this
    }
    func setEndPoint(endpoint: EndPoint): ISpan {
        return this
    }
    func toSpanData(): ISpanData
    override func serialize(): DataModel {
        return DataModelStruct()
    }
    static func deserialize(dm: DataModel): ISpan {
        return Option<ISpan>.None.getOrThrow()
    }
}
