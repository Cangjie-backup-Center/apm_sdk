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

package apm_sdk.sdk.trace.span

import apm_sdk.api.trace.{SpanContext, ISpanData}
import apm_sdk.api.trace.enums.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import apm_sdk.api.resource.Attributes
import std.time.*
import std.collection.*
import apm_sdk.sdk.common.util.*

public class SpanData <: ISpanData & Serializable<SpanData> {
    private let name: String
    private let kind: SpanKind
    private let context: SpanContext
    private let parentId: (String, Int64)
    private let startTime: String
    private let endTime: String
    private let attributes: Attributes
    private let events: ArrayList<Event>
    private let links: ArrayList<Link>
    private var statusCode: SpanStatus
    private var statusMsg: String
    private let flowType: FlowType
    public init(
        name: String,
        kind: SpanKind,
        context: SpanContext,
        parentId: (String, Int64),
        startTime: Duration,
        endTime: Duration,
        attributes: Attributes,
        events: ArrayList<Event>,
        links: ArrayList<Link>,
        statusCode: SpanStatus,
        statusMsg: String,
        flowType: FlowType
    ) {
        this.name = name
        this.kind = kind
        this.context = context
        this.parentId = parentId
        this.startTime = CommonUtils.nanoString(startTime)
        this.endTime = CommonUtils.nanoString(endTime)
        this.attributes = attributes
        this.events = events
        this.links = links
        this.statusCode = statusCode
        this.statusMsg = statusMsg
        this.flowType = flowType
    }
    public override func serialize(): DataModel {
        let dm = DataModelStruct()
            .add(field<String>("name", this.name))
            .add(field<String>("kind", this.kind.value()))
            .add(field<String>("traceId", this.context.getTraceId()))
            .add(field<String>("spanId", this.context.getLongSpanId()))
            .add(field<String>("parentSpanId", this.parentId[0]))
            .add(field<String>("startTimeUnixNano", this.startTime))
            .add(field<String>("endTimeUnixNano", this.endTime))
            .toJson()
            .asObject()
        let status = JsonObject()
        status.put("message", JsonString(this.statusMsg))
        status.put("code", JsonString(this.statusCode.value()))
        dm.put("status", status)
        //扩展字段开始
        attributes.addString("spanType", this.flowType.value())
        attributes.addInt("shortSpanId", this.context.getShortSpanId())
        attributes.addInt("shortParentId", this.parentId[1])
        //扩展字段结束
        if (attributes.otSerialize().size() > 0) {
            dm.put("attributes", this.attributes.otSerialize())
        }
        if (events.size > 0) {
            let eventArray = JsonArray()
            for (x in events) {
                eventArray.add(x.otSerialize().toJson())
            }
            dm.put("events", eventArray)
        }
        if (links.size > 0) {
            let linkArray = JsonArray()
            for (x in links) {
                linkArray.add(x.otSerialize().toJson())
            }
            dm.put("links", linkArray)
        }
        return DataModel.fromJson(dm)
    }
    public static func deserialize(dm: DataModel): SpanData {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<SpanData>.None.getOrThrow()
    }
    public override func toJson(): JsonValue {
        return this.serialize().toJson()
    }
}

public class EmptySpanData <: ISpanData {
    public static func instance() {
        EmptySpanData()
    }
}
