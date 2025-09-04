package silo_demo_2024.dish.controller

internal import silo_demo_2024.dish.entity.DishInfo
internal import silo_demo_2024.dish.service.{DishService, OrderService}
internal import silo_demo_2024.dish.model.{Kid, Person}
import silo_woods.silo.web.macros.*
import silo_framework.silo.seeds.macros.Inject
internal import cax_rs.rest.RestContext
internal import cax_rs.rest.RestSession
internal import stdx.net.http.Cookie
internal import std.time.DateTime
internal import std.math.numeric.Decimal
import apm_sdk.macros.*

@Rest["/rest_demo/demo/test"]
public open class DemoController {
    let dishService: DishService

    let orderService: OrderService

    @Inject["dishService", "orderService"]
    public init(dishService: DishService, orderService: OrderService) {
        this.dishService = dishService
        this.orderService = orderService
    }

    @Get["/displayAllDishes"]
    @ApmSpan["/rest_demo/demo/test/displayAllDishes"]
    public func displayAllDishes(): String {
        println("_________________get")
        let res = dishService.displayAllDishes()
        return res
    }

    @ApmSpan["/rest_demo/demo/test/queryDishByPageModel"]
    @Post["queryDishByPageModel"]
    @RequestBody
    @QueryParameter
    @QueryParameter
    public func queryDishByPageModel(dishInfo: DishInfo, offsize: Int64, pageSize: Int64): ArrayList<DishInfo> {
        macrosSpan.addAttribute(SemanticAttributes.HTTP_METHOD, "POST");
        macrosSpan.addAttribute(SemanticAttributes.HTTP_SCHEME, "http");
        macrosSpan.addAttribute("type", "page");
        macrosSpan.addAttribute("cueernt", offsize);
        macrosSpan.addAttribute("size", pageSize);
        dishService.queryDishesByPageModel(dishInfo, offsize, pageSize)
    }

    @Get["/displayAllDishes_withdecimal"]
    @ApmSpan["/rest_demo/demo/test/displayAllDishes_withdecimal"]
    public func displayAllDishes_withdecimal(): String {
        println("_________________get")
        let res = dishService.displayAllDishes_withdecimal()
        return res
    }

    @Get["/saveDishInfo_withdecimal"]
    @ApmSpan["/rest_demo/demo/test/saveDishInfo_withdecimal"]
    public func saveDishInfo_withdecimal(): Bool {
        let dishInfo = DishInfo()
        dishInfo.setDishId(10000)
        dishInfo.setDishName("test_dish")
        dishInfo.setDishPrice(100)
        dishInfo.setDishStock(100)
        dishInfo.setDishPrice1(Decimal(200))
        let res = dishService.insertDishInfo_withdecimal(dishInfo)
        return res
    }

    @Get["/saveDishInfo"]
    @ApmSpan["/rest_demo/demo/test/saveDishInfo"]
    public func saveDishInfo(): Bool {
        let dishInfo = DishInfo()
        dishInfo.setDishId(10000)
        dishInfo.setDishName("test_dish")
        dishInfo.setDishPrice(100)
        dishInfo.setDishStock(100)
        let res = dishService.insertDishInfo(dishInfo)
        return res
    }

    @Get["/deleteById"]
    @ApmSpan["/rest_demo/demo/test/deleteById"]
    @QueryParameter[name = "dishId"]
    public func deleteById(dishId: Int64): Bool {
        return dishService.deleteById(dishId)
    }

    @Post["/submitOrderById"]
    @ApmSpan["/rest_demo/demo/test/submitOrderById"]
    @QueryParameter[name = "dishId"]
    public func submitOrderById(dishId: Int64): String {
        println("_________________post")
        let res = orderService.submitOrderById(dishId)
        return res
    }

    @ApmSpan["/rest_demo/demo/test/submitOrderByInfo"]
    @Post["/submitOrderByInfo"]
    @Produces["application/json"]
    @Consumes["application/json"]
    @RequestBody
    public func submitOrderByInfo(dishInfo: DishInfo): String {
        println("_________________post")
        let res = orderService.submitOrderByInfo(dishInfo)
        return res
    }

