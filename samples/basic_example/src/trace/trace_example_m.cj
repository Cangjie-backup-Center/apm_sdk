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
        macrosSpan.setCompent(Compent.WOODS)
        //显示创建父span，span嵌套场景
        runParent()
        sleep(3 * Duration.second)
    }

    @ApmSpanAsync["/cangjie/spawn_call/one"]
    public func asyncSpan(asyncSpan: ISpan) {
        //创建span3，跨线程并嵌套场景
        //该异步线程为一个新的segment span编号从0开始
        macrosSpan.setCompent(Compent.SERVER)
        for (x in (0..2)) {
            child3_child(macrosTrace, x)
        }
    }

    @ApmSpanAsync["/cangjie/spawn_call/two"]
    public func asyncSpan_1(asyncSpan: ISpan): Future<Unit> {
        //创建span4，跨线程并嵌套场景
        //该异步线程为一个新的segment span编号从0开始
        macrosSpan.addAttribute("spawn_call", true).setCompent(Compent.HTTP_SERVER)
        child5_child(macrosTrace, 999)
    }

    @ApmSpan["/tow"]
    public func apmSpan(link: SpanContext) {
        //创建span2，单个span执行场景
        macrosSpan.setCompent(Compent.HTTP_CURL).setFlowType(FlowType.EXIT)
        sleep(Random().nextInt64(1800) * Duration.millisecond)
        child1(100)
        //创建异步span3，跨线程并嵌套场景
        asyncSpan(macrosSpan)
    }

    @ApmSpan["/parent"]
    public func runParent(): ISpan {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET").addAttribute(
            SemanticAttributes.HTTP_URL,
            "/parent"
        )
        macrosSpan.addEvent("log", Attributes.of("init", true))
        macrosSpan.addEvent("log", Attributes.of("process", false))
        for (x in (0..2)) {
            //循环启动子span
            child(x)
        }
        macrosSpan.addEvent("log", Attributes.of("end", true))
        //创建同步span2
        apmSpan(macrosSpan.getSpanContext())
        return macrosSpan
    }

    @ApmSpan["/child"]
    private func child(x: Int64): Unit {
        //创建子span
        child_child(x)
    }
    @ApmSpan["/child/1"]
    private func child1(x: Int64): Unit {
        //创建子span
        child2_child(x)
    }
    @ApmSpan["/child/2"]
    private func child2_child(x: Int64): Unit {
        //创建子span
        macrosSpan.setCompent(Compent.HTTP_CURL).setFlowType(FlowType.EXIT)
        //创建异步span4，跨线程场景
        asyncSpan_1(macrosSpan)
    }

    @ApmSpan["/child/child/1"]
    private func child_child(x: Int64): Unit {
        //创建子span
        macrosSpan.setCompent(Compent.MYSQL).setSql("SELECT * FROM t_m_notice_record where template_id=?").
            setSqlParameters("${x}").setFlowType(FlowType.EXIT)
    }

    @ApmSpan["/child/3"]
    private func child3_child(trace: ITracer, x: Int64): Unit {
        //创建子span
        child4_child(trace, x)
    }

    @ApmSpan["/child/4"]
    private func child4_child(trace: ITracer, x: Int64): Unit {
        //创建子span
        macrosSpan.setCompent(Compent.MYSQL).setSql("select * from t_m_user where id=?").setSqlParameters("${x}").
            setFlowType(FlowType.EXIT)
    }

    //跨进程调用，第二个参数必须为true自动传递 trace 链路
    @ApmSpan["localhost:9300/process", true]
    private func child5_child(trace: ITracer, x: Int64): Unit {
        macrosSpan.setCompent(Compent.HTTP_CURL).setFlowType(FlowType.EXIT)
        //创建子span
        HttpClient.post("http://${path}", body: "{}", header: headers)
    }
}
