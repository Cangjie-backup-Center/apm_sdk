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

public class MetricHolder<T> {
    private static let UP_DOWN_COUNTER_MAP = HashMap<String, T>()
    public static func put(k: String, v: T) {
        UP_DOWN_COUNTER_MAP.putIfAbsent(k, v)
    }
    public static func get(k: String): T {
        UP_DOWN_COUNTER_MAP.get(k).getOrThrow()
    }
}

public class MetricConst {
    let keyValue: String
    let descValue: String
    let unitValue: String
    protected init(keyValue: String, descValue: String, unitValue: String) {
        this.keyValue = keyValue
        this.descValue = descValue
        this.unitValue = unitValue
    }
    public static let REQUEST_ACTIVE_TOTAL_COUNT = MetricConst("app.request.active.total.count", "活动请求数","个")
    public static let REQUEST_ACTIVE_MAX_TIME = MetricConst("app.request.active.max.time", "最大请求时间", "ms")
    public static let RESPONSE_TIME_AVG = MetricConst("app.response-time.avg", "平均响应时间", "ms")
    public static let REQUEST_FAILED = MetricConst("app.request.failed", "请求失败", "个")
    public static let HEAP_USED = MetricConst("cjvm.memory.heap.used", "堆内存已使用内存量", "Byte")
    public static let HEAP_MAX = MetricConst("cjvm.memory.heap.max", "堆内存最大内存量", "Byte")
    public static let HEAP_USED_RATIO = MetricConst("cjvm.heap.used.ratio", "堆内存使用率", "%")
    public static let THREAD_COUNT = MetricConst("cjvm.thread.count", "线程数量", "个")
    public static let THREAD_BLOCKING_COUNT = MetricConst("cjvm.thread.blocking.count", "阻塞线程数量", "个")
    public static let TRACE_QUEUE_SIZE = MetricConst("trace.queue.size", "The number of spans queued", "个")
    public static let TRACE_PROCESSED_SPANS = MetricConst("trace.processed.spans","The number of spans processed by the BatchProcessor.", "个")
    public static let INTERNAL_SPAN_TIMESTAP_SIZE = MetricConst("internal.span.timestap.size", "span时间戳数量", "个")
    public static let INTERNAL_INDENT_SIZE = MetricConst("internal.indent.size", "indent数量", "个")
    public static let INTERNAL_SEQUENCE_SIZE = MetricConst("internal.sequence.size", "sequence数量", "个")
    public static let INTERNAL_SPAN_TYPE_SIZE = MetricConst("internal.span.type.size", "span类型数量", "个")

    public prop key: String {
        get() {
            this.keyValue
        }
    }
    public prop desc: String {
        get() {
            this.descValue
        }
    }
    public prop unit: String {
        get() {
            this.unitValue
        }
    }
}
