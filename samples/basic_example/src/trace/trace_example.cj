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

from apm_sdk import api.trace.ISpan
from apm_sdk import sdk.common.log.*
from std import log.LogLevel
from std import sync.sleep
from std import time.{Duration, DurationExtension}
from net import http.HttpHeaders
from apm_sdk import api.resource.Attributes
/*
 * 普通实现trace 示例
 */
public class Trace {
    private static let logger = ApmLogger("test.main")

    public var tracer: ITracer
    public var telemetry: OpenTelemetry
    public init() {
        this.telemetry = TelemetryConfig.openTelemetry
        //实际场景中对对每次请求生成一个trace
        this.tracer = telemetry.getTracer("cangjie.library").build()
    }

    public func start() {
        //创建tracer对象
        let rootSpan = tracer.spanBuilder("/root").startSpan()
        //创建子span,自动传递parentSpan
        try (scope = rootSpan.makeCurrent()) {
            this.run()
        } finally {
            logger.info("root span end.${rootSpan.toString()}")
            //结束span
            rootSpan.end()
        }
        sleep(1 * Duration.second)
    }
    private func run() {
        let parentSpan = tracer.spanBuilder("/parent").startSpan()

        //创建父span，span嵌套场景
        try (scope = parentSpan.makeCurrent()) {
            parentSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET").addAttribute(
                SemanticAttributes.HTTP_URL,
                "/parent"
            )
            parentSpan.addEvent("init")
            for (x in (0..10)) {
                //循环启动子span
                child(x)
            }
            parentSpan.addEvent("process", Attributes.of("key", "aaa").addInt("value", 1))
            parentSpan.addEvent("end")
        } finally {
            parentSpan.end()
            logger.info("parent span end.${parentSpan.toString()}")
        }

        //创建span2，单个span执行场景
        let span2 = tracer.spanBuilder("/tow").addLink(parentSpan.getSpanContext()).startSpan()
        try (scope = span2.makeCurrent()) {
            logger.info("2 span start.")
            logger.info(
                "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
            )
            child2(100)
        } finally {
            span2.end()
            logger.info("2 span end.${span2.toString()}")
        }

        //创建span3，跨线程并嵌套场景
        spawn {
             =>
            //该异步线程为一个新的segment span编号从0开始
            let t = telemetry.getTracer(parentSpan).build()
            let span3 = t.spanBuilder("/three").startSpan()
            try (scope = span3.makeCurrent()) {
                logger.info("3 span start.*****************")
                for (x in (0..2)) {
                    child3_child(t, x)
                }
            } finally {
                span3.end()
                logger.info("3 span end.${span3.toString()}")
            }
        }
        //创建span4，跨线程场景
        spawn {
             =>
            //备注：全局变量会被多线程覆盖，子方法调用时慎用全局变量
            tracer = telemetry.getTracer(span2).build()
            let span4 = tracer.spanBuilder("/four").startSpan()
            try (scope = span4.makeCurrent()) {
                logger.info("4 span start.*****************")
            } finally {
                span4.end()
                logger.info("4 span end.${span4.toString()}")
            }
        }

        sleep(10 * Duration.second)
    }
    private func child(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/child").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info("child ======== ${x}.")
            child_child(x)
        } finally {
            spanchild.end()
            logger.info("child end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child2(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/child").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info("child2 ======== ${x}.")
            child2_child(x)
        } finally {
            spanchild.end()
            logger.info("child2 end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child2_child(x: Int64) {
        //创建子span
        var spanchild = tracer.spanBuilder("/child/2").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info("child2_child ======== ${x}.")
        } finally {
            spanchild.end()
            logger.info("child2_child end ======== ${x}.${spanchild.toString()}")
        }
    }
    private func child_child(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/child/1").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info("child_child ======== ${x}.")
        } finally {
            spanchild.end()
            logger.info("child_child end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child3_child(t: ITracer, x: Int64) {
        //创建子span
        let spanchild = t.spanBuilder("/child/3").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info(
                "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
            )
            logger.info("child3_child ======== ${x}.")
            child4_child(t, x)
        } finally {
            spanchild.end()
            logger.info("child3_child end ======== ${x}.${spanchild.toString()}")
        }
    }

    private func child4_child(t: ITracer, x: Int64) {
        //创建子span
        let spanchild = t.spanBuilder("/child/4").startSpan()
        try (scope = spanchild.makeCurrent()) {
            logger.info(
                "####################current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}####################"
            )
            sleep(1 * Duration.second)
            logger.info("child4_child ======== ${x}.")
        } finally {
            spanchild.end()
            logger.info("child4_child end ======== ${x}.${spanchild.toString()}")
        }
    }

    //todo:跨进程上下文传递场景
    private func propagator() {
        let headers = HttpHeaders()
        telemetry.getPropagators().getTextMapPropagator().inject(
            TraceContext.current(),
            headers,
            {
                carrier, key, value => (carrier as HttpHeaders).getOrThrow().add(key, value)
            }
        )
        telemetry.getPropagators().getTextMapPropagator().extract(
            headers,
            {
                carrier, key => (carrier as HttpHeaders).getOrThrow().getFirst(key)
            }
        )
    }
}
