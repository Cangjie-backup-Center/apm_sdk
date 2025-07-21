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

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import apm_sdk.api.trace.enums.*
import apm_sdk.api.trace.{SpanContext, ISpanData}
import apm_sdk.api.resource.Attributes

public open class Link <: Serializable<Link> {
    private var linkType: RefType
    private let context: SpanContext
    private var tags: Attributes = Attributes.default()
    public init(context: SpanContext, tags: Attributes, linkType: RefType) {
        this.context = context
        this.tags = tags
        this.linkType = linkType
    }

    public override func serialize(): DataModel {
        return DataModelStruct().add(field<String>("traceId", this.context.getTraceId())).add(
            field<String>("segmentId", this.context.getSegmentId())).add(
            field<String>("spanId", this.context.getLongSpanId())).add(field<Attributes>("tags", this.tags)).add(
            field<Int32>("type", linkType.value()))
    }
    public func otSerialize(): DataModel {
        let dm = DataModelStruct().add(field<String>("traceId", this.context.getTraceId())).add(
            field<String>("spanId", this.context.getLongSpanId())).toJson().asObject()
        if (tags.size() > 0) {
            dm.put("attributes", this.tags.otSerialize())
        }
        return DataModel.fromJson(dm)
    }

    public static func deserialize(dm: DataModel): Link {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<Link>.None.getOrThrow()
    }
}
