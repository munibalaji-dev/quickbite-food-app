<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>

<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>
<%@ page import="jakarta.servlet.http.HttpServletResponse" %>
<%@ page import="com.baluuu.quickbite.dao_Interfaces.OrderDAO" %>
<%@ page import="com.baluuu.quickbite.dao_Interfaces.OrderItemDAO" %>
<%@ page import="com.baluuu.quickbite.dao_imp.OrderDAOImplementation" %>
<%@ page import="com.baluuu.quickbite.dao_imp.OrderItemDAOImplementation" %>
<%@ page import="com.baluuu.quickbite.dao_imp.MenuDAOImplementation" %>
<%@ page import="com.baluuu.quickbite.dao_imp.RestaurantDAOImplementation" %>
<%@ page import="com.baluuu.quickbite.models.Order" %>
<%@ page import="com.baluuu.quickbite.models.OrderItem" %>
<%@ page import="com.baluuu.quickbite.models.Menu" %>
<%@ page import="com.baluuu.quickbite.models.Restaurant" %>
<%@ page import="com.baluuu.quickbite.models.Role" %>
<%@ page import="com.baluuu.quickbite.models.User" %>

<%!
    private static String esc(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String formatStatus(Object status) {
        return status == null ? "" : String.valueOf(status).replace('_', ' ');
    }
%>

<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.html");
        return;
    }
    if (loggedUser.getRole() != Role.USER) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "You are not authorized to access this page.");
        return;
    }

    OrderDAO orderDAO = new OrderDAOImplementation();
    List<Order> orders = orderDAO.getOrdersByUserId(loggedUser.getId());
    OrderItemDAO orderItemDAO = new OrderItemDAOImplementation();
    MenuDAOImplementation menuDAO = new MenuDAOImplementation();
    RestaurantDAOImplementation restaurantDAO = new RestaurantDAOImplementation();
    SimpleDateFormat orderDateFormat = new SimpleDateFormat("d MMM yyyy, h:mm a");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Orders | QuickBite</title>
    <style>
        :root { --orange: #ff6a1a; --ink: #fffaf5; --muted: #d1c5bd; --line: rgba(255,255,255,.16); }
        * { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; background: #130e0c; color: var(--ink); font-family: Arial, sans-serif; overflow-x: hidden; }
        a { color: inherit; text-decoration: none; }
        .cinematic-bg { position: fixed; inset: 0; z-index: 0; overflow: hidden; background: #130e0c; pointer-events: none; }
        .cinematic-bg::after { content: ""; position: absolute; inset: 0; background: linear-gradient(90deg, rgba(14,10,9,.88), rgba(19,13,11,.48) 55%, rgba(14,10,9,.72)), linear-gradient(0deg, rgba(12,9,8,.78), transparent 60%); }
        .scene { position: absolute; inset: -5%; background-position: center; background-size: cover; opacity: 0; animation: sceneFade 30s infinite, slowZoom 30s linear infinite; }
        .scene-one { background-image: url("https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=7680&q=95"); }
        .scene-two { background-image: url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=7680&q=95"); animation-delay: 10s; }
        .scene-three { background-image: url("https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=7680&q=95"); animation-delay: 20s; }
        @keyframes sceneFade { 0%, 4% { opacity: 0; } 10%, 29% { opacity: 1; } 35%, 100% { opacity: 0; } }
        @keyframes slowZoom { from { transform: scale(1.02); } to { transform: scale(1.15) translate(-1.5%, -1%); } }
        @keyframes emberRise { from { transform: translate3d(0, 0, 0) scale(.5); opacity: 0; } 12% { opacity: .8; } to { transform: translate3d(var(--drift), -110vh, 0) scale(1.25); opacity: 0; } }
        .embers { position: absolute; inset: 0; z-index: 1; overflow: hidden; }
        .embers i { position: absolute; bottom: -16px; width: 5px; height: 5px; border-radius: 50%; background: #ffb064; box-shadow: 0 0 15px 4px rgba(255,104,26,.7); animation: emberRise linear infinite; }
        .header { position: relative; z-index: 1; background: rgba(20,15,13,.4); border-bottom: 1px solid rgba(255,255,255,.16); backdrop-filter: blur(16px); }
        .nav { max-width: 1080px; min-height: 72px; margin: auto; padding: 0 24px; display: flex; align-items: center; justify-content: space-between; }
        .brand { font-size: 24px; font-weight: 800; letter-spacing: -.8px; }
        .brand span { color: var(--orange); }
        .back { color: var(--muted); font-size: 14px; font-weight: 700; }
        .back:hover { color: #ffb17a; }
        main { position: relative; z-index: 1; max-width: 900px; margin: 48px auto 80px; padding: 0 24px; }
        .heading { display: flex; align-items: center; justify-content: space-between; gap: 24px; margin-bottom: 26px; animation: reveal .8s both; }
        .heading-copy { min-width: 0; }
        .heading p { margin: 0 0 7px; color: #ffb17a; font-size: 12px; font-weight: 800; letter-spacing: 1.3px; text-transform: uppercase; }
        h1 { margin: 0; font-size: clamp(30px, 5vw, 46px); letter-spacing: -1.5px; }
        .intro { margin: 10px 0 0; color: #e4d8d0; }
        .gif-frame { width: 116px; height: 116px; flex: 0 0 116px; padding: 5px; overflow: hidden; border: 1px solid rgba(255,255,255,.45); border-radius: 50%; background: rgba(255,255,255,.14); box-shadow: 0 0 34px rgba(255,106,26,.4); animation: gifFloat 4s ease-in-out infinite; }
        .food-gif { width: 100%; height: 100%; object-fit: cover; border-radius: 50%; }
        @keyframes gifFloat { 50% { transform: translateY(-8px) rotate(4deg); } }
        @keyframes reveal { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: none; } }
        @keyframes successIn { from { opacity: 0; transform: translateY(14px) scale(.98); } to { opacity: 1; transform: none; } }
        .order-list { display: grid; gap: 16px; }
        .order { background: rgba(30,24,22,.72); border: 1px solid var(--line); border-radius: 18px; padding: 22px 24px; box-shadow: 0 18px 46px rgba(0,0,0,.2); backdrop-filter: blur(14px); animation: reveal .7s both; transition: transform .25s, border-color .25s, background .25s; }
        .order:hover { transform: translateY(-4px); border-color: rgba(255,177,122,.55); background: rgba(42,31,26,.82); }
        .order-top, .order-bottom { display: flex; justify-content: space-between; align-items: center; gap: 16px; }
        .order-top { padding-bottom: 16px; border-bottom: 1px solid var(--line); }
        .restaurant { font-size: 18px; font-weight: 800; }
        .order-number, .date, .payment { color: #d1c5bd; font-size: 13px; }
        .status { padding: 7px 11px; border-radius: 20px; background: rgba(255,106,26,.2); color: #ffc08f; font-size: 11px; font-weight: 800; letter-spacing: .4px; white-space: nowrap; }
        .order-actions { display: grid; justify-items: end; gap: 9px; }
        .order-items { color: #ffb17a; font-size: 12px; font-weight: 700; }
        .order-items summary { cursor: pointer; list-style: none; }
        .order-items summary::-webkit-details-marker { display: none; }
        .order-items summary::after { content: " +"; }
        .order-items[open] summary::after { content: " −"; }
        .item-list { min-width: min(320px, 72vw); margin-top: 12px; padding: 12px 14px; border: 1px solid var(--line); border-radius: 12px; background: rgba(15,11,10,.78); }
        .order-line { display: flex; justify-content: space-between; gap: 18px; padding: 9px 0; border-bottom: 1px solid var(--line); }
        .order-line:last-child { border-bottom: 0; }
        .item-name { display: grid; gap: 4px; color: var(--ink); }
        .item-quantity, .items-empty { color: var(--muted); font-size: 12px; font-weight: 400; }
        .item-total { white-space: nowrap; color: var(--ink); }
        .order-bottom { padding-top: 16px; }
        .details { display: grid; gap: 6px; }
        .total { font-size: 19px; font-weight: 800; white-space: nowrap; }
        .empty { background: rgba(30,24,22,.72); border: 1px solid var(--line); border-radius: 20px; padding: 54px 24px; text-align: center; backdrop-filter: blur(14px); }
        .empty-icon { font-size: 42px; margin-bottom: 12px; animation: gifFloat 3s ease-in-out infinite; }
        .empty h2 { margin: 0; font-size: 22px; }
        .empty p { margin: 9px 0 22px; color: #d1c5bd; }
        .shop { display: inline-flex; background: linear-gradient(135deg, #ff6a1a, #e44800); color: #fff; padding: 12px 19px; border-radius: 11px; font-size: 14px; font-weight: 800; box-shadow: 0 10px 24px rgba(255,82,0,.25); transition: transform .2s, box-shadow .2s; }
        .shop:hover { transform: translateY(-2px); box-shadow: 0 14px 28px rgba(255,82,0,.4); }
        @media (max-width: 560px) {
            .nav { padding: 0 18px; }
            main { margin-top: 34px; padding: 0 16px; }
            .heading { align-items: flex-start; }
            .gif-frame { width: 78px; height: 78px; flex-basis: 78px; }
            .order { padding: 18px; }
            .order-top, .order-bottom { align-items: flex-start; }
            .order-top { flex-direction: column; }
            .order-bottom { gap: 8px; flex-direction: column; }
            .total { align-self: flex-end; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; scroll-behavior: auto !important; transition-duration: .01ms !important; }
            .scene-one { opacity: 1; }
            .gif-frame { visibility: hidden; }
        }
    </style>
</head>
<body>
    <div class="cinematic-bg" aria-hidden="true">
        <div class="scene scene-one"></div>
        <div class="scene scene-two"></div>
        <div class="scene scene-three"></div>
        <div class="embers" id="embers"></div>
    </div>
    <header class="header">
        <nav class="nav">
            <a class="brand" href="<%= request.getContextPath() %>/restaurant">Quick<span>Bite</span></a>
            <a class="back" href="<%= request.getContextPath() %>/profile.jsp">&larr; Back to profile</a>
        </nav>
    </header>
    <main>
        <div class="heading">
            <div class="heading-copy">
                <p>QuickBite account</p>
                <h1>Your orders</h1>
                <div class="intro">Order history for <%= esc(loggedUser.getName()) %>.</div>
            </div>
            <div class="gif-frame" aria-hidden="true">
                <img class="food-gif" src="https://media.giphy.com/media/q2ePk5TyEq8da/giphy.gif" alt="" loading="lazy">
            </div>
        </div>
        <% if (orders.isEmpty()) { %>
            <section class="empty">
                <div class="empty-icon" aria-hidden="true">&#127828;</div>
                <h2>No orders yet</h2>
                <p>Your next favourite meal is just around the corner.</p>
                <a class="shop" href="<%= request.getContextPath() %>/restaurant">Browse restaurants</a>
            </section>
        <% } else { %>
            <div class="order-list">
                <% for (Order order : orders) {
                    Restaurant restaurant = restaurantDAO.getRestaurant(order.getRestaurantId());
                    String restaurantName = restaurant == null ? "Restaurant #" + order.getRestaurantId() : restaurant.getName();
                    String status = formatStatus(order.getStatus());
                %>
                    <article class="order">
                        <div class="order-top">
                            <div>
                                <div class="restaurant"><%= esc(restaurantName) %></div>
                                <div class="order-number">Order #<%= order.getId() %></div>
                            </div>
                            <div class="order-actions">
                                <span class="status"><%= esc(status) %></span>
                                <details class="order-items">
                                    <summary>View order</summary>
                                    <div class="item-list">
                                        <%
                                            List<OrderItem> orderItems = orderItemDAO.getOrderItemsByOrderId(order.getId());
                                            if (orderItems.isEmpty()) {
                                        %>
                                            <p class="items-empty">Item details are unavailable for this order.</p>
                                        <% } else {
                                            for (OrderItem orderItem : orderItems) {
                                                Menu menu = menuDAO.getMenuById(orderItem.getMenuId());
                                                String itemName = menu == null ? "Menu item #" + orderItem.getMenuId() : menu.getItemName();
                                        %>
                                            <div class="order-line">
                                                <span class="item-name"><%= esc(itemName) %><small class="item-quantity">Qty: <%= orderItem.getQuantity() %></small></span>
                                                <strong class="item-total">&#8377;<%= String.format("%.2f", orderItem.getItemTotal()) %></strong>
                                            </div>
                                        <%  }
                                           }
                                        %>
                                    </div>
                                </details>
                            </div>
                        </div>
                        <div class="order-bottom">
                            <div class="details">
                                <span class="date"><%= order.getOrderDate() == null ? "Date unavailable" : esc(orderDateFormat.format(order.getOrderDate())) %></span>
                                <span class="payment">Paid via <%= esc(order.getPaymentMethod()) %></span>
                            </div>
                            <div class="total">&#8377;<%= String.format("%.2f", order.getTotalAmount()) %></div>
                        </div>
                    </article>
                <% } %>
            </div>
        <% } %>
    </main>
    <script>
        const embers = document.getElementById("embers");
        for (let i = 0; i < 22; i++) {
            const ember = document.createElement("i");
            ember.style.left = Math.random() * 100 + "%";
            ember.style.setProperty("--drift", (Math.random() * 100 - 50) + "px");
            ember.style.animationDuration = (8 + Math.random() * 10) + "s";
            ember.style.animationDelay = (-Math.random() * 16) + "s";
            const size = 2 + Math.random() * 4;
            ember.style.width = size + "px";
            ember.style.height = size + "px";
            embers.appendChild(ember);
        }
    </script>
</body>
</html>
