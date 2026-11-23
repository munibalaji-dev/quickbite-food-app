package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.OrderItem;

import java.util.List;

public interface OrderItemDAO {

    void addOrderItem(OrderItem orderItem);
    OrderItem getOrderItemById(int id);
    void updateOrderItem(OrderItem orderItem);
    void deleteOrderItem(int id);
    List<OrderItem> getAllOrderItems();
}
