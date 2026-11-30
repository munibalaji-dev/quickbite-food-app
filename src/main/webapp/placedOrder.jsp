<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>

<%@ page import="com.baluuu.quickbite.models.Role" %>
<%@ page import="com.baluuu.quickbite.models.User" %>

<%!
    private static String esc(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    User loggedUser = (User) session.getAttribute("loggedUser");
    if (loggedUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.html");
        return;
    }
    if (loggedUser.getRole() != Role.USER) {
        response.sendError(403, "You are not authorized to access this page.");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order received | QuickBite</title>
    <style>
        * { box-sizing: border-box; }
        body { min-height: 100vh; margin: 0; display: grid; place-items: center; padding: 24px; background: #f5f2ee; color: #201914; font-family: Arial, sans-serif; }
        .card { width: min(100%, 560px); padding: clamp(28px, 7vw, 52px); border: 1px solid #eee4dc; border-radius: 24px; background: #fff; box-shadow: 0 24px 70px rgba(58, 35, 18, .1); opacity: 0; animation: page-reveal .45s ease 2s both; }
        .success-splash { position: fixed; inset: 0; z-index: 10; display: grid; place-content: center; justify-items: center; gap: 18px; background: #198754; color: #fff; animation: splash-exit .3s ease 2s forwards; }
        .success-splash svg { width: clamp(100px, 24vw, 150px); height: auto; overflow: visible; }
        .success-splash path { fill: none; stroke: #fff; stroke-width: 10; stroke-linecap: round; stroke-linejoin: round; stroke-dasharray: 100; stroke-dashoffset: 100; animation: draw-tick .55s cubic-bezier(.65, 0, .45, 1) .25s forwards; }
        .success-splash p { margin: 0; font-size: clamp(18px, 4vw, 24px); font-weight: 700; letter-spacing: .2px; animation: splash-text .45s ease .35s both; }
        @keyframes draw-tick { to { stroke-dashoffset: 0; } }
        @keyframes splash-text { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: none; } }
        @keyframes splash-exit { to { opacity: 0; visibility: hidden; } }
        @keyframes page-reveal { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: none; } }
        .brand { display: inline-block; margin-bottom: 42px; color: #201914; font-size: 21px; font-weight: 800; letter-spacing: -.8px; text-decoration: none; }
        .brand span { color: #f05a1a; }
        .eyebrow { margin: 0 0 10px; color: #bd4a18; font-size: 12px; font-weight: 800; letter-spacing: 1.4px; text-transform: uppercase; }
        h1 { margin: 0; font-size: clamp(32px, 7vw, 44px); letter-spacing: -1.6px; }
        .message { margin: 14px 0 28px; color: #70665f; font-size: 16px; line-height: 1.65; }
        .actions { display: flex; flex-wrap: wrap; gap: 12px; }
        .button { display: inline-flex; min-height: 48px; align-items: center; justify-content: center; padding: 0 18px; border: 1px solid #e8ddd4; border-radius: 12px; color: #352922; font-size: 14px; font-weight: 700; text-decoration: none; transition: transform .2s, box-shadow .2s; }
        .button:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(58, 35, 18, .1); }
        .button.primary { border-color: #f05a1a; background: #f05a1a; color: #fff; }
        .note { margin: 24px 0 0; color: #877c74; font-size: 13px; }
        @media (prefers-reduced-motion: reduce) {
            .success-splash { display: none; }
            .card { opacity: 1; animation: none; }
            *, *::before, *::after { transition-duration: .01ms !important; }
        }
    </style>
</head>
<body>
    <div class="success-splash" role="status" aria-live="polite">
        <svg viewBox="0 0 100 100" aria-hidden="true">
            <path pathLength="100" d="M22 51 L42 71 L79 31"></path>
        </svg>
        <p>Order placed</p>
    </div>
    <main class="card">
        <a class="brand" href="<%= request.getContextPath() %>/restaurant">Quick<span>Bite</span></a>
        <p class="eyebrow">Order received</p>
        <h1>Thanks, <%= esc(loggedUser.getName()) %>.</h1>
        <p class="message">Your order has been submitted. You can check its status and details in your order history.</p>
        <div class="actions">
            <a class="button primary" href="<%= request.getContextPath() %>/orders.jsp">View your orders</a>
            <a class="button" href="<%= request.getContextPath() %>/restaurant">Continue browsing</a>
        </div>
        <p class="note">Need help? Your order details are available anytime from your profile.</p>
    </main>
</body>
</html>
