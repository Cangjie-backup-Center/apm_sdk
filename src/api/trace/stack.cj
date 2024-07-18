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

package api.trace

from serialization import serialization.*
from encoding import json.*
import sdk.common.util.CommonUtils


public class Stack <: ToString & Serializable<Stack> {
    private let threadId: Int64
    private let threadName: String
    private var createTime: Int64 = CommonUtils.timestamp()
    public var stack: String
    public init(ex: Exception) {
        let thread = Thread.currentThread
        this.threadId = thread.id
        this.threadName = thread.name
        let stacks = ex.getStackTrace()
        let builder = StringBuilder()
        for (stack in stacks) {
            builder.append(stack.declaringClass)
            builder.append(".")
            builder.append(stack.methodName)
            builder.append("(")
            builder.append(stack.fileName)
            builder.append(":")
            builder.append(stack.lineNumber)
            builder.append(")")
        }
        this.stack = builder.toString()
    }
    public static func create(e: Exception) {
        return Stack(e)
    }
    public override func serialize(): DataModel {
        return DataModelStruct().add(field<Int64>("threadId", this.threadId)).add(
            field<String>("threadName", this.threadName)).add(field<Int64>("createTime", this.createTime)).add(
            field<String>("stack", this.stack))
    }
    public static func deserialize(dm: DataModel): Stack {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<Stack>.None.getOrThrow()
    }
    public override func toString() {
        return this.serialize().toJson().toString()
    }
}
