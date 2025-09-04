/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-06
 */
package silo_demo_2024.dish.entity
import crystal.annotation.*
@reflection
public class OrderInfo <: ToString {
    var order_id: Int64 = 0
    var user_id: Int64 = 0
    var order_amount: Int64 = 0

    public func getOrderId(): Int64 {
        return this.order_id
    }

    public func setOrderId(orderId: Int64) {
        this.order_id = orderId
    }

    public func getUserId(): Int64 {
        return this.user_id
    }

    public func setUserId(userId: Int64) {
        this.user_id = userId
    }

    public func getOrderAmount(): Int64 {
        return this.order_amount
    }

    public func setOrderAmount(orderAmount: Int64) {
        this.order_amount = orderAmount
    }

    public func toString(): String {
        return "{order_id:${order_id}, user_id:${user_id}, order_amount:${order_amount}}"
    }
}
