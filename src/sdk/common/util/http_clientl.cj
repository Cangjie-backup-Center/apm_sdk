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

package apm_sdk.sdk.common.util

import stdx.net.http.*
import std.time.*
import stdx.encoding.json.*
import std.io.StringReader
import apm_sdk.sdk.common.exception.ResponseException

public class ContentType {
    private let mimeType: String
    private let chartSet: String
    private init(mimeType: String, chartSet: String) {
        this.mimeType = mimeType
        this.chartSet = chartSet
    }
}

public class HttpClient {
    private static let READ_TIMEOUT = 1000;
    private static let WRITE_TIMEOUT = 3000;

    public static func get(url: String, header!: ?HttpHeaders = None): JsonObject {
        let client = ClientBuilder()
            .readTimeout(READ_TIMEOUT * Duration.millisecond)
            .writeTimeout(WRITE_TIMEOUT * Duration.millisecond)
            .build()

        var builder = HttpRequestBuilder().get()
        if (let Some(v) <- header) {
            builder.addHeaders(v)
        }
        let req = builder.url(url).header(
            "Content-Type",
            "application/json;charset=UTF-8"
        ).build()
        let response: HttpResponse
        try {
            response = client.send(req)
        } catch (x: Exception) {
            throw ResponseException("reques ${url} fail,please try again,${x.message}")
        } finally {
            client.close()
        }
        if (response.status != 200) {
            throw ResponseException("reques ${url} fail.")
        }
        let reader = StringReader(response.body)
        let json = reader.readToEnd()
        if (let Some(v) <- CommonUtils.toJson(json)) {
            return v.asObject()
        }
        throw ResponseException("response convert json fail,${json}.")
    }
    public static func post(url: String, body!: ?String = None, header!: ?HttpHeaders = None): JsonObject {
        let client = ClientBuilder()
            .readTimeout(READ_TIMEOUT * Duration.millisecond)
            .writeTimeout(WRITE_TIMEOUT * Duration.millisecond)
            .build()

        var builder = HttpRequestBuilder().post()
        if (let Some(v) <- header) {
            builder.addHeaders(v)
        }
        if (let Some(v) <- body) {
            builder.body(v)
        }
        let req = builder.url(url).header(
            "Content-Type",
            "application/json;charset=UTF-8"
        ).build()
        let response: HttpResponse
        try {
            response = client.send(req)
        } catch (x: Exception) {
            throw ResponseException("reques ${url} fail,${x.message}.")
        } finally {
            client.close()
        }
        if (response.status != 200) {
            throw ResponseException("post url:${url} error response [${response.status}].")
        }
        let reader = StringReader(response.body)
        let json = reader.readToEnd()
        if (let Some(v) <- CommonUtils.toJson(json)) {
            return v.asObject()
        }
        throw ResponseException("response convert json fail,${json}.")
    }
    public static func put(url: String, body!: ?String = None, header!: ?HttpHeaders = None): JsonObject {
        let client = ClientBuilder()
            .readTimeout(READ_TIMEOUT * Duration.millisecond)
            .writeTimeout(WRITE_TIMEOUT * Duration.millisecond)
            .build()

        var builder = HttpRequestBuilder().put()
        if (let Some(v) <- header) {
            builder.addHeaders(v)
        }
        if (let Some(v) <- body) {
            builder.body(v)
        }
        let req = builder.url(url).header(
            "Content-Type",
            "application/json;charset=UTF-8"
        ).build()
        let response: HttpResponse
        try {
            response = client.send(req)
        } catch (x: Exception) {
            throw ResponseException("reques ${url} fail,${x.message}.")
            return JsonObject()
        } finally {
            client.close()
        }
        if (response.status != 200) {
            throw ResponseException("put url:${url} error response [${response.status}].")
        }
        let reader = StringReader(response.body)
        let json = reader.readToEnd()
        if (let Some(v) <- CommonUtils.toJson(json)) {
            return v.asObject()
        }
        throw ResponseException("response convert json fail,${json}.")
    }
}
