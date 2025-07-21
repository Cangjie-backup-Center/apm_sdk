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

import std.sort.*
import std.collection.*
import std.sync.*
import apm_sdk.sdk.common.util.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import apm_sdk.api.trace.*
import apm_sdk.api.trace.enums.*
import apm_sdk.api.resource.enums.ResourceAttributes
import apm_sdk.sdk.trace.samplers.*
import apm_sdk.sdk.common.log.LoggerFactory
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.api.resource.InstrumentationScopeInfo

public class Tracer <: ITracer & Serializable<ITracer> {
    private let id: String
    private let rate: String
    private let version: String
    private let sampler: ISampler
    protected let segmentId: String
    private var parentId: String
    private var traceEntrance = false
    private var localInstance = Instance()
    protected prop traceKind: String {
        get() {
            "APM"
        }
    }
    private let stackList = ArrayList<TraceStack>()
    public prop stackListProp: ArrayList<TraceStack> {
        get() {
            return stackList
        }
    }
    private let processors: ArrayList<IProcessor>
    private var tracestate: HashMap<String, String>
    public let spans: ArrayList<ISpan> = ArrayList<ISpan>()
    private let processId: String = CommonUtils.processId()
    private let instrumentationScopeInfo: InstrumentationScopeInfo
    private let threadId: String = Thread.currentThread.id.toString()
    private let tags: HashMap<String, String> = HashMap<String, String>()
    private static let logger = LoggerFactory.instance(name: "sdk.trace.Tracer")

    public init(version: String, rate: String, sharedState: TracerSharedState) {
        this(
            version,
            CommonUtils.globale32Id(),
            CommonUtils.empty16Id(),
            rate,
            HashMap<String, String>(),
            sharedState
        )
        traceEntrance = true
    }
    public init(
        version: String,
        id: String,
        parentId: String,
        rate: String,
        tracestate: HashMap<String, String>,
        sharedState: TracerSharedState
    ) {
        //赋值traceId
        this.id = id
        //自动生成segmentId
        this.segmentId = CommonUtils.globale32Id()
        this.rate = rate
        this.version = version
        this.parentId = parentId
        this.tracestate = tracestate
        this.sampler = sharedState.getSampler()
        this.processors = sharedState.getProcessors()
        this.instrumentationScopeInfo = sharedState.getInstrumentationScopeInfo()
        TraceHolder.set(this)
        //初始化Scope对象
        Consts.INDENT.addIfAbsent(segmentId, AtomicInt32(0))
        Consts.SEQUENCE.addIfAbsent(segmentId, AtomicInt32(0))
        Consts.SPAN_TIMESTAMP.add(segmentId, HashMap<Int32, Int64>())
        CommonUtils.SPAN_INCETMENT.set(AtomicInt64(0))
        if (tracestate.isEmpty()) {
            let resource = Consts.getResource()
            tracestate.add("traceId", this.id)
            tracestate.add("parentTraceSegmentId", this.segmentId)
            tracestate.add("networkAddressUsedAtPeer", CommonUtils.systemIp())
            tracestate.add("parentService", resource.getAttribute(ResourceAttributes.SERVICE))
            tracestate.add("parentServiceInstance", resource.getAttribute(ResourceAttributes.SERVICE_INSTANCE))
        }
        //scope--attributes内新增扩展字段
        this.instrumentationScopeInfo.getAttributes().addString("segmentId", this.segmentId).addAll(tracestate)
    }
    public override func spanBuilder(operation: String): ISpanBuilder {
        //不能在构造函数内设置，避免初始化trace跟启动span线程不一样
        let traceparent: Array<String> = [this.version, this.id, this.parentId, this.rate]
        return SpanBuilder(operation, segmentId, spans, this.tracestate, traceparent, this.sampler)
    }
    public override func serialize(): DataModel {
        for (x in this.spans) {
            var span = (x as Span).getOrThrow()
            span.indent -= 1
            span.sequence -= 1
            if (span.flowType.value() == FlowType.ENTRY.value()) {
                this.localInstance.setServiceStr(span.operation).setServiceType(span.compent.serviceType().value())
                break;
            }
        }
        sort(
            spans,
            by: {
                rht, lht =>
                if ((rht as Span).getOrThrow().sequence < (lht as Span).getOrThrow().sequence) {
                    return Ordering.LT
                }
                if ((rht as Span).getOrThrow().sequence > (lht as Span).getOrThrow().sequence) {
                    return Ordering.GT
                }
                return Ordering.EQ
            },
            stable: true
        )
        let dm = DataModelStruct()
            .add(field<String>("traceId", this.id))
            .add(field<String>("traceKind", this.traceKind))
            .add(field<String>("traceProvider", Compent.TRACE_PROVIDER))
            .add(field<Int64>("acceptTime", CommonUtils.timestamp()))
            .add(field<String>("segmentId", this.segmentId))
            .add(field<String>("threadId", this.threadId))
            .add(field<String>("processId", this.processId))
            .add(field<ArrayList<ISpan>>("spans", this.spans))
            .add(field<Instance>("localInstance", this.localInstance))
            .add(field<Bool>("segmentFinished", true))
            .add(field<Bool>("segmentSuccess", true))
            .add(field<Bool>("traceEntrance", traceEntrance))
            .add(field<Bool>("segmentTimeout", !stackList.isEmpty()))
        if (!this.stackList.isEmpty()) {
            dm.add(field<ArrayList<TraceStack>>("stackList", this.stackList))
        }
        return dm;
    }
    public static func deserialize(dm: DataModel): ITracer {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<ITracer>.None.getOrThrow()
    }
    public override func toJson() {
        return this.serialize().toJson()
    }
    public override func toString() {
        return this.toJson().toString()
    }
    public override func spanList(): ArrayList<ISpan> {
        return this.spans
    }
    public override func scopeInfo(): InstrumentationScopeInfo {
        return this.instrumentationScopeInfo
    }
    protected static func current() {
        return TraceHolder.tracer
    }
    public func finish() {
        //清除context
        Context.finish()
        //清除segment
        TraceHolder.removeTrace()
        CommonUtils.SPAN_INCETMENT.set(None)
        if (this.spans.isEmpty()) {
            logger.info("this trace ${id} filtered by samplers,igonre upload")
            return
        }
        logger.debug("############trace size[${this.spans.size}] finish,stack=${stackList.size}.############")
        for (processor in processors) {
            //记录入process结果
            logger.debug("processor [${processor.toString()}] exec start")
            let process = processor.process(this)
            logger.debug("processor [${processor.toString()}] exec over [${process}]")
        }
    }
}
