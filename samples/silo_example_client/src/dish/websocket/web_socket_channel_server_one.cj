package silo_demo_2024.dish.websocket

import cax_rs.websocket.common.{ChannelInterceptor, WebSocketSession, CommonSession}
import cax_rs.websocket.common.message.{ReadMessage, ReadTextMessage, WriteMessage, WriteTextMessage}
import cax_rs.rest.{RestRequest, RestResponse}

public class WebSocketChannelServerOne <: ChannelInterceptor{

    /**
     * 接收消息前置处理
     *
     * @param message 对端发送的消息，可以进行加工修改
     * @param session 会话信息
     * @return true - 不拦截信息，将执行后续的处理，false - 拦截接收信息
     */
    public func preHandler(message: ReadMessage, _: WebSocketSession): Bool {
        if(let Some(value) <- (message as ReadTextMessage)){
            if(value.getTextMessage().size > 200){
                return false
            }else{
                value.setTextMessage(value.getTextMessage() + "_preHandler")
            }
        }else{
            throw Exception("can not read Binary Message")
        }
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Handler one end")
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
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Handler Completion one end")
    }

    /**
     * 发送消息前置处理
     *
     * @param message 给对端发送的消息，可以进行加工修改
     * @param session session会话信息
     * @return true - 不拦截处理，会执行后续操作，false - 拦截发送信息
     */
    public func preSend(message: WriteMessage, _: CommonSession): Bool {
        if(let Some(value) <- (message as WriteTextMessage)){
            if(value.getTextMessage().size > 200){
                return false
            }else{
                value.setTextMessage(value.getTextMessage() + "_preSend")
            }
        }else{
            throw Exception("can not send Binary Message")
        }
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Send one end")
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
        WebSocketDemoServer.CHANNEL_LOG.add("Pre Send Completion one end")
    }
}