package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.UserDAO;
import com.baluuu.quickbite.dao_imp.UserDAOImplementation;
import com.baluuu.quickbite.models.Role;
import com.baluuu.quickbite.models.User;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {


    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String address = req.getParameter("address");
        Role role = Role.USER;


        String hashpw = BCrypt.hashpw(password, BCrypt.gensalt());

        User user = new User(name, email, hashpw, address, role);


        UserDAO userDAO = new UserDAOImplementation();

        int addedUser = userDAO.addUser(user);

        if (addedUser > 0){

            // Load the saved user so it has its real id (and createdAt, etc.)
            User savedUser = userDAO.getUserByEmail(email);


            if(savedUser != null) {
                // never keep the password in the session
                savedUser.setPassword(null);

                HttpSession session = req.getSession();
                session.setAttribute("loggedUser", savedUser);

                resp.sendRedirect(req.getContextPath() + "/restaurant");

                resp.sendRedirect(req.getContextPath()+"restaurant");
            }
            else{
                resp.sendRedirect("register.html?error=Registration successful, but login failed");
            }
        }
        else{
            PrintWriter writer = resp.getWriter();
            writer.println("Registration failed");
        }
    }
}
