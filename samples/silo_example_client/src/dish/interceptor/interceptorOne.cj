/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2023-2023. All rights reserved.
 */

package silo_demo_2024.dish.interceptor

internal import rest_server.rest.server.interceptors.*
internal import rest_common.rest.common.log.LogFactory
internal import cax_rs.rest.*
internal import crystal.reflection.*
import crystal.annotation.*

@reflection
public class InterceptorOne <: Interceptor {
    /*
     * 前置拦截
     */
    public override func preHandle(request: RestRequest, response: RestResponse): Bool {
        LogFactory.getInstance().info("InterceptorOne preHandle")
        let userId = request.getQueryParam("id")
        if (userId == Some("404")) {
            LogFactory.getInstance().error("the user is forbidden")
            response.forbidden("the user is forbidden".toArray())
            return false
        } else {
            return true
        }
    }

    /*
     * 后置拦截
     */
    public override func postHandle(request: RestRequest, response: RestResponse): Unit {
        LogFactory.getInstance().warn("InterceptorOne postHandle")
    }

    /*
     * 完成处理拦截
     */
    public override func afterCompletion(request: RestRequest, response: RestResponse, exception: Option<Exception>): Unit {
        LogFactory.getInstance().warn("InterceptorOne afterCompletion")

        if (let Some(e) <- exception) {
            response.internalServerError(e.toString().toArray())
        }
    }
}