    @ApmSpan["/rest_demo/demo/test/displayOrder"]
    @Get["/displayOrder"]
    public func displayOrder(): String {
        println("_________________get")
        let res = orderService.displayOrder()
        return res
    }

    @ApmSpan["/rest_demo/demo/test/sessionTest"]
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

    @ApmSpan["/rest_demo/demo/test/gettest"]
    @Get["/gettest"]
    @QueryParameter
    @QueryParameter[name = "test", defaultValue = "defaultStr", maxLength = 10, minLength = 2, pattern = "\\D*"]
    @QueryParameter
    @QueryParameter[name = "count", max = 100000, min = 0]
    @QueryParameter[max = 999999.2, min = 0.1]
    public func get(id: String, str: Option<String>, isValid: Bool, count: Option<Int64>, totalMoney: Float64): String {
        println("_________________get")

        let res = "get response: id: ${id}, str: ${str.getOrThrow()}, isValid: ${isValid}, count: ${count}, totalMoney: ${totalMoney}"
        return res
    }

    @ApmSpan["/rest_demo/demo/test/gettest/PathParameter/${pathId}/${pathStr}/${pathBool}"]
    @Get["/gettest/PathParameter/:pathId/:pathStr/:pathBool"]
    @PathParameter[max = 9999, min = 1]
    @PathParameter[name = "pathStr", maxLength = 999, min = 1]
    @PathParameter
    public func get2(pathId: Int64, pathStr: String, pathBool: Bool): String {
        println("_________________get2")

        let res = "pathId: ${pathId.toString()}, pathStr: ${pathStr}, pathBool: ${pathBool.toString()}"
        return res
    }

    @ApmSpan["/rest_demo/demo/test/gettest/HeaderParameter"]
    @Get["/gettest/HeaderParameter"]
    @HeaderParameter[max = 9999, min = 1]
    @HeaderParameter[name = "header2", maxLength = 999, min = 1, pattern = "\\D*"]
    @HeaderParameter
    public func get3(header1: Int64, header2: String, header3: Option<Bool>): String {
        println("_________________get3")

        let res = "header1: ${header1.toString()}, header2: ${header2}, header3: ${header3.toString()}"
        return res
    }

    @ApmSpan["/rest_demo/demo/test/gettest/CookieParameter"]
    @Get["/gettest/CookieParameter"]
    @CookieParameter[max = 9999, min = 1]
    @CookieParameter[name = "cookie2", maxLength = 3, min = 1, pattern = "\\D*"]
    @CookieParameter
    public func get4(cookie1: Int64, cookie2: String, cookie3: String): String {
        println("_________________get4")

        let res = "cookie1: ${cookie1.toString()}, cookie2: ${cookie2}, cookie3: ${cookie3}"
        return res
    }

    @ApmSpan["/rest_demo/demo/test/cookieTest"]
    @Get["/cookieTest"]
    @Context
    public func setCookieTest(context: RestContext): String {
        var testCookie = Cookie("cookie3", DateTime.now().toString(), expires: Some(DateTime.now().addMinutes(1)))
        context.response.addCookie(testCookie)
        return "成功返回"
    }

    @ApmSpan["/rest_demo/demo/test/posttest"]
    @Post["/posttest"]
    @RequestBody
    public func post(person: Person): Person {
        println("_________________post")
        return person
    }

    @ApmSpan["/rest_demo/demo/test/posttest2"]
    @Post["/posttest2"]
    @Consumes["application/json"]
    @Produces["application/json"]
    @RequestBody
    public func post2(person: Person): Person {
        println("_________________post2")
        return person
    }

    @ApmSpan["/rest_demo/demo/test/posttest3"]
    @Post["/posttest3"]
    @QueryParameter
    @RequestBody
    public func post3(id: String, person: Person): String {
        println("_________________post3")
        return "id: ${id}"
    }

    @ApmSpan["/rest_demo/demo/test/posttest4"]
    @Post["/posttest4"]
    @RequestBody
    public func testJsonSerifyAndBeanValidateWithInheritance(kid: Kid): String {
        println("_________________post4")
        "kid, info:${String.fromUtf8(jsonSerialize<Kid>(kid))}"
    }
}
