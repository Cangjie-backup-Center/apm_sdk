
// this file is generated automatically

package silo_demo_2024.generated.silo_aop_initialization

internal import silo_framework.silo.aop.*

internal import silo_framework.silo.seeds.inf.*

internal import silo_framework.silo.seeds.factory.FactorySeed

internal import silo_demo_2024.generated.silo_cache_initialization.CacheDemoService_CACHE_PROXY

internal import silo_demo_2024.dish.aop.UserBusinessAspect



public open class AopCenterFactorySeed <: FactorySeed < AopCenter > {

private let silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY: CacheDemoService_CACHE_PROXY


private let silo_demo_2024_dish_aop_UserBusinessAspect: UserBusinessAspect


public func getObject(): AopCenter {
let adviceCenter = AdviceCenter()
adviceCenter.addAliasNotifyIndex("silo_demo_2024.dish.service.CacheDemoService.cacheFunc1(String):String",
AroundAdvice({ joinPoint: ProceedingJoinPoint =>
silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY.aroundCachecacheFunc1(joinPoint)
})
)
adviceCenter.addAliasNotifyIndex("silo_demo_2024.dish.service.CacheDemoService.cacheFunc2(String):Unit",
AroundAdvice({ joinPoint: ProceedingJoinPoint =>
silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY.aroundCachecacheFunc2(joinPoint)
})
)
adviceCenter.addAliasNotifyIndex("silo_demo_2024.dish.service.CacheDemoService.cacheFunc3(String):String",
AroundAdvice({ joinPoint: ProceedingJoinPoint =>
silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY.aroundCachecacheFunc3(joinPoint)
})
)
adviceCenter.addAliasAdviceIndex("silo_demo_2024.dish.service.DishService.displayAllDishes",
BeforeAdvice({ joinPoint: JoinPoint =>
silo_demo_2024_dish_aop_UserBusinessAspect.beforeQuery()
}, order: 255)
)
adviceCenter.addAliasAdviceIndex("silo_demo_2024.dish.service.DishService.displayAllDishes",
AfterAdvice({ joinPoint: JoinPoint =>
silo_demo_2024_dish_aop_UserBusinessAspect.logoutOpt()
}, order: 255)
)
adviceCenter.addAliasAdviceIndex("silo_demo_2024.dish.service.DishService.displayAllDishes",
AfterReturningAdvice({ joinPoint: JoinPoint =>
silo_demo_2024_dish_aop_UserBusinessAspect.resultOpt()
}, order: 255)
)
adviceCenter.addAliasAdviceIndex("silo_demo_2024.dish.service.DishService.displayAllDishes",
AfterThrowingAdvice({ joinPoint: JoinPoint =>
silo_demo_2024_dish_aop_UserBusinessAspect.catchErrorOpt()
}, order: 255)
)
return AopCenter(adviceCenter)
}


public init(silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY: CacheDemoService_CACHE_PROXY, silo_demo_2024_dish_aop_UserBusinessAspect: UserBusinessAspect) {
this.silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY = silo_demo_2024_generated_silo_cache_initialization_CacheDemoService_CACHE_PROXY
this.silo_demo_2024_dish_aop_UserBusinessAspect = silo_demo_2024_dish_aop_UserBusinessAspect
}

}


