
// this file is generated automatically

package silo_demo_2024.generated.silo_ioc_initialization

private import silo_woods.silo.web.parser.SiloRestfulContext

private import silo_demo_2024.dish.interceptor.InterceptorOne



public func registerRest(context: SiloContext): Unit {
SiloRestfulContext.context = context

let webSocketDemoServer = SiloRestfulContext.context.getSeed < WebSocketDemoServer >("webSocketDemoServer")

webSocketDemoServer.registerWebSocketServerRouter()



let woodsController = SiloRestfulContext.context.getSeed < WoodsController >("woodsController")

woodsController.registerRestfulRouters()



let demoClientController = SiloRestfulContext.context.getSeed < DemoClientController >("demoClientController")

demoClientController.registerRestfulRouters()



let cacheDemoController = SiloRestfulContext.context.getSeed < CacheDemoController >("cacheDemoController")

cacheDemoController.registerRestfulRouters()



let demoController = SiloRestfulContext.context.getSeed < DemoController >("demoController")

demoController.registerRestfulRouters()


}


