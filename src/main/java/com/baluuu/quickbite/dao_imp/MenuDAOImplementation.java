package com.baluuu.quickbite.dao_imp;

import com.baluuu.quickbite.dao_Interfaces.MenuDAO;
import com.baluuu.quickbite.models.Menu;
import com.baluuu.quickbite.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MenuDAOImplementation implements MenuDAO {

    Connection connection = DBConnection.getConnection();

    @Override
    public void addMenu(Menu menu) {
        String INSERT_QUERY = "INSERT INTO MENU (restaurantId, itemName, description, price, isAvailable, imagePath) values(?, ?, ?, ?, ?, ?)";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(INSERT_QUERY);
            preparedStatement.setInt(1, menu.getRestaurantId());
            preparedStatement.setString(2, menu.getItemName());
            preparedStatement.setString(3, menu.getDescription());
            preparedStatement.setDouble(4, menu.getPrice());
            preparedStatement.setBoolean(5, menu.isAvailable());
            preparedStatement.setString(6, menu.getImagePath());

            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public Menu getMenuById(int id) {

        Menu menuRes = null;
        String SELECT_QUERY_FOR_ONE_MENU = "SELECT * FROM MENU WHERE ID = ?";
        try {
            PreparedStatement preparedStatement = connection.prepareStatement(SELECT_QUERY_FOR_ONE_MENU);
            preparedStatement.setInt(1, id);
            ResultSet resultSet = preparedStatement.executeQuery();
            while (resultSet.next()){
                menuRes = getMenuResultSet(resultSet);
            }
        }
        catch (SQLException s){
            throw new RuntimeException();
        }
        return menuRes;
    }

    private Menu getMenuResultSet(ResultSet resultSet) throws SQLException{
        Menu menu = null;

        int id = resultSet.getInt("id");
        int restaurantId = resultSet.getInt("restaurantId");
        String itemName = resultSet.getString("itemName");
        String description = resultSet.getString("description");
        double price = resultSet.getDouble("price");
        boolean isAvailable = resultSet.getBoolean("isAvailable");
        String imagePath = resultSet.getString("imagePath");

        menu = new Menu(id, restaurantId, itemName, description, price, isAvailable, imagePath);


        return menu;
    }

    @Override
    public void updateMenu(Menu menu) {
        String UPDATE_QUERY = "UPDATE MENU SET restaurantId = ?, itemName = ?, description = ?, price = ?, isAvailable = ?, imagePath = ? WHERE id = ?";

        try (PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_QUERY)) {
            preparedStatement.setInt(1, menu.getRestaurantId());
            preparedStatement.setString(2, menu.getItemName());
            preparedStatement.setString(3, menu.getDescription());
            preparedStatement.setDouble(4, menu.getPrice());
            preparedStatement.setBoolean(5, menu.isAvailable());
            preparedStatement.setString(6, menu.getImagePath());
            preparedStatement.setInt(7, menu.getId());

            preparedStatement.executeUpdate();


        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public void deleteMenuById(int id) {

        String DELETE_QUERY = "DELETE FROM MENU WHERE ID = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(DELETE_QUERY);
            preparedStatement.setInt(1, id);

            preparedStatement.executeUpdate();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public List<Menu> getAllMenus() {

        Menu menu = null;

        ArrayList<Menu> allMenus = new ArrayList<>();

        String SELECT_QUERY_FOR_ALL_MENU = "SELECT * FROM MENU";
        try {
            Statement statement = connection.createStatement();
            ResultSet resultSet = statement.executeQuery(SELECT_QUERY_FOR_ALL_MENU);
            while (resultSet.next()){
                Menu menu2 = getMenuResultSet(resultSet);
                allMenus.add(menu2);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        return allMenus;
    }

    @Override
    public List<Menu> getAllMenusById(int id) {

        String GET_ALL_MENUS_BY_ID = "SELECT * FROM MENU WHERE restaurantId = ?";

        List<Menu> allMenus = new ArrayList<>();

        try(PreparedStatement preparedStatement = connection.prepareStatement(GET_ALL_MENUS_BY_ID)) {

            preparedStatement.setInt(1, id);


            try (ResultSet resultSet = preparedStatement.executeQuery()) {

                while (resultSet.next()) {
                    Menu menuResultSet = getMenuResultSet(resultSet);

                    allMenus.add(menuResultSet);
                }
            }
        }
        catch (SQLException s){
            s.printStackTrace();
        }

        return allMenus;
    }
}
