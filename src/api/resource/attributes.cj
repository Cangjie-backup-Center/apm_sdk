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

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.collection.HashMap
import apm_sdk.sdk.common.log.LoggerFactory

public class Attributes <: Serializable<Attributes> & Hashable & Equatable<Attributes> & ToString {
    public static let logger = LoggerFactory.instance(name: "api.resource.Attributes")
    private let json = JsonObject()
    private init() {
    }
    public operator override func ==(that: Attributes): Bool {
        return that.json.toString() == json.toString()
    }
    public operator override func !=(that: Attributes): Bool {
        return that.json.toString() != json.toString()
    }
    public override func hashCode() {
        let prime = 31
        var result = 1
        result = prime * result + this.json.toString().hashCode()
        return result
    }
    public func isEmpty() {
        json.size() <= 0
    }
    private init(key: String, value: String) {
        this.addString(key, value)
    }
    private init(key: String, value: Float64) {
        this.addFloat(key, value)
    }
    private init(key: String, value: Int64) {
        this.addInt(key, value)
    }
    private init(key: String, value: Bool) {
        this.addBool(key, value)
    }
    public func get(key: String) {
        return this.get(key, "Undefined")
    }
    public func get(key: String, default: String) {
        if (let Some(v) <- this.json.get(key)) {
            return v.asString().getValue()
        }
        return default
    }
    public func clear() {
        this.json.getFields().clear()
    }
    public func size() {
        return this.json.size()
    }
    private func getAll() {
        return this.json
    }
    public func addString(key: String, value: String) {
        if (this.exists(key)) {
            logger.warn("the key [${key}] is exists already,overwritten by new value [${value}].")
        }
        this.json.put(key, JsonString(value))
        return this
    }
    public func addFloat(key: String, value: Float64) {
        if (this.exists(key)) {
            logger.warn("the key [${key}] is exists already,overwritten by new value [${value}].")
        }
        this.json.put(key, JsonFloat(value))
        return this
    }
    public func addInt(key: String, value: Int64) {
        if (this.exists(key)) {
            logger.warn("the key [${key}] is exists already,overwritten by new value [${value}].")
        }
        this.json.put(key, JsonInt(value))
        return this
    }
    public func addBool(key: String, value: Bool) {
        if (this.exists(key)) {
            logger.warn("the key [${key}] is exists already,overwritten by new value [${value}].")
        }
        this.json.put(key, JsonBool(value))
        return this
    }
    public func exists(key: String): Bool {
        return !this.json.get(key).isNone()
    }
    public func addAll(value: HashMap<String, String>) {
        if (!value.isEmpty()) {
            for ((k, v) in value) {
                this.json.put(k, JsonString(v))
            }
        }
        return this
    }
    public func addAll(value: Attributes) {
        if (value.getAll().size() > 0) {
            for ((k, v) in value.getAll().getFields()) {
                if (this.exists(k)) {
                    logger.warn("the key [${k}] is exists already,overwritten by new value [${v}].")
                }
                this.json.put(k, v)
            }
        }
        return this
    }
    public static func default() {
        return Attributes()
    }
    public static func of(key: String, value: String) {
        return Attributes(key, value)
    }

    public static func of(key: String, value: Float64) {
        return Attributes(key, value)
    }

    public static func of(key: String, value: Int64) {
        return Attributes(key, value)
    }

    public static func of(key: String, value: Bool) {
        return Attributes(key, value)
    }
    public func otSerialize(): JsonArray {
        let datas = JsonArray()
        for ((k, v) in this.json.getFields()) {
            match (v.kind()) {
                case JsBool =>
                    let data = JsonObject()
                    data.put("key", JsonString(k))
                    let value = JsonObject()
                    value.put("boolValue", v.asBool())
                    data.put("value", value)
                    datas.add(data)
                    continue
                case JsFloat =>
                    let data = JsonObject()
                    data.put("key", JsonString(k))
                    let value = JsonObject()
                    value.put("doubleValue", v.asFloat())
                    data.put("value", value)
                    datas.add(data)
                    continue
                case JsInt =>
                    let data = JsonObject()
                    data.put("key", JsonString(k))
                    let value = JsonObject()
                    value.put("intValue", v.asInt())
                    data.put("value", value)
                    datas.add(data)
                    continue
                case JsString =>
                    let data = JsonObject()
                    data.put("key", JsonString(k))
                    let value = JsonObject()
                    value.put("stringValue", v.asString())
                    data.put("value", value)
                    datas.add(data)
                    continue
                case _ => print("none match.")
            }
        }
        return datas
    }
    public override func serialize(): DataModel {
        return DataModel.fromJson(json)
    }
    public static func deserialize(dm: DataModel): Attributes {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<Attributes>.None.getOrThrow()
    }
    public override func toString() {
        return this.serialize().toJson().toString()
    }
}
