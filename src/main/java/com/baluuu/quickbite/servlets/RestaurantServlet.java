package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.RestaurantDAO;
import com.baluuu.quickbite.dao_imp.RestaurantDAOImplementation;
import com.baluuu.quickbite.models.Restaurant;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/restaurant")
public class RestaurantServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        RestaurantDAO restaurantDAO = new RestaurantDAOImplementation();
        List<Restaurant> allRestaurants = restaurantDAO.getAllRestaurants();

        req.setAttribute("allRestaurants", allRestaurants);

        RequestDispatcher requestDispatcher = req.getRequestDispatcher("restaurant.jsp");
        requestDispatcher.forward(req, resp);

    }
}
