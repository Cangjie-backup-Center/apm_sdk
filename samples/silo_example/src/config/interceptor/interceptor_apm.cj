/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package config.interceptor

from rest_server import rest.server.interceptors.*
from rest_common import rest.common.log.LogFactory
from cax_rs import rest.*
from crystal import reflection.*
from crystal import annotation.*
import config.TelemetryConfig
from net import http.HttpHeaders
from apm_sdk import api.trace.TraceHolder
from apm_sdk import api.resource.Attributes
from apm_sdk import sdk.common.util.CommonUtils
from apm_sdk import api.metric.{MetricHolder, IDoubleCounter, ILongCounter, MetricConst, CalculateType}
from std import convert.*

@reflection
public class InterceptorApm <: Interceptor {
    private let responseTimeAvg = MetricHolder<IDoubleCounter>.get(MetricConst.RESPONSE_TIME_AVG.key)
    private let requestActiveMaxTime = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_ACTIVE_MAX_TIME.key)
    private let requestActiveTotalCount = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_ACTIVE_TOTAL_COUNT.key)
    private let requestFailed = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_FAILED.key)
    /*
     * 处理上跨进程下文传播对象
     */
    public override func preHandle(request: RestRequest, response: RestResponse): Bool {
        requestActiveTotalCount.add(1, Attributes.of("request", "pre"))
        LogFactory.getInstance().debug("InterceptorApm preHandle")
        let openTelemetry = TelemetryConfig.openTelemetry
        //通过拦截器自动extract 上下文对象
        openTelemetry.getPropagators().getTextMapPropagator().extract(
            request.header,
            {
                carrier, key => (carrier as HttpHeaders).getOrThrow().getFirst(key)
            }
        )
        request.setPathParams(Array<(String, String)>([("apm_start", CommonUtils.timestamp().toString())]))
        TraceHolder.set(openTelemetry.getTracer("io.silo").build())
        return true
    }

    /*
     * 后置拦截
     */
    public override func postHandle(request: RestRequest, response: RestResponse): Unit {
        if (let Some(v) <- request.getPathParam("apm_start")) {
            LogFactory.getInstance().debug("get path param value ${v}")
            let time = Float64(CommonUtils.timestamp() - Int64.parse(v))
            requestActiveMaxTime.calculate(time, CalculateType.MAX)
            responseTimeAvg.calculate(time, CalculateType.AVG)
        }
        LogFactory.getInstance().debug("InterceptorApm postHandle")
    }

    /*
     * 完成处理拦截
     */
    public override func afterCompletion(request: RestRequest, response: RestResponse, exception: Option<Exception>): Unit {
        LogFactory.getInstance().debug("InterceptorApm afterCompletion")

        if (let Some(e) <- exception) {
            requestFailed.add(1, Attributes.of("requestFail", true))
            response.internalServerError(e.toString().toArray())
        }
        //重置Tracer
        TraceHolder.removeTrace()
    }
}
