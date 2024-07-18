package sdk.common.util

from net import http.*
from std import time.Duration
from encoding import json.*
from std import io.StringReader
import sdk.common.exception.ResponseException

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
        let client = ClientBuilder().readTimeout(READ_TIMEOUT * Duration.millisecond).writeTimeout(
            WRITE_TIMEOUT * Duration.millisecond).build()

        var builder = HttpRequestBuilder().get()
        if (let Some(v) <- header) {
            builder.addHeaders(v)
        }
        let req = builder.url(url).header(
            "Content-Type",
            "application/json;charset=UTF-8"
        ).build()
        let response = client.send(req)
        if (response.status != 200) {
            throw ResponseException("get url:${url} error response [${response.status}].")
        }
        let reader = StringReader(response.body)
        let json = reader.readToEnd()
        if (let Some(v) <- CommonUtils.toJson(json)) {
            return v.asObject()
        }
        throw ResponseException("response convert json fail,${json}.")
    }
    public static func post(url: String, body!: ?String = None, header!: ?HttpHeaders = None): JsonObject {
        let client = ClientBuilder().readTimeout(READ_TIMEOUT * Duration.millisecond).writeTimeout(
            WRITE_TIMEOUT * Duration.millisecond).build()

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
        let response = client.send(req)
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
        let client = ClientBuilder().readTimeout(READ_TIMEOUT * Duration.millisecond).writeTimeout(
            WRITE_TIMEOUT * Duration.millisecond).build()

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
        let response = client.send(req)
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
