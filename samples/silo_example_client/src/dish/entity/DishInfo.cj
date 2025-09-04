/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-06
 */
package silo_demo_2024.dish.entity

import crystal.annotation.*
internal import std.math.numeric.Decimal
import derive.derive_serializable.*
import derive.serify.*
import rest_openapi.rest.openapi.macros.*

@reflection
@OpenAPISchema
@JsonSerify
public class DishInfo {
    @Attr[]
    var dish_id: Int64 = 0
    @Attr[]
    var dish_name: String = ""
    @Attr[]
    var dish_price: Int64 = 0
    @Attr[]
    var dish_stock: Int64 = 0
    @Attr[]
    var dish_price1: Option<Decimal> = None

    public func getDishId(): Int64 {
        return this.dish_id
    }

    public func setDishId(dishId: Int64) {
        this.dish_id = dishId
    }

    public func getDishName(): String {
        return this.dish_name
    }

    public func setDishName(dishName: String) {
        this.dish_name = dishName
    }

    public func getDishPrice(): Int64 {
        return this.dish_price
    }

    public func setDishPrice(dishPrice: Int64) {
        this.dish_price = dishPrice
    }

    public func getDishStock(): Int64 {
        return this.dish_stock
    }

    public func setDishStock(dishStock: Int64) {
        this.dish_stock = dishStock
    }

    public func getDishPrice1(): Option<Decimal> {
        return this.dish_price1
    }

    public func setDishPrice1(dish_price1: Option<Decimal>) {
        this.dish_price1 = dish_price1
    }
}
