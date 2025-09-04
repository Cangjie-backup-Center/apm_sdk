
// this file is generated automatically

package silo_demo_2024.generated.silo_enhanced.dish.service

private import silo_framework.silo.seeds.stereotype.*

private import silo_cache.stereotype.*

internal import silo_demo_2024.dish.service.CacheDemoService

private import silo_framework.silo.aop.*

private import std.collection.HashMap



public open class CacheDemoService_EnhancedBySilo <: CacheDemoService {

private var aopCenter: Option < AopCenter >= Option < AopCenter >.None


public func setAopCenter(aopCenter: AopCenter): Unit {
this.aopCenter = aopCenter
}


public open func cacheFunc1(key: String): String {

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc1(String):String"
let annotationNames =["Cacheable"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let orgin_func = {
key: String =>

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc1(String):String"
let annotationNames =["Cacheable"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let joinPoint = JoinPoint(joinPointName, this, argumentsMapping)
let adviceProxy = this.aopCenter.getOrThrow().getAdviceProxyByJoinPointAndAnnotation(joinPointName, annotationNames)
adviceProxy.executeBeforeEntrance(joinPoint)
try {
let ret = super.cacheFunc1(key)
adviceProxy.executeAfterReturning(joinPoint)
return ret
} catch(e: Exception) {
joinPoint.setException(e)
adviceProxy.executeAfterThrowing(joinPoint)
throw e
} finally {
adviceProxy.executeAfterExecution(joinPoint)
}

}
let delegate = { =>
return orgin_func(key) as Any
}
let joinPoint = ProceedingJoinPoint(joinPointName, this, argumentsMapping, delegate)

let aroundProxy = this.aopCenter.getOrThrow().getAroundProxyByJoinPointAndAnnotation(joinPointName, annotationNames)

aroundProxy.execute < String >(joinPoint)

}


public open func cacheFunc2(key: String): Unit {

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc2(String):Unit"
let annotationNames =["CacheEvict"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let orgin_func = {
key: String =>

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc2(String):Unit"
let annotationNames =["CacheEvict"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let joinPoint = JoinPoint(joinPointName, this, argumentsMapping)
let adviceProxy = this.aopCenter.getOrThrow().getAdviceProxyByJoinPointAndAnnotation(joinPointName, annotationNames)
adviceProxy.executeBeforeEntrance(joinPoint)
try {
let ret = super.cacheFunc2(key)
adviceProxy.executeAfterReturning(joinPoint)
return ret
} catch(e: Exception) {
joinPoint.setException(e)
adviceProxy.executeAfterThrowing(joinPoint)
throw e
} finally {
adviceProxy.executeAfterExecution(joinPoint)
}

}
let delegate = { =>
return orgin_func(key) as Any
}
let joinPoint = ProceedingJoinPoint(joinPointName, this, argumentsMapping, delegate)

let aroundProxy = this.aopCenter.getOrThrow().getAroundProxyByJoinPointAndAnnotation(joinPointName, annotationNames)

aroundProxy.execute < Unit >(joinPoint)

}


public open func cacheFunc3(key: String): String {

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc3(String):String"
let annotationNames =["CachePut"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let orgin_func = {
key: String =>

let joinPointName ="silo_demo_2024.dish.service.CacheDemoService.cacheFunc3(String):String"
let annotationNames =["CachePut"]
let argumentsMapping = HashMap < String, Any >([("key", key)])
let joinPoint = JoinPoint(joinPointName, this, argumentsMapping)
let adviceProxy = this.aopCenter.getOrThrow().getAdviceProxyByJoinPointAndAnnotation(joinPointName, annotationNames)
adviceProxy.executeBeforeEntrance(joinPoint)
try {
let ret = super.cacheFunc3(key)
adviceProxy.executeAfterReturning(joinPoint)
return ret
} catch(e: Exception) {
joinPoint.setException(e)
adviceProxy.executeAfterThrowing(joinPoint)
throw e
} finally {
adviceProxy.executeAfterExecution(joinPoint)
}

}
let delegate = { =>
return orgin_func(key) as Any
}
let joinPoint = ProceedingJoinPoint(joinPointName, this, argumentsMapping, delegate)

let aroundProxy = this.aopCenter.getOrThrow().getAroundProxyByJoinPointAndAnnotation(joinPointName, annotationNames)

aroundProxy.execute < String >(joinPoint)

}

}


