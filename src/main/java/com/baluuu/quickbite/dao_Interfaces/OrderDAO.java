package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.Order;
import com.baluuu.quickbite.models.Status;

import java.util.List;

public interface OrderDAO {

    int addOrder(Order order);
    Order getOrderById(int id);
    List<Order> getOrdersByUserId(int userId);
    void updateOrder(Order order);
    void updateOrderStatus(int orderId, Status status);
    void deleteOrder(int id);
    List<Order> getAllOrders();
}
