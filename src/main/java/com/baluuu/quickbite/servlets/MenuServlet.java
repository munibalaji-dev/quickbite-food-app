package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.MenuDAO;
import com.baluuu.quickbite.dao_imp.MenuDAOImplementation;
import com.baluuu.quickbite.models.Menu;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/menu")
public class MenuServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));

        MenuDAO menuDAO = new MenuDAOImplementation();
        List<Menu> allMenusById = menuDAO.getAllMenusById(restaurantId);


        req.setAttribute("allMenusById", allMenusById);


        if(allMenusById != null){
            RequestDispatcher requestDispatcher = req.getRequestDispatcher("menu.jsp");
            requestDispatcher.forward(req, resp);
        }
        else{
            PrintWriter writer = resp.getWriter();
            writer.println("Menus Not Found try other restaurant");
        }
    }
}
