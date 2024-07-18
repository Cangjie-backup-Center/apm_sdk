/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-05
 */
package dish.service


@Component
public open class OrderService {
    let orderDao: OrderDao

    let dishDao: DishDao
    @Inject["dish.dao.OrderDao","dish.dao.DishDao"]
    public init(orderDao: OrderDao, dishDao: DishDao) {
        this.orderDao = orderDao
        this.dishDao = dishDao
    }

    // 默认使用预置用户
    let userId = 18888881111

    /**
     * 下单
     */
    @ApmSpan["/submitOrderById"]
    public func submitOrderById(dishId: Int64): String {
        // 生成订单号
        let curOrderId = orderDao.queryMaxOrderId() + 1
        // 生成订单
        addOrder(curOrderId)
        // 生成订单详情
        addOrderDetail(curOrderId, dishId)
        // 更新菜品信息
        let status = updateDish(dishId)
        return "订单号: " + curOrderId.toString() + ", 下单状态: " + status.toString()
    }

    /**
     * 下单
     */
    @ApmSpan["/submitOrderByInfo"]
    public func submitOrderByInfo(dishInfo: DishInfo): String {
        let dishId = dishInfo.getDishId()
        // 生成订单号
        let curOrderId = orderDao.queryMaxOrderId() + 1

        // 生成订单
        addOrder(curOrderId)

        // 生成订单详情
        addOrderDetail(curOrderId, dishId)

        // 更新菜品信息
        let status = updateDish(dishId)

        return "订单号: " + curOrderId.toString() + ", 下单状态: " + status.toString()
    }

    /**
     * 展示订单详情
     */
    public func displayOrder(): String {
        var orderInfo = StringBuilder()

        // 查询用户所有的订单
        let orderList: ArrayList<OrderInfo> = orderDao.queryOrderByUserId(userId)
        for (order in orderList) {
            orderInfo.append("订单：" + order.toString() + "\n")

            // 查询订单详细信息
            let orderDetailList: ArrayList<OrderDetailInfo> = orderDao.queryOrderDetailByOrderId(order.getOrderId())
            for (orderDetail in orderDetailList) {
                orderInfo.append("订单详情：" + orderDetail.toString() + "\n")
            }
        }
        return orderInfo.toString()
    }
    @ApmSpan["/addOrder"]
    private func addOrder(orderId: Int64) {
        macrosSpan.addAttribute("orderId", orderId)
        let orderInfo = OrderInfo()
        orderInfo.setOrderId(orderId)
        orderInfo.setUserId(userId)
        orderDao.addOrder(orderInfo)
        println("生成订单成功")
    }

    @ApmSpan["/addOrderDetail"]
    private func addOrderDetail(orderId: Int64, dishId: Int64) {
        macrosSpan.addAttribute("orderId", orderId)
        macrosSpan.addAttribute("dishId", dishId)
        let orderDetailInfo = OrderDetailInfo()
        orderDetailInfo.setOrderId(orderId)
        orderDetailInfo.setDishId(dishId)
        orderDetailInfo.setDishCount(1)
        orderDao.addOrderDetail(orderDetailInfo)
        println("生成订单详情成功")
    }

    @ApmSpan["/updateDish"]
    private func updateDish(dishId: Int64): Bool {
        macrosSpan.addAttribute("dishId", dishId)
        let dishInfo = DishInfo()
        dishInfo.setDishId(dishId)
        return dishDao.updateDishInfo(dishInfo)
    }
}
