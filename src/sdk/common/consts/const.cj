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

package apm_sdk.sdk.common.consts

import std.sync.AtomicInt32
import std.collection.concurrent.ConcurrentHashMap
import std.collection.{HashSet, HashMap}
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.resource.SdkResource
import apm_sdk.api.resource.IResource
import apm_sdk.api.resource.enums.ResourceAttributes

public class Consts {
    public static let WAS_TYPE: String = "wasType"
    public static let END_TIME: String = "endTime"
    public static let AGENT_PATH: String = "agentPath"
    public static let VERSION: String = "java.version"
    public static let START_TIME: String = "startTime"
    public static let INSTNACE_ID: String = "instanceId"
    public static let TRACE_STATE: String = "tracestate"
    public static let TRACE_PARENT: String = "traceparent"
    public static let WEBGATE_TRACE_STATE: String = "webgate-tracestate"
    public static let WEBGATE_TRACE_PARENT: String = "webgate-traceparent"
    public static let PRODUCT: Attributes = Attributes.of(ResourceAttributes.SOURCE.value(), "apm")
    public static let SDK_RESOURCE = SdkResource.create()

    public static var CURRENT_RESOURCE: ?IResource = None
    public static let EXCEPTION_CACHE = ThreadLocal<HashSet<Int64>>()
    public static let INDENT = ConcurrentHashMap<String, AtomicInt32>()
    public static let SEQUENCE = ConcurrentHashMap<String, AtomicInt32>()
    public static let SPAN_TIMESTAMP = ConcurrentHashMap<String, HashMap<Int32, Int64>>()
    public static let TOTAL_ACTIVE_COUNT_MAP = ConcurrentHashMap<Int64, Int64>()
    public static var OT_TRACE_EXPOTOR = false
    public static var OT_METRIC_EXPOTOR = false
    public static func getResource(): IResource {
        let resource = CURRENT_RESOURCE.getOrThrow()
        return resource
    }
}
