package dish.controller

import dish.entity.DishInfo
import dish.service.{DishService, OrderService}
import dish.model.Person
from silo_woods import silo.web.macros.*
from silo_seeds import silo.seeds.macros.Inject
from cax_rs import rest.RestContext
from cax_rs import rest.RestSession
from commons_json import commons.json.toJsonString
from net import http.Cookie
from std import time.DateTime

@Rest["/rest_demo/demo/test"]
public open class DemoController {
    let dishService: DishService

    let orderService: OrderService

    @Inject["dish.service.DishService","dish.service.OrderService"]
    public init(dishService: DishService, orderService: OrderService) {
        this.dishService = dishService
        this.orderService = orderService
    }

    @Get["/displayAllDishes"]
    @Consumes["application/json"]
    public func displayAllDishes(): String {
        println("_________________get")
        let res = dishService.displayAllDishes()
        return res
    }

    @Get["/submitOrderById"]
    @QueryParameter[name ="dishId"]
    public func submitOrderById(dishId: Int64): String {
        println("_________________post")
        let res = orderService.submitOrderById(dishId)
        return res
    }

    @Post["/submitOrderByInfo"]
    @Produces["application/json"]
    @Consumes["application/json"]
    @RequestBody
    public func submitOrderByInfo(dishInfo: DishInfo): String {
        println("_________________post")
        let res = orderService.submitOrderByInfo(dishInfo)
        return res
    }

    @Get["/displayOrder"]
    public func displayOrder(): String {
        println("_________________get")
        let res = orderService.displayOrder()
        return res
    }

    @Get["/sessionTest"]
    @Context
    public func setSessionTest(context: RestContext): String {
        println("_________________get session test")

        var session: RestSession = context.request.session.getOrThrow()
        var sessionAttrValue = session.getAttribute("demo_test").getOrDefault {"None"}

        var str = match (sessionAttrValue) {
            case value: String => value
            case _ => ""
        }

        var ret = "session attr value is :${str}, session id:${session.getSessionId()}"
        session.setAttribute("demo_test", "session_demo")
        return ret
    }

    @Get["/gettest"]
    @QueryParameter[name ="id"]
    @QueryParameter[name ="str", defaultValue ="defaultStr", maxLength = 10, minLength = 2, pattern ="\\D*"]
    @QueryParameter[name ="isValid"]
    @QueryParameter[name ="count", max = 100000, min = 0]
    @QueryParameter[name ="totalMoney", max = 999999.2, min = 0.1]
    @ApmSpan["/GET /gettest"]
    public func get(id: String, str: Option<String>, isValid: Bool, count: Option<Int64>, totalMoney: Float64): String {
        println("_________________get")
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "GET");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_SCHEME, "http");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_HOST, "localhost:8080");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_TARGET, "/resource");
        let res = "get response: id: ${id}, str: ${str.getOrThrow()}, isValid: ${isValid}, count: ${count}, totalMoney: ${totalMoney}"
        return res
    }

    @Get["/gettest/PathParameter/:pathId/:pathStr/:pathBool"]
    @PathParameter[name ="pathId", max = 9999, min = 1]
    @PathParameter[name ="pathStr", maxLength = 999, min = 1]
    @PathParameter[name ="pathBool"]
    public func get2(pathId: Int64, pathStr: String, pathBool: Bool): String {
        println("_________________get2")

        let res = "pathId: ${pathId.toString()}, pathStr: ${pathStr}, pathBool: ${pathBool.toString()}"
        return res
    }

    @Get["/gettest/HeaderParameter"]
    @HeaderParameter[name ="header1", max = 9999, min = 1]
    @HeaderParameter[name ="header2", maxLength = 999, min = 1, pattern ="\\D*"]
    @HeaderParameter[name ="header3"]
    public func get3(header1: Int64, header2: String, header3: Option<Bool>): String {
        println("_________________get3")

        let res = "header1: ${header1.toString()}, header2: ${header2}, header3: ${header3.toString()}"
        return res
    }

    @Get["/gettest/CookieParameter"]
    @CookieParameter[name ="cookie1", max = 9999, min = 1]
    @CookieParameter[name ="cookie2", maxLength = 3, min = 1, pattern ="\\D*"]
    @CookieParameter[name ="cookie3"]
    public func get4(cookie1: Int64, cookie2: String, cookie3: String): String {
        println("_________________get4")

        let res = "cookie1: ${cookie1.toString()}, cookie2: ${cookie2}, cookie3: ${cookie3}"
        return res
    }

    @Get["/cookieTest"]
    @Context
    public func setCookieTest(context: RestContext): String {
        var testCookie = Cookie("cookie3", DateTime.now().toString(), expires: Some(DateTime.now().addMinutes(1)))
        context.response.addCookie(testCookie)
        return "成功返回"
    }

    @Post["/posttest"]
    @RequestBody
    public func post(person: Person): Person {
        println("_________________post")
        return person
    }

    @Post["/posttest2"]
    @Consumes["application/json"]
    @Produces["application/json"]
    @RequestBody
    public func post2(person: Person): Person {
        println("_________________post2")
        return person
    }

    @Post["/posttest3"]
    @QueryParameter[name ="id"]
    @RequestBody
    public func post3(id: String, person: Person): String {
        println("_________________post3")
        return "id: ${id}, person: ${toJsonString(person)}"
    }
}
