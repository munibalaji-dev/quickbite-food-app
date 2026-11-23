package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.Order;

import java.util.List;

public interface OrderDAO {

    void addOrder(Order order);
    Order getOrderById(int id);
    void updateOrder(Order order);
    void deleteOrder(int id);
    List<Order> getAllOrders();
}
