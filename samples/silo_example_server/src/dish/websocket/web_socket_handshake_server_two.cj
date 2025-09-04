package silo_demo_2024.dish.websocket

import cax_rs.websocket.server.HandshakeInterceptor
import cax_rs.rest.{RestRequest, RestResponse}

public class WebSocketHandshakeServerTwo <: HandshakeInterceptor{

    /**
     * 握手前拦截处理
     *
     * @param request 请求信息
     * @param response 当返回false拦截请求时，可用response设置响应信息
     * @return 返回true - 继续后续的操作，false - 对后续操作进行拦截
     */
    public func beforeHandshake(_ : RestRequest, _: RestResponse): Bool {
        WebSocketDemoServer.HANDSHAKE_LOG.add("Before Handshake two end")
        return true
    }

    /**
     * 握手后或发生异常时进行处理
     *
     * @param request 请求信息
     * @param response 发生异常时可用response设置响应信息
     * @exception 异常信息，没有发生异常时，此入参为None
     */
    public func afterHandshake(_ : RestRequest, _: RestResponse, _: Option<Exception>): Unit {
        WebSocketDemoServer.HANDSHAKE_LOG.add("After Handshake two end")
    }
}