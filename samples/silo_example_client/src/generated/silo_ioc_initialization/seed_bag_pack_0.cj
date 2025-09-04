
// this file is generated automatically

package silo_demo_2024.generated.silo_ioc_initialization

internal import std.collection.ArrayList



class SeedBagFor_silo_demo_2024_dish_websocket_WebSocketDemoServer <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = WebSocketDemoServer()
return component
}


public override func getSeedName(): String {
return"webSocketDemoServer"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.websocket.WebSocketDemoServer"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >(["WebSocketServerHandler"])
}

}


class SeedBagFor_silo_demo_2024_dish_controller_WoodsController <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = WoodsController()
return component
}


public override func getSeedName(): String {
return"woodsController"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.controller.WoodsController"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_controller_DemoClientController <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = DemoClientController()
return component
}


public override func getSeedName(): String {
return"demoClientController"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.controller.DemoClientController"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = UserBusinessAspect()
return component
}


public override func getSeedName(): String {
return"userBusinessAspect"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.aop.UserBusinessAspect"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_booter_WucaiLogBooter <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = WucaiLogBooter()
return component
}


public override func getSeedName(): String {
return"wucaiLogBooter"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.WucaiLogBooter"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_booter_SiloLogger <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_booter_WucaiLogBooter: SeedBag


init(seedBagFor_silo_demo_2024_booter_WucaiLogBooter: SeedBag) {
this.seedBagFor_silo_demo_2024_booter_WucaiLogBooter = seedBagFor_silo_demo_2024_booter_WucaiLogBooter
}


public override func getInstance(): Any {

let component: WucaiLogBooter = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_booter_WucaiLogBooter)

return component.getLogger()
}


public override func getSeedName(): String {
return"siloLogger"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.SiloLogger"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_booter_SiloWoodsWebComponent <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = SiloWoodsWebComponent()
return component
}


public override func getSeedName(): String {
return"siloWoodsWebComponent"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.SiloWoodsWebComponent"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >(["SiloBootWebComponent"])
}

}


class SeedBagFor_silo_demo_2024_booter_SiloCacheBooter <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = SiloCacheBooter()
return component
}


public override func getSeedName(): String {
return"siloCacheBooter"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.SiloCacheBooter"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_booter_MyCacheProxy <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_booter_SiloCacheBooter: SeedBag


init(seedBagFor_silo_demo_2024_booter_SiloCacheBooter: SeedBag) {
this.seedBagFor_silo_demo_2024_booter_SiloCacheBooter = seedBagFor_silo_demo_2024_booter_SiloCacheBooter
}


public override func getInstance(): Any {

let component: SiloCacheBooter = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_booter_SiloCacheBooter)

return component.get()
}


public override func getSeedName(): String {
return"myCacheProxy"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.MyCacheProxy"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY <: LazySingletonSeedBag {

private let seedBagFor_silo_demo_2024_booter_MyCacheProxy: SeedBag


init(seedBagFor_silo_demo_2024_booter_MyCacheProxy: SeedBag) {
this.seedBagFor_silo_demo_2024_booter_MyCacheProxy = seedBagFor_silo_demo_2024_booter_MyCacheProxy
}


public override func getInstance(): Any {

let silo_demo_2024_booter_MyCacheProxy: MyCacheProxy = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_booter_MyCacheProxy)

let component = CacheDemoService_CACHE_PROXY(silo_demo_2024_booter_MyCacheProxy)
return component
}


public override func getSeedName(): String {
return"cacheDemoService_CACHE_PROXY"
}


public override func getClassType(): String {
return"silo_demo_2024.generated.silo_cache_initialization.CacheDemoService_CACHE_PROXY"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_framework_silo_aop_AopCenter <: LazySingletonSeedBag {

private let seedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY: SeedBag


private let seedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect: SeedBag


init(seedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY: SeedBag, seedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect: SeedBag) {
this.seedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY = seedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY
this.seedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect = seedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect
}


public override func getInstance(): Any {

let silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY: CacheDemoService_CACHE_PROXY = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY)


let silo_demo_2024_dish_aop_UserBusinessAspect: UserBusinessAspect = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect)

let component = AopCenterFactorySeed(silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY, silo_demo_2024_dish_aop_UserBusinessAspect)
return component.getObject()
}


