from rest_cjweb import rest.adapter.cjweb.CJWebServer
import generated.ioc.initialization.getAppContext
import generated.ioc.initialization.registerWebContainer
import user.interceptor.*
import config.interceptor.InterceptorApm

main(): Unit {
    // AOT 解析并注册路由
    registerWebContainer(getAppContext())
    // 启动cjwebserver
    CJWebServer.getInstance().startServer("./resources/applicationContext.json")
}
