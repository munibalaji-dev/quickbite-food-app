package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.MenuDAO;
import com.baluuu.quickbite.dao_imp.MenuDAOImplementation;
import com.baluuu.quickbite.models.Cart;
import com.baluuu.quickbite.models.CartItem;
import com.baluuu.quickbite.models.Menu;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;


@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        String action = req.getParameter("action");

        HttpSession session = req.getSession();

        Cart cart = (Cart)session.getAttribute("cart");

        Integer oldRestaurantId = (Integer) session.getAttribute("restaurantId");

        int newRestaurantId = Integer.parseInt(req.getParameter("restaurantId"));

        if (cart == null || oldRestaurantId != newRestaurantId) {
            cart = new Cart();
            session.setAttribute("cart", cart);
        }
            session.setAttribute("restaurantId", newRestaurantId);

        if(action.equals("add")){

            System.out.println("Item Added ");
            addItemToCart(cart, req);
        }
        else if (action.equals("update")){

            System.out.println("Item Updated");
            updateItemInCart(cart, req);
        }
        else if (action.equals("delete")){
            System.out.println("Item Deleted");
            deleteCartItem(cart, req);
        }

//
//        resp.sendRedirect("cart.jsp");

//        resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        String returnTo = req.getParameter("returnTo");

        if ("menu".equals(returnTo)) {

            resp.sendRedirect(
                    req.getContextPath() + "/menu?restaurantId=" + newRestaurantId
            );

        } else {

            resp.sendRedirect(req.getContextPath() + "/cart.jsp");

        }

    }
    private void addItemToCart(Cart cart, HttpServletRequest req){


        HttpSession session = req.getSession();

        int menuId = Integer.parseInt(req.getParameter("menuId"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));

        MenuDAO menuDAO = new MenuDAOImplementation();
        Menu menuById = menuDAO.getMenuById(menuId);

        session.setAttribute("restaurantId", menuById.getRestaurantId());

        CartItem cartItem = new CartItem(
                menuId,
                menuById.getRestaurantId(),
                menuById.getItemName(),
                menuById.getPrice(),
                quantity,
                menuById.getImagePath());


        cart.addItem(cartItem);
    }

    private void updateItemInCart(Cart cart, HttpServletRequest req) {

        int quantity = Integer.parseInt(req.getParameter("quantity"));

        int menuId = Integer.parseInt(req.getParameter("menuId"));


        cart.updateItem(menuId, quantity);
    }

    private void deleteCartItem(Cart cart, HttpServletRequest req) {
        int menuId = Integer.parseInt(req.getParameter("menuId"));

        cart.deleteItem(menuId);
    }
}
