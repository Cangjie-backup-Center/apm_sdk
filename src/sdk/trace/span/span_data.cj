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

package sdk.trace.span

import api.trace.{SpanContext, ISpanData}
import api.trace.enums.*
from serialization import serialization.*
from encoding import json.*
import api.resource.Attributes
from std import time.{Duration}

public class SpanData <: ISpanData & Serializable<SpanData> {
    private let name: String
    private let kind: SpanKind
    private let context: SpanContext
    private let parentId: String
    private let startTime: String
    private let endTime: String
    private let attributes: Attributes
    private let events: ArrayList<Event>
    private let links: ArrayList<Link>
    private var statusCode: SpanStatus
    private var statusMsg: String
    public init(
        name: String,
        kind: SpanKind,
        context: SpanContext,
        parentId: String,
        startTime: Duration,
        endTime: Duration,
        attributes: Attributes,
        events: ArrayList<Event>,
        links: ArrayList<Link>,
        statusCode: SpanStatus,
        statusMsg: String
    ) {
        this.name = name
        this.kind = kind
        this.context = context
        this.parentId = parentId
        this.startTime = CommonUtils.nano(startTime)
        this.endTime = CommonUtils.nano(endTime)
        this.attributes = attributes
        this.events = events
        this.links = links
        this.statusCode = statusCode
        this.statusMsg = statusMsg
    }
    public override func serialize(): DataModel {
        return DataModelStruct().add(field<String>("name", this.name)).add(
            field<String>("kind", this.kind.value())).add(field<SpanContext>("context", this.context)).add(
            field<String>("parent_id", this.parentId)).add(field<String>("start_time", this.startTime)).add(
            field<String>("end_time", this.endTime)).add(field<Attributes>("attributes", this.attributes)).add(
            field<ArrayList<Event>>("events", this.events)).add(field<ArrayList<Link>>("links", this.links)).add(
            field<String>("status_code", this.statusCode.value())).add(field<String>("status_msg", this.statusMsg))
    }
    public static func deserialize(dm: DataModel): SpanData {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<SpanData>.None.getOrThrow()
    }
    public override func toJson():JsonValue {
        return this.serialize().toJson()
    }
}

public class EmptySpanData <: ISpanData {
    public static func instance() {
        EmptySpanData()
    }
}
