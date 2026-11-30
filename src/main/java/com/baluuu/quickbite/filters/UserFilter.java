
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

@WebFilter({"/cart", "/checkout", "/orders"})
public class UserFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }

        User loggedUser = (User) session.getAttribute("loggedUser");

        if (loggedUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return;
        }

        if (loggedUser.getRole() != Role.USER) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "You are not authorized to access this page.");
            return;
        }

        chain.doFilter(request, response);

    }
}
