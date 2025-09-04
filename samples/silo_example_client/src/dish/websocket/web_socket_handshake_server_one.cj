package silo_demo_2024.dish.websocket

import cax_rs.websocket.server.HandshakeInterceptor
import cax_rs.rest.{RestRequest, RestResponse}

public class WebSocketHandshakeServerOne <: HandshakeInterceptor{

    /**
     * 握手前拦截处理
     *
     * @param request 请求信息
     * @param response 当返回false拦截请求时，可用response设置响应信息
     * @return 返回true - 继续后续的操作，false - 对后续操作进行拦截
     */
    public func beforeHandshake(request : RestRequest, response: RestResponse): Bool {
        if(let Some(value) <- request.header.getFirst("test")){
            if(value != "websocket_req"){
                response.internalServerError("handshake one error, test value: ${value}".toArray())
                WebSocketDemoServer.HANDSHAKE_LOG.add("Before Handshake failed, test value: ${value}")
                return false
            }
        }else{
            WebSocketDemoServer.HANDSHAKE_LOG.add("Before Handshake one error")
            throw NoneValueException("test header is None")
        }
        WebSocketDemoServer.HANDSHAKE_LOG.add("Before Handshake one end")
        return true
    }

    /**
     * 握手后或发生异常时进行处理
     *
     * @param request 请求信息
     * @param response 发生异常时可用response设置响应信息
     * @exception 异常信息，没有发生异常时，此入参为None
     */
    public func afterHandshake(_ : RestRequest, response: RestResponse, exception: Option<Exception>): Unit {
        if(let Some(value) <- exception){
            response.internalServerError("handshake error, test header is None".toArray())
        }
        WebSocketDemoServer.HANDSHAKE_LOG.add("After Handshake one end")
    }
}