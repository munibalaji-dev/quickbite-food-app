package com.baluuu.quickbite.dao_imp;

import com.baluuu.quickbite.dao_Interfaces.RestaurantDAO;
import com.baluuu.quickbite.models.Restaurant;
import com.baluuu.quickbite.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RestaurantDAOImplementation implements RestaurantDAO {


    Connection connection = DBConnection.getConnection();

    @Override
    public void addRestaurant(Restaurant restaurant) {
        String INSERT_QUERY = "INSERT INTO RESTAURANT (name, cuisineType, deliveryTime, address, adminUserId, rating, isActive, imagePath) values(?, ?, ?, ?, ?, ?, ?)";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(INSERT_QUERY);
            preparedStatement.setString(1, restaurant.getName());
            preparedStatement.setString(2, restaurant.getCuisineType());
            preparedStatement.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setString(4, restaurant.getAddress());
            preparedStatement.setInt(5, restaurant.getAdminUserId());
            preparedStatement.setDouble(5, restaurant.getRating());
            preparedStatement.setBoolean(6, restaurant.isActive());
            preparedStatement.setString(7, restaurant.getImagePath());

            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public Restaurant getRestaurant(int id) {

        Restaurant restaurant1 = null;
        String SELECT_QUERY = "SELECT * FROM RESTAURANT WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(SELECT_QUERY);
            preparedStatement.setInt(1, id);
            ResultSet resultSet = preparedStatement.executeQuery();
            while(resultSet.next()) {
                restaurant1 = getResultFromRestaurant(resultSet);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }

        return restaurant1;
    }
    private Restaurant getResultFromRestaurant(ResultSet resultSet) throws SQLException {
        Restaurant restaurant2 = null;


        int id = resultSet.getInt("id");
        String name = resultSet.getString("name");
        String cuisineType = resultSet.getString("cuisineType");
        Timestamp deliveryTime = resultSet.getTimestamp("deliveryTime");
        String address = resultSet.getString("address");
        int adminUserId = resultSet.getInt("adminUserId");
        double rating = resultSet.getFloat("rating");
        boolean isActive = resultSet.getBoolean("isActive");
        String imagePath = resultSet.getString("imagePath");


        restaurant2 = new Restaurant(id, name, cuisineType, deliveryTime, address, adminUserId, rating, isActive, imagePath);


        return restaurant2;

    }
    @Override
    public void updateRestaurant(Restaurant restaurant) {

        // In Updating the restaurant we select a particular field and set data to it using setter but here we get that value and set into prep stmt but other values are overriding with its actual values.
        String UPDATE_QUERY = "UPDATE RESTAURANT SET name = ?, cuisineType = ?, deliveryTime = ?, address = ?, adminUserId = ?, rating = ?, isActive = ?, imagePath = ? where id = ?";
        try {
            PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_QUERY);
            preparedStatement.setString(1, restaurant.getName());
            preparedStatement.setString(2, restaurant.getCuisineType());
            preparedStatement.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setString(4, restaurant.getAddress());
            preparedStatement.setInt(5, restaurant.getAdminUserId());
            preparedStatement.setDouble(5, restaurant.getRating());
            preparedStatement.setBoolean(6, restaurant.isActive());
            preparedStatement.setString(7, restaurant.getImagePath());

            preparedStatement.setInt(8, restaurant.getId());


            preparedStatement.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public void deleteRestaurant(int id) {
        String DELETE_QUERY = "DELETE FROM RESTAURANT WHERE id = ?";
        try {
            PreparedStatement preparedStatement = connection.prepareStatement(DELETE_QUERY);
            preparedStatement.setInt(1, id);
            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public List<Restaurant> getAllRestaurants() {

        Restaurant restaurant;

        ArrayList<Restaurant> allRestaurants = new ArrayList<>();

        String SELECT_QUERY_FOR_ALL_RESTAURANTS = "SELECT * FROM RESTAURANT";
        try {
            Statement statement = connection.createStatement();
            ResultSet res = statement.executeQuery(SELECT_QUERY_FOR_ALL_RESTAURANTS);
            while(res.next()){
                restaurant = getResultFromRestaurant(res);
                allRestaurants.add(restaurant);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }

        return allRestaurants;
    }
}
