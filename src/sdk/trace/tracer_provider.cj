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

package sdk.trace

from std import convert.*
from std import collection.concurrent.BlockingQueue
import sdk.common.config.CommonConfig
import sdk.trace.samplers.*
import api.resource.*
import api.trace.ITracerProvider
import api.trace.*
import exporter.SimpleProcessor
import sdk.resource.SdkResource

public class TracerProvider <: ITracerProvider {
    private var config: CommonConfig
    //采样器
    private var sharedState: TracerSharedState
    private static let logger = LoggerFactory.instance(name: "sdk.trace.TracerProvider")
    public init(config: CommonConfig, processors: ArrayList<IProcessor>, sampler: ISampler) {
        this.config = config
        this.sharedState = TracerSharedState(sampler, processors)
    }
    public override func get(scopeName: String): ITracerBuilder {
        return TraceBuilder(scopeName, this.config.getRate(), this.sharedState)
    }
    public override func get(span: ISpan): ITracerBuilder {
        let spanContext = span.getSpanContext()
        let traceparent = spanContext.getTraceparent()
        traceparent.set(2, spanContext.getSpanId())
        //跨线程传递父Span赋值
        let context: Context = Context(traceparent, spanContext.getTracestate(), span)
        context.setTraceparent(traceparent)
        Context.set(context)
        return this.get("apm.library")
    }
    /*
       结束全部processors
     */
    public override func shutdown() {
        for (p in this.sharedState.getProcessors()) {
            p.shutdown()
            logger.info("processor [${ p.toString()}] shutdown success.")
        }
    }
    /*
       手动强制flush
     */
    public override func forceFlush() {
        for (p in this.sharedState.getProcessors()) {
            logger.info("processor [${ p.toString()}] is force flush.")
            p.forceFlush()
        }
    }

    public static func builder(): TracerProviderBuilder {
        return TracerProviderBuilder()
    }
}

public class TraceBuilder <: ITracerBuilder {
    private let rate: String
    private static let logger = LoggerFactory.instance(name: "sdk.trace.TraceBuilder")
    private var sharedState: TracerSharedState
    private let instrumentationScopeInfo: InstrumentationScopeInfo
    public init(scopeName: String, rate: String, sharedState: TracerSharedState) {
        this.rate = rate
        this.sharedState = sharedState
        this.instrumentationScopeInfo = InstrumentationScopeInfo(scopeName)
    }
    public override func setScopeVersion(scopeVersion: String) {
        this.instrumentationScopeInfo.setVersion(scopeVersion)
        return this
    }
    public override func setSchemaUrl(schemaUrl: String) {
        this.instrumentationScopeInfo.setSchemaUrl(schemaUrl)
        return this
    }
    public override func build(): ITracer {
        sharedState.setInstrumentationScopeInfo(this.instrumentationScopeInfo)
        if (let Some(x) <- Context.currentOption()) {
            //tracer已经存在（跨进程/跨线程），赋值后传递
            let traceparent: Array<String> = x.getTraceparent();
            let tracestate = x.getTracestate().clone()
            if (tracestate.get("refType").isNone()) {
                tracestate.put("refType", RefType.CrossThread.value())
            }
            if (let Some(v) <- x.getPropagatedSpan()) {
                if (v is Span) {
                    logger.debug("coross thread refresh segmentId=${v.getSpanContext().getSegmentId()}")
                    tracestate.put("parentTraceSegmentId", v.getSpanContext().getSegmentId())
                }
            }
            let split = traceparent.get(2).getOrThrow()
            if (let Some(start) <- split.indexOf("_")) {
                tracestate.put("parentSpanId", split[start + 1..split.size])
            }
            return Tracer(
                traceparent.get(0).getOrThrow(),
                traceparent.get(1).getOrThrow(),
                traceparent.get(2).getOrThrow(),
                traceparent.get(3).getOrThrow(),
                tracestate,
                this.sharedState
            )
        } else {
            //tracer不存在，赋默认值后传递
            return Tracer("00", this.rate, this.sharedState)
        }
    }
}

public sealed class TracerProviderBuilder {
    private var sampler: ISampler = GloabalRatioBasedSampler.create(0.1)
    private var config = CommonConfig.getInstance()
    private var processors = ArrayList<IProcessor>()
    public func addProcessor(processor: IProcessor) {
        this.processors.append(processor)
        return this;
    }
    public func setConfig(config: CommonConfig) {
        this.config = config
        return this;
    }
    public func setSampler(sampler: ISampler) {
        this.sampler = sampler
        return this;
    }
    public func build() {
        return TracerProvider(this.config, this.processors, this.sampler)
    }
}
