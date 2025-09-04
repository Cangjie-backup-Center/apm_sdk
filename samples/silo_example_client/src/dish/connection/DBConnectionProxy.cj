package silo_demo_2024.dish.connection

internal import cangjie_spirit.spirit.dbconnection.{DriverFactoryIF, DBConnectionManager}
internal import opengauss.driver.*
internal import opengauss.sqlpool.*
internal import std.database.sql.*
internal import stdx.net.tls.*

// 初始化数据库(xx.xx.xx.xx:xxxx需替换成实际的ip:端口形式)
let dbconnection =
    {
     => DBConnectionManager.initDefaultPoolDB(PgDriverFactory(), "opengauss",
        "opengauss://test:Gauss@123@xx.xx.xx.xx:xxxx/postgres?sslmode=disable")
}()

public class PgDriverFactory <: DriverFactoryIF {
    public func loadDriver(driverName: String): Driver {
        PGDriver(driverName)
    }
}
