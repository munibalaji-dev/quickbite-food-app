package com.baluuu.quickbite.dao_Interfaces;

import com.baluuu.quickbite.models.Restaurant;

import java.util.List;

public interface RestaurantDAO {

    void addRestaurant(Restaurant restaurant);
    Restaurant getRestaurant(int id);
    void updateRestaurant(Restaurant restaurant);
    void deleteRestaurant(int id);
    List<Restaurant> getAllRestaurants();
}
