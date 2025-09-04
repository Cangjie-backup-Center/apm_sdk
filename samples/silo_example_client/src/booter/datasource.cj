package silo_demo_2024.booter

import std.database.sql.{DriverManager, Datasource, Connection}
import cangjie_spirit.spirit.dbconnection.PoolDatasourceProxy
import cangjie_spirit.spirit.configuration.GlobalConfiguration
import silo_framework.silo.seeds.factory.FactorySeed
import silo_framework.silo.seeds.macros.Component
import silo_framework.silo.cdbc.datasource.DriverManagerDatasource
import silo_spirit.silo.spirit.DataSourceRegister
import silo_spirit.silo.spirit.config.DatasourceConfig
import silo_boot_api.macros.{Value, Config}
import silo_boot_core.env.{SiloBootEnv, ValueInjector}
import silo_boot_api.SiloBootConfig
import stdx.encoding.json.*
import opengauss.driver.*
@Component[alias = "datasource", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBean <: FactorySeed<Datasource> {
    @Value["datasource.url"]
    var url: String

    @Value["datasource.username"]
    var userName: String

    @Value["datasource.password"]
    var password: String

    @Value["datasource.type"]
    var dstype: String

    @Value["datasource.schema"]
    var schema: String

    @Config["datasource"]
    var config: DatasourceConfig

    public func getObject(): Datasource {
        return getDatasource()
    }

    func getDatasource() {
        let drv = DriverManager.getDriver("opengauss").getOrThrow()
        let datasource = drv.open("opengauss://${userName}:${password}@${url}?sslmode=disable&search_path=${schema}")
        // DatasourceHolder.registerDatasource(datasource)

        if (dstype == "pooled") {
            // 资源池
            let datasourceProxy = PoolDatasourceProxy(datasource, config.poolSettings)
            return datasourceProxy.getDatasource()
        } else {
            return datasource
        }
    }
}
