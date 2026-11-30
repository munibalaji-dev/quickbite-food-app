package com.baluuu.quickbite.servlets;

import com.baluuu.quickbite.dao_Interfaces.MenuDAO;
import com.baluuu.quickbite.dao_Interfaces.OrderDAO;
import com.baluuu.quickbite.dao_Interfaces.RestaurantDAO;
import com.baluuu.quickbite.dao_Interfaces.UserDAO;
import com.baluuu.quickbite.dao_imp.MenuDAOImplementation;
import com.baluuu.quickbite.dao_imp.OrderItemDAOImplementation;
import com.baluuu.quickbite.dao_imp.OrderDAOImplementation;
import com.baluuu.quickbite.dao_imp.RestaurantDAOImplementation;
import com.baluuu.quickbite.dao_imp.UserDAOImplementation;
import com.baluuu.quickbite.models.Menu;
import com.baluuu.quickbite.models.Order;
import com.baluuu.quickbite.models.OrderItem;
import com.baluuu.quickbite.models.Role;
import com.baluuu.quickbite.models.Restaurant;
import com.baluuu.quickbite.models.Status;
import com.baluuu.quickbite.models.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.security.MessageDigest;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;


@WebServlet(urlPatterns = {"/admin", "/admin/*"})
public class AdminServlet extends HttpServlet{

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loggedUser = requireAdmin(req, resp);
        if (loggedUser == null) return;

        HttpSession session = req.getSession(false);
        String csrfToken = (String) session.getAttribute("adminCsrfToken");
        if (csrfToken == null) {
            csrfToken = UUID.randomUUID().toString();
            session.setAttribute("adminCsrfToken", csrfToken);
        }

        UserDAO userDAO = new UserDAOImplementation();
        RestaurantDAO restaurantDAO = new RestaurantDAOImplementation();
        MenuDAO menuDAO = new MenuDAOImplementation();
        OrderDAO orderDAO = new OrderDAOImplementation();

        List<User> users = userDAO.getAllUsers();
        List<Restaurant> restaurants = restaurantDAO.getAllRestaurants();
        List<Menu> menuItems = menuDAO.getAllMenus();
        List<Order> orders = orderDAO.getAllOrders();

        int customerCount = 0;
        for (User user : users) {
            if (user.getRole() == Role.USER) customerCount++;
        }

        int activeRestaurantCount = 0;
        Map<Integer, Restaurant> restaurantsById = new HashMap<>();
        for (Restaurant restaurant : restaurants) {
            restaurantsById.put(restaurant.getId(), restaurant);
            if (restaurant.isActive()) activeRestaurantCount++;
        }

        int availableMenuItemCount = 0;
        Map<Integer, User> usersById = new HashMap<>();
        for (User user : users) {
            user.setPassword(null);
            usersById.put(user.getId(), user);
        }
        for (Menu menuItem : menuItems) {
            if (menuItem.isAvailable()) availableMenuItemCount++;
        }

        double orderValue = 0;
        int activeOrderCount = 0;
        for (Order order : orders) {
            orderValue += order.getTotalAmount();
            if (order.getStatus() != Status.CANCELLED && order.getStatus() != Status.FAILED
                    && order.getStatus() != Status.DELIVERED) {
                activeOrderCount++;
            }
        }

        Collections.sort(orders, new Comparator<Order>() {
            @Override
            public int compare(Order first, Order second) {
                if (first.getOrderDate() == null) return second.getOrderDate() == null ? 0 : 1;
                if (second.getOrderDate() == null) return -1;
                return second.getOrderDate().compareTo(first.getOrderDate());
            }
        });

        req.setAttribute("adminUser", loggedUser);
        req.setAttribute("csrfToken", csrfToken);
        req.setAttribute("notice", req.getParameter("notice"));
        req.setAttribute("customerCount", customerCount);
        req.setAttribute("restaurantCount", restaurants.size());
        req.setAttribute("activeRestaurantCount", activeRestaurantCount);
        req.setAttribute("menuItemCount", menuItems.size());
        req.setAttribute("availableMenuItemCount", availableMenuItemCount);
        req.setAttribute("orderCount", orders.size());
        req.setAttribute("activeOrderCount", activeOrderCount);
        req.setAttribute("orderValue", orderValue);
        req.setAttribute("orders", orders);
        req.setAttribute("restaurants", restaurants);
        req.setAttribute("menuItems", menuItems);
        req.setAttribute("statuses", Status.values());
        req.setAttribute("usersById", usersById);
        req.setAttribute("restaurantsById", restaurantsById);

