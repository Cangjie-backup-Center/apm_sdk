/**
 * @brief boot连接器，提供web容器和统一启动器的连接
 *
 */

package silo_demo_2024.booter
import silo_boot_api.stereotype.SiloBoot
import silo_boot_api.{SiloBootWebComponent, SiloBootConfig}
import silo_boot_api.macros.*
import silo_boot_core.env.ValueInjector
import stdx.encoding.json.JsonObject
import rest_server.rest.server.adapter.model.{WebApp, AppInfo, InterceptorInfo}
import rest_server.rest.server.utils.RestUtility
import std.collection.ArrayList
import rest_cjweb.rest.adapter.cjweb.CJWebServer

@SiloBoot
public open class SiloWoodsWebComponent <: SiloBootWebComponent {
    
    @Config["woods"]
    var siloWoodsConfig: SiloWoodsConfig

    /**
     * 启动web服务
     */
    public func run(): Unit {
        CJWebServer.getInstance().startServer(appInfo: siloWoodsConfig.getAppInfo(), interceptors: siloWoodsConfig.getInterceptors())
    }
}

public class SiloWoodsConfig <: SiloBootConfig<SiloWoodsConfig> {
    private var webApp: WebApp = WebApp()

    public init(jsonObject: JsonObject) {
        this.webApp = RestUtility.commonDeserialize<WebApp>(jsonObject.toString())
    }

    /*
    * 实现统一配置注入的处理逻辑
    *
    * @param jsonObject 配置注入的json串
    */
    public static func fromJSONObject(jsonObject: JsonObject): SiloWoodsConfig {
        SiloWoodsConfig(jsonObject)
    }

    /**
     * 获取app信息
     *
     * @return app信息
     */
    public func getAppInfo(): AppInfo {
        this.webApp.getAppInfo()
    }

    public func getInterceptors(): ArrayList<InterceptorInfo> {
        this.webApp.getInterceptors()
    }
}
