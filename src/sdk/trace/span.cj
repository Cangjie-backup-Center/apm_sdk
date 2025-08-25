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

import std.collection.*
import apm_sdk.sdk.common.util.CommonUtils
import apm_sdk.sdk.common.config.CommonConfig
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.common.log.LoggerFactory
import apm_sdk.sdk.trace.span.*
import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.sync.*
import std.convert.*
import apm_sdk.api.trace.*
import apm_sdk.api.trace.enums.*
import apm_sdk.api.resource.Attributes
import std.time.*

public class Span <: ISpan {
    protected var flowType: FlowType = FlowType.LOCAL
    protected let operation: String
    private var startTime: Duration = 0 * Duration.second
    private var endTime: Duration = 0 * Duration.second
    private var statusCode: SpanStatus
    private var statusMsg: String
    private let spanContext: SpanContext
    private var parentSpan: ?ISpan = None
    public var parentId: String
    protected var sequence: Int32 = 0
    protected var indent: Int32 = 0
    protected var spanSuccess = true
    private let spans: ArrayList<ISpan>
    private let events: ArrayList<Event> = ArrayList<Event>()
    private var kind: SpanKind
    private let links: ArrayList<Link>
    private let tags: Attributes
    public static let logger = LoggerFactory.instance(name: "sdk.trace.Span")
    private let config: CommonConfig
    private let scope = Scope.getInstance()
    public var compent = Compent.CANGJIE
    public var endPoint: EndPoint
    private var sql = "Empty_SQL"
    private var sqlParameters = ""
    protected let remoteInstance: Instance
    //声明上报的span对象
    public init(
        spanContext: SpanContext,
        operation: String,
        spans: ArrayList<ISpan>,
        parentId: String,
        links: ArrayList<Link>,
        kind: SpanKind,
        tags: Attributes
    ) {
        this.operation = operation
        this.statusCode = SpanStatus.OK
        this.statusMsg = "success"
        this.spans = spans
        this.parentId = parentId
        this.spanContext = spanContext
        this.links = links
        this.kind = kind
        this.tags = tags
        config = CommonConfig.getInstance()
        remoteInstance = Instance()
        endPoint = EndPoint()
        TraceHolder.set(this)
    }
    public override func makeCurrent(): IScope {
        let segmentId = this.getSpanContext().getSegmentId()
        let context = Context.current()
        let traceparent: Array<String> = context.getTraceparent();
        //调用顺序+1
        var num = scope.fetchSequence(segmentId)
        if (let Some(v) <- scope.getMetaSpan()) {
            this.parentSpan = v
        }
        scope.setMetaSpan(this)
        if (num <= 0) {
            //首次进来不处理parentId，为默认赋值
            //赋值context的traceparent parent赋值为当前SpanId

            traceparent[2] = spanContext.getSpanId()
            context.setTraceparent(traceparent)
        } else {
            if (this.parentSpan.isNone()) {
                //parentId重置
                traceparent[2] = CommonUtils.empty16Id()
            } else {
                let span = (this.parentSpan.getOrThrow() as ISpan).getOrThrow()
                traceparent[2] = span.getSpanContext().getSpanId()
                logger.debug("scope not none , auto set parent ${span.getSpanContext().getSpanId()}.")
            }
            context.setTraceparent(traceparent)
            this.setParent(context)
        }
        //调用栈+1
        scope.fetchIndent(segmentId)
        this.sequence = num + 1
        //统计每个span内务业务逻辑开始执行的时间（判定其是否执行超时）
        Consts.SPAN_TIMESTAMP.get(segmentId).getOrThrow().add(this.sequence, CommonUtils.timestamp())
        return scope
    }

    public override func setStatus(code: SpanStatus, msg: String): ISpan {
        this.statusCode = code
        this.statusMsg = msg
        return this
    }

    public override func getSpanContext(): SpanContext {
        return this.spanContext;
    }
    public override func getParentId(): String {
        let option = this.parentId.indexOf("_")
        if (let Some(start) <- option) {
            return this.parentId[0..start]
        }
        return this.parentId
    }
    public func getTupleParentId(): (String, Int64) {
        let option = this.parentId.indexOf("_")
        if (let Some(start) <- option) {
            return (this.parentId[0..start], Int64.parse(this.parentId[start + 1..this.parentId.size]))
        }
        throw UnsupportedException("parent span is invalid.")
    }
    public func getWgParentId(): String {
        if (getTupleParentId()[0] == CommonUtils.emptyId()) {
            return "-1";
        }
        return getTupleParentId()[0];
    }
    private func setParent(context: Context) {
        Context.set(context)
        this.parentId = context.getParentId()
        //实时刷新当前span
        TraceHolder.set(this)
    }

