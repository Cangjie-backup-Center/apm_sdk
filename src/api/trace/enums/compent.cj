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

package apm_sdk.api.trace.enums

import stdx.serialization.serialization.*
import stdx.encoding.json.*

public enum Compent {
    CANGJIE_THREAD
    | CANGJIE
    | WOODS
    | ES
    | MEMCACHED
    | CLIENT
    | SERVER
    | REDIS
    | MYSQL
    | HTTP_CURL
    | HTTP
    | HTTP_SERVER
    | SOCKET
    | FILE
    | ZOOKEEPER

    public static prop TRACE_PROVIDER: String {
        get() {
            "webgate_apm_cangjie_agent_1.0"
        }
    }

    public func spanType(): String {
        match (this) {
            case CANGJIE_THREAD => "CangjieThreading"
            case CANGJIE => "CANGJIE"
            case WOODS => "WOODS"
            case MEMCACHED => "MEMCACHED"
            case ES => return "ElasticSearch-TCP"
            case CLIENT => return "CLIENT"
            case SERVER => return "SERVER"
            case REDIS => return "REDIS"
            case MYSQL => return "MYSQL"
            case HTTP => return "HTTP"
            case HTTP_CURL => return "HTTP-CURL"
            case HTTP_SERVER => return "HTTP-SERVER"
            case SOCKET => return "SOCKET"
            case FILE => return "FILE"
            case ZOOKEEPER => return "ZOOKEEPER"
        }
    }

    public func compent(): String {
        match (this) {
            case CANGJIE => "CangjieLocal"
            case WOODS => "Woods"
            case MEMCACHED => "Memcached"
            case ES => return "ElasticSearch"
            case CLIENT | SERVER => return "Mesh"
            case REDIS => return "Redis"
            case MYSQL => return "Mysql"
            case HTTP => return "APP"
            case HTTP_CURL => return "Http_curl"
            case HTTP_SERVER => return "Silo_Service"
            case SOCKET => return "Socket"
            case FILE => return "File"
            case ZOOKEEPER => return "Zookeeper"
            case CANGJIE_THREAD => return ""
        }
    }

    public func serviceType(): ServiceType {
        match (this) {
            case MEMCACHED | ES | REDIS => return ServiceType.NOSQL
            case CLIENT | HTTP | HTTP_CURL => return ServiceType.SEND_URL
            case SERVER | HTTP_SERVER | SOCKET | WOODS => return ServiceType.ACCEPT_URL
            case MYSQL => return ServiceType.SQL
            case FILE | CANGJIE | CANGJIE_THREAD => return ServiceType.NULL
            case ZOOKEEPER => return ServiceType.SEND_API
        }
    }

    public func spanKind(): SpanKind {
        match (this) {
            case MEMCACHED => SpanKind.CLIENT
            case ES => return SpanKind.CLIENT
            case CLIENT => return SpanKind.CLIENT
            case SERVER | WOODS => return SpanKind.SERVER
            case REDIS => return SpanKind.CLIENT
            case MYSQL => return SpanKind.CLIENT
            case HTTP_CURL | HTTP => return SpanKind.CLIENT
            case HTTP_SERVER => return SpanKind.SERVER
            case SOCKET => return SpanKind.CLIENT
            case FILE | CANGJIE | CANGJIE_THREAD => return SpanKind.INTERNAL
            case ZOOKEEPER => return SpanKind.CLIENT
        }
    }

    public func layer(): Layer {
        match (this) {
            case MEMCACHED | ES | REDIS | MYSQL => Layer.DB
            case CLIENT | SERVER => return Layer.MESH
            case HTTP_CURL | WOODS => return Layer.WEB
            case HTTP => return Layer.APP
            case HTTP_SERVER => return Layer.WEB
            case SOCKET => return Layer.SOCKET
            case FILE => return Layer.FILE
            case ZOOKEEPER => return Layer.SERVICE
            case CANGJIE => return Layer.METHOD
            case CANGJIE_THREAD => Layer.ASYNC
        }
    }

    public func callType(): CallType {
        match (this) {
            case MEMCACHED | ES | REDIS => return CallType.NOSQL
            case CLIENT | SERVER | SOCKET => return CallType.MESH
            case HTTP_SERVER | HTTP_CURL | WOODS | HTTP => return CallType.HTTP
            case MYSQL => return CallType.SQL
            case FILE | CANGJIE | CANGJIE_THREAD => return CallType.LOCAL
            case ZOOKEEPER => return CallType.RPC
        }
    }
}

public enum CallType {
    MESH | RPC | LOCAL | HTTP | NOSQL | SQL

    public func value(): String {
        match (this) {
            case MESH => "Mesh"
            case RPC => "RPC"
            case LOCAL => return "Local"
            case HTTP => return "HTTP"
            case NOSQL => return "NoSQL"
            case SQL => return "SQL"
        }
    }
}

public class EndPoint <: Serializable<EndPoint> {
    private var addr: String = "0.0.0.0"
    private var port: Int32 = 80
    public func setAddr(addr: String) {
        this.addr = addr
        return this
    }
    public func setPort(port: Int32) {
        this.port = port
        return this
    }

    public override func serialize(): DataModel {
        let dm = DataModelStruct().add(field<String>("addr", this.addr)).add(field<Int32>("port", this.port))
        return dm
    }
    public static func deserialize(dm: DataModel): EndPoint {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        //todo：从dms内解析数值并赋值
        return Option<EndPoint>.None.getOrThrow()
    }
}
