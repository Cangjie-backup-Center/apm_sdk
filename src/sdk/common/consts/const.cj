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

package sdk.common.consts

from std import sync.AtomicInt32
from std import collection.concurrent.ConcurrentHashMap
from std import collection.HashMap

public class Consts {
    public static let TRACE_PARENT: String = "traceparent"
    public static let TRACE_STATE: String = "tracestate"
    public static let WEBGATE_TRACE_PARENT: String = "webgate-traceparent"
    public static let WEBGATE_TRACE_STATE: String = "webgate-tracestate"
    public static let IP_ADDRESS: String = "IP_ADDRESS"
    public static let LOG_LEVEL: String = "LOG_LEVEL"
    public static let LOG_TYPE: String = "LOG_TYPE"
    public static let SPAN_TIMESTAP = ConcurrentHashMap<String, HashMap<Int32, Int64>>()
    public static let INDENT = ConcurrentHashMap<String, AtomicInt32>()
    public static let SEQUENCE = ConcurrentHashMap<String, AtomicInt32>()
    public static let SPAN_TYPE = ConcurrentHashMap<String, Int32>()
}
