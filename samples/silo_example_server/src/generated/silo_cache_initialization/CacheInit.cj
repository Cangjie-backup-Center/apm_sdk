
// this file is generated automatically

package silo_demo_2024.generated.silo_cache_initialization

private import silo_framework.silo.aop.ProceedingJoinPoint

private import silo_cache.*

private import silo_cache.model.DefaultSiloCacheConfig

private import silo_cache.cache_proxy.*

private import silo_cache.key_generator.DefaultSiloCacheKeyGenerator



public open class CacheDemoService_CACHE_PROXY {

private let cacheMgr: ISiloCacheManager


public init(cacheProxy: ISiloCacheProxy) {

let keyGenerator = DefaultSiloCacheKeyGenerator()
let cacheConfig = DefaultSiloCacheConfig()
this.cacheMgr = SiloCacheManager(keyGenerator, cacheProxy)
}


public func aroundCachecacheFunc1(joinPoint: ProceedingJoinPoint): Any {

let cacheNames: Array < String >=["cache1"]
let cacheKey: String ="#{key}"
return this.cacheMgr.cacheable(cacheNames, cacheKey, joinPoint)

}


public func aroundCachecacheFunc2(joinPoint: ProceedingJoinPoint): Any {

let cacheNames: Array < String >=["cache1"]
let cacheKey: String ="#{key}"
return this.cacheMgr.cacheEvict(cacheNames, cacheKey, joinPoint)

}


public func aroundCachecacheFunc3(joinPoint: ProceedingJoinPoint): Any {

let cacheNames: Array < String >=["cache1"]
let cacheKey: String ="#{key}"
return this.cacheMgr.cachePut(cacheNames, cacheKey, joinPoint)

}

}


