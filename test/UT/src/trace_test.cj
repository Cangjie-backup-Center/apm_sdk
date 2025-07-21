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
package unit_test

import stdx.unittest.data.*
import apm_sdk.sdk.common.util.*
import apm_sdk.api.trace.*
import apm_sdk.api.*
import apm_sdk.api.trace.enums.*
import apm_sdk.exporter.*
import apm_sdk.sdk.common.config.*
import apm_sdk.sdk.resource.SdkResource
import apm_sdk.sdk.trace.*
import apm_sdk.sdk.trace.samplers.*
import apm_sdk.sdk.*
import apm_sdk.sdk.metric.*
import apm_sdk.exporter.metric.*
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.common.consts.Consts

@Test
public class TraceTest {
    public static let ot = TestUtil.openTelemetry()
    @TestCase
    public func testRorate() {
        for (i in 0..100) {
            FileUtils.rorate(
                FileType.LOG,
                callback: {
                    writter => for (x in 0..1000) {
                        writter.writeln("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa${i}")
                        writter.flush()
                    }
                }
            )
            @Assert(true)
        }
        println("file rorate end.")
    }
    @TestCase
    public func sapnCrossThread(): Unit {
        let tracer = ot.getTracer("test.cross.thread").setScopeVersion("2.0.0").build()
        let rootSpan = tracer.spanBuilder("/span").startSpan()
        try (scope = rootSpan.makeCurrent()) {
            println("process root.")
            sleep(100 * Duration.millisecond)
            span_child(tracer)
        } finally {
            rootSpan.end()
        }
        spawn {
            =>
            let t = ot.getTracer(rootSpan).build()
            let spawnSpan = t.spanBuilder("/spawn").startSpan()
            try (scope = spawnSpan.makeCurrent()) {
                println("process spawn.")
                sleep(100 * Duration.millisecond)
                span_child(t)
                @Assert(spawnSpan.getParentId(),rootSpan.getSpanContext().getLongSpanId())
                @Assert(spawnSpan.getSpanContext().getTraceId(),rootSpan.getSpanContext().getTraceId())
            } finally {
                spawnSpan.end()
            }
        }
        sleep(4 * Duration.second)
    }
    private func span_child(tracer: ITracer) {
        //创建子span
        let childSpan = tracer
            .spanBuilder("/span_child")
            .addAttribute(SemanticAttributes.HTTP_METHOD, "PUT")
            .addAttribute(
                SemanticAttributes.HTTP_URL,
                "/ot"
            )
            .startSpan()
        try (scope = childSpan.makeCurrent()) {
            println("process span_child.")
            sleep(100 * Duration.millisecond)
        } finally {
            childSpan.end()
        }
        return childSpan
    }
    @TestCase
    @Bench
    public func nestedSpan(): Unit {
        for (x in 0..1) {
            let tracer = ot.getTracer("test.nestd.span").build()
            let parentSpan = tracer.spanBuilder("/parent").startSpan()
            //创建父span
            try (scope = parentSpan.makeCurrent()) {
                parentSpan
                    .addAttribute(SemanticAttributes.HTTP_METHOD, "GET")
                    .addAttribute(
                        SemanticAttributes.HTTP_URL,
                        "/parent"
                    )
                parentSpan.addEvent("init")
                parentSpan.addEvent("process", Attributes.of("key", 1.6).addInt("value", 1))
                println("process parent.")
                parentSpan.addEvent("end")
                sleep(100 * Duration.millisecond)
                let childSpan = child(tracer)
                if (x % 2 == 0) {
                    //parent id
                    @Assert(parentSpan.getSpanContext().getLongSpanId(),childSpan.getParentId())
                    //span id
                    @Assert(Span.current().getSpanContext().getLongSpanId(),childSpan.getSpanContext().getLongSpanId())
                    //trace id
                    @Assert(parentSpan.getSpanContext().getTraceId(),childSpan.getSpanContext().getTraceId())
                    //segment id
                    @Assert(parentSpan.getSpanContext().getSegmentId(),childSpan.getSpanContext().getSegmentId())
                }
            } finally {
                parentSpan.end()
            }
        }
    }
    private func child(tracer: ITracer) {
        //创建子span
        let childSpan = tracer
            .spanBuilder("/child")
            .addAttribute(SemanticAttributes.HTTP_METHOD, "DELETE")
            .addAttribute(
                SemanticAttributes.HTTP_URL,
                "/child"
            )
            .startSpan()
        try (scope = childSpan.makeCurrent()) {
            sleep(100 * Duration.millisecond)
            println("process child.")
        } finally {
            childSpan.end()
        }
        return childSpan
    }
}
