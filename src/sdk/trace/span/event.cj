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

import sdk.common.util.CommonUtils
from serialization import serialization.*
from encoding import json.*
from std import collection.ArrayList
from std import collection.HashMap
import api.resource.Attributes
from std import time.{Duration}

public open class Event <: Serializable<Event> {
    private let name: String
    private var time: Duration = CommonUtils.unixTimeStamp()
    private var tags: Attributes = Attributes.default()

    public init(name: String) {
        this.name = name
    }
    public init(name: String, tags: Attributes) {
        this.name = name
        this.tags = tags
    }
    public func otSerialize(): DataModel {
        let dm = DataModelStruct().add(field<String>("name", this.name)).add(
            field<String>("timeUnixNano", CommonUtils.nanoString(this.time))).toJson().asObject()
        if (tags.otSerialize().size() > 0) {
            dm.put("attributes", this.tags.otSerialize())
        }
        return DataModel.fromJson(dm)
    }
    public override func serialize(): DataModel {
        let dm = DataModelStruct().add(field<String>("name", this.name)).add(
            field<Int64>("time", this.time.toMilliseconds())).toJson().asObject()
        if (tags.otSerialize().size() > 0) {
            dm.put("tags", this.tags.serialize().toJson())
        }
        return DataModel.fromJson(dm)
    }
    public static func deserialize(dm: DataModel): Event {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<Event>.None.getOrThrow()
    }
}