    public override func addAttribute(key: String, value: String): ISpan {
        this.tags.addString(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Float64): ISpan {
        this.tags.addFloat(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Int64): ISpan {
        this.tags.addInt(key, value)
        return this
    }
    public override func addAttribute(key: String, value: Bool): ISpan {
        this.tags.addBool(key, value)
        return this
    }
    public override func addAttribute(key: SemanticAttributes, value: String): ISpan {
        this.addAttribute(key.value(), value)
        return this
    }
    public override func addEvent(name: String): ISpan {
        this.events.add(Event(name))
        return this
    }
    public override func addEvent(name: String, tags: Attributes): ISpan {
        this.events.add(Event(name, tags))
        return this
    }
    public override func end(): Unit {
        let now = CommonUtils.unixTimeStamp()
        let segmentId = this.getSpanContext().getSegmentId()
        if (this.statusCode.value() != SpanStatus.ERROR.value()) {
            this.statusCode = SpanStatus.OK
        }
        //组装Span对象，添加至trace中,最大数量300
        if (spans.size <= config.spanLimitProp) {
            spans.add(this)
        } else {
            logger.warn("trace ${segmentId} span size is exceed limit ${config.spanLimitProp}.")
        }
        //方法出栈处理，调用层级赋值
        this.indent = Scope.getIndent(segmentId)
        let stackList = TraceHolder.tracer.stackListProp
        //最多在一个segment周期内采集stack的次数
        if (stackList.size < config.maxStackProp) {
            //业务方法执行耗时,单位毫秒
            let time = CommonUtils.timestamp() -
                Consts.SPAN_TIMESTAMP.get(segmentId).getOrThrow().get(this.sequence).getOrThrow()
            if (time > config.stackTimeoutProp) {
                stackList.add(TraceStack.create(now.toMilliseconds(), Exception()))
                logger.debug("&&&&&&&& this span ${this.spanContext.getSpanId()} processed time=${time}ms &&&&&&&&")
            }
        }
        //方法出栈重新赋值mateSpan
        if (let Some(v) <- this.parentSpan) {
            scope.setMetaSpan(v)
        }
        if (this.sequence == 1) {
            logger.debug(
                "clean resource start segmentId=${segmentId}.spanId=${this.spanContext.getSpanId()}.spans=${this.spans.size}")
            this.setFlowType(FlowType.ENTRY)
            if (this.compent.compent() == Compent.CANGJIE.compent()) {
                this.setCompent(Compent.WOODS)
            }
            Scope.finish(segmentId)
            //span结束清理span对象
            TraceHolder.removeSpan()
            //每个segment生命周期完成上报后重置spans
            //this.spans.clear()
            logger.debug("clean resource success")
        }
        this.endTime = CommonUtils.unixTimeStamp()
    }

    public override func serialize(): DataModel {
        var dm = DataModelStruct()
            .add(field<String>("spanId", this.spanContext.getLongSpanId()))
            .add(field<String>("parentSpanId", getWgParentId()))
            .add(field<Int32>("indent", this.indent))
            .add(field<Int32>("sequence", this.sequence))
            .add(field<Int16>("statusCode", this.statusCode.wg()))
            .add(field<String>("flowType", this.flowType.wg()))
            .add(field<String>("statusMsg", this.statusMsg))
            .add(field<String>("operationName", this.operation))
            .add(field<Int64>("startTime", this.startTime.toMilliseconds()))
            .add(field<Int64>("endTime", this.endTime.toMilliseconds()))
            .add(field<Int64>("nextSpanId", -1))
            .add(field<Int64>("gapTime", 0))
            .add(field<Int64>("count", 1))
        dm.add(field<Int64>("duration", this.endTime.toMilliseconds() - startTime.toMilliseconds()))
        dm.add(field<String>("type", this.compent.spanType()))
        dm.add(field<String>("layer", this.compent.layer().value()))
        dm.add(field<String>("kind", this.compent.spanKind().wg()))
        dm.add(field<String>("cmpt", this.compent.compent()))
        dm.add(field<String>("callType", this.compent.callType().value()))
        if (!this.links.isEmpty()) {
            dm.add(field<ArrayList<Link>>("links", this.links))
        }
        if (!this.tags.isEmpty()) {
            dm.add(field<Attributes>("tags", this.tags))
        }
        if (!this.events.isEmpty()) {
            dm.add(field<ArrayList<Event>>("events", this.events))
        }
        if (compent.serviceType().value() == ServiceType.SQL.value()) {
            dm.add(field<String>("sql", this.sql)).add(field<String>("sqlParameters", this.sqlParameters))
        }
        if (this.flowType.value() != FlowType.ENTRY.value()) {
            if (compent.serviceType().value() == ServiceType.SQL.value()) {
                this.remoteInstance.setServiceStr(this.sql)
            } else {
                this.remoteInstance.setServiceStr(this.operation)
            }
            this.remoteInstance.setServiceType(this.compent.serviceType().value())
            dm.add(field<Instance>("remoteInstance", this.remoteInstance))
        }
        if (this.flowType.value() != FlowType.LOCAL.value()) {
            if (compent.spanType() == Compent.SOCKET.spanType()) {
                dm.add(field<EndPoint>("localEndPoint", this.endPoint))
            } else {
                dm.add(field<EndPoint>("remoteEndPoint", this.endPoint))
            }
        }
        return dm
    }
    public static func deserialize(dm: DataModel): ISpan {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        String.deserialize(dms.get("spanId"))
        //todo：从dms内解析数值并赋值
        return Option<ISpan>.None.getOrThrow()
    }
    public override func toString(): String {
        return this.serialize().toJson().toString()
    }
    public override func recordException(ex: Exception): ISpan {
        this.spanSuccess = false
        let segmentId = this.getSpanContext().getSegmentId()
        if (let Some(x) <- Consts.EXCEPTION_CACHE.get()) {
            if (x.contains(CommonUtils.getStackTrace(ex).hashCode())) {
                return this
            } else {
                x.add(CommonUtils.getStackTrace(ex).hashCode())
            }
        } else {
            let set = HashSet<Int64>()
            set.add(CommonUtils.getStackTrace(ex).hashCode())
            Consts.EXCEPTION_CACHE.set(set)
        }
        this.addEvent(
            "exception",
            Attributes
                .of(
                    SemanticAttributes.EXCEPTION_MESSAGE.value(),
                    ex.message
                )
                .addString(SemanticAttributes.EXCEPTION_STACKTRACE.value(), CommonUtils.getStackTrace(ex))
        )
        this.setStatus(SpanStatus.ERROR, ex.toString())
        return this
    }
    public override func setFlowType(flowType: FlowType): ISpan {
        this.flowType = flowType
        return this
    }
    protected func setStartTime(startTime: Duration): ISpan {
        this.startTime = startTime
        return this
    }
    public override func setSql(sql: String): ISpan {
        this.sql = sql
        return this
    }
    public override func setSqlParameters(sqlParameters: String): ISpan {
        this.sqlParameters = sqlParameters
        return this
    }
    public override func setCompent(compent: Compent): ISpan {
        this.compent = compent
        return this
    }
    public override func setEndPoint(endPoint: EndPoint): ISpan {
        this.endPoint = endPoint
        return this
    }
    public override func toSpanData(): ISpanData {
        return SpanData(
            this.operation,
            this.kind,
            this.spanContext,
            getTupleParentId(),
            this.startTime,
            this.endTime,
            this.tags,
            this.events,
            this.links,
            this.statusCode,
            this.statusMsg,
            this.flowType
        )
    }
}

public class PropagatedSpan <: ISpan {
    protected var sequence: Int32 = 0
    private let spanContext: SpanContext
    public init(spanContext: SpanContext) {
        this.spanContext = spanContext
        TraceHolder.set(this)
    }
    public static func create(spanContext: SpanContext): ISpan {
        PropagatedSpan(spanContext)
    }
    public override func toString(): String {
        return "[sampler PASS this trace and span]"
    }
    public override func getSpanContext(): SpanContext {
        return this.spanContext
    }
    public override func getParentId(): String {
        return "None"
    }
    public override func makeCurrent(): IScope {
        let scope = Scope.getInstance()
        let segmentId = this.getSpanContext().getSegmentId()
        var num = scope.fetchSequence(segmentId)
        this.sequence = num + 1
        return scope
    }
    public override func end(): Unit {
        let segmentId = this.getSpanContext().getSegmentId()
        if (this.sequence == 1) {
            Scope.finish(segmentId)
        }
    }
    public override func toSpanData(): ISpanData {
        return EmptySpanData.instance()
    }
}
