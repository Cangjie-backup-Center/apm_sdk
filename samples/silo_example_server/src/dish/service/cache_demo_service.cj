package silo_demo_2024.dish.service

import silo_framework.silo.seeds.stereotype.*
import silo_cache.stereotype.*

@EnableCache[cacheName:"cache1",manager:"myCacheProxy"]
@Seed["cacheService"]
public open class CacheDemoService {
    @Cacheable[key : "#{key}"]
    public open func cacheFunc1(key: String):String {
        //二次调用后会从缓存读取，因此不会打印该方法，而是直接返回结果
        println("cacheFunc1 has been executed")
        return "this is cacheFunc1 result"
    }

    @CacheEvict[key : "#{key}"]
    public open func cacheFunc2(key: String):Unit {
        println("cacheFunc2 has been executed")
    }

    @CachePut[key :"#{key}"]
    public open func cacheFunc3(key: String) :String{
        println("cacheFunc3 has been executed")
        return "this is cacheFunc3 result" 
    }
}
