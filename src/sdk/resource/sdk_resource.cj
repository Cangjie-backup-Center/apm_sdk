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

package sdk.resource

import api.resource.enums.ResourceAttributes
import api.resource.IResource
from serialization import serialization.*
from encoding import json.*
import api.resource.enums.*
import api.resource.Attributes

public class SdkResource <: IResource {
    private let schemaUrl: String
    private static let ATTRIBUTES = Attributes.default()
    private init(schemaUrl: String) {
        this.schemaUrl = schemaUrl
    }
    static init() {
        ATTRIBUTES.addString(ResourceAttributes.SERVICE.value(), "unknown_service:cangjie")
        ATTRIBUTES.addString(ResourceAttributes.TELEMETRY_SDK_NAME.value(), "apm_sdk")
        ATTRIBUTES.addString(ResourceAttributes.TELEMETRY_SDK_LANGUAGE.value(), "cangjie")
        ATTRIBUTES.addString(ResourceAttributes.TELEMETRY_SDK_VERSION.value(), "1.0.0")
        ATTRIBUTES.addString(ResourceAttributes.SOURCE.value(), "apm")
    }

    public override func attribute(key: ResourceAttributes, value: String): IResource {
        this.attribute(key.value(), value)
        return this
    }
    public override func attribute(key: String, value: String): IResource {
        ATTRIBUTES.addString(key, value)
        return this
    }
    public override func attribute(attribute: Attributes): IResource {
        ATTRIBUTES.addAll(attribute)
        return this
    }
    public override func getAttributes(): Attributes {
        return ATTRIBUTES
    }
    public override func getAttribute(key: ResourceAttributes): String {
        return ATTRIBUTES.get(key.value())
    }
    public override func getSchemaUrl(): String {
        return this.schemaUrl
    }
    public static func create(schemaUrl!: String = "https://opentelemetry.io/schemas/1.27.0"): IResource {
        return SdkResource(schemaUrl)
    }
    public override func serialize(): DataModel {
        let data = JsonObject()
        data.put("schemaUrl", JsonString(this.schemaUrl))
        let resource = JsonObject()
        resource.put("attributes", ATTRIBUTES.otSerialize())
        data.put("resource", resource)
        return DataModel.fromJson(data)
    }
    public static func deserialize(dm: DataModel): IResource {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<IResource>.None.getOrThrow()
    }
}
