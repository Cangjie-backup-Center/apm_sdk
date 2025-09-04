package silo_demo_2024.dish.controller

import silo_demo_2024.dish.entity.DishInfo
import silo_demo_2024.dish.service.*
import silo_woods.silo.web.macros.*
import silo_framework.silo.seeds.stereotype.*
import cax_rs.rest.RestContext
import cax_rs.rest.RestSession
import derive.serialization.jsonSerialize
import stdx.net.http.Cookie
import std.time.DateTime
import std.math.numeric.Decimal
import stdx.log.*
@Rest["/cache"]
public open class CacheDemoController {
    let logger=getGlobalLogger()
    let cacheDemoService: CacheDemoService

    @Injects
    public init(@Named["cacheService"] cacheDemoService: CacheDemoService) {
        this.cacheDemoService = cacheDemoService
    }

    @Get["/getData"]
    public func getDataTest(): String {
        logger.info("call getDataTest ")
        let res = cacheDemoService.cacheFunc1("123")
        return res
    }

    
    @Get["/setCache"]
    public func setDataTest(): String {
        logger.info("call setDataTest ")
        let res = cacheDemoService.cacheFunc3("123")
        return res
    }

    @Get["/cleanCache"]
    public func cleanCache(): String {
        logger.info("call setDataTest ")
        cacheDemoService.cacheFunc2("123")
        ""
    }
}
