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
import apm_sdk.sdk.common.util.CommonUtils

public class TraceStack <: ToString & Serializable<TraceStack> {
    private let threadId: Int64
    private var threadName: String
    private let createTime: Int64
    public var stack: String
    public init(createTime: Int64, ex: Exception) {
        let thread = Thread.currentThread
        this.threadId = thread.id
        this.threadName = thread.name
        this.createTime = createTime
        if (this.threadName.isEmpty()) {
            this.threadName = "cangjie-worker-thread-${thread.id}"
        }
        this.stack = CommonUtils.getStackTrace(ex)
    }
    public static func create(createTime: Int64, e: Exception) {
        return TraceStack(createTime, e)
    }
    public override func serialize(): DataModel {
        return DataModelStruct()
            .add(field<Int64>("threadId", this.threadId))
            .add(field<String>("threadName", this.threadName))
            .add(field<Int64>("createTime", this.createTime))
            .add(field<String>("stack", this.stack))
    }
    public static func deserialize(dm: DataModel): TraceStack {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<TraceStack>.None.getOrThrow()
    }
    public override func toString() {
        return this.serialize().toJson().toString()
    }
}
