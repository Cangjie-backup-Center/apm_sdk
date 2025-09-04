package silo_demo_2024.dish.controller

internal import silo_demo_2024.dish.model.*
import silo_woods.silo.web.macros.*
internal import rest_client.rest.client.model.RestfulOptions
internal import rest_client.rest.client.model.RestfulResponse
internal import rest_client.rest.client.model.RestfulParameters
internal import rest_client.rest.client.http.HttpRest
internal import stdx.encoding.url.Form
internal import derive.serialization.{jsonSerialize, jsonDeserialize, jsonSerializeToString}
import apm_sdk.macros.*

@Rest["/rest_demo/demo/client/test"]
public open class DemoClientController {
    @Get["/sendGetMsg"]
    @ApmSpan["/rest_demo/demo/client/test/sendGetMsg"]
    public func sendGetMsg(): String {
        var configuredOptions = RestfulOptions()
        configuredOptions.setHost("127.0.0.1")
        configuredOptions.setPort("8082")
        return sendGetMsg(configuredOptions)
    }

    @ApmSpan["/rest/rest_demo/demo/test/gettest", true]
    private func sendGetMsg(configuredOptions: RestfulOptions) {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_URL, path);
        var client = HttpRest(configuredOptions)
        var restParam = RestfulParameters()
        restParam.setHeaderMap(headers)
        var queryParameter = Form("id=test1&count=100000&totalMoney=0.1&isValid=true")
        restParam.setParamForm(queryParameter)

        var res = client.get(path, restParam)
        var result = RestfulResponse(res).getResponseContent()
        println("response info: ${result}")
        return result
    }

    @Get["/sendPostMsg"]
    @ApmSpan["/rest_demo/demo/client/test/sendPostMsg"]
    public func sendPostMsg(): Person {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "POST");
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
        var res = sendPostMsg(postData)
        var result = res.getResponseContent()
        println("response info: ${result}")
        var person = jsonDeserialize<Person>(result)
        return person
    }

    @ApmSpan["/rest/rest_demo/demo/test/posttest2", true]
    private func sendPostMsg(postData: String) {
        var configuredOptions = RestfulOptions()
        configuredOptions.setHost("127.0.0.1")
        configuredOptions.setPort("8082")

        var client = HttpRest(configuredOptions)
        var restParam = RestfulParameters()

        // 设置header信息
        headers.set("Content-Type", "application/json")
        headers.set("Accept", "*/*")
        restParam.setHeaderMap(headers)

        // 设置Post信息
        restParam.setRawData(postData)
        return RestfulResponse(client.post(path, restParam))
    }

    @Get["/beanValidate"]
    @ApmSpan["/rest_demo/demo/client/test/beanValidate"]
    public func testBeanValidate(): String {
        var postData = """
{
    "nickName": "kid",
	"年龄": 15,
	"major": "math",
	"身高": 170,
	"id": "id-name",
	"age": 18,
	"optionAge": 18,
    "locations":[{"country":"countryStr","province":"aa"},{"country":"country2","province":"aa"}],
    "arrLocations":[{"country":"countryStr","province":"bb"},{"country":"country2","province":"bb"}],
    "numberList":[1,2,3,4,5],
    "loc":{"country":"country3","province":"cc"},
    "mixCollectionOpj2":[{"test":[{"country":"country3","province":"cc"},{"country":"country4","province":"cc"}]},
    {"test1":[{"country":"country5","province":"cc"},{"country":"country3","province":"cc"}],"test2":[{"country":"country3","province":"cc"},{"country":"country3","province":"cc"}]}]
}
"""
        var response = posttest4(postData)
        if (response.getResponseContent() != "age is not multipleOf of 5") {
            return "failed to test BeanValidate: multipleOf"
        }

        /* var kid = jsonDeserialize<Kid>(postData)
        kid.age = 1
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "age less than the minimum value, minimum value is 15") {
            return "failed to test BeanValidate: min"
        }

        kid.age = 11000
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "age exceeded the maximum value, maximum value is 1000") {
            return "failed to test BeanValidate: max"
        }

        kid.age = 20
        kid.name = "123"
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "name is invalid, not match for \\D*") {
            return "failed to test BeanValidate: pattern"
        }

        kid.name = "maxLength10"
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "name is longer than maxLength, maxLength is 10") {
            return "failed to test BeanValidate: maxLength"
        }

        kid.name = "a"
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "name is shorter than minLength, minLength is 2") {
            return "failed to test BeanValidate: minLength"
        }

        kid.name = "小杰"
        kid.locations.clear()
        kid.locations.add(Location())
        kid.locations.add(Location())
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "locations is not unique ") {
            return "failed to test BeanValidate: uniqueItems"
        }

        kid.locations.clear()
        kid.locations.add(jsonDeserialize<Location>(#"{"country":"countryStr","province":"aa"}"#))
        kid.locations.add(jsonDeserialize<Location>(#"{"country":"countryStr1","province":"aa"}"#))
        kid.locations.add(jsonDeserialize<Location>(#"{"country":"countryStr2","province":"aa"}"#))
        kid.locations.add(jsonDeserialize<Location>(#"{"country":"countryStr3","province":"aa"}"#))
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "locations exceeded the max items value, max items value is 3") {
            return "failed to test BeanValidate: maxItems"
        }

        kid.locations.clear()
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "locations exceeded the min items value, min items value is 1") {
            return "failed to test BeanValidate: minItems"
        }

        kid.locations.add(jsonDeserialize<Location>(#"{"country":"countryStr","province":"aa"}"#))
        kid.date = "2024/04/08"
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getResponseContent() != "2024/04/08 is invalid date") {
            return "failed to test BeanValidate: format"
        }

        kid.date = "2024-04-08"
        response = sendPost("/rest/rest_demo/demo/test/posttest4", jsonSerializeToString<Kid>(kid), headers)
        if (response.getStatus() != 200) {
            return "failed to test BeanValidate: format"
        } */
        return "success to test jsonSerialize, jsonDeserialize, BeanValidate"
    }

    @ApmSpan["/rest/rest_demo/demo/test/posttest4", true]
    private func posttest4(postData: String): RestfulResponse {
        var configuredOptions = RestfulOptions()
        configuredOptions.setHost("127.0.0.1")
        configuredOptions.setPort("8082")

        var client = HttpRest(configuredOptions)
        var restParam = RestfulParameters()

        // 设置header信息
        headers.set("Content-Type", "application/json")
        headers.set("Accept", "*/*")
        restParam.setHeaderMap(headers)

        // 设置Post信息
        restParam.setRawData(postData)
        return RestfulResponse(client.post(path, restParam))
    }
}
