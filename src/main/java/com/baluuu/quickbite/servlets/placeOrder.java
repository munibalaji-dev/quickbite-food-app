package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.OrderDAO;
import com.baluuu.quickbite.dao_Interfaces.OrderItemDAO;
import com.baluuu.quickbite.dao_imp.OrderDAOImplementation;
import com.baluuu.quickbite.dao_imp.OrderItemDAOImplementation;
import com.baluuu.quickbite.models.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/placeorder")
public class placeOrder extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User loggedUser = (User) session.getAttribute("loggedUser");
        if (loggedUser == null){
            resp.sendRedirect("login.html");
        }
        else{
            int userId = loggedUser.getId();

            int restaurantId = (Integer) session.getAttribute("restaurantId");

            Cart cart = (Cart) session.getAttribute("cart");

            int totalAmount = 0;
            double itemTotal = cart.getItemTotal();
            totalAmount += itemTotal;


            String selected = req.getParameter("paymentMethod");

            PaymentMethod paymentMethod = PaymentMethod.valueOf(selected);

            Order order = new Order(userId, restaurantId, totalAmount, Status.CONFIRMED, paymentMethod);

            OrderDAO orderDAO = new OrderDAOImplementation();
            int orderId = orderDAO.addOrder(order);

            OrderItemDAO orderItemDAO = new OrderItemDAOImplementation();
            for (CartItem cartItem : cart.getItems().values()) {
                double lineTotal = cartItem.getPrice() * cartItem.getQuantity();
                OrderItem orderItem = new OrderItem(
                        orderId,
                        cartItem.getMenuId(),
                        cartItem.getQuantity(),
                        lineTotal
                );
                orderItemDAO.addOrderItem(orderItem);
            }

            resp.sendRedirect(req.getContextPath() + "/placedOrder.jsp");
        }
    }
}
