package silo_demo_2024.dish.dao

import silo_framework.silo.seeds.macros.{Component, Inject}
import apm_sdk.macros.*

@Component
public open class DishDao <: DishBaseDao<DishMapper> {
    @Inject["sqlTemplate"]
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        super(sqlTemplate)
    }

    @ApmSpan["DishDao.updateDishInfo"]
    public func updateDishInfo(dishInfo: DishInfo): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).updateDishInfo(dishInfo)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }

    @ApmSpan["DishDao.queryAllDishInfo"]
    public func queryAllDishInfo(): ArrayList<DishInfo> {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).queryAllDishInfo()
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }

    @ApmSpan["DishDao.queryDishByPageModel"]
    public func queryDishByPageModel(pageModel: PageModel): ArrayList<DishInfo> {
        getMapper().queryDishByPageModel(pageModel)
    }

    @ApmSpan["DishDao.queryAllDishInfo_withdecimal"]
    public func queryAllDishInfo_withdecimal(): ArrayList<DishInfo> {
        getMapper().queryAllDishInfo_withdecimal()
    }

    @ApmSpan["DishDao.insertDishInfo_withdecimal"]
    public func insertDishInfo_withdecimal(dishInfo: DishInfo): Bool {
        return getMapper().insertDishInfo_withdecimal(dishInfo)
    }

    @ApmSpan["DishDao.insertDishInfo"]
    public func insertDishInfo(dishInfo: DishInfo): Bool {
        return getMapper().insertDishInfo(dishInfo)
    }

    @ApmSpan["DishDao.deleteById"]
    public func deleteById(dishId: Int64): Bool {
        return getMapper().deleteById(dishId)
    }
}
