/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-06
 */
package silo_demo_2024.dish.service

import derive.derive_serializable.*
import derive.serify.*
internal import derive.serialization.jsonSerializeToString
import silo_framework.silo.seeds.stereotype.*
import std.collection.*
import silo_demo_2024.dish.dao.*
import silo_demo_2024.dish.entity.*
import apm_sdk.macros.*

@Seed
public open class DishService {
    let dishDao: DishDao

    @Injects
    public init(@Named["dishDao"] dishDao: DishDao) {
        this.dishDao = dishDao
    }

    /**
     * 显示所有菜品
     */
    @ApmSpan["DishService.displayAllDishes"]
    public open func displayAllDishes(): String {
        let allDishInfoList: ArrayList<DishInfo> = dishDao.queryAllDishInfo()
        var allDish = StringBuilder()
        for (dishInfo in allDishInfoList) {
            allDish.append(jsonSerializeToString(dishInfo) + "\n")
        }
        return allDish.toString()
    }

    @ApmSpan["DishService.queryDishesByPageModel"]
    public func queryDishesByPageModel(dishInfo: DishInfo, offsize: Int64, pageSize: Int64): ArrayList<DishInfo> {
        var pageModel = PageModel()
        pageModel.setDishInfo(dishInfo, offsize, pageSize)
        dishDao.queryDishByPageModel(pageModel)
    }

    /**
     * 显示所有菜品
     */
    @ApmSpan["DishService.displayAllDishes_withdecimal"]
    public func displayAllDishes_withdecimal(): String {
        let allDishInfoList: ArrayList<DishInfo> = dishDao.queryAllDishInfo_withdecimal()
        var allDish = StringBuilder()
        for (dishInfo in allDishInfoList) {
            allDish.append(jsonSerializeToString(dishInfo) + "\n")
        }
        return allDish.toString()
    }

    /**
     * 显示所有菜品
     */
    @ApmSpan["DishService.insertDishInfo_withdecimal"]
    public func insertDishInfo_withdecimal(dishInfo: DishInfo): Bool {
        dishDao.insertDishInfo_withdecimal(dishInfo)
    }

    /**
     * 显示所有菜品
     */
    @ApmSpan["DishService.insertDishInfo"]
    public func insertDishInfo(dishInfo: DishInfo): Bool {
        dishDao.insertDishInfo(dishInfo)
    }

    // 通过sqlId的方式来执行
    @ApmSpan["DishService.deleteById"]
    public func deleteById(dishId: Int64): Bool {
        dishDao.deleteById(dishId)
    }
}
