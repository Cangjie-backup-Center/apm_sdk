package silo_demo_2024.dish.controller

import silo_woods.silo.web.macros.*
internal import rest_server.rest.server.tools.DownloadFileUtil
internal import stdx.encoding.json.{JsonArray, JsonObject}
import web_socket_client.core.StandardWebSocketClient
import silo_demo_2024.dish.websocket.WebSocketDemoClient
import stdx.encoding.url.URL
import rest_server.rest.server.tools.upload.*
import rest_server.rest.server.tools.upload.minterface.*
import std.fs.{File, copy}

@Rest["/rest_demo/demo/woods"]
public open class WoodsController {
    @Get["/gettest/unit"]
    @QueryParameter
    @QueryParameter[name ="str", defaultValue ="defaultStr", maxLength = 10, minLength = 2, pattern ="\\D*"]
    @QueryParameter
    @QueryParameter[name ="count", max = 100000, min = 0]
    @QueryParameter[name ="totalMoney", max = 999999.2, min = 0.1]
    public func getUnit(id: String, str: Option<String>, isValid: Bool, count: Option<Int64>, totalMoney: Float64): Unit {
        println("get response: id:${id}, str:${str.getOrThrow()}, isValid:${isValid}, count:${count}, totalMoney:${totalMoney}")
    }    

    @Get["/gettest/basetype"]
    public func getString(): Int64 {
        var ret = 123
        return ret
    }    

    @Get["/gettest/bool"]
    public func getBool(): Bool {
        var ret = true
        return ret
    }

    @Post["/posttest/jsonarray"]
    @RequestBody
    public func post(json: JsonArray): JsonArray {
        println(json.toString())
        return json
    }

    @Post["/posttest/jsonobject"]
    @RequestBody
    public func post(json: JsonObject): JsonObject {
        println(json.toString())
        return json
    }    

    @Get["/downloadFile"]
    @QueryParameter
    @Context
    public func getFile(filePath: Option<String>, context: RestContext): Unit {
        if (let Some(value) <- filePath) {
            DownloadFileUtil.downloadFile(value, context.response)
        } else {
            DownloadFileUtil.downloadFile("./resources/applicationContext.json", context.response)
        }
    }

    @Post["/fileUpload"]
    @Context
    public func fileUpload(context: RestContext): String {
        let req = context.request
        // 创建文件上传工厂类，可以自定义文件上传后保存的临时路径
        let fileItemFactory: MFileItemFactory = MFileItemFactory()
        fileItemFactory.setUploadPath("./temp")
        // 用工厂类初始化文件上传类
        let upload: RestFileUpload = RestFileUpload(fileItemFactory)
        // 将请求体解析成fileItem数组
        let fileItems: ArrayList<FileItem> = upload.parseRequestToList(req).getOrThrow()
        // 拿到第一个表单项
        let field: FileItem = fileItems.get(0).getOrThrow()
        // 获取表单项名称 和 文件名称
        let fieldName = field.getFieldName()
        let fileName = field.getName()
        // 获取对应的文件
        let file: Option<File> = field.getFile()
        let filePath = file.getOrThrow().info.path.toString()
        // 将文件copy到temp目录下
        copy(filePath, to:"./temp/${field.getName()}", overwrite:true)
        let res = "fieldName:${fieldName}, fileName:${fileName}, filePath:${filePath}"

        return res
    }    

    @Get["/websockettest"]
    public func websockettest(): String {
        let client = StandardWebSocketClient()
        var clientHandler = WebSocketDemoClient() 

        var headers: HttpHeaders = HttpHeaders()
        headers.add("test", "websocket_req")
        client.connect(URL.parse("ws://127.0.0.1:8081/rest/demo/testwebsocket"), clientHandler, headers:headers)

        let res = "success"
        return res
    }       
}