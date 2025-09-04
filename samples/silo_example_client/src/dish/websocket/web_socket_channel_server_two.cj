package silo_demo_2024.dish.websocket

import cax_rs.websocket.common.{ChannelInterceptor, WebSocketSession, CommonSession}
import cax_rs.websocket.common.message.{ReadMessage, ReadTextMessage, WriteMessage, WriteTextMessage}
import cax_rs.rest.{RestRequest, RestResponse}

public class WebSocketChannelServerTwo <: ChannelInterceptor{

    /**
     * 接收消息前置处理
     *
     * @param message 对端发送的消息，可以进行加工修改
     * @param session 会话信息
     * @return true - 不拦截信息，将执行后续的处理，false - 拦截接收信息
     */
    public func preHandler(_: ReadMessage, _: WebSocketSession): Bool {
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Handler two end")
        return true
    }

    /**
     * 接收消息完成后的处理，在用户自定义处理消息方法前调用，不管是否进行拦截都会被调用
     *
     * @param message 对端发送的消息
     * @param session 会话信息
     * @param exception 异常信息，None说明没有异常
     */
    public func preHandlerCompletion(_: ReadMessage, _: WebSocketSession, _: Option<Exception>): Unit {
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Handler Completion two end")
    }

    /**
     * 发送消息前置处理
     *
     * @param message 给对端发送的消息，可以进行加工修改
     * @param session session会话信息
     * @return true - 不拦截处理，会执行后续操作，false - 拦截发送信息
     */
    public func preSend(_: WriteMessage, _: CommonSession): Bool {
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Send two end")
        return true
    }

    /**
     * 发送消息完成后处理
     *
     * @param message 给对端发送的消息
     * @param session session会话信息
     * @param exception 异常信息，None说明没有异常
     */
    public func afterSendCompletion(_: WriteMessage, _: CommonSession, _: Option<Exception>): Unit {
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Send Completion two end")
    }
}