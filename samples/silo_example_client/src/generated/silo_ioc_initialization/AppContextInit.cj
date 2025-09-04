
// this file is generated automatically

package silo_demo_2024.generated.silo_ioc_initialization

internal import silo_framework.silo.seeds.inf.SeedBag

internal import silo_framework.silo.seeds.inf.PrototypeSeedBag

internal import silo_framework.silo.seeds.factory.EagerSingletonSeedBag

internal import silo_framework.silo.seeds.factory.LazySingletonSeedBag

internal import silo_framework.silo.seeds.factory.AotSeedBagStore

internal import silo_framework.silo.context.SiloContext

internal import silo_framework.silo.core.extension.PluginCenter



public func getAppContext(): SiloContext {
let pluginCenter = getExtPlugin()
let storeHouse = AotSeedBagStore(pluginCenter)
let siloContext = SiloContext(storeHouse, pluginCenter)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_websocket_WebSocketDemoServer(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_controller_WoodsController(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_controller_DemoClientController(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_aop_UserBusinessAspect(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_WucaiLogBooter(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_SiloLogger(storeHouse.getSeedBag("wucaiLogBooter")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_SiloWoodsWebComponent(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_SiloCacheBooter(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_MyCacheProxy(storeHouse.getSeedBag("siloCacheBooter")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY(storeHouse.getSeedBag("myCacheProxy")), lazyInit: true)
storeHouse.register(SeedBagFor_silo_framework_silo_aop_AopCenter(storeHouse.getSeedBag("cacheDemoService_CACHE_PROXY"), storeHouse.getSeedBag("userBusinessAspect")), lazyInit: true)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_service_CacheDemoService(storeHouse.getSeedBag("aopCenter")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_controller_CacheDemoController(storeHouse.getSeedBag("cacheService")), lazyInit: false)
storeHouse.register(SeedBagFor_std_database_sql_Datasource(), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_booter_SiloSpiritBootProcessor(storeHouse.getSeedBag("datasource")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_spirit_silo_spirit_SiloSpiritSqlSessionTemplate(storeHouse.getSeedBag("siloSpiritBootProcessor")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_dao_OrderDao(storeHouse.getSeedBag("sqlTemplate")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_dao_DishDao(storeHouse.getSeedBag("sqlTemplate")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_service_OrderService(storeHouse.getSeedBag("orderDao"), storeHouse.getSeedBag("dishDao")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_service_DishService(storeHouse.getSeedBag("dishDao"), storeHouse.getSeedBag("aopCenter")), lazyInit: false)
storeHouse.register(SeedBagFor_silo_demo_2024_dish_controller_DemoController(storeHouse.getSeedBag("dishService"), storeHouse.getSeedBag("orderService")), lazyInit: false)
return siloContext
}


