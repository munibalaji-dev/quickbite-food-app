package com.baluuu.quickbite.dao_imp;

import com.baluuu.quickbite.dao_Interfaces.OrderDAO;
import com.baluuu.quickbite.dao_Interfaces.OrderItemDAO;
import com.baluuu.quickbite.models.OrderItem;
import com.baluuu.quickbite.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderItemDAOImplementation implements OrderItemDAO {


    Connection connection = DBConnection.getConnection();


    @Override
    public void addOrderItem(OrderItem orderItem) {

        String INSERT_QUERY = "INSERT INTO ORDERITEM (orderId, menuId, quantity, itemTotal) values(?, ?, ?, ?)";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(INSERT_QUERY);
            preparedStatement.setInt(1, orderItem.getOrderId());
            preparedStatement.setInt(2, orderItem.getMenuId());
            preparedStatement.setInt(3, orderItem.getQuantity());
            preparedStatement.setDouble(4, orderItem.getItemTotal());


            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public OrderItem getOrderItemById(int id) {
        OrderItem orderItem = null;
        String SELECT_QUERY_FOR_ONE_ORDERITEM = "SELECT * FROM ORDERITEM WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(SELECT_QUERY_FOR_ONE_ORDERITEM);
            preparedStatement.setInt(1, id);

            ResultSet resultSet = preparedStatement.executeQuery();
            while (resultSet.next()){
                orderItem = getOrderItemResultSet(resultSet);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return orderItem;
    }

    @Override
    public List<OrderItem> getOrderItemsByOrderId(int orderId) {
        List<OrderItem> orderItems = new ArrayList<>();
        String query = "SELECT * FROM ORDERITEM WHERE orderId = ?";

        try (PreparedStatement preparedStatement = connection.prepareStatement(query)) {
            preparedStatement.setInt(1, orderId);

            try (ResultSet resultSet = preparedStatement.executeQuery()) {
                while (resultSet.next()) {
                    orderItems.add(getOrderItemResultSet(resultSet));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return orderItems;
    }

    private OrderItem getOrderItemResultSet(ResultSet resultSet) throws SQLException{
        OrderItem orderItem = null;

        int id = resultSet.getInt("id");
        int orderId = resultSet.getInt("orderId");
        int menuId = resultSet.getInt("menuId");
        int quantity = resultSet.getInt("quantity");
        double itemTotal = resultSet.getDouble("itemTotal");


        orderItem = new OrderItem(id, orderId, menuId, quantity, itemTotal);

        return orderItem;
    }
    @Override
    public void updateOrderItem(OrderItem orderItem) {

        String UPDATE_QUERY = "UPDATE ORDERITEM SET orderId = ?, menuId = ?, quantity = ?, itemTotal = ? WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_QUERY);
            preparedStatement.setInt(1, orderItem.getOrderId());
            preparedStatement.setInt(2, orderItem.getMenuId());
            preparedStatement.setInt(3, orderItem.getQuantity());
            preparedStatement.setDouble(4, orderItem.getItemTotal());

            // for to update a particular orderItem.
            preparedStatement.setInt(5, orderItem.getId());


            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public void deleteOrderItem(int id) {
        String DELETE_QUERY = "DELETE FROM ORDERITEM WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(DELETE_QUERY);
            preparedStatement.setInt(1, id);

            preparedStatement.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public List<OrderItem> getAllOrderItems() {

        OrderItem orderItem = null;

        ArrayList<OrderItem> allOrderItems = new ArrayList<>();

        String SELECT_QUERY_FOR_ALL_ORDERITEMS = "SELECT * FROM ORDERITEM";
        try {
            Statement statement = connection.createStatement();
            ResultSet resultSet = statement.executeQuery(SELECT_QUERY_FOR_ALL_ORDERITEMS);
            while(resultSet.next()){
                orderItem = getOrderItemResultSet(resultSet);
                allOrderItems.add(orderItem);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return allOrderItems;
    }
}
