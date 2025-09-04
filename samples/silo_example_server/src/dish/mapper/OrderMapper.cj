package silo_demo_2024.dish.mapper
import cangjie_spirit.spirit.annotation.SqlConfigInterface
@SqlConfigInterface
public interface OrderMapper {
    func addOrder(orderInfo: OrderInfo): Bool

    func queryMaxOrderId(): Int64

    func deleteOrder(order_id: Int64): Bool

    func queryOrderByUserId(user_id: Int64): ArrayList<OrderInfo>

    func addOrderDetail(orderDetailInfo: OrderDetailInfo): Bool

    func deleteOrderDetail(order_id: Int64, dish_id: Int64): Bool

    func updateOrderDetail(orderDetailInfo: OrderDetailInfo): Bool

    func queryOrderDetailByOrderId(order_id: Int64): ArrayList<OrderDetailInfo>
}