        req.getRequestDispatcher("/WEB-INF/admin/dashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User loggedUser = requireAdmin(req, resp);
        if (loggedUser == null) return;

        HttpSession session = req.getSession(false);
        String expectedToken = (String) session.getAttribute("adminCsrfToken");
        String submittedToken = req.getParameter("csrfToken");
        if (expectedToken == null || submittedToken == null
                || !MessageDigest.isEqual(expectedToken.getBytes("UTF-8"), submittedToken.getBytes("UTF-8"))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "The form expired. Reload the admin dashboard and try again.");
            return;
        }

        String notice;
        String entity = req.getParameter("entity");
        String action = req.getParameter("action");
        try {
            if ("orders".equals(entity) && "status".equals(action)) {
                updateOrderStatus(req);
                notice = "Order status updated.";
            } else if ("restaurants".equals(entity) && "save".equals(action)) {
                saveRestaurant(req, loggedUser);
                notice = "Restaurant saved.";
            } else if ("restaurants".equals(entity) && "toggle".equals(action)) {
                toggleRestaurant(req);
                notice = "Restaurant availability updated.";
            } else if ("restaurants".equals(entity) && "delete".equals(action)) {
                deleteRestaurant(req);
                notice = "Restaurant deleted.";
            } else if ("menu".equals(entity) && "save".equals(action)) {
                saveMenuItem(req);
                notice = "Menu item saved.";
            } else if ("menu".equals(entity) && "toggle".equals(action)) {
                toggleMenuItem(req);
                notice = "Menu item availability updated.";
            } else if ("menu".equals(entity) && "delete".equals(action)) {
                deleteMenuItem(req);
                notice = "Menu item deleted.";
            } else {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Unknown admin action.");
                return;
            }
        } catch (IllegalArgumentException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
            return;
        } catch (IllegalStateException e) {
            resp.sendError(HttpServletResponse.SC_CONFLICT, e.getMessage());
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/admin?notice=" + java.net.URLEncoder.encode(notice, "UTF-8"));
    }

