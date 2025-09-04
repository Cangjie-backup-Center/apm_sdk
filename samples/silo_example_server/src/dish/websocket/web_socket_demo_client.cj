package silo_demo_2024.dish.websocket

import web_socket_client.handler.WebSocketClientHandler
import web_socket_client.handler.WebSocketClientConfig
import cax_rs.websocket.common.WebSocketSession
import cax_rs.websocket.common.CommonSession
import cax_rs.websocket.common.message.ReadTextMessage
import cax_rs.websocket.common.message.WriteTextMessage
import std.collection.ArrayList

public class WebSocketDemoClient <: WebSocketClientHandler{

    public static var READ_MSG = ArrayList<String>()

    public static var HEADER_VALUE: String = ""

    public func initWebSocketClientConfig(): WebSocketClientConfig{
        WebSocketClientConfig()
    }

    /**
     * 握手后处理
     *
     * @param session 会话信息
     */
    public func afterConnectionEstablished(session: WebSocketSession): Unit {
        var resp = session.handshakeHeaders.getFirst("resp").getOrDefault{""}
        println("client receive header: ${resp}")
        HEADER_VALUE = resp
    }


    /**
     * 接收文本消息处理
     *
     * @param session 会话信息
     * @param textMessage 文本消息
     */
    public func handleTextMessage(session: WebSocketSession, textMessage: ReadTextMessage): Unit {
        println("client receive msg: ${textMessage.getTextMessage()},sessionId:${session.sessionId}")
        READ_MSG.add(textMessage.getTextMessage())
        var message = WriteTextMessage("websocket client send")
        session.sendMessage(message)
    }

    /**
     * 关闭连接后处理
     *
     * @param session 会话信息
     * @param status 关闭状态码
     * @param reason 关闭原因
     */
    public func afterConnectionClosed(session: CommonSession, status: ?UInt16, reason: String): Unit {
        println("client has close ,sessionId:${session.sessionId}, status:${status}, reason:${reason}")
    }
}