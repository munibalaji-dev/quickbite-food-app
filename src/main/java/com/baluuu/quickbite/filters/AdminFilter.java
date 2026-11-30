package com.baluuu.quickbite.filters;

import com.baluuu.quickbite.models.Role;
import com.baluuu.quickbite.models.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter("/admin/*")
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;


        HttpSession session = req.getSession(false);

        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }


        User loggedUser = (User) session.getAttribute("loggedUser");

        // Check whether the user object exists
        if (loggedUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }

        // Check whether the user has ADMIN role
        if (loggedUser.getRole() != Role.ADMIN) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "You are not authorized to access this page.");
            return;
        }

        // Allow the request to continue
        chain.doFilter(request, response);
    }
}
