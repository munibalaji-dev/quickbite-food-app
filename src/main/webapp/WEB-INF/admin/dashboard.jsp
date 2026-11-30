<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.baluuu.quickbite.models.Menu" %>
<%@ page import="com.baluuu.quickbite.models.Order" %>
<%@ page import="com.baluuu.quickbite.models.Restaurant" %>
<%@ page import="com.baluuu.quickbite.models.Status" %>
<%@ page import="com.baluuu.quickbite.models.User" %>
<%!
    private static String esc(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String money(Object value) {
        double amount = value instanceof Number ? ((Number) value).doubleValue() : 0;
        return NumberFormat.getCurrencyInstance(new Locale("en", "IN")).format(amount);
    }

    private static String orderDate(java.sql.Timestamp value) {
        if (value == null) return "Date unavailable";
        return new SimpleDateFormat("dd MMM, hh:mm a").format(value);
    }

    private static String statusClass(Status status) {
        if (status == Status.DELIVERED) return "delivered";
        if (status == Status.CANCELLED || status == Status.FAILED) return "cancelled";
        if (status == Status.PLACED || status == Status.CONFIRMED || status == Status.PREPARING
                || status == Status.READY_FOR_PICKUP || status == Status.PICKED_UP
                || status == Status.OUT_FOR_DELIVERY) return "progress";
        return "default";
    }

    private static String initials(String value) {
        if (value == null || value.trim().isEmpty()) return "QB";
        String[] parts = value.trim().split("\\s+");
        String result = parts[0].substring(0, 1);
        if (parts.length > 1) result += parts[parts.length - 1].substring(0, 1);
        return result.toUpperCase(Locale.ROOT);
    }
%>
<%
    User adminUser = (User) request.getAttribute("adminUser");
    Integer customerCount = (Integer) request.getAttribute("customerCount");
    Integer restaurantCount = (Integer) request.getAttribute("restaurantCount");
    Integer activeRestaurantCount = (Integer) request.getAttribute("activeRestaurantCount");
    Integer menuItemCount = (Integer) request.getAttribute("menuItemCount");
    Integer availableMenuItemCount = (Integer) request.getAttribute("availableMenuItemCount");
    Integer orderCount = (Integer) request.getAttribute("orderCount");
    Integer activeOrderCount = (Integer) request.getAttribute("activeOrderCount");
    Double orderValue = (Double) request.getAttribute("orderValue");
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    List<Restaurant> restaurants = (List<Restaurant>) request.getAttribute("restaurants");
    List<Menu> menuItems = (List<Menu>) request.getAttribute("menuItems");
    Status[] statuses = (Status[]) request.getAttribute("statuses");
    Map<Integer, User> usersById = (Map<Integer, User>) request.getAttribute("usersById");
    Map<Integer, Restaurant> restaurantsById = (Map<Integer, Restaurant>) request.getAttribute("restaurantsById");
    String csrfToken = (String) request.getAttribute("csrfToken");
    String notice = (String) request.getAttribute("notice");
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#f7f8fa">
    <title>Admin Dashboard | QuickBite</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,700;12..96,800&family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --pri: #ff5200;
            --pri-soft: #fff1e9;
            --ink: #17121f;
            --muted: #85818e;
            --line: #eceaf0;
            --canvas: #f7f8fa;
            --green: #178555;
            --nav: #19151f;
        }
        * { box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body { margin: 0; color: var(--ink); background: var(--canvas); font-family: "DM Sans", sans-serif; }
        h1, h2, h3, .brand-name { font-family: "Bricolage Grotesque", sans-serif; }
        a { color: inherit; text-decoration: none; }
        button { font: inherit; }
        :focus-visible { outline: 3px solid #f5a623; outline-offset: 3px; }
        .app { min-height: 100vh; display: grid; grid-template-columns: 248px minmax(0, 1fr); }
        .sidebar { position: sticky; top: 0; height: 100vh; display: flex; flex-direction: column; padding: 26px 17px 18px; color: #fff; background: var(--nav); }
        .brand { display: flex; align-items: center; gap: 11px; padding: 0 10px 28px; }
        .brand-icon { width: 39px; height: 39px; display: grid; place-items: center; border-radius: 13px; color: #fff; background: linear-gradient(135deg, #ff8045, #e94200); font-size: 19px; font-weight: 800; box-shadow: 0 8px 18px rgba(255,82,0,.25); }
        .brand-name { font-size: 22px; font-weight: 800; letter-spacing: -1px; }
        .brand-name span { color: #ff8150; }
        .workspace-label { padding: 0 12px; color: #898491; font-size: 10px; font-weight: 700; letter-spacing: 1.4px; text-transform: uppercase; }
        .side-nav { display: grid; gap: 6px; margin-top: 13px; }
        .side-link { display: flex; align-items: center; gap: 12px; padding: 11px 12px; border-radius: 11px; color: #bdb8c5; font-size: 13px; font-weight: 600; transition: background .2s, color .2s; }
        .side-link .side-icon { width: 20px; text-align: center; font-size: 16px; }
        .side-link:hover, .side-link.active { color: #fff; background: rgba(255,255,255,.09); }
        .side-link.active { box-shadow: inset 3px 0 #ff6a32; }
        .side-link.active .side-icon { color: #ff8150; }
        .side-bottom { margin-top: auto; }
        .side-note { padding: 15px; border: 1px solid rgba(255,255,255,.09); border-radius: 13px; color: #bcb7c3; background: rgba(255,255,255,.04); font-size: 11px; line-height: 1.6; }
        .side-note strong { display: block; margin-bottom: 4px; color: #fff; font-size: 12px; }
        .side-footer { display: flex; align-items: center; gap: 10px; margin-top: 14px; padding: 14px 5px 0; border-top: 1px solid rgba(255,255,255,.1); }
        .admin-profile { min-width: 0; flex: 1; display: flex; align-items: center; gap: 10px; color: inherit; }
        .admin-profile:hover .admin-meta strong { color: #ff9a72; }
        .avatar { width: 36px; height: 36px; display: grid; flex: 0 0 auto; place-items: center; border-radius: 50%; color: #ffe4d7; background: #59321f; font-size: 12px; font-weight: 800; }
        .admin-meta { min-width: 0; flex: 1; }
        .admin-meta strong, .admin-meta small { display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .admin-meta strong { color: #fff; font-size: 12px; }
        .admin-meta small { margin-top: 3px; color: #a9a4b0; font-size: 10px; }
        .logout { color: #a9a4b0; font-size: 10px; font-weight: 700; white-space: nowrap; }
        .logout:hover { color: #ff8150; }

        .main { min-width: 0; }
        .topbar { height: 72px; display: flex; align-items: center; justify-content: space-between; gap: 20px; padding: 0 38px; border-bottom: 1px solid var(--line); background: rgba(255,255,255,.86); }
        .crumb { color: var(--muted); font-size: 12px; }
        .crumb strong { color: var(--ink); }
        .top-actions { display: flex; align-items: center; gap: 12px; }
        .live { display: inline-flex; align-items: center; gap: 7px; color: #666170; font-size: 11px; font-weight: 600; }
        .live-dot { width: 7px; height: 7px; border-radius: 50%; background: #29a66d; box-shadow: 0 0 0 4px #e6f5ed; }
        .view-site { padding: 9px 13px; border: 1px solid var(--line); border-radius: 9px; color: #403b48; background: #fff; font-size: 11px; font-weight: 700; transition: .2s; }
        .view-site:hover { border-color: #ffc9ad; color: var(--pri); }
        .content { width: min(1440px, 100%); margin: auto; padding: 34px 38px 52px; }
        .welcome { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; margin-bottom: 25px; animation: rise .5s both; }
        .eyebrow { color: var(--pri); font-size: 10px; font-weight: 800; letter-spacing: 1.5px; text-transform: uppercase; }
        .welcome h1 { margin: 8px 0 6px; font-size: clamp(26px, 3vw, 36px); letter-spacing: -1.3px; }
        .welcome p { margin: 0; color: var(--muted); font-size: 13px; }
        .welcome-mark { display: flex; align-items: center; gap: 10px; padding: 10px 13px; border: 1px solid #f5e4d7; border-radius: 12px; color: #7e4c2b; background: #fff8f2; font-size: 11px; font-weight: 700; white-space: nowrap; }
        .welcome-mark span { font-size: 17px; }
        .metrics { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px; }
        .metric { min-width: 0; padding: 18px; border: 1px solid var(--line); border-radius: 16px; background: #fff; box-shadow: 0 8px 24px rgba(25,20,35,.025); animation: rise .55s both; }
        .metric:nth-child(2) { animation-delay: .06s; }
        .metric:nth-child(3) { animation-delay: .12s; }
        .metric:nth-child(4) { animation-delay: .18s; }
        .metric-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; color: var(--muted); font-size: 11px; font-weight: 600; }
        .metric-icon { width: 34px; height: 34px; display: grid; place-items: center; border-radius: 11px; color: var(--pri); background: var(--pri-soft); font-size: 16px; }
        .metric:nth-child(2) .metric-icon { color: #4a65bf; background: #eef1ff; }
        .metric:nth-child(3) .metric-icon { color: #148252; background: #e8f6ee; }
        .metric:nth-child(4) .metric-icon { color: #a86e13; background: #fff5df; }
        .metric-value { display: block; margin-top: 13px; font: 800 clamp(22px, 2.4vw, 30px)/1 "Bricolage Grotesque", sans-serif; letter-spacing: -.8px; overflow-wrap: anywhere; }
        .metric-foot { display: flex; align-items: center; gap: 6px; margin-top: 9px; color: var(--muted); font-size: 10px; }
        .metric-foot b { color: var(--green); font-weight: 700; }

        .overview-grid { display: grid; grid-template-columns: minmax(0, 1.7fr) minmax(255px, .9fr); gap: 17px; margin-top: 18px; }
        .panel { min-width: 0; border: 1px solid var(--line); border-radius: 16px; background: #fff; box-shadow: 0 8px 24px rgba(25,20,35,.025); }
        .panel-head { display: flex; align-items: center; justify-content: space-between; gap: 15px; padding: 18px 20px; border-bottom: 1px solid var(--line); }
        .panel-head h2 { margin: 0; font-size: 17px; letter-spacing: -.35px; }
        .panel-head p { margin: 4px 0 0; color: var(--muted); font-size: 11px; }
        .panel-link { color: var(--pri); font-size: 11px; font-weight: 700; white-space: nowrap; }
        .table-scroll { overflow-x: auto; }
        .orders-table { width: 100%; min-width: 620px; border-collapse: collapse; text-align: left; }
        .orders-table th { padding: 12px 16px; color: #928d99; background: #fcfbfd; font-size: 9px; font-weight: 700; letter-spacing: .6px; text-transform: uppercase; }
        .orders-table td { padding: 14px 16px; border-top: 1px solid #f1eff3; color: #4b4653; font-size: 11px; }
        .orders-table tbody tr:hover { background: #fffaf7; }
        .order-id { color: var(--ink); font-weight: 800; }
        .buyer { display: flex; align-items: center; gap: 8px; min-width: 120px; }
        .buyer-mark { width: 27px; height: 27px; display: grid; flex: 0 0 auto; place-items: center; border-radius: 9px; color: #6540a0; background: #f0ebfb; font-size: 9px; font-weight: 800; }
        .buyer-name { max-width: 135px; overflow: hidden; color: var(--ink); font-size: 11px; font-weight: 700; text-overflow: ellipsis; white-space: nowrap; }
        .restaurant-name { max-width: 135px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .status { display: inline-flex; align-items: center; gap: 5px; padding: 5px 8px; border-radius: 20px; font-size: 9px; font-weight: 700; white-space: nowrap; }
        .status::before { width: 5px; height: 5px; border-radius: 50%; background: currentColor; content: ""; }
        .status.progress { color: #9c6710; background: #fff5dd; }
        .status.delivered { color: #138251; background: #e8f6ee; }
        .status.cancelled { color: #bd4d4d; background: #fff0ef; }
        .status.default { color: #6d6874; background: #f1f0f3; }
        .amount { color: var(--ink); font-weight: 800; white-space: nowrap; }
        .empty-row { padding: 38px 15px !important; color: var(--muted) !important; text-align: center; }
        .status-form { display: flex; align-items: center; gap: 5px; }
        .status-form select, .form-control { min-width: 0; padding: 8px 9px; border: 1px solid var(--line); border-radius: 8px; color: #393440; background: #fff; font: 11px "DM Sans", sans-serif; }
        .small-button, .primary-button, .danger-button, .quiet-button { display: inline-flex; align-items: center; justify-content: center; gap: 6px; border: 0; border-radius: 8px; cursor: pointer; font-size: 10px; font-weight: 700; transition: .2s; }
        .small-button { padding: 8px 9px; color: #fff; background: var(--ink); }
        .small-button:hover { background: var(--pri); }
        .primary-button { padding: 10px 14px; color: #fff; background: var(--pri); }
        .primary-button:hover { background: #e64900; transform: translateY(-1px); }
        .quiet-button { padding: 8px 10px; border: 1px solid var(--line); color: #504b57; background: #fff; }
        .quiet-button:hover { border-color: #ffc9ad; color: var(--pri); }
        .danger-button { padding: 8px 10px; color: #ad3f3f; background: #fff0ef; }
        .danger-button:hover { color: #fff; background: #c74646; }
        .notice { margin-bottom: 18px; padding: 12px 15px; border: 1px solid #ccebd9; border-radius: 11px; color: #176b43; background: #effaf3; font-size: 12px; font-weight: 600; }
        .management { margin-top: 20px; }
        .management-head { display: flex; align-items: center; justify-content: space-between; gap: 15px; padding: 19px 20px; border-bottom: 1px solid var(--line); }
        .management-head h2 { margin: 0; font-size: 18px; }
        .management-head p { margin: 4px 0 0; color: var(--muted); font-size: 11px; }
        .management-list { padding: 2px 20px; }
        .manage-item { padding: 14px 0; border-bottom: 1px solid #f1eff3; }
        .manage-item:last-child { border-bottom: 0; }
        .manage-summary { display: flex; align-items: center; gap: 12px; list-style: none; }
        .manage-summary::-webkit-details-marker { display: none; }
        .manage-main { min-width: 0; flex: 1; }
        .manage-main strong, .manage-main small { display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .manage-main strong { font-size: 12px; }
        .manage-main small { margin-top: 4px; color: var(--muted); font-size: 10px; }
        .manage-actions { display: flex; align-items: center; gap: 7px; }
        .manage-actions details { position: relative; }
        .manage-actions details[open] .manage-edit { position: absolute; top: calc(100% + 6px); right: 0; z-index: 20; width: min(460px, calc(100vw - 50px)); box-shadow: 0 16px 38px rgba(23,18,31,.16); }
        .manage-edit { margin-top: 14px; padding: 16px; border: 1px solid var(--line); border-radius: 12px; background: #fcfbfd; }
        .form-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
        .form-field { display: grid; gap: 5px; min-width: 0; }
        .form-field.wide { grid-column: 1 / -1; }
        .form-field label { color: #66616d; font-size: 10px; font-weight: 700; }
        .form-control { width: 100%; padding: 10px 11px; font-size: 12px; }
        .form-control:focus { border-color: var(--pri); outline: 0; box-shadow: 0 0 0 3px rgba(255,82,0,.1); }
        textarea.form-control { min-height: 68px; resize: vertical; }
        .form-check { display: inline-flex; align-items: center; gap: 7px; color: #504b57; font-size: 11px; font-weight: 600; }
        .form-check input { accent-color: var(--pri); }
        .form-end { display: flex; justify-content: space-between; align-items: center; gap: 12px; margin-top: 12px; }
        .form-hint { color: var(--muted); font-size: 10px; }
        .add-details { margin: 16px 20px; border: 1px dashed #ffc4a5; border-radius: 12px; background: #fffaf7; }
        .add-details summary { padding: 13px 15px; color: var(--pri); cursor: pointer; font-size: 11px; font-weight: 800; list-style: none; }
        .add-details summary::-webkit-details-marker { display: none; }
        .add-details summary::before { content: "+ "; font-size: 15px; }
        .add-details[open] summary { border-bottom: 1px solid #ffe6d9; }
        .add-details .manage-edit { margin: 0; border: 0; background: transparent; }
        .table-action-cell { min-width: 170px; }
        .empty-management { padding: 24px; color: var(--muted); font-size: 12px; text-align: center; }

        .side-panels { display: grid; align-content: start; gap: 17px; }
        .attention { padding: 18px; }
        .attention-top { display: flex; justify-content: space-between; gap: 12px; }
        .attention h2 { margin: 0; font-size: 16px; }
        .attention p { margin: 5px 0 0; color: var(--muted); font-size: 11px; line-height: 1.5; }
        .attention-count { width: 40px; height: 40px; display: grid; flex: 0 0 auto; place-items: center; border-radius: 13px; color: #a2650b; background: #fff3d8; font: 800 17px "Bricolage Grotesque", sans-serif; }
        .attention-bar { height: 7px; margin-top: 17px; overflow: hidden; border-radius: 10px; background: #f0eef2; }
        .attention-bar span { display: block; width: <%= orderCount == 0 ? 0 : Math.min(100, (activeOrderCount * 100) / Math.max(1, orderCount)) %>%; height: 100%; border-radius: inherit; background: linear-gradient(90deg, #ffad45, #ff6c30); }
        .attention-foot { display: flex; justify-content: space-between; margin-top: 8px; color: var(--muted); font-size: 9px; }
        .catalog-list { padding: 2px 18px 8px; }
        .catalog-row { display: flex; align-items: center; gap: 10px; padding: 12px 0; border-bottom: 1px solid #f1eff3; }
        .catalog-row:last-child { border-bottom: 0; }
        .restaurant-avatar { width: 34px; height: 34px; display: grid; flex: 0 0 auto; place-items: center; border-radius: 11px; color: #d65b2b; background: #fff0e8; font-size: 14px; }
        .catalog-meta { min-width: 0; flex: 1; }
        .catalog-meta strong, .catalog-meta small { display: block; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .catalog-meta strong { color: var(--ink); font-size: 11px; }
        .catalog-meta small { margin-top: 3px; color: var(--muted); font-size: 9px; }
        .catalog-state { color: #168253; font-size: 9px; font-weight: 700; white-space: nowrap; }
        .catalog-state.off { color: #9b6271; }
        .catalog-empty { padding: 18px 0; color: var(--muted); font-size: 11px; }
        .catalog-foot { display: flex; justify-content: space-between; gap: 8px; padding: 12px 18px 15px; border-top: 1px solid var(--line); color: var(--muted); font-size: 10px; }
        .catalog-foot b { color: var(--ink); }
        .footer { margin-top: 18px; color: #9a95a0; font-size: 10px; text-align: center; }
        @keyframes rise { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: none; } }

        @media (max-width: 1100px) {
            .app { grid-template-columns: 218px minmax(0, 1fr); }
            .topbar { padding: 0 25px; }
            .content { padding: 28px 25px 42px; }
            .metrics { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .overview-grid { grid-template-columns: 1fr; }
            .side-panels { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }
        @media (max-width: 700px) {
            .app { display: block; }
            .sidebar { position: static; width: 100%; height: auto; padding: 12px 16px; }
            .brand { padding: 0; }
            .brand-icon { width: 34px; height: 34px; }
            .brand-name { font-size: 20px; }
            .workspace-label, .side-note, .side-footer { display: none; }
            .side-nav { display: flex; gap: 5px; margin: 12px 0 0; overflow-x: auto; }
            .side-link { flex: 0 0 auto; padding: 8px 10px; font-size: 10px; }
            .side-link .side-icon { width: auto; }
            .topbar { height: 54px; padding: 0 17px; }
            .content { padding: 24px 17px 36px; }
            .welcome { align-items: flex-start; }
            .welcome-mark { display: none; }
            .side-panels { grid-template-columns: 1fr; }
            .manage-summary { flex-wrap: wrap; }
            .manage-actions { width: 100%; justify-content: flex-end; }
            .form-grid { grid-template-columns: 1fr; }
            .form-field.wide { grid-column: auto; }
        }
        @media (max-width: 440px) {
            .metrics { gap: 10px; }
            .metric { padding: 14px; }
            .metric-head { align-items: flex-start; font-size: 10px; }
            .metric-value { font-size: 23px; }
            .metric-foot { font-size: 9px; }
            .panel-head { padding: 15px; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { scroll-behavior: auto !important; animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
        }
    </style>
</head>
<body>
<div class="app">
    <aside class="sidebar">
        <a class="brand" href="<%= contextPath %>/admin" aria-label="QuickBite admin dashboard">
            <span class="brand-icon" aria-hidden="true">Q</span>
            <span class="brand-name">Quick<span>Bite</span></span>
        </a>
        <div class="workspace-label">Workspace</div>
        <nav class="side-nav" aria-label="Admin navigation">
            <a class="side-link active" href="#overview"><span class="side-icon">&#9638;</span>Overview</a>
            <a class="side-link" href="#orders"><span class="side-icon">&#9776;</span>Orders</a>
            <a class="side-link" href="#restaurant-management"><span class="side-icon">&#127869;</span>Restaurants</a>
            <a class="side-link" href="#menu-management"><span class="side-icon">&#9783;</span>Menu items</a>
            <a class="side-link" href="<%= contextPath %>/profile.jsp"><span class="side-icon">&#9786;</span>My profile</a>
        </nav>
        <div class="side-bottom">
            <div class="side-note">
                <strong>Admin overview</strong>
                Review live order activity and your current QuickBite catalog at a glance.
            </div>
            <div class="side-footer">
                <a class="admin-profile" href="<%= contextPath %>/admin" aria-label="Return to admin dashboard">
                    <span class="avatar"><%= esc(initials(adminUser.getName())) %></span>
                    <span class="admin-meta">
                        <strong><%= esc(adminUser.getName()) %></strong>
                        <small>Administrator</small>
                    </span>
                </a>
                <a class="logout" href="<%= contextPath %>/logout" aria-label="Log out" title="Log out">Log out</a>
            </div>
        </div>
    </aside>

    <main class="main">
        <header class="topbar">
            <div class="crumb">QuickBite <span aria-hidden="true">/</span> <strong>Admin overview</strong></div>
            <div class="top-actions">
                <span class="live"><span class="live-dot"></span> Dashboard active</span>
                <a class="view-site" href="<%= contextPath %>/restaurant">View storefront &rarr;</a>
            </div>
        </header>

        <div class="content" id="overview">
            <% if (notice != null && !notice.trim().isEmpty()) { %>
                <div class="notice" role="status"><%= esc(notice) %></div>
            <% } %>
            <section class="welcome">
                <div>
                    <span class="eyebrow">Admin dashboard</span>
                    <h1>Welcome back, <%= esc(adminUser.getName()) %></h1>
                    <p>Here’s what’s happening across your QuickBite platform.</p>
                </div>
                <div class="welcome-mark"><span>&#10022;</span> Operations at a glance</div>
            </section>

            <section class="metrics" aria-label="Platform metrics">
                <article class="metric">
                    <div class="metric-head">Recorded order value <span class="metric-icon">&#8377;</span></div>
                    <strong class="metric-value"><%= money(orderValue) %></strong>
                    <div class="metric-foot"><b><%= orderCount %></b> orders recorded</div>
                </article>
                <article class="metric">
                    <div class="metric-head">Total orders <span class="metric-icon">&#9776;</span></div>
                    <strong class="metric-value"><%= orderCount %></strong>
                    <div class="metric-foot"><b><%= activeOrderCount %></b> currently in progress</div>
                </article>
                <article class="metric">
                    <div class="metric-head">Active restaurants <span class="metric-icon">&#127860;</span></div>
                    <strong class="metric-value"><%= activeRestaurantCount %></strong>
                    <div class="metric-foot"><b><%= restaurantCount %></b> restaurants in catalog</div>
                </article>
                <article class="metric">
                    <div class="metric-head">Customers <span class="metric-icon">&#9786;</span></div>
                    <strong class="metric-value"><%= customerCount %></strong>
                    <div class="metric-foot"><b><%= availableMenuItemCount %></b> of <%= menuItemCount %> menu items available</div>
                </article>
            </section>

            <div class="overview-grid">
                <section class="panel" id="orders">
                    <div class="panel-head">
                        <div>
                            <h2>Order management</h2>
                            <p>Review and update order statuses</p>
                        </div>
                        <span class="panel-link"><%= orderCount %> total</span>
                    </div>
                    <div class="table-scroll">
                        <table class="orders-table">
                            <thead>
                            <tr>
                                <th>Order</th>
                                <th>Customer</th>
                                <th>Restaurant</th>
                                <th>Status</th>
                                <th>Total / update</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% if (orders == null || orders.isEmpty()) { %>
                                <tr><td class="empty-row" colspan="5">No orders have been placed yet.</td></tr>
                            <% } else { %>
                                <% for (Order order : orders) {
                                    User buyer = usersById.get(order.getUserId());
                                    Restaurant restaurant = restaurantsById.get(order.getRestaurantId());
                                    String buyerName = buyer == null ? "Customer #" + order.getUserId() : buyer.getName();
                                    String restaurantName = restaurant == null ? "Restaurant #" + order.getRestaurantId() : restaurant.getName();
                                    Status status = order.getStatus();
                                    String statusText = status == null ? "Unknown" : status.name().replace('_', ' ');
                                %>
                                    <tr>
                                        <td><span class="order-id">#<%= order.getId() %></span><br><span style="color:#9993a0;font-size:9px"><%= esc(orderDate(order.getOrderDate())) %></span></td>
                                        <td><span class="buyer"><span class="buyer-mark"><%= esc(initials(buyerName)) %></span><span class="buyer-name"><%= esc(buyerName) %></span></span></td>
                                        <td><span class="restaurant-name"><%= esc(restaurantName) %></span></td>
                                        <td><span class="status <%= statusClass(status) %>"><%= esc(statusText) %></span></td>
                                        <td class="table-action-cell">
                                            <span class="amount"><%= money(order.getTotalAmount()) %></span>
                                            <form class="status-form" method="post" action="<%= contextPath %>/admin">
                                                <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                                <input type="hidden" name="entity" value="orders">
                                                <input type="hidden" name="action" value="status">
                                                <input type="hidden" name="orderId" value="<%= order.getId() %>">
                                                <select name="status" aria-label="New status for order <%= order.getId() %>">
                                                    <% for (Status option : statuses) { %>
                                                        <option value="<%= option.name() %>" <%= option == status ? "selected" : "" %>><%= option.name().replace('_', ' ') %></option>
                                                    <% } %>
                                                </select>
                                                <button class="small-button" type="submit">Save</button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </section>

                <div class="side-panels">
                    <section class="panel attention">
                        <div class="attention-top">
                            <div>
                                <h2>Orders in progress</h2>
                                <p>Orders not yet delivered, cancelled, or failed.</p>
                            </div>
                            <span class="attention-count"><%= activeOrderCount %></span>
                        </div>
                        <div class="attention-bar" aria-hidden="true"><span></span></div>
                        <div class="attention-foot"><span>Current order queue</span><span><%= activeOrderCount %> / <%= orderCount %></span></div>
                    </section>

                    <section class="panel" id="catalog">
                        <div class="panel-head">
                            <div>
                                <h2>Restaurant catalog</h2>
                                <p>Availability snapshot</p>
                            </div>
                            <span class="panel-link"><%= activeRestaurantCount %> active</span>
                        </div>
                        <div class="catalog-list">
                            <% if (restaurants == null || restaurants.isEmpty()) { %>
                                <div class="catalog-empty">No restaurants in the catalog yet.</div>
                            <% } else {
                                int shownRestaurants = Math.min(5, restaurants.size());
                                for (int i = 0; i < shownRestaurants; i++) {
                                    Restaurant restaurant = restaurants.get(i);
                            %>
                                <div class="catalog-row">
                                    <span class="restaurant-avatar">&#127860;</span>
                                    <span class="catalog-meta">
                                        <strong><%= esc(restaurant.getName()) %></strong>
                                        <small><%= esc(restaurant.getCuisineType()) %> &middot; &#9733; <%= String.format(Locale.ROOT, "%.1f", restaurant.getRating()) %></small>
                                    </span>
                                    <span class="catalog-state <%= restaurant.isActive() ? "" : "off" %>"><%= restaurant.isActive() ? "Active" : "Paused" %></span>
                                </div>
                            <% } } %>
                        </div>
                        <div class="catalog-foot">
                            <span><b><%= menuItemCount %></b> menu items</span>
                            <span><b><%= availableMenuItemCount %></b> available</span>
                        </div>
                    </section>
                </div>
            </div>

            <section class="panel management" id="restaurant-management">
                <div class="management-head">
                    <div>
                        <h2>Manage restaurants</h2>
                        <p>Edit restaurant details, availability, and catalog entries.</p>
                    </div>
                    <span class="panel-link"><%= restaurantCount %> restaurants</span>
                </div>
                <details class="add-details">
                    <summary>Add a restaurant</summary>
                    <form class="manage-edit" method="post" action="<%= contextPath %>/admin">
                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                        <input type="hidden" name="entity" value="restaurants">
                        <input type="hidden" name="action" value="save">
                        <div class="form-grid">
                            <div class="form-field"><label for="newRestaurantName">Name</label><input class="form-control" id="newRestaurantName" name="name" maxlength="100" required></div>
                            <div class="form-field"><label for="newCuisine">Cuisine</label><input class="form-control" id="newCuisine" name="cuisineType" maxlength="100" required></div>
                            <div class="form-field wide"><label for="newRestaurantAddress">Address</label><input class="form-control" id="newRestaurantAddress" name="address" maxlength="255" required></div>
                            <div class="form-field"><label for="newRestaurantRating">Rating</label><input class="form-control" id="newRestaurantRating" name="rating" type="number" min="0" max="5" step="0.1" value="0" required></div>
                            <div class="form-field"><label for="newRestaurantImage">Image path or URL (optional)</label><input class="form-control" id="newRestaurantImage" name="imagePath" maxlength="500"></div>
                        </div>
                        <div class="form-end"><span class="form-hint">New restaurants are created active.</span><button class="primary-button" type="submit">Add restaurant</button></div>
                    </form>
                </details>
                <div class="management-list">
                    <% if (restaurants == null || restaurants.isEmpty()) { %>
                        <div class="empty-management">No restaurants yet. Add one above.</div>
                    <% } else { for (Restaurant restaurant : restaurants) { %>
                        <div class="manage-item">
                            <div class="manage-summary">
                                <span class="restaurant-avatar">&#127860;</span>
                                <span class="manage-main">
                                    <strong><%= esc(restaurant.getName()) %></strong>
                                    <small><%= esc(restaurant.getCuisineType()) %> &middot; &#9733; <%= String.format(Locale.ROOT, "%.1f", restaurant.getRating()) %> &middot; #<%= restaurant.getId() %></small>
                                </span>
                                <span class="catalog-state <%= restaurant.isActive() ? "" : "off" %>"><%= restaurant.isActive() ? "Active" : "Paused" %></span>
                                <span class="manage-actions">
                                    <details>
                                        <summary class="quiet-button">Edit</summary>
                                        <form class="manage-edit" method="post" action="<%= contextPath %>/admin">
                                            <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                            <input type="hidden" name="entity" value="restaurants">
                                            <input type="hidden" name="action" value="save">
                                            <input type="hidden" name="restaurantId" value="<%= restaurant.getId() %>">
                                            <div class="form-grid">
                                                <div class="form-field"><label for="restaurantName<%= restaurant.getId() %>">Name</label><input class="form-control" id="restaurantName<%= restaurant.getId() %>" name="name" maxlength="100" value="<%= esc(restaurant.getName()) %>" required></div>
                                                <div class="form-field"><label for="restaurantCuisine<%= restaurant.getId() %>">Cuisine</label><input class="form-control" id="restaurantCuisine<%= restaurant.getId() %>" name="cuisineType" maxlength="100" value="<%= esc(restaurant.getCuisineType()) %>" required></div>
                                                <div class="form-field wide"><label for="restaurantAddress<%= restaurant.getId() %>">Address</label><input class="form-control" id="restaurantAddress<%= restaurant.getId() %>" name="address" maxlength="255" value="<%= esc(restaurant.getAddress()) %>" required></div>
                                                <div class="form-field"><label for="restaurantRating<%= restaurant.getId() %>">Rating</label><input class="form-control" id="restaurantRating<%= restaurant.getId() %>" name="rating" type="number" min="0" max="5" step="0.1" value="<%= restaurant.getRating() %>" required></div>
                                                <div class="form-field"><label for="restaurantImage<%= restaurant.getId() %>">Image path or URL</label><input class="form-control" id="restaurantImage<%= restaurant.getId() %>" name="imagePath" maxlength="500" value="<%= esc(restaurant.getImagePath()) %>"></div>
                                            </div>
                                            <div class="form-end"><span class="form-hint">Restaurant #<%= restaurant.getId() %></span><button class="primary-button" type="submit">Save changes</button></div>
                                        </form>
                                    </details>
                                    <form method="post" action="<%= contextPath %>/admin">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="entity" value="restaurants">
                                        <input type="hidden" name="action" value="toggle">
                                        <input type="hidden" name="restaurantId" value="<%= restaurant.getId() %>">
                                        <button class="quiet-button" type="submit"><%= restaurant.isActive() ? "Pause" : "Activate" %></button>
                                    </form>
                                    <form method="post" action="<%= contextPath %>/admin" onsubmit="return confirm('Delete this restaurant? Restaurants with menu items or order history must be kept and paused instead.');">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="entity" value="restaurants">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="restaurantId" value="<%= restaurant.getId() %>">
                                        <button class="danger-button" type="submit">Delete</button>
                                    </form>
                                </span>
                            </div>
                        </div>
                    <% } } %>
                </div>
            </section>

            <section class="panel management" id="menu-management">
                <div class="management-head">
                    <div>
                        <h2>Manage menu items</h2>
                        <p>Add items, edit pricing and details, or change menu availability.</p>
                    </div>
                    <span class="panel-link"><%= menuItemCount %> items</span>
                </div>
                <details class="add-details">
                    <summary>Add a menu item</summary>
                    <% if (restaurants == null || restaurants.isEmpty()) { %>
                        <div class="empty-management">Add a restaurant before creating menu items.</div>
                    <% } else { %>
                        <form class="manage-edit" method="post" action="<%= contextPath %>/admin">
                            <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                            <input type="hidden" name="entity" value="menu">
                            <input type="hidden" name="action" value="save">
                            <div class="form-grid">
                                <div class="form-field"><label for="newMenuRestaurant">Restaurant</label><select class="form-control" id="newMenuRestaurant" name="restaurantId" required><option value="">Select a restaurant</option><% for (Restaurant restaurant : restaurants) { %><option value="<%= restaurant.getId() %>"><%= esc(restaurant.getName()) %></option><% } %></select></div>
                                <div class="form-field"><label for="newMenuName">Item name</label><input class="form-control" id="newMenuName" name="itemName" maxlength="120" required></div>
                                <div class="form-field"><label for="newMenuPrice">Price (₹)</label><input class="form-control" id="newMenuPrice" name="price" type="number" min="0.01" step="0.01" required></div>
                                <div class="form-field"><label for="newMenuImage">Image path or URL (optional)</label><input class="form-control" id="newMenuImage" name="imagePath" maxlength="500"></div>
                                <div class="form-field wide"><label for="newMenuDescription">Description</label><textarea class="form-control" id="newMenuDescription" name="description" maxlength="500"></textarea></div>
                                <div class="form-field wide"><label class="form-check"><input type="checkbox" name="isAvailable" value="true" checked> Available to customers</label></div>
                            </div>
                            <div class="form-end"><span class="form-hint">Changes are saved to the menu catalog.</span><button class="primary-button" type="submit">Add menu item</button></div>
                        </form>
                    <% } %>
                </details>
                <div class="management-list">
                    <% if (menuItems == null || menuItems.isEmpty()) { %>
                        <div class="empty-management">No menu items have been added yet.</div>
                    <% } else { for (Menu menu : menuItems) {
                        Restaurant owner = restaurantsById.get(menu.getRestaurantId());
                        String restaurantName = owner == null ? "Restaurant #" + menu.getRestaurantId() : owner.getName();
                    %>
                        <div class="manage-item">
                            <div class="manage-summary">
                                <span class="restaurant-avatar">&#127869;</span>
                                <span class="manage-main">
                                    <strong><%= esc(menu.getItemName()) %></strong>
                                    <small><%= esc(restaurantName) %> &middot; <%= money(menu.getPrice()) %> &middot; #<%= menu.getId() %></small>
                                </span>
                                <span class="catalog-state <%= menu.isAvailable() ? "" : "off" %>"><%= menu.isAvailable() ? "Available" : "Unavailable" %></span>
                                <span class="manage-actions">
                                    <details>
                                        <summary class="quiet-button">Edit</summary>
                                        <form class="manage-edit" method="post" action="<%= contextPath %>/admin">
                                            <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                            <input type="hidden" name="entity" value="menu">
                                            <input type="hidden" name="action" value="save">
                                            <input type="hidden" name="menuId" value="<%= menu.getId() %>">
                                            <div class="form-grid">
                                                <div class="form-field"><label for="menuRestaurant<%= menu.getId() %>">Restaurant</label><select class="form-control" id="menuRestaurant<%= menu.getId() %>" name="restaurantId" required><% for (Restaurant restaurant : restaurants) { %><option value="<%= restaurant.getId() %>" <%= restaurant.getId() == menu.getRestaurantId() ? "selected" : "" %>><%= esc(restaurant.getName()) %></option><% } %></select></div>
                                                <div class="form-field"><label for="menuName<%= menu.getId() %>">Item name</label><input class="form-control" id="menuName<%= menu.getId() %>" name="itemName" maxlength="120" value="<%= esc(menu.getItemName()) %>" required></div>
                                                <div class="form-field"><label for="menuPrice<%= menu.getId() %>">Price (₹)</label><input class="form-control" id="menuPrice<%= menu.getId() %>" name="price" type="number" min="0.01" step="0.01" value="<%= menu.getPrice() %>" required></div>
                                                <div class="form-field"><label for="menuImage<%= menu.getId() %>">Image path or URL</label><input class="form-control" id="menuImage<%= menu.getId() %>" name="imagePath" maxlength="500" value="<%= esc(menu.getImagePath()) %>"></div>
                                                <div class="form-field wide"><label for="menuDescription<%= menu.getId() %>">Description</label><textarea class="form-control" id="menuDescription<%= menu.getId() %>" name="description" maxlength="500"><%= esc(menu.getDescription()) %></textarea></div>
                                                <div class="form-field wide"><label class="form-check"><input type="checkbox" name="isAvailable" value="true" <%= menu.isAvailable() ? "checked" : "" %>> Available to customers</label></div>
                                            </div>
                                            <div class="form-end"><span class="form-hint">Menu item #<%= menu.getId() %></span><button class="primary-button" type="submit">Save changes</button></div>
                                        </form>
                                    </details>
                                    <form method="post" action="<%= contextPath %>/admin">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="entity" value="menu">
                                        <input type="hidden" name="action" value="toggle">
                                        <input type="hidden" name="menuId" value="<%= menu.getId() %>">
                                        <button class="quiet-button" type="submit"><%= menu.isAvailable() ? "Make unavailable" : "Make available" %></button>
                                    </form>
                                    <form method="post" action="<%= contextPath %>/admin" onsubmit="return confirm('Delete this menu item? Items used in order history must be marked unavailable instead.');">
                                        <input type="hidden" name="csrfToken" value="<%= esc(csrfToken) %>">
                                        <input type="hidden" name="entity" value="menu">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="menuId" value="<%= menu.getId() %>">
                                        <button class="danger-button" type="submit">Delete</button>
                                    </form>
                                </span>
                            </div>
                        </div>
                    <% } } %>
                </div>
            </section>
            <footer class="footer">QuickBite Admin &middot; Overview uses the current application database records.</footer>
        </div>
    </main>
</div>
</body>
</html>
