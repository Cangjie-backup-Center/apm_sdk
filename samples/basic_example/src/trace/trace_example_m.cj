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

package trace

from apm_sdk import api.trace.SpanContext
/*
 * 宏实现trace 示例
 */
public class TraceMacros {
    private static let logger = ApmLogger("test.main")
    public var tracer: ITracer
    public var telemetry: OpenTelemetry
    public init() {
        this.telemetry = TelemetryConfig.openTelemetry
        //实际场景中对对每次请求生成一个trace
        this.tracer = telemetry.getTracer("cangjie.library").build()
        TraceHolder.set(tracer)
    }
    @ApmSpan["/root"]
    public func start(): Unit {
        this.run()
        sleep(1 * Duration.second)
    }
    @ApmSpanAsync["/three"]
    public func asyncSpan(asyncSpan: ISpan) {
        //创建span3，跨线程并嵌套场景
        //该异步线程为一个新的segment span编号从0开始
        logger.info("3 span start.*****************")
        for (x in (0..2)) {
            child3_child(macrosTrace, x)
        }
    }
    @ApmSpanAsync["/four"]
    public func asyncSpan_1(asyncSpan: ISpan): Future<Unit> {
        //创建span4，跨线程并嵌套场景
        //该异步线程为一个新的segment span编号从0开始
        logger.info("4 span start.*****************")
    }

    @ApmSpan["/tow"]
    public func apmSpan(link: SpanContext) {
        //创建span2，单个span执行场景
        logger.info("2 span start.");
        logger.info(
            "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
        )
        child2(100)
    }
    @ApmSpan["/parent"]
    public func runParent(): ISpan {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET").addAttribute(
            SemanticAttributes.HTTP_URL,
            "/parent"
        )
        macrosSpan.addEvent("init");
        for (x in (0..10)) {
            //循环启动子span
            child(x)
        }
        macrosSpan.addEvent("process", Attributes.of("key", "aaa").addInt("value", 1))
        macrosSpan.addEvent("end")
        return macrosSpan
    }
    private func run() {
        //显示创建父span，span嵌套场景
        let parentSpan = runParent()
        //创建同步span2
        apmSpan(parentSpan.getSpanContext())
        //创建异步span3，跨线程并嵌套场景
        asyncSpan(parentSpan)
        //创建异步span4，跨线程场景
        asyncSpan_1(parentSpan)
        sleep(10 * Duration.second)
    }

    @ApmSpan["/child"]
    private func child(x: Int64): Unit {
        //创建子span
        logger.info("child ======== ${x}.")
        child_child(x)
    }
    @ApmSpan["/child"]
    private func child2(x: Int64): Unit {
        //创建子span
        logger.info("child2 ======== ${x}.")
        child2_child(x)
    }
    @ApmSpan["/child/2"]
    private func child2_child(x: Int64): Unit {
        //创建子span
        logger.info("child2_child ======== ${x}.")
    }
    @ApmSpan["/child/1"]
    private func child_child(x: Int64): Unit {
        //创建子span
        logger.info("child_child ======== ${x}.")
    }
    @ApmSpan["/child/3"]
    private func child3_child(trace: ITracer, x: Int64): Unit {
        //创建子span
        logger.info(
            "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
        )
        logger.info("child3_child ======== ${x}.")
        child4_child(trace, x)
    }
    @ApmSpan["/child/4"]
    private func child4_child(trace: ITracer, x: Int64): Unit {
        //创建子span
        logger.info(
            "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
        )
        logger.info("child4_child ======== ${x}.")
    }
}
