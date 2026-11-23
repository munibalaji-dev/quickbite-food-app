package com.baluuu.quickbite.dao_imp;

import com.baluuu.quickbite.dao_Interfaces.OrderDAO;
import com.baluuu.quickbite.models.Order;
import com.baluuu.quickbite.models.PaymentMethod;
import com.baluuu.quickbite.models.Status;
import com.baluuu.quickbite.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OrderDAOImplementation implements OrderDAO {

    Connection connection = DBConnection.getConnection();

    @Override
    public void addOrder(Order order) {

        // Order is a mysql keyword so i use backticks` `
        String INSERT_QUERY = "INSERT INTO orders(userId, restaurantId, orderDate, totalAmount, status, paymentMethod)values(?, ?, ?, ?, ?, ?)";


        try {
            PreparedStatement preparedStatement = connection.prepareStatement(INSERT_QUERY);
            preparedStatement.setInt(1, order.getUserId());
            preparedStatement.setInt(2, order.getRestaurantId());
            preparedStatement.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setDouble(4, order.getTotalAmount());
            preparedStatement.setString(5, order.getStatus().toString());
            preparedStatement.setString(6, order.getPaymentMethod().toString());


            preparedStatement.executeUpdate();


        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public Order getOrderById(int id) {
        Order order = null;
        String SELECT_QUERY_FOR_ONE_ORDER = "SELECT * FROM ORDERS WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(SELECT_QUERY_FOR_ONE_ORDER);
            preparedStatement.setInt(1, id);

            ResultSet resultSet = preparedStatement.executeQuery();
            while(resultSet.next()){
                order = getOrderResultSet(resultSet);
            }

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return order;
    }

    public Order getOrderResultSet(ResultSet resultSet) throws SQLException {
        Order order = null;

        int id = resultSet.getInt("id");
        int userId = resultSet.getInt("userId");
        int restaurantId = resultSet.getInt("restaurantId");
        Timestamp orderDate = resultSet.getTimestamp("orderDate");
        double totalAmount = resultSet.getDouble("totalAmount");
        Status status = Status.valueOf(resultSet.getString("status"));
        PaymentMethod paymentMethod = PaymentMethod.valueOf(resultSet.getString("paymentMethod"));


        order = new Order(id, userId, restaurantId, orderDate, totalAmount, status, paymentMethod);

        return order;
    }
    @Override
    public void updateOrder(Order order) {
        String UPDATE_QUERY = "UPDATE ORDERS SET userId = ?, restaurantId = ?, totalAmount = ?, status = ?, paymentMethod = ? where id = ?";


        try {
            PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_QUERY);
            preparedStatement.setInt(1, order.getUserId());
            preparedStatement.setInt(2, order.getRestaurantId());
//            I dont update order date because we have to update the details of order not the order date
//            preparedStatement.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setDouble(3, order.getTotalAmount());
            preparedStatement.setString(4, order.getStatus().toString());
            preparedStatement.setString(5, order.getPaymentMethod().toString());

            preparedStatement.setInt(6, order.getId());


            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }



    }

    @Override
    public void deleteOrder(int id) {
        String DELETE_ORDER = "DELETE FROM ORDERS WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(DELETE_ORDER);
            preparedStatement.setInt(1, id);

            preparedStatement.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }

    }

    @Override
    public List<Order> getAllOrders() {

        ArrayList<Order> allOrders = new ArrayList<>();


        String SELECT_QUERY_FOR_ALL_ORDERS = "SELECT * FROM ORDERS";

        try {
            Statement statement = connection.createStatement();
            ResultSet resultSet = statement.executeQuery(SELECT_QUERY_FOR_ALL_ORDERS);
            while (resultSet.next()){
                Order orderResultSet = getOrderResultSet(resultSet);
                allOrders.add(orderResultSet);

            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return allOrders;
    }
}
