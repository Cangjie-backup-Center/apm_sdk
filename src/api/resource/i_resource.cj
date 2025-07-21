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

package apm_sdk.api.resource

import apm_sdk.api.resource.enums.ResourceAttributes
import std.collection.HashMap
import stdx.serialization.serialization.*
import stdx.encoding.json.*

public interface IResource <: Serializable<IResource> & ToString {
    func attribute(attribute: Attributes): IResource
    func attribute(key: ResourceAttributes, value: String): IResource
    func attribute(key: String, value: String): IResource
    func getAttributes(): Attributes
    func getAttribute(key: ResourceAttributes): String
    func getSchemaUrl(): String
    override func serialize(): DataModel {
        return DataModelStruct()
    }
    static func deserialize(dm: DataModel): IResource {
        return Option<IResource>.None.getOrThrow()
    }
    func toJson(): JsonValue {
        return this.serialize().toJson()
    }
    override func toString() {
        return this.toJson().toString()
    }
}
