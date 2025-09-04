package silo_demo_2024.dish.aop

import silo_framework.silo.aop.stereotype.Aspect
import silo_framework.silo.aop.stereotype.{Before, After, AfterReturning, AfterThrowing, PointCut}
import silo_framework.silo.aop.PointCutAlias
import stdx.log.*

@Aspect
public open class UserBusinessAspect {
    let logger= getGlobalLogger()
    // 定义一个切点
    @PointCut["silo_demo_2024.dish.service.DishService.displayAllDishes"]
    let pointcutAlias: PointCutAlias=""

    @Before[pointCutAlias :"pointcutAlias", order : 1]
    public func beforeQuery(): Unit {
       logger.info("Before \"silo_demo_2024.dish.service.DishService.displayAllDishes\" func execute ")
    }

    @After[pointCutAlias :"pointcutAlias"]
    public func logoutOpt(): Unit {
       logger.info("After \"silo_demo_2024.dish.service.DishService.displayAllDishes\" func execute ")
    }

    @AfterReturning[pointCutAlias :"pointcutAlias"]
    public func resultOpt(): Unit {
       logger.info("AfterReturning \"silo_demo_2024.dish.service.DishService.displayAllDishes\" func execute ")
    }

    @AfterThrowing[pointCutAlias :"pointcutAlias"]
    public func catchErrorOpt(): Unit {
       logger.info("AfterThrowing \"silo_demo_2024.dish.service.DishService.displayAllDishes\" func execute ")
    }
}
