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

package apm_sdk.sdk.trace

import apm_sdk.api.trace.ISpanBuilder
import std.convert.*
import std.collection.*
import apm_sdk.api.trace.*
import apm_sdk.api.resource.Attributes
import std.collection.concurrent.ConcurrentHashMap
import apm_sdk.api.trace.enums.*
import apm_sdk.sdk.trace.span.Link
import apm_sdk.sdk.trace.samplers.ISampler
import apm_sdk.sdk.common.util.*
import apm_sdk.sdk.common.log.*

public class SpanBuilder <: ISpanBuilder {
    //外部传入
    private let operation: String
    private let id: String
    private let rate: Bool
    protected let segmentId: String
    private let parentId: String
    public let spans: ArrayList<ISpan>
    private let tracestate: HashMap<String, String>
    private let traceparent: Array<String>
    //默认内部
    private var kind: SpanKind = SpanKind.CLIENT
    private let links: ArrayList<Link> = ArrayList<Link>()
    //最大支持2048个采样器请求分组
    private static let operatorGroup = ConcurrentHashMap<String, ISampler>(2048)
    private let tags: Attributes = Attributes.default()
    private static let logger = LoggerFactory.instance(name: "sdk.trace.SpanBuilder")
    private let sampler: ISampler
    public init(
        operation: String,
        segmentId: String,
        spans: ArrayList<ISpan>,
        tracestate: HashMap<String, String>,
        traceparent: Array<String>,
        sampler: ISampler
    ) {
        this.id = traceparent[1]
        this.parentId = traceparent[2]
        this.rate = Int64.parse(traceparent[3]) == 1
        this.operation = operation
        this.segmentId = segmentId
        this.spans = spans
        this.traceparent = traceparent
        this.tracestate = tracestate
        this.sampler = sampler
    }

    public override func setSpanKind(kind: SpanKind): ISpanBuilder {
        this.kind = kind
        return this
    }
    public override func addLink(context: SpanContext, attributes: Attributes, refType: RefType): ISpanBuilder {
        this.links.add(Link(context, attributes, refType))
        return this
    }
    public override func addLink(context: SpanContext, attributes: Attributes): ISpanBuilder {
        this.links.add(Link(context, attributes, RefType.CrossThread))
        return this
    }
    public override func addLink(context: SpanContext): ISpanBuilder {
        this.links.add(Link(context, Attributes.of("cross", true), RefType.CrossThread))
        return this
    }
    public override func addAttribute(key: String, value: String): ISpanBuilder {
        this.tags.addString(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Float64): ISpanBuilder {
        this.tags.addFloat(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Int64): ISpanBuilder {
        this.tags.addInt(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Bool): ISpanBuilder {
        this.tags.addBool(key, value)
        return this
    }
    public override func addAttribute(key: SemanticAttributes, value: String): ISpanBuilder {
        this.addAttribute(key.value(), value)
        return this
    }
    private prop groupSampler: ISampler {
        get() {
            if (let Some(v) <- operatorGroup.get(this.operation)) {
                return v
            }
            //获取不到剩余的请求路径公用一个采样器
            return this.sampler
        }
    }
    public override func startSpan(): ISpan {
        let spanContext = SpanContext(
            this.id,
            CommonUtils.globale16Id(),
            this.traceparent,
            this.tracestate,
            segmentId: this.segmentId
        )
        //验证context是否赋值,已经赋值代表首span已经处理，忽略处理
        if (let Some(x) <- Context.currentOption()) {
            if (let Some(v) <- x.getPropagatedSpan()) {
                //if (v is PropagatedSpan) {
                v.getSpanContext().setSegmentId(this.segmentId)
                //}
            }
        } else {
            //初始化上下文对象
            //首context第一次初始化的时候父span为空
            let context: Context = Context(this.traceparent, this.tracestate, None)
            //按照trace请求路径对采样器分组
            if (operatorGroup.size <= 2048) {
                operatorGroup.addIfAbsent(operation, sampler.new())
            }
            Context.set(context)
            Scope.SAMPLER_FLAG.set(true)
        }
        var span = Span(
            spanContext,
            this.operation,
            this.spans,
            this.parentId,
            this.links,
            this.kind,
            this.tags
        )
        //跨进程的span是PropagatedSpan，跨线程的正常span
        if (this.rate) {
            if (Context.current().getPropagatedSpan().isNone() && Scope.SAMPLER_FLAG.get().getOrThrow()) {
                Scope.SAMPLER_FLAG.set(false)
                //跨线程逻辑
                //头部采样，保证该采样器在整个Trace生命周期内只执行一次
                let samplingResult = groupSampler.shouldSample()
                //根据采样率判断首端是否要采样执行校验，只在首端匹配是否采样
                let result = ISampler.recording(samplingResult.getDecision())
                //缓存result结果用来判断后续是否需要采样
                Scope.SAMPLER_DATA_FLAG.set(result)
                logger.debug(
                    "############# sampler thread [${this.operation}] traceparent ${spanContext.getTraceparent()}############# ${result}"
                )
                spanContext.setRecord(ISampler.convert(result))
                logger.debug(
                    "@@@@@@@@@@@@@@ sampler thread [${this.operation}] traceparent ${spanContext.getTraceparent()} @@@@@@@@@@@@@@ ${result}"
                )
                if (result) {
                    let attributes = samplingResult.getAttributes()
                    for ((k, v) in attributes) {
                        this.addAttribute(k, v)
                    }
                    span.setStartTime(CommonUtils.unixTimeStamp())
                    return span
                }
            } else if (!Context.current().getPropagatedSpan().isNone() &&
                Context.current().getPropagatedSpan().getOrThrow() is PropagatedSpan) {
                //跨进程逻辑
                span.setStartTime(CommonUtils.unixTimeStamp())
                logger.debug(
                    "############# sampler process [${this.operation}] traceparent ${spanContext.getTraceparent()}#############"
                )
                return span
            } else {
                var result = this.rate
                if (let Some(v) <- Scope.SAMPLER_DATA_FLAG.get()) {
                    result = v
                }
                spanContext.setRecord(ISampler.convert(result))
                if (result) {
                    span.setStartTime(CommonUtils.unixTimeStamp())
                    return span
                }
            }
        }
        return PropagatedSpan.create(spanContext)
    }
}
