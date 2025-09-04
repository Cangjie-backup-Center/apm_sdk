package silo_demo_2024.booter

import std.database.sql.Datasource
import silo_boot_api.macros.Seed
import silo_boot_api.macros.SiloBoot
import silo_boot_api.SiloBootConfig
import silo_boot_core.env.{SiloBootEnv, ValueInjector}
import silo_boot_api.macros.{Value, Config}
import silo_spirit.silo.spirit.SiloSpiritSqlSessionTemplate
import cangjie_spirit.spirit.session.factory.builder.DaoFactoryBuilder
import silo_framework.silo.seeds.macros.Inject
import cangjie_spirit.spirit.configuration.kinds.ConfigType
import silo_spirit.silo.spirit.config.SiloSpiritConfig
import silo_spirit.silo.spirit.DataSourceRegister
import cangjie_spirit.spirit.transaction.managed.ManagedTransactionFactory
import cangjie_spirit.spirit.plugin.PluginMonitor

@SiloBoot
public open class SiloSpiritBootProcessor {
    @Config["spirit"]
    var config: SiloSpiritConfig

    let dataSource: Datasource

    @Inject["datasource"]
    public init(dataSource: Datasource) {
        this.dataSource = dataSource
    }

    @Seed[alias = "sqlTemplate", seedModuleName = "", seedPackageName = "silo_spirit.silo.spirit"]
    public func getTemplate(): SiloSpiritSqlSessionTemplate {
        PluginMonitor.DEFAULT_MONITOR_INSTANCE.register("ParameterHandler.generateSqlDbTypes", SqlInterceptor())
        let newSiloSqlSessionFactory = DaoFactoryBuilder(ConfigType.Mybatis).build(config, dataSource,
            DataSourceRegister(dataSource))
        newSiloSqlSessionFactory.getConfiguration().transactionFactory = ManagedTransactionFactory()
        return SiloSpiritSqlSessionTemplate(newSiloSqlSessionFactory)
    }
}
