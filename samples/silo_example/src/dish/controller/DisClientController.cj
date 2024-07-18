package dish.controller

import dish.model.Person
from silo_woods import silo.web.macros.*
from rest_client import rest.client.model.RestfulOptions
from rest_client import rest.client.model.RestfulResponse
from rest_client import rest.client.model.RestfulParameters
from rest_client import rest.client.http.HttpRest
from commons_json import commons.json.fromJson
from net import http.HttpHeaders
from encoding import url.Form
from rest_common import rest.common.log.LogFactory

@Rest["/rest_demo/demo/client/test"]
public open class DemoClientController {
    @Get["/sendGetMsg"]
    @ApmSpan["/rest/rest_demo/demo/test/gettest", true]
    public func sendGetMsg(): String {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_URL, path);
        var configuredOptions = RestfulOptions()
        configuredOptions.setHost("127.0.0.1")
        configuredOptions.setPort("8080")

        var client = HttpRest(configuredOptions)
        var restParam = RestfulParameters()
        restParam.setHeaderMap(headers)
        var queryParameter = Form("id=test1&count=100000&totalMoney=0.1&isValid=true")
        restParam.setParamForm(queryParameter)
        var res = client.get(path, restParam)

        var result = RestfulResponse(res).getResponseContent()
        LogFactory.getInstance().info("response info: ${result}")
        return result
    }

    @Get["/sendPostMsg"]
    public func sendPostMsg(): Person {
        var configuredOptions = RestfulOptions()
        configuredOptions.setHost("127.0.0.1")
        configuredOptions.setPort("8081")

        var client = HttpRest(configuredOptions)
        var restParam = RestfulParameters()

        // 设置header信息
        var header = HttpHeaders()
        header.set("Content-Type", "application/json")
        header.set("Accept", "*/*")
        restParam.setHeaderMap(header)

        // 设置Post信息
        var postData = """
{
    "id":"testId",
     "age":15,
     "locations":[{"country":"countryStr","province":"aa"},{"country":"country2","province":"aa"}],
     "arrLocations":[{"country":"countryStr","province":"bb"},{"country":"country2","province":"bb"}],
     "numberList":[1,2,3,4,5],
     "loc":{"country":"country3","province":"cc"},
     "mixCollectionOpj2":[{"test":[{"country":"country3","province":"cc"},{"country":"country4","province":"cc"}]},
     {"test1":[{"country":"country5","province":"cc"},{"country":"country3","province":"cc"}],"test2":[{"country":"country3","province":"cc"},{"country":"country3","province":"cc"}]}]
}
"""
        restParam.setRawData(postData)

        var res = client.post("/rest/rest_demo/demo/test/posttest2", restParam)
        var result = RestfulResponse(res).getResponseContent()
        println("response info: ${result}")
        var person = fromJson<Person>(result)
        return person
    }
}
