package silo_demo_2024.dish.entity

import crystal.annotation.*

@reflection
public class PageModel {

    public var dishInfo: DishInfo = DishInfo()

    public var offsize: Int64 = 0

    public var pageSize: Int64 = 0

    public func setDishInfo(dishInfo: DishInfo, offsize:Int64, pageSize:Int64){
        this.dishInfo = dishInfo
        this.offsize = offsize
        this.pageSize = pageSize
    }
}