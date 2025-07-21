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

package basic_example.trace

import apm_sdk.api.trace.ISpan
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.common.util.*
import stdx.log.LogLevel
import std.sync.*
import std.random.*
import std.time.*
import stdx.net.http.HttpHeaders
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.common.util.HttpClient
import apm_sdk.api.trace.enums.FlowType
import apm_sdk.api.trace.enums.Compent
import apm_sdk.sdk.trace.*
import apm_sdk.api.trace.enums.*
import apm_sdk.api.trace.*
import apm_sdk.sdk.OpenTelemetry
import basic_example.config.TelemetryConfig
//避免与宏@Context冲突
import apm_sdk.api.trace.{TraceHolder, ITracer, Context as TraceContext}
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
        let rootSpan = tracer.spanBuilder("/root").startSpan().setCompent(Compent.WOODS)
        //创建子span,自动传递parentSpan
        try (scope = rootSpan.makeCurrent()) {
            this.run()
        } finally {
            logger.info("root span end.")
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
            parentSpan.addEvent("log", Attributes.of("init", true))
            for (x in (0..2)) {
                sleep(Random().nextInt64(1800) * Duration.millisecond)
                //循环启动子span
                parent1(600)
            }
            parentSpan.addEvent("log", Attributes.of("process", false))
            parentSpan.addEvent("log", Attributes.of("end", true))
        } finally {
            parentSpan.end()
            logger.info("parent span end.")
        }

        //创建span2，单个span执行场景
        let span2 = tracer.spanBuilder("/tow").addLink(parentSpan.getSpanContext()).startSpan()
        try (scope = span2.makeCurrent()) {
            //logger.info("2 span start.")
            //logger.info("###current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}#####")
            sleep(Random().nextInt64(1800) * Duration.millisecond)
            child2(100)
            spawnSpan(span2)
        } finally {
            span2.end()
            logger.info("2 span end.")
        }
    }
    private func parent1(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/parent1").startSpan()
        try (scope = spanchild.makeCurrent()) {
            parent_child(x)
        } finally {
            spanchild.end()
            //logger.info("child end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child2(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/child2").startSpan()
        try (scope = spanchild.makeCurrent()) {
            //logger.info("child2 ======== ${x}.")
            child2_child(x)
        } finally {
            spanchild.end()
            //logger.info("child2 end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child2_child(x: Int64) {
        //创建子span
        var spanchild = tracer.spanBuilder("/child2/child").startSpan()
        spanchild.setCompent(Compent.CANGJIE)
        try (scope = spanchild.makeCurrent()) {
            //logger.info("child2_child ======== ${x}.")
        } finally {
            spanchild.end()
            //logger.info("child2_child end ======== ${x}.${spanchild.toString()}")
        }
        //异步调用span
        spawnSpanSingle(spanchild)
    }

    private func spawnSpanSingle(span: ISpan) {
        //创建span4，跨线程场景
        spawn {
             =>
            //备注：全局变量会被多线程覆盖，子方法调用时慎用全局变量
            tracer = telemetry.getTracer(span).build()
            let span4 = tracer.spanBuilder("cangjie/spawn_call/two").addAttribute("spawn_call", true).startSpan().
                setCompent(Compent.HTTP_SERVER)
            try (scope = span4.makeCurrent()) {
                //logger.info("4 span start.*****************")
                sleep(Random().nextInt64(1800) * Duration.millisecond)
                child5_child(tracer, 999)
            } finally {
                span4.end()
                //logger.info("4 span end.${span4.toString()}")
            }
        }
    }
    private func spawnSpan(span: ISpan) {
        //创建span3，跨线程并嵌套场景
        spawn {
             =>
            //该异步线程为一个新的segment span编号从0开始
            let t = telemetry.getTracer(span).build()
            let span3 = t.spanBuilder("cangjie/spawn_call/one").startSpan().setCompent(Compent.SERVER)
            try (scope = span3.makeCurrent()) {
                //logger.info("3 span start.*****************")
                for (x in (0..2)) {
                    sleep(Random().nextInt64(10) * Duration.millisecond)
                    child3_child(t, x)
                }
            } finally {
                span3.end()
                //logger.info("3 span end.${span3.toString()}")
            }
        }
    }
    private func parent_child(x: Int64) {
        //创建子span
        let spanchild = tracer.spanBuilder("/parent/child").startSpan()
        try (scope = spanchild.makeCurrent()) {
            //logger.info("child_child ======== ${x}.")
            spanchild.setCompent(Compent.MYSQL).setSql("SELECT * FROM t_m_notice_record where template_id=?").
                setSqlParameters("${x}").setFlowType(FlowType.EXIT)
        } finally {
            spanchild.end()
            //logger.info("child_child end======== ${x}.${spanchild.toString()}")
        }
    }
    private func child3_child(t: ITracer, x: Int64) {
        //创建子span
        let spanchild = t.spanBuilder("/child3").startSpan()
        try (scope = spanchild.makeCurrent()) {
            //logger.info("###current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}###")
            //logger.info("child3_child ======== ${x}.")
            child4_child(t, x)
        } finally {
            spanchild.end()
            //logger.info("child3_child end ======== ${x}.${spanchild.toString()}")
        }
    }

    private func child4_child(t: ITracer, x: Int64) {
        //创建子span
        let spanchild = t.spanBuilder("/child3/child").startSpan()
        spanchild.setCompent(Compent.MYSQL).setSql("select * from t_m_user where id=?").setSqlParameters("${x}").
            setFlowType(FlowType.EXIT)
        try (scope = spanchild.makeCurrent()) {
            //logger.info("####current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}###")
            sleep(Random().nextInt64(10) * Duration.millisecond)
            //logger.info("child4_child ======== ${x}.")
        } finally {
            spanchild.end()
            //logger.info("child4_child end ======== ${x}.${spanchild.toString()}")
        }
    }

    private func child5_child(t: ITracer, x: Int64) {
        //创建子span
        let spanchild = t.spanBuilder("/child5/${x}").startSpan()
        spanchild.setCompent(Compent.HTTP_CURL).setFlowType(FlowType.EXIT)
        try (scope = spanchild.makeCurrent()) {
            //logger.info("####current span ${ISpan.current().getSpanContext()},${ISpan.current().getParentId()}###")
            sleep(Random().nextInt64(1800) * Duration.millisecond)
            //logger.info("child4_child ======== ${x}.")
            propagator()
        } catch (e: Exception) {
            spanchild.recordException(e)
        } finally {
            spanchild.end()
            //logger.info("child4_child end ======== ${x}.${spanchild.toString()}")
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
        //headers为宏自动生成
        HttpClient.post("http://localhost:9300/process", body: "{}", header: headers)
    }
}
