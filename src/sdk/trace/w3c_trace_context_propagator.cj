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

import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.common.util.CommonUtils
import apm_sdk.api.trace.*
import apm_sdk.api.trace.enums.*
import std.sync.{AtomicOptionReference}
import apm_sdk.api.trace.ITextMapPropagator
import apm_sdk.api.trace.ISpan
import apm_sdk.sdk.common.log.*
import std.collection.HashMap
import apm_sdk.api.resource.enums.ResourceAttributes


public class W3CTraceContextPropagator <: ITextMapPropagator<Object> {
    private static let logger = LoggerFactory.instance(name: "sdk.trace.W3CTraceContextPropagator")
    private static let INSTANCE = AtomicOptionReference<W3CTraceContextPropagator>()
    public static func getInstance(): ITextMapPropagator<Object> {
        var scope: Option<W3CTraceContextPropagator> = INSTANCE.load()
        if (let Some(v) <- scope) {
            return v
        }
        scope = W3CTraceContextPropagator()
        if (INSTANCE.compareAndSwap(None, scope)) {
            return scope.getOrThrow()
        }
        throw NoneValueException("get instance error.")
    }
    private static let FIELDS = [Consts.TRACE_PARENT, Consts.TRACE_STATE]
    public override func fields(): Array<String> {
        FIELDS
    }
    public func inject(context: Context, carrier: Object, setter: (Object, String, String) -> Unit): Unit {
        let traceparens = context.getTraceparent()
        let tracestates = context.getTracestate()
        traceparens[2] = ISpan.current().getSpanContext().getSpanId()
        logger.info("inject traceparent ${traceparens}.")
        setter(carrier, Consts.TRACE_PARENT, CommonUtils.join(traceparens))
        if (!tracestates.isEmpty()) {
            let resource = Consts.getResource()
            if (let Some(v) <- context.getPropagatedSpan()) {
                logger.warn("cross process end refresh segmentId= ${v.getSpanContext().getSegmentId()}.")
                tracestates.add("parentTraceSegmentId", v.getSpanContext().getSegmentId())
            }
            tracestates.add("networkAddressUsedAtPeer", CommonUtils.systemIp())
            tracestates.add("parentService", resource.getAttribute(ResourceAttributes.SERVICE))
            tracestates.add("parentServiceInstance", resource.getAttribute(ResourceAttributes.SERVICE_INSTANCE))
            logger.info("inject tracestates ${tracestates}.")
            setter(carrier, Consts.TRACE_STATE, CommonUtils.join(tracestates))
        }
    }
    public override func extract(carrier: Object, getter: (Object, String) -> ?String): Unit {
        var traceparentArray: Array<String> = Array<String>()
        if (let Some(x) <- getter(carrier, Consts.TRACE_PARENT)) {
            traceparentArray = x.split("-")
            logger.info("extract traceparent ${x} ${traceparentArray}.")
        } else {
            logger.debug("according to [${Consts.TRACE_PARENT}] get value is none , ignore this extract.")
            return
        }
        let tracestateMap = HashMap<String, String>(16)
        if (let Some(x) <- getter(carrier, Consts.TRACE_STATE)) {
            let array = x.split(",")
            for (x in array) {
                let split = x.split("=")
                tracestateMap.add(split[0], split[1])
            }
        }
        tracestateMap.add("refType", RefType.CrossProcess.name())
        logger.info("extract tracestate ${tracestateMap}.")
        let spanContext = SpanContext(traceparentArray[1], traceparentArray[2], traceparentArray, tracestateMap)
        spanContext.setRemote(true)
        //跨线程传递父Span赋值：声明一个内部传播的PropagatedSpan
        let c: Context = Context(traceparentArray, tracestateMap, PropagatedSpan.create(spanContext))
        Context.set(c)
    }
}
