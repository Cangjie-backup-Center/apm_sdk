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

package apm_sdk.api.metric

import std.collection.HashMap

public class MetricHolder<T> {
    private static let UP_DOWN_COUNTER_MAP = HashMap<String, Any>()
    public static func put(k: String, v: T) {
        UP_DOWN_COUNTER_MAP.add(k, v)
    }
    public static func get(k: String): T {
        (UP_DOWN_COUNTER_MAP.get(k).getOrThrow() as T).getOrThrow()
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
    public static let REQUEST_ACTIVE_TOTAL_COUNT = MetricConst(
        "app.request.active.total.count",
        "活动请求数",
        "个"
    )
    public static let REQUEST_RPS = MetricConst(
        "app.rps",
        "每秒rps",
        "个"
    )
    public static let REQUEST_TPS = MetricConst(
        "app.tps",
        "每秒tps",
        "个"
    )
    public static let REQUEST_ACTIVE_0_2_COUNT = MetricConst(
        "app.request.active.cost0-2.count",
        "活动请求数[0-3)秒",
        "s"
    )
    public static let REQUEST_ACTIVE_3_4_COUNT = MetricConst(
        "app.request.active.cost3-4.count",
        "活动请求数[3-5)秒",
        "s"
    )
    public static let REQUEST_ACTIVE_5_7_COUNT = MetricConst(
        "app.request.active.cost5-7.count",
        "活动请求数[5-8)秒",
        "s"
    )
    public static let REQUEST_ACTIVE_8_OVER_COUNT = MetricConst(
        "app.request.active.cost8-over.count",
        "活动请求数[8-∞)秒",
        "s"
    )
    public static let GC_COUNT = MetricConst("jvm.gc.count", "Full GC次数", "个")
    public static let GC_TIME = MetricConst("jvm.gc.time", "Full GC时间", "ms")
    public static let REQUEST_ACTIVE_MAX_TIME = MetricConst("app.request.active.max.time", "最大请求时间", "ms")
    public static let RESPONSE_TIME_AVG = MetricConst("app.response-time.avg", "平均响应时间", "ms")
    public static let REQUEST_FAILED = MetricConst("app.request.failed", "请求失败", "个")
    public static let HEAP_USED = MetricConst("jvm.memory.heap.used", "堆内存已使用内存量", "Byte")
    public static let HEAP_MAX = MetricConst("jvm.memory.heap.max", "堆内存最大内存量", "Byte")
    public static let HEAP_USED_RATIO = MetricConst("jvm.memory.heap.used.ratio", "堆内存使用率", "%")
    public static let THREAD_COUNT = MetricConst("jvm.thread.count", "线程数量", "个")
    public static let THREAD_BLOCKING_COUNT = MetricConst("jvm.thread.blocking.count", "阻塞线程数量", "个")
    public static let TRACE_QUEUE_SIZE = MetricConst("trace.queue.size", "队列中的span数量", "个")
    public static let TRACE_PROCESSED_SPANS = MetricConst(
        "trace.processed.spans",
        "已经批量export的span集合数量",
        "个"
    )
    public static let INTERNAL_SPAN_TIMESTAMP_SIZE = MetricConst(
        "internal.span.timestamp.size",
        "并行计算segment下span内务业务逻辑开始执行的时间数量",
        "个"
    )
    public static let INTERNAL_INDENT_SIZE = MetricConst(
        "internal.indent.map.size",
        "并行计算segment下span层级的hashmap数量",
        "个"
    )
    public static let INTERNAL_SEQUENCE_SIZE = MetricConst(
        "internal.sequence.map.size",
        "并行计算segment下span编号的hashmap数量",
        "个"
    )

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
