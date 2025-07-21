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
package apm_sdk.sdk.trace

import stdx.serialization.serialization.*
import stdx.encoding.json.*

public class Instance <: Serializable<Instance> {
    private var serviceStr: String = ""
    private var serviceType: String = ""

    public func setServiceStr(serviceStr: String) {
        this.serviceStr = serviceStr
        return this
    }
    public func setServiceType(serviceType: String) {
        this.serviceType = serviceType
        return this
    }

    public override func serialize(): DataModel {
        let dm = DataModelStruct().add(field<String>("serviceStr", this.serviceStr)).add(
            field<String>("serviceType", this.serviceType))
        return dm
    }
    public static func deserialize(dm: DataModel): Instance {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<Instance>.None.getOrThrow()
    }
}