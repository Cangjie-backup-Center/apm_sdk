
// this file is generated automatically

package silo_demo_2024.generated.silo_enhanced.dish.service

private import derive.derive_serializable.*

private import derive.serify.*

internal import derive.serialization.jsonSerializeToString

private import silo_framework.silo.seeds.stereotype.*

private import std.collection.*

private import silo_demo_2024.dish.dao.*

private import silo_demo_2024.dish.entity.*

internal import silo_demo_2024.dish.service.DishService

private import silo_framework.silo.aop.*

private import std.collection.HashMap



public open class DishService_EnhancedBySilo <: DishService {

private var aopCenter: Option < AopCenter >= Option < AopCenter >.None


public init(dishDao: DishDao) {
super(dishDao)
}


public func setAopCenter(aopCenter: AopCenter): Unit {
this.aopCenter = aopCenter
}


public open func displayAllDishes(): String {

let joinPointName ="silo_demo_2024.dish.service.DishService.displayAllDishes():String"
let annotationNames =[""]
let argumentsMapping = HashMap < String, Any >([])
let joinPoint = JoinPoint(joinPointName, this, argumentsMapping)
let adviceProxy = this.aopCenter.getOrThrow().getAdviceProxyByJoinPointAndAnnotation(joinPointName, annotationNames)
adviceProxy.executeBeforeEntrance(joinPoint)
try {
let ret = super.displayAllDishes()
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

}


