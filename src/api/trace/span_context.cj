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

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.convert.*
import std.collection.HashMap

public class SpanContext <: Serializable<SpanContext> & ToString {
    private let traceId: String
    private let spanId: String
    private var segmentId: String
    private let traceparent: Array<String>
    private var tracestate: HashMap<String, String>
    private var traceFlags: Int64 = 1
    //是否时远程
    private var remote: Bool = false
    public override func serialize(): DataModel {
        return DataModelStruct().add(field<String>("trace_id", this.traceId)).add(field<String>("span_id", this.spanId))
    }
    public static func deserialize(dm: DataModel): SpanContext {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<SpanContext>.None.getOrThrow()
    }
    public override func toString(): String {
        return this.serialize().toJson().toString()
    }
    public init(
        traceId: String,
        spanId: String,
        traceparent: Array<String>,
        tracestate: HashMap<String, String>,
        segmentId!: String = ""
    ) {
        this.traceId = traceId
        this.spanId = spanId
        this.segmentId = segmentId
        this.traceparent = traceparent
        this.tracestate = tracestate
    }
    public func setRemote(remote: Bool) {
        return this.remote = remote
    }
    public func getTraceparent() {
        return this.traceparent
    }
    public func getTracestate() {
        return this.tracestate
    }
    public func getTraceId(): String {
        return this.traceId;
    }
    public func getSegmentId(): String {
        return this.segmentId;
    }
    public func setSegmentId(segmentId: String) {
        this.segmentId = segmentId
    }
    public func getSpanId(): String {
        return this.spanId;
    }
    public func getLongSpanId(): String {
        return getUnionSpan()[0]
    }
    public func getShortSpanId(): Int64 {
        return getUnionSpan()[1]
    }
    private func getUnionSpan(): (String, Int64) {
        let option = this.spanId.indexOf("_")
        if (let Some(start) <- option) {
            return (this.spanId[0..start], Int64.parse(this.spanId[start + 1..this.spanId.size]))
        }
        throw UnsupportedException("span is invalid.")
    }
    public func getTraceFlags(): Int64 {
        return this.traceFlags;
    }
    public func setRecord(traceFlags: Int64) {
        //执行采样结果刷入traceparent
        this.traceparent[3] = "0" + traceFlags.toString()
        this.traceFlags = traceFlags
    }
}
