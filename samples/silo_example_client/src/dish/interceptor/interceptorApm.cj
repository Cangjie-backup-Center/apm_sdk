/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package silo_demo_2024.dish.interceptor

import std.convert.*
import silo_demo_2024.config.TelemetryConfig
import rest_server.rest.server.interceptors.*
import rest_common.rest.common.log.LogFactory
import cax_rs.rest.*
import crystal.reflection.*
import crystal.annotation.reflection
import stdx.net.http.HttpHeaders
import apm_sdk.api.trace.TraceHolder
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.common.util.CommonUtils
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.api.metric.{MetricHolder, IDoubleCounter, ILongCounter, MetricConst, CalculateType}
import apm_sdk.exporter.AbstractWorkerBase

@reflection
public class InterceptorApm <: Interceptor {
    private static let responseTimeAvg = MetricHolder<IDoubleCounter>.get(MetricConst.RESPONSE_TIME_AVG.key)
    private static let requestActiveMaxTime = MetricHolder<IDoubleCounter>.get(MetricConst.REQUEST_ACTIVE_MAX_TIME.key)
    private static let requestFailed = MetricHolder<ILongCounter>.get(MetricConst.REQUEST_FAILED.key)
    public override func preHandle(request: RestRequest, response: RestResponse): Bool {
        let startTime = CommonUtils.timestamp()
        Consts.TOTAL_ACTIVE_COUNT_MAP.add(startTime, 1)
        LogFactory.getInstance().debug("InterceptorApm preHandle")
        let openTelemetry = TelemetryConfig.openTelemetry
        //通过拦截器自动extract 上下文对象
        openTelemetry
            .getPropagators()
            .getTextMapPropagator()
            .extract(
                request.header,
                {
                    carrier, key => (carrier as HttpHeaders).getOrThrow().getFirst(key)
                }
            )
        request.setAttribute("apm_start", startTime)
        TraceHolder.set(openTelemetry.getTracer("io.silo").build())
        AbstractWorkerBase.RPS.add(1)
        return true
    }

    /*
     * 后置拦截
     */
    public override func postHandle(request: RestRequest, response: RestResponse): Unit {
        LogFactory.getInstance().debug("InterceptorApm postHandle")
    }

    /*
     * 完成处理拦截
     */
    public override func afterCompletion(request: RestRequest, response: RestResponse, exception: Option<Exception>): Unit {
        LogFactory.getInstance().debug("InterceptorApm afterCompletion")
        if (let Some(x) <- request.getAttribute("apm_start")) {
            let start = (x as Int64).getOrThrow()
            Consts.TOTAL_ACTIVE_COUNT_MAP.remove(start)
            LogFactory.getInstance().info("get request attribute value ${start}")
            let time = Float64(CommonUtils.timestamp() - start)
            requestActiveMaxTime.calculate(time, CalculateType.MAX)
            responseTimeAvg.calculate(time, CalculateType.AVG)
        }

        if (let Some(e) <- exception) {
            requestFailed.add(1, Attributes.of("requestFail", true))
            response.internalServerError(e.toString().toArray())
        }
        AbstractWorkerBase.TPS.add(1)
    }
}
