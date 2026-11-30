package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.UserDAO;
import com.baluuu.quickbite.dao_imp.UserDAOImplementation;
import com.baluuu.quickbite.models.Role;
import com.baluuu.quickbite.models.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        String email = req.getParameter("email");
        String loginPassword = req.getParameter("password");

        UserDAO userDAO = new UserDAOImplementation();

        User userByEmail = userDAO.getUserByEmail(email);

        if (userByEmail != null){

            String dbPassword = userByEmail.getPassword();

            boolean checkpw = BCrypt.checkpw(loginPassword, dbPassword);

            if (checkpw){

                // security step; only if a session already exists. req.changeSessionId() throws an error if no session exists yet.
                req.changeSessionId();
                userByEmail.setPassword(null);

                HttpSession session = req.getSession();
                session.setAttribute("loggedUser", userByEmail);

//                resp.sendRedirect(req.getContextPath() + "/restaurant");

                if (userByEmail.getRole() == Role.ADMIN) {
                    resp.sendRedirect(req.getContextPath() + "/admin");
                }
                else if (userByEmail.getRole() == Role.USER) {
                    resp.sendRedirect(req.getContextPath() + "/restaurant");
                }
                else if (userByEmail.getRole() == Role.DELIVERY_AGENT) {
                    resp.sendRedirect(req.getContextPath() + "/delivery");
                }
            }
            else{
                PrintWriter writer = resp.getWriter();
                writer.println("PASSWORD WRONG!");
            }
        }
        else{
            PrintWriter writer = resp.getWriter();
            writer.println("User Not found with email!");
        }

    }
}
