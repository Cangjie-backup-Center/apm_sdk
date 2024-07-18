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

package api.metric

from std import format.*
from std import convert.*
from std import sync.*

public class Bigdecimal {
    private var value: Float64
    public init(value: Float64) {
        this.value = value
    }
    public func reset() {
        value = 0.0
    }
    public func set(v: Float64) {
        this.value = v
        return this
    }
    public func add(v: Float64) {
        value += v
        return this
    }
    public func getValue(): Float64 {
        return Float64.parse(value.format("0.2"))
    }
}
public class Long {
    private var value: Int64
    public init(value: Int64) {
        this.value = value
    }
    public static func instance() {
        return Long(0)
    }
    public func getValue(): Int64 {
        return value
    }
}