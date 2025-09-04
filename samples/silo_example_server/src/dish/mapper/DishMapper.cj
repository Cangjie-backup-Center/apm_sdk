package silo_demo_2024.dish.mapper
import cangjie_spirit.spirit.annotation.SqlConfigInterface
@SqlConfigInterface
public interface DishMapper {
    func updateDishInfo(dishInfo: DishInfo): Bool

    func queryAllDishInfo(): ArrayList<DishInfo>

    func queryDishByPageModel(pageModel: PageModel): ArrayList<DishInfo>

    func queryAllDishInfo_withdecimal(): ArrayList<DishInfo>

    func insertDishInfo_withdecimal(dishInfo: DishInfo): Bool

    func insertDishInfo(dishInfo: DishInfo): Bool

    func deleteById(dish_id: Int64): Bool

}
