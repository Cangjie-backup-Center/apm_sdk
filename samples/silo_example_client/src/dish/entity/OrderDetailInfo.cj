package silo_demo_2024.dish.entity
import crystal.annotation.*
@reflection
public class OrderDetailInfo <: ToString {
    var order_id: Int64 = 0
    var dish_id: Int64 = 0
    var dish_count: Int64 = 0

    public func getOrderId(): Int64 {
        return this.order_id
    }

    public func setOrderId(orderId: Int64) {
        this.order_id = orderId
    }

    public func getDishId(): Int64 {
        return this.dish_id
    }

    public func setDishId(dishId: Int64) {
        this.dish_id = dishId
    }

    public func getDishCount(): Int64 {
        return this.dish_count
    }

    public func setDishCount(dishCount: Int64) {
        this.dish_count = dishCount
    }

    public func toString(): String {
        return "{order_id:${order_id}, dish_id:${dish_id}, dish_count:${dish_count}}"
    }
}