public override func getSeedName(): String {
return"aopCenter"
}


public override func getClassType(): String {
return"silo_framework.silo.aop.AopCenter"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_service_CacheDemoService <: EagerSingletonSeedBag {

private let seedBagFor_silo_framework_silo_aop_AopCenter: SeedBag


init(seedBagFor_silo_framework_silo_aop_AopCenter: SeedBag) {
this.seedBagFor_silo_framework_silo_aop_AopCenter = seedBagFor_silo_framework_silo_aop_AopCenter
}


public override func getInstance(): Any {

let silo_framework_silo_aop_AopCenter: AopCenter = SeedBag.getSeedFrom(this.seedBagFor_silo_framework_silo_aop_AopCenter)

let component = CacheDemoService_EnhancedBySilo()
component.setAopCenter(silo_framework_silo_aop_AopCenter)
return component
}


public override func getSeedName(): String {
return"cacheService"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.service.CacheDemoService"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_controller_CacheDemoController <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_dish_service_CacheDemoService: SeedBag


init(seedBagFor_silo_demo_2024_dish_service_CacheDemoService: SeedBag) {
this.seedBagFor_silo_demo_2024_dish_service_CacheDemoService = seedBagFor_silo_demo_2024_dish_service_CacheDemoService
}


public override func getInstance(): Any {

let silo_demo_2024_dish_service_CacheDemoService: CacheDemoService = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_service_CacheDemoService)

let component = CacheDemoController(silo_demo_2024_dish_service_CacheDemoService)
return component
}


public override func getSeedName(): String {
return"cacheDemoController"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.controller.CacheDemoController"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_std_database_sql_Datasource <: EagerSingletonSeedBag {

init() {

}


public override func getInstance(): Any {
let component = DatasourceBean()
return component.getObject()
}


public override func getSeedName(): String {
return"datasource"
}


public override func getClassType(): String {
return"std.database.sql.Datasource"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor <: EagerSingletonSeedBag {

private let seedBagFor_std_database_sql_Datasource: SeedBag


init(seedBagFor_std_database_sql_Datasource: SeedBag) {
this.seedBagFor_std_database_sql_Datasource = seedBagFor_std_database_sql_Datasource
}


public override func getInstance(): Any {

let std_database_sql_Datasource: Datasource = SeedBag.getSeedFrom(this.seedBagFor_std_database_sql_Datasource)

let component = SiloSpiritBootProcessor(std_database_sql_Datasource)
return component
}


public override func getSeedName(): String {
return"siloSpiritBootProcessor"
}


public override func getClassType(): String {
return"silo_demo_2024.booter.SiloSpiritBootProcessor"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor: SeedBag


init(seedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor: SeedBag) {
this.seedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor = seedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor
}


public override func getInstance(): Any {

let component: SiloSpiritBootProcessor = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor)

return component.getTemplate()
}


public override func getSeedName(): String {
return"sqlTemplate"
}


public override func getClassType(): String {
return"silo_spirit.silo.spirit.SiloSpiritSqlSessionTemplate"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_dao_OrderDao <: EagerSingletonSeedBag {

private let seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SeedBag


init(seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SeedBag) {
this.seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate = seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate
}


public override func getInstance(): Any {

let silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SiloSpiritSqlSessionTemplate = SeedBag.getSeedFrom(this.seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate)

let component = OrderDao(silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate)
return component
}


public override func getSeedName(): String {
return"orderDao"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.dao.OrderDao"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >(["DishBaseDao < OrderMapper >"])
}

}


class SeedBagFor_silo_demo_2024_dish_dao_DishDao <: EagerSingletonSeedBag {

private let seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SeedBag


init(seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SeedBag) {
this.seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate = seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate
}


public override func getInstance(): Any {

let silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate: SiloSpiritSqlSessionTemplate = SeedBag.getSeedFrom(this.seedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate)

let component = DishDao(silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate)
return component
}


public override func getSeedName(): String {
return"dishDao"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.dao.DishDao"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >(["DishBaseDao < DishMapper >"])
}

}


class SeedBagFor_silo_demo_2024_dish_service_OrderService <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_dish_dao_OrderDao: SeedBag


private let seedBagFor_silo_demo_2024_dish_dao_DishDao: SeedBag


init(seedBagFor_silo_demo_2024_dish_dao_OrderDao: SeedBag, seedBagFor_silo_demo_2024_dish_dao_DishDao: SeedBag) {
this.seedBagFor_silo_demo_2024_dish_dao_OrderDao = seedBagFor_silo_demo_2024_dish_dao_OrderDao
this.seedBagFor_silo_demo_2024_dish_dao_DishDao = seedBagFor_silo_demo_2024_dish_dao_DishDao
}


public override func getInstance(): Any {

let silo_demo_2024_dish_dao_OrderDao: OrderDao = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_dao_OrderDao)


let silo_demo_2024_dish_dao_DishDao: DishDao = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_dao_DishDao)

let component = OrderService(silo_demo_2024_dish_dao_OrderDao, silo_demo_2024_dish_dao_DishDao)
return component
}


public override func getSeedName(): String {
return"orderService"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.service.OrderService"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_service_DishService <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_dish_dao_DishDao: SeedBag


private let seedBagFor_silo_framework_silo_aop_AopCenter: SeedBag


init(seedBagFor_silo_demo_2024_dish_dao_DishDao: SeedBag, seedBagFor_silo_framework_silo_aop_AopCenter: SeedBag) {
this.seedBagFor_silo_demo_2024_dish_dao_DishDao = seedBagFor_silo_demo_2024_dish_dao_DishDao
this.seedBagFor_silo_framework_silo_aop_AopCenter = seedBagFor_silo_framework_silo_aop_AopCenter
}


public override func getInstance(): Any {

let silo_demo_2024_dish_dao_DishDao: DishDao = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_dao_DishDao)


let silo_framework_silo_aop_AopCenter: AopCenter = SeedBag.getSeedFrom(this.seedBagFor_silo_framework_silo_aop_AopCenter)

let component = DishService_EnhancedBySilo(silo_demo_2024_dish_dao_DishDao)
component.setAopCenter(silo_framework_silo_aop_AopCenter)
return component
}


public override func getSeedName(): String {
return"dishService"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.service.DishService"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


class SeedBagFor_silo_demo_2024_dish_controller_DemoController <: EagerSingletonSeedBag {

private let seedBagFor_silo_demo_2024_dish_service_DishService: SeedBag


private let seedBagFor_silo_demo_2024_dish_service_OrderService: SeedBag


init(seedBagFor_silo_demo_2024_dish_service_DishService: SeedBag, seedBagFor_silo_demo_2024_dish_service_OrderService: SeedBag) {
this.seedBagFor_silo_demo_2024_dish_service_DishService = seedBagFor_silo_demo_2024_dish_service_DishService
this.seedBagFor_silo_demo_2024_dish_service_OrderService = seedBagFor_silo_demo_2024_dish_service_OrderService
}


public override func getInstance(): Any {

let silo_demo_2024_dish_service_DishService: DishService = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_service_DishService)


let silo_demo_2024_dish_service_OrderService: OrderService = SeedBag.getSeedFrom(this.seedBagFor_silo_demo_2024_dish_service_OrderService)

let component = DemoController(silo_demo_2024_dish_service_DishService, silo_demo_2024_dish_service_OrderService)
return component
}


public override func getSeedName(): String {
return"demoController"
}


public override func getClassType(): String {
return"silo_demo_2024.dish.controller.DemoController"
}


public override func getParentClassTypes(): ArrayList < String > {
return ArrayList < String >()
}

}


