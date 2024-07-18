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

from std import log.*
from std import convert.*
from std import collection.concurrent.BlockingQueue
import sdk.common.config.CommonConfig
import sdk.trace.samplers.*
import api.resource.IResource
import api.trace.ITracerProvider
import api.trace.*
import exporter.SimpleProcessor
import exporter.FileExporter
import sdk.resource.SdkResource

public class TracerProvider <: ITracerProvider {
    private var config: CommonConfig
    //采样器
    private var sharedState: TracerSharedState
    private static let VERSION = "00"
    private static let logger = ApmLogger("sdk.trace.TracerProvider")
    public init(resource: IResource, config: CommonConfig, processors: ArrayList<IProcessor>, sampler: ISampler) {
        this.config = config
        this.sharedState = TracerSharedState(sampler, resource, processors)
    }
    public override func get(): ITracer {
        var t: Tracer
        if (let Some(x) <- Context.currentOption()) {
            //tracer已经存在（跨进程/跨线程），赋值后传递
            let traceparent: Array<String> = x.getTraceparent();
            t = Tracer(
                traceparent.get(0).getOrThrow(),
                traceparent.get(1).getOrThrow(),
                traceparent.get(2).getOrThrow(),
                traceparent.get(3).getOrThrow(),
                x.getTracestate(),
                this.sharedState
            )
        } else {
            //tracer不存在，赋默认值后传递
            t = Tracer(VERSION, this.config.getRate(), this.sharedState)
        }
        //初始化Scope对象
        Consts.INDENT.putIfAbsent(t.segmentId, AtomicInt32(0))
        Consts.SEQUENCE.putIfAbsent(t.segmentId, AtomicInt32(0))

        Consts.SPAN_TIMESTAP.put(t.segmentId, HashMap<Int32, Int64>())
        return t;
    }
    public override func get(span: ISpan): ITracer {
        let spanContext = span.getSpanContext()
        let traceparent = spanContext.getTraceparent()
        traceparent.set(2, spanContext.getSpanId())
        //跨线程传递父Span赋值
        let context: Context = Context(traceparent, spanContext.getTracestate(), span)
        context.setTraceparent(traceparent)
        Context.set(context)
        return this.get()
    }
    /*
       结束全部processors
     */
    public func shutdown() {
        for (p in this.sharedState.getProcessors()) {
            p.shutdown()
        }
    }
    /*
       手动强制flush
     */
    public func forceFlush() {
        for (p in this.sharedState.getProcessors()) {
            p.forceFlush()
        }
    }

    public static func builder(): TracerProviderBuilder {
        return TracerProviderBuilder()
    }
}
public sealed class TracerProviderBuilder {
    private var sampler: ISampler = GloabalRatioBasedSampler.create(0.1)
    private var config = CommonConfig()
    //设定默认resource
    private var resource = SdkResource.create()
    private var processors = ArrayList<IProcessor>()
    public func setResource(resource: IResource) {
        this.resource = resource
        return this;
    }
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
        return TracerProvider(this.resource, this.config, this.processors, this.sampler)
    }
}
