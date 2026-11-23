package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.User;

import java.util.List;

public interface UserDAO {

    int addUser(User user);
    User getUserById(int id);
    User getUserByEmail(String email);
    void updateUser(User user);
    void deleteUserById(int id);
    List<User> getAllUsers();
}