    private User requireAdmin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return null;
        }
        User loggedUser = (User) session.getAttribute("loggedUser");
        if (loggedUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login.html");
            return null;
        }
        if (loggedUser.getRole() != Role.ADMIN) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You are not authorized to access this page.");
            return null;
        }
        return loggedUser;
    }

    private void updateOrderStatus(HttpServletRequest req) {
        int orderId = positiveId(req.getParameter("orderId"), "Order");
        Status status = enumValue(Status.class, req.getParameter("status"), "Order status");
        new OrderDAOImplementation().updateOrderStatus(orderId, status);
    }

    private void saveRestaurant(HttpServletRequest req, User admin) {
        RestaurantDAO dao = new RestaurantDAOImplementation();
        String idValue = req.getParameter("restaurantId");
        String name = requiredText(req.getParameter("name"), "Restaurant name", 100);
        String cuisine = requiredText(req.getParameter("cuisineType"), "Cuisine type", 100);
        String address = requiredText(req.getParameter("address"), "Restaurant address", 255);
        String imagePath = optionalText(req.getParameter("imagePath"), "Image path", 500);
        double rating = decimal(req.getParameter("rating"), "Rating");
        if (rating < 0 || rating > 5) throw new IllegalArgumentException("Rating must be between 0 and 5.");

        if (idValue == null || idValue.trim().isEmpty()) {
            Restaurant restaurant = new Restaurant(name, cuisine, new java.sql.Timestamp(System.currentTimeMillis()),
                    address, admin.getId(), rating, true, imagePath);
            dao.addRestaurant(restaurant);
            return;
        }

        int id = positiveId(idValue, "Restaurant");
        Restaurant restaurant = dao.getRestaurant(id);
        if (restaurant == null) throw new IllegalArgumentException("Restaurant was not found.");
        restaurant.setName(name);
        restaurant.setCuisineType(cuisine);
        restaurant.setAddress(address);
        restaurant.setRating(rating);
        restaurant.setImagePath(imagePath);
        dao.updateRestaurant(restaurant);
    }

    private void toggleRestaurant(HttpServletRequest req) {
        RestaurantDAO dao = new RestaurantDAOImplementation();
        int id = positiveId(req.getParameter("restaurantId"), "Restaurant");
        Restaurant restaurant = dao.getRestaurant(id);
        if (restaurant == null) throw new IllegalArgumentException("Restaurant was not found.");
        restaurant.setActive(!restaurant.isActive());
        dao.updateRestaurant(restaurant);
    }

    private void deleteRestaurant(HttpServletRequest req) {
        int id = positiveId(req.getParameter("restaurantId"), "Restaurant");
        RestaurantDAO restaurantDAO = new RestaurantDAOImplementation();
        Restaurant restaurant = restaurantDAO.getRestaurant(id);
        if (restaurant == null) throw new IllegalArgumentException("Restaurant was not found.");

        for (Order order : new OrderDAOImplementation().getAllOrders()) {
            if (order.getRestaurantId() == id) {
                throw new IllegalStateException("This restaurant has order history. Deactivate it instead to preserve records.");
            }
        }
        for (Menu menu : new MenuDAOImplementation().getAllMenus()) {
            if (menu.getRestaurantId() == id) {
                throw new IllegalStateException("Remove this restaurant's menu items before deleting it.");
            }
        }
        restaurantDAO.deleteRestaurant(id);
    }

    private void saveMenuItem(HttpServletRequest req) {
        MenuDAO menuDAO = new MenuDAOImplementation();
        int restaurantId = positiveId(req.getParameter("restaurantId"), "Restaurant");
        if (new RestaurantDAOImplementation().getRestaurant(restaurantId) == null) {
            throw new IllegalArgumentException("Choose an existing restaurant.");
        }
        String name = requiredText(req.getParameter("itemName"), "Item name", 120);
        String description = optionalText(req.getParameter("description"), "Description", 500);
        String imagePath = optionalText(req.getParameter("imagePath"), "Image path", 500);
        double price = decimal(req.getParameter("price"), "Price");
        if (price <= 0) throw new IllegalArgumentException("Price must be greater than zero.");
        boolean available = "true".equals(req.getParameter("isAvailable"));
        String idValue = req.getParameter("menuId");

        if (idValue == null || idValue.trim().isEmpty()) {
            menuDAO.addMenu(new Menu(restaurantId, name, description, price, available, imagePath));
            return;
        }

        Menu menu = menuDAO.getMenuById(positiveId(idValue, "Menu item"));
        if (menu == null) throw new IllegalArgumentException("Menu item was not found.");
        menu.setRestaurantId(restaurantId);
        menu.setItemName(name);
        menu.setDescription(description);
        menu.setPrice(price);
        menu.setAvailable(available);
        menu.setImagePath(imagePath);
        menuDAO.updateMenu(menu);
    }

    private void toggleMenuItem(HttpServletRequest req) {
        MenuDAO dao = new MenuDAOImplementation();
        Menu menu = dao.getMenuById(positiveId(req.getParameter("menuId"), "Menu item"));
        if (menu == null) throw new IllegalArgumentException("Menu item was not found.");
        menu.setAvailable(!menu.isAvailable());
        dao.updateMenu(menu);
    }

    private void deleteMenuItem(HttpServletRequest req) {
        int id = positiveId(req.getParameter("menuId"), "Menu item");
        Menu menu = new MenuDAOImplementation().getMenuById(id);
        if (menu == null) throw new IllegalArgumentException("Menu item was not found.");
        for (OrderItem item : new OrderItemDAOImplementation().getAllOrderItems()) {
            if (item.getMenuId() == id) {
                throw new IllegalStateException("This item appears in order history. Mark it unavailable instead of deleting it.");
            }
        }
        new MenuDAOImplementation().deleteMenuById(id);
    }

    private static int positiveId(String value, String label) {
        try {
            int id = Integer.parseInt(value);
            if (id > 0) return id;
        } catch (NumberFormatException ignored) {
            // Return the same validation message for missing, malformed, and non-positive identifiers.
        }
        throw new IllegalArgumentException("Select a valid " + label.toLowerCase() + ".");
    }

    private static String requiredText(String value, String label, int maxLength) {
        String text = value == null ? "" : value.trim();
        if (text.isEmpty() || text.length() > maxLength) {
            throw new IllegalArgumentException(label + " is required and must be at most " + maxLength + " characters.");
        }
        return text;
    }

    private static String optionalText(String value, String label, int maxLength) {
        String text = value == null ? "" : value.trim();
        if (text.length() > maxLength) {
            throw new IllegalArgumentException(label + " must be at most " + maxLength + " characters.");
        }
        return text;
    }

    private static double decimal(String value, String label) {
        try {
            double number = Double.parseDouble(value);
            if (Double.isFinite(number)) return number;
        } catch (NumberFormatException ignored) {
            // Report one consistent validation message for malformed numbers.
        }
        throw new IllegalArgumentException(label + " must be a valid number.");
    }

    private static <T extends Enum<T>> T enumValue(Class<T> type, String value, String label) {
        try {
            return Enum.valueOf(type, value);
        } catch (IllegalArgumentException | NullPointerException e) {
            throw new IllegalArgumentException("Choose a valid " + label.toLowerCase() + ".");
        }
    }
}
