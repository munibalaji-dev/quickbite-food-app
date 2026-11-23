package com.baluuu.quickbite.dao_imp;

import com.baluuu.quickbite.dao_Interfaces.UserDAO;
import com.baluuu.quickbite.models.Role;
import com.baluuu.quickbite.models.User;
import com.baluuu.quickbite.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAOImplementation implements UserDAO {

    Connection connection = DBConnection.getConnection();

    @Override
    public int addUser(User user){
        String INSERT_QUERY = "INSERT INTO USER (name, email, password, address, role, createdAt, lastLoginDate) values (?, ?, ?, ?, ?, ?, ?)";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(INSERT_QUERY);

            preparedStatement.setString(1, user.getName());
            preparedStatement.setString(2, user.getEmail());
            preparedStatement.setString(3, user.getPassword());
            preparedStatement.setString(4, user.getAddress());
            preparedStatement.setString(5, user.getRole().toString());
            preparedStatement.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setTimestamp(7, new Timestamp(System.currentTimeMillis()));


            int affectedRows = preparedStatement.executeUpdate();

            System.out.println("Rows added in db "+affectedRows);

            return affectedRows;

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    @Override
    public User getUserById(int id){

        User userResult = null;

        String SELECT_QUERY_BY_ID = "SELECT * FROM USER WHERE ID = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(SELECT_QUERY_BY_ID);
            preparedStatement.setInt(1, id);
            ResultSet result = preparedStatement.executeQuery();

            while(result.next()) {
                userResult = getUserResultFromUser(result);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }

        return userResult;
    }

    @Override
    public User getUserByEmail(String email) {

        String BY_EMAIL_QUERY = "SELECT * FROM USER WHERE EMAIL = ?";

        User userResultFromUser = null;

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(BY_EMAIL_QUERY);

            preparedStatement.setString(1, email);

            ResultSet resultSet = preparedStatement.executeQuery();

            while(resultSet.next()){
                userResultFromUser = getUserResultFromUser(resultSet);
            }

        }
        catch (SQLException s){
            s.printStackTrace();
        }

        return userResultFromUser;
    }

    private User getUserResultFromUser(ResultSet result) throws SQLException {

        User user = null;


        int id = result.getInt("id");
        String name = result.getString("name");
        String email = result.getNString("email");
        String password = result.getNString("password");
        String address = result.getString("address");
        Role role = Role.valueOf(result.getString("role"));
        Timestamp createdAt = result.getTimestamp("createdAt");
        Timestamp lastLoginDate = result.getTimestamp("lastLoginDate");

        user = new User(id, name, email, password, address, role, createdAt, lastLoginDate);



        return user;
    }


    @Override
    public void updateUser(User user){

        String UPDATE_QUERY = "UPDATE USER SET name = ?, email = ?, password = ?, address = ?, lastLoginDate = ? where id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_QUERY);

            preparedStatement.setString(1, user.getName());
            preparedStatement.setString(2, user.getEmail());
            preparedStatement.setString(3, user.getPassword());
            preparedStatement.setString(4, user.getAddress());
            preparedStatement.setTimestamp(5, new Timestamp(System.currentTimeMillis()));
            preparedStatement.setInt(6, user.getId());

            preparedStatement.executeUpdate();


        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public void deleteUserById(int id){
        String DELETE_QUERY = "DELETE FROM USER WHERE id = ?";

        try {
            PreparedStatement preparedStatement = connection.prepareStatement(DELETE_QUERY);
            preparedStatement.setInt(1, id);

            preparedStatement.executeUpdate();


        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public List<User> getAllUsers(){

        String SELECT_QUERY_FOR_ALL_USERS = "SELECT * FROM USER";

        ArrayList<User> allUsers = new ArrayList<>();

        try {
            Statement statement = connection.createStatement();
            ResultSet resultSet = statement.executeQuery(SELECT_QUERY_FOR_ALL_USERS);

            while(resultSet.next()){
                User userResult = getUserResultFromUser(resultSet);
                allUsers.add(userResult);
            }
        } catch (SQLException e) {
            throw new RuntimeException(e);
        }

        return allUsers;
    }
}
