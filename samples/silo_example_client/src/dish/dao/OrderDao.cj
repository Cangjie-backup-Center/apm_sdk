package silo_demo_2024.dish.dao

import silo_framework.silo.seeds.macros.{Component, Inject}
import apm_sdk.macros.*

@Component
public open class OrderDao <: DishBaseDao<OrderMapper> {
    @Inject["sqlTemplate"]
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        super(sqlTemplate)
    }

    @ApmSpan["OrderDao.addOrder"]
    public func addOrder(orderInfo: OrderInfo): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).addOrder(orderInfo)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.queryMaxOrderId"]
    public func queryMaxOrderId(): Int64 {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).queryMaxOrderId()
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.deleteOrder"]
    public func deleteOrder(orderId: Int64): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).deleteOrder(orderId)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.queryOrderByUserId"]
    public func queryOrderByUserId(userId: Int64): ArrayList<OrderInfo> {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).queryOrderByUserId(userId)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.addOrderDetail"]
    public func addOrderDetail(orderDetailInfo: OrderDetailInfo): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).addOrderDetail(orderDetailInfo)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.deleteOrderDetail"]
    public func deleteOrderDetail(orderId: Int64, dishId: Int64): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).deleteOrderDetail(orderId, dishId)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.updateOrderDetail"]
    public func updateOrderDetail(orderDetailInfo: OrderDetailInfo): Bool {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).updateOrderDetail(orderDetailInfo)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
    @ApmSpan["OrderDao.queryOrderDetailByOrderId"]
    public func queryOrderDetailByOrderId(orderId: Int64): ArrayList<OrderDetailInfo> {
        let sqlSession = sqlTemplate.getSqlSession()
        let result = getMapper(sqlSession).queryOrderDetailByOrderId(orderId)
        sqlTemplate.closeSqlSession(sqlSession)
        return result
    }
}
