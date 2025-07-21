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

import std.collection.*

public open class Context {
    private var traceparent: Array<String>
    private let tracestate: HashMap<String, String>
    /*
       跨线程/进程的Span
     */
    private let propagatedSpan: ?ISpan
    private static let CONTEXT: ThreadLocal<Context>
    static init() {
        CONTEXT = ThreadLocal<Context>()
    }
    public init(traceparent: Array<String>, tracestate: HashMap<String, String>, propagatedSpan: ?ISpan) {
        this.traceparent = traceparent
        this.tracestate = tracestate
        this.propagatedSpan = propagatedSpan
    }
    public static func currentOption(): ?Context {
        return CONTEXT.get()
    }
    public static func current(): Context {
        return currentOption().getOrThrow()
    }
    public static func set(value: Context) {
        //初始化trace赋值
        CONTEXT.set(value)
    }
    public static func finish() {
        CONTEXT.set(None)
    }
    public func getPropagatedSpan(): ?ISpan {
        return this.propagatedSpan
    }
    public func getParentId(): String {
        return this.traceparent.get(2).getOrThrow()
    }
    public func getTraceparent() {
        return this.traceparent
    }
    public func getTracestate() {
        return this.tracestate
    }
    public open func setTraceparent(traceparent: Array<String>) {
        this.traceparent = traceparent
    }
}
