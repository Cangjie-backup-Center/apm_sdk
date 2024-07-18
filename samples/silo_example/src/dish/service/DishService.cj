/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-06
 */
package dish.service

@Component
public open class DishService {
    let dishDao: DishDao

    @Inject["dish.dao.DishDao"]
    public init(dishDao: DishDao) {
        this.dishDao = dishDao
    }

    /**
     * 显示所有菜品
     */
    public func displayAllDishes(): String {
        let allDishInfoList: ArrayList<DishInfo> = dishDao.queryAllDishInfo()
        var allDish = StringBuilder()
        for (dishInfo in allDishInfoList) {
            allDish.append(dishInfo.toString() + "\n")
        }
        return allDish.toString()
    }
}
