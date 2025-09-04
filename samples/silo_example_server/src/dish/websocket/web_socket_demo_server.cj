package silo_demo_2024.dish.websocket

import silo_woods.silo.websocket.macros.*
import web_socket_server.handler.WebSocketServerHandler
import web_socket_server.handler.WebSocketServerConfig
import cax_rs.rest.RestRequest
import cax_rs.websocket.common.WebSocketSession
import cax_rs.websocket.common.{CommonSession, ChannelInterceptor}
import cax_rs.websocket.server.HandshakeInterceptor
import cax_rs.websocket.common.message.ReadTextMessage
import cax_rs.websocket.common.message.WriteTextMessage
import std.collection.ArrayList
import stdx.net.http.HttpHeaders
import std.core.sleep

@WebSocketServer["/demo/testwebsocket"]
public open class WebSocketDemoServer <: WebSocketServerHandler{

    public static var HANDSHAKE_LOG = ArrayList<String>()

    public static var CHANNEL_LOG = ArrayList<String>()

    public static var READ_MSG = ArrayList<String>()

    public func initWebSocketServerConfig(): WebSocketServerConfig{
        let channelInterceptors: ArrayList<ChannelInterceptor> = ArrayList<ChannelInterceptor>()
        let handshakeInterceptors: ArrayList<HandshakeInterceptor> = ArrayList<HandshakeInterceptor>()
        let userFunc: (RestRequest) -> HttpHeaders = {req: RestRequest => 
            var respHeader = HttpHeaders() 
            respHeader.add("resp",req.header.getFirst("test").getOrDefault{""} + "_server")
            respHeader
        }
        
        channelInterceptors.add(WebSocketChannelServerOne())
        channelInterceptors.add(WebSocketChannelServerTwo())
        handshakeInterceptors.add(WebSocketHandshakeServerOne())
        handshakeInterceptors.add(WebSocketHandshakeServerTwo())

        WebSocketServerConfig(channelInterceptors:channelInterceptors, handshakeInterceptors:handshakeInterceptors,userFunc:userFunc, maxSessionNum:1)
    }


    /**
     * 握手后处理
     *
     * @param session 会话信息
     */
    public func afterConnectionEstablished(session: WebSocketSession): Unit{
        sleep(Duration.second * 1)
        var message = WriteTextMessage("websocket server send")
        session.sendMessage(message)
    }


    /**
     * 接收文本消息处理
     *
     * @param session 会话信息
     * @param textMessage 文本消息
     */
    public func handleTextMessage(session: WebSocketSession, textMessage: ReadTextMessage): Unit {
        println("server receive msg: ${textMessage.getTextMessage()},sessionId:${session.sessionId}")
        READ_MSG.add(textMessage.getTextMessage())
        session.sendCloseFrame(status:1000,reason:"server closed")
    }

    /**
     * 关闭连接后处理
     *
     * @param session 会话信息
     * @param status 关闭状态码
     * @param reason 关闭原因
     */
    public func afterConnectionClosed(session: CommonSession, status: ?UInt16, reason: String): Unit {
        println("server has close ,sessionId:${session.sessionId}, status:${status}, reason:${reason}")
    }
}