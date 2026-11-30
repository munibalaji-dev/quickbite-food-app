
package com.baluuu.quickbite.filters;

import com.baluuu.quickbite.models.User;
import com.baluuu.quickbite.models.Role;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter({"/delivery", "/delivery/*"})
public class DeliveryFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        // Check whether the user is logged in
        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }

        // Get logged-in user
        User loggedUser = (User) session.getAttribute("loggedUser");

        if (loggedUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }

        // Check DELIVERY_AGENT role
        if (loggedUser.getRole() != Role.DELIVERY_AGENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "You are not authorized to access this page.");
            return;
        }

        // Allow delivery agent
        chain.doFilter(request, response);
    }
}
