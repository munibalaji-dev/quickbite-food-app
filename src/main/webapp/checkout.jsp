<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" isELIgnored="true" %>

<%@ page import="com.baluuu.quickbite.models.User" %>
<%@ page import="com.baluuu.quickbite.models.Cart" %>
<%@ page import="com.baluuu.quickbite.models.CartItem" %>
<%@ page import="java.util.HashMap" %>

<%!
    /* Escapes text so user-typed values (name, address) cannot break the page */
    private static String esc(Object o) {
        if (o == null) return "";
        return String.valueOf(o)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    // Logged-in user and cart are both stored in the session.
    User loggedUser = (User) session.getAttribute("loggedUser");
    Cart cart = (Cart) session.getAttribute("cart");
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");

    HashMap<Integer, CartItem> cartItems = (cart == null) ? null : cart.getItems();
    boolean isCartEmpty = cartItems == null || cartItems.isEmpty();

    int totalQuantity = 0;
    double itemTotal = 0;

    if (!isCartEmpty) {
        for (CartItem item : cartItems.values()) {
            totalQuantity += item.getQuantity();
            itemTotal += item.getPrice() * item.getQuantity();
        }
    }

    // Same bill rules as cart.jsp.
    double deliveryFee = itemTotal >= 299 ? 0 : 35;
    double tax = itemTotal * 0.05;
    double grandTotal = itemTotal + deliveryFee + tax;

    String ctx = request.getContextPath();
    String cartUrl = ctx + "/cart.jsp";
    String menuUrl = restaurantId != null ? ctx + "/menu?restaurantId=" + restaurantId : ctx + "/restaurant";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout | QuickBite</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,800&family=DM+Sans:wght@400;500;700&display=swap" rel="stylesheet">

    <style>
        /* ==============================
           GLOBAL STYLES
        ============================== */
        :root {
            --pri: #ff5200;
            --pri-l: #fff1e9;
            --ink: #17121f;
            --mut: #7d7886;
            --bg: #f1eff4;
            --bd: #e6e0ec;
            --green: #198754;
            --red: #d63a2f;
            --gold: #f5a623;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--ink); overflow-x: hidden; }
        h1, h2, h3, .brand-name { font-family: 'Bricolage Grotesque', sans-serif; }
        a { text-decoration: none; color: inherit; }
        button, input, textarea { font-family: inherit; }
        button { cursor: pointer; }
        img { display: block; max-width: 100%; }
        :focus-visible { outline: 3px solid var(--gold); outline-offset: 3px; }
        ::selection { background: var(--pri); color: #fff; }

        @keyframes fadeUp { from { opacity: 0; transform: translateY(26px); } to { opacity: 1; transform: none; } }
        @keyframes slideFade { 0% { opacity: 0; } 8% { opacity: 1; } 33% { opacity: 1; } 41% { opacity: 0; } 100% { opacity: 0; } }
        @keyframes kenburns { 0% { transform: scale(1.02); } 100% { transform: scale(1.2) translate(-2%, -1.5%); } }
        @keyframes bob { 50% { transform: translateY(-12px) rotate(4deg); } }
        @keyframes ride { 0% { left: 0; } 100% { left: calc(100% - 26px); } }
        @keyframes spin { to { transform: rotate(360deg); } }
        @keyframes shake { 20%,60% { transform: translateX(-6px); } 40%,80% { transform: translateX(6px); } }
        @keyframes pulseRing { 0% { box-shadow: 0 0 0 0 rgba(255,82,0,.5); } 100% { box-shadow: 0 0 0 14px rgba(255,82,0,0); } }
        @keyframes foodTicker { to { transform: translateX(-50%); } }
        @keyframes borderFlow { to { background-position: 200% 0; } }

        /* ==============================
           HEADER (same as cart page)
        ============================== */
        .main-header { position: sticky; top: 0; z-index: 1000; background: rgba(255,255,255,.9); backdrop-filter: blur(18px); border-bottom: 1px solid var(--bd); }
        .navbar { max-width: 1350px; margin: auto; min-height: 78px; padding: 0 35px; display: flex; align-items: center; gap: 24px; }
        .brand { display: flex; align-items: center; gap: 11px; flex-shrink: 0; }
        .logo { width: 46px; height: 46px; transition: .4s; filter: drop-shadow(0 8px 14px rgba(255,82,0,.4)); }
        .brand:hover .logo { transform: rotate(-12deg) scale(1.08); }
        .brand-name { font-size: 27px; font-weight: 800; letter-spacing: -1.3px; }
        .brand-name span { color: var(--pri); }
        .food-ticker { flex: 1; min-width: 90px; max-width: 290px; margin-left: 12px; overflow: hidden; mask-image: linear-gradient(90deg, transparent, #000 8%, #000 92%, transparent); }
        .food-ticker-track { display: flex; width: max-content; gap: 8px; animation: foodTicker 28s linear infinite; will-change: transform; }
        .food-ticker img { width: 48px; height: 44px; flex: 0 0 auto; border: 1px solid rgba(255,82,0,.15); border-radius: 11px; object-fit: cover; box-shadow: 0 4px 12px rgba(23,18,31,.12); }
        .nav-menu { display: flex; align-items: center; gap: 24px; margin-left: auto; }
        .nav-item { position: relative; font-size: 14px; font-weight: 700; color: #41434a; white-space: nowrap; transition: .25s; }
        .nav-item::after { content: ""; position: absolute; left: 0; bottom: -6px; width: 0; height: 2px; background: var(--pri); transition: .3s; }
        .nav-item:hover, .nav-item.active { color: var(--pri); }
        .nav-item:hover::after, .nav-item.active::after { width: 100%; }
        .cart-count { background: var(--pri); color: #fff; border-radius: 20px; font-size: 11px; padding: 2px 7px; margin-left: 3px; }
        .signin-button { background: var(--ink); color: #fff; padding: 12px 22px; border-radius: 12px; font-size: 13px; font-weight: 700; transition: .3s; }
        .signin-button:hover { background: var(--pri); transform: translateY(-3px); box-shadow: 0 10px 22px rgba(255,82,0,.3); }

        /* ==============================
           CINEMATIC BANNER + STEPS
        ============================== */
        .banner { position: relative; overflow: hidden; color: #fff; background: #0d0a13; padding: 46px 0 96px; }
        .slide { position: absolute; inset: -4%; background-size: cover; background-position: center; opacity: 0; animation: slideFade 24s infinite, kenburns 24s linear infinite; will-change: transform, opacity; }
        .slide:nth-child(1) { background-image: url('https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=2400&q=85'); }
        .slide:nth-child(2) { background-image: url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85'); animation-delay: 8s; }
        .slide:nth-child(3) { background-image: url('https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=2400&q=85'); animation-delay: 16s; }
        .banner::before { content: ""; position: absolute; inset: 0; z-index: 1; background: linear-gradient(90deg, rgba(13,10,19,.95) 10%, rgba(13,10,19,.6) 65%, rgba(13,10,19,.85)), linear-gradient(0deg, rgba(255,82,0,.25), transparent 50%); }
        .banner-in { position: relative; z-index: 2; max-width: 1180px; margin: auto; padding: 0 28px; animation: fadeUp .9s both; }
        .banner h1 { font-size: clamp(34px, 4.6vw, 58px); letter-spacing: -2px; line-height: 1; font-weight: 800; }
        .banner h1 span { background: linear-gradient(90deg,#ff7a3d,#ffb627); -webkit-background-clip: text; background-clip: text; color: transparent; }
        .steps { display: flex; align-items: center; gap: 12px; margin-top: 26px; flex-wrap: wrap; }
        .step { display: flex; align-items: center; gap: 10px; font-size: 13.5px; font-weight: 700; color: #cfc6dd; }
        .step i { width: 30px; height: 30px; border-radius: 50%; display: grid; place-items: center; font-style: normal; font-size: 13px; background: rgba(255,255,255,.14); border: 1px solid rgba(255,255,255,.3); }
        .step.done i { background: var(--green); border-color: var(--green); color: #fff; }
        .step.now { color: #fff; }
        .step.now i { background: var(--pri); border-color: var(--pri); color: #fff; animation: pulseRing 1.8s infinite; }
        .step-line { width: 46px; height: 2px; background: rgba(255,255,255,.25); border-radius: 2px; }
        .step-line.done { background: var(--green); }

        /* ==============================
           CHECKOUT LAYOUT
        ============================== */
        .checkout { position: relative; z-index: 5; max-width: 1180px; margin: -62px auto 0; padding: 0 28px 90px; display: grid; grid-template-columns: minmax(0, 1fr) 400px; gap: 26px; align-items: start; }
        .col { display: grid; gap: 22px; }
        .panel { background: #fff; border-radius: 28px; box-shadow: 0 24px 60px -24px rgba(23,18,31,.35); padding: 26px; animation: fadeUp .8s both; }
        .col .panel:nth-child(2) { animation-delay: .1s; }
        .col .panel:nth-child(3) { animation-delay: .2s; }
        .col .panel:nth-child(4) { animation-delay: .3s; }

        .sec-head { display: flex; align-items: center; gap: 14px; margin-bottom: 20px; }
        .sec-ico { flex-shrink: 0; width: 48px; height: 48px; border-radius: 15px; background: var(--pri-l); display: grid; place-items: center; font-size: 22px; }
        .sec-head h2 { font-size: 22px; letter-spacing: -.7px; }
        .sec-head small { display: block; color: var(--mut); font-size: 13px; margin-top: 2px; }

        .alert { background: #fdecec; border: 1px solid #f5c2bd; color: var(--red); border-radius: 12px; padding: 12px 16px; font-size: 13.5px; font-weight: 700; margin-bottom: 18px; animation: shake .4s; }

        /* form fields */
        .field { margin-bottom: 16px; }
        .field:last-child { margin-bottom: 0; }
        .field label.l { display: block; font-size: 12.5px; font-weight: 700; margin-bottom: 7px; color: #3c3846; }
        .control { display: flex; align-items: center; background: #fff; border: 1.5px solid var(--bd); border-radius: 14px; transition: .25s; }
        .control:focus-within { border-color: var(--pri); box-shadow: 0 0 0 4px rgba(255,82,0,.13); }
        .control .pre { padding-left: 15px; font-weight: 700; color: #3c3846; }
        .control input, .control textarea { flex: 1; min-width: 0; border: 0; outline: 0; background: none; padding: 14px; font-size: 14.5px; color: var(--ink); resize: none; }
        .control textarea { height: 86px; }
        .field.bad .control { border-color: var(--red); }
        .msg { display: none; color: var(--red); font-size: 12px; margin-top: 6px; }
        .field.bad .msg { display: block; }
        .row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }

        /* delivery time strip */
        .eta { display: flex; align-items: center; gap: 16px; background: linear-gradient(110deg, #fff6ee, #fff); border: 1px solid #ffe1cf; border-radius: 18px; padding: 16px 18px; }
        .eta b { display: block; font-size: 16px; }
        .eta small { color: var(--mut); font-size: 13px; }
        .eta-track { position: relative; flex: 1; height: 6px; border-radius: 6px; background: #f0e6df; min-width: 80px; }
        .eta-track::before { content: ""; position: absolute; left: 0; top: 0; bottom: 0; width: 100%; border-radius: 6px; background: linear-gradient(90deg, var(--pri), #ffb627); opacity: .35; }
        .eta-rider { position: absolute; top: -16px; left: 0; font-size: 22px; animation: ride 4s ease-in-out infinite alternate; }

        /* payment: horizontal method tiles + brand app tiles */
        .methods { display: flex; gap: 10px; overflow-x: auto; padding: 11px 11px 8px 2px; scrollbar-width: none; }
        .methods::-webkit-scrollbar { display: none; }
        .method { position: relative; flex: 0 0 auto; cursor: pointer; }
        .method input { position: absolute; opacity: 0; inset: 0; cursor: pointer; }
        .m-tile { width: 112px; height: 86px; border: 1.5px solid var(--bd); border-radius: 16px; background: #fff; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 7px; font-size: 12.5px; font-weight: 700; color: #3c3846; transition: .3s; text-align: center; }
        .m-ico { height: 28px; display: grid; place-items: center; font-size: 24px; line-height: 1; transition: .3s; }
        .upi-badge { font: italic 800 15px 'Bricolage Grotesque'; letter-spacing: -.5px; color: #1a6b3c; }
        .upi-badge b { color: #f26b1d; }
        .method:hover .m-tile { border-color: #ffb18d; transform: translateY(-2px); }
        .method input:checked + .m-tile { border-color: var(--pri); background: var(--pri-l); color: #c43f00; box-shadow: 0 12px 22px -12px rgba(255,82,0,.6); }
        .method input:checked + .m-tile .m-ico { transform: scale(1.15); }
        .m-tile::after, .app-tile::after { content: "\2713"; position: absolute; top: -7px; right: -7px; width: 22px; height: 22px; border-radius: 50%; background: var(--pri); color: #fff; font-size: 12px; font-weight: 800; display: grid; place-items: center; transform: scale(0); transition: .25s cubic-bezier(.2,1.6,.4,1); box-shadow: 0 4px 10px rgba(255,82,0,.5); }
        .method input:checked + .m-tile::after, .app input:checked + .app-tile::after { transform: scale(1); }
        .method input:focus-visible + .m-tile, .app input:focus-visible + .app-tile { outline: 3px solid var(--gold); outline-offset: 2px; }

        .pay-panel { display: none; margin-top: 18px; padding-top: 18px; border-top: 1.5px dashed #ddd6e6; }
        .pay-panel.show { display: block; animation: fadeUp .35s; }
        .pay-panel h4 { font-size: 14px; margin-bottom: 14px; color: #3c3846; }
        .pay-note { display: flex; gap: 12px; align-items: flex-start; background: #f8f5fb; border-radius: 14px; padding: 14px 16px; font-size: 13.5px; line-height: 1.6; color: #55505f; }
        .pay-note span { font-size: 20px; }
        .nets { display: flex; gap: 8px; margin-top: 12px; flex-wrap: wrap; }
        .nets i { font-style: normal; font-size: 11.5px; font-weight: 700; background: #fff; border: 1px solid var(--bd); border-radius: 20px; padding: 5px 12px; color: #55505f; }

        .apps { display: flex; gap: 14px; flex-wrap: wrap; }
        .app { position: relative; cursor: pointer; }
        .app input { position: absolute; opacity: 0; inset: 0; cursor: pointer; }
        .app-tile { position: relative; width: 104px; border: 1.5px solid var(--bd); border-radius: 18px; background: #fff; padding: 14px 8px 12px; display: flex; flex-direction: column; align-items: center; gap: 9px; font-size: 12.5px; font-weight: 700; color: #3c3846; transition: .3s; }
        .app:hover .app-tile { border-color: #ffb18d; transform: translateY(-3px); box-shadow: 0 14px 24px -14px rgba(23,18,31,.4); }
        .app input:checked + .app-tile { border-color: var(--pri); background: var(--pri-l); box-shadow: 0 14px 26px -12px rgba(255,82,0,.55); }
        .brand-logo { position: relative; width: 52px; height: 52px; border-radius: 15px; overflow: hidden; box-shadow: 0 6px 14px -6px rgba(23,18,31,.35); }
        .brand-logo svg, .brand-logo img { position: absolute; inset: 0; width: 100%; height: 100%; }
        .brand-logo img { object-fit: contain; background: transparent; padding: 4px; }
        .upi-apps { gap: 18px; }
        .upi-apps .app-tile { width: 66px; padding: 0; border: 0; border-radius: 0; background: transparent; box-shadow: none; gap: 7px; font-size: 10.5px; }
        .upi-apps .app:hover .app-tile { transform: none; box-shadow: none; }
        .upi-apps .app input:checked + .app-tile { background: transparent; box-shadow: none; color: var(--ink); }
        .upi-apps .app input:checked + .app-tile .brand-logo { outline: 2px solid var(--pri); outline-offset: 3px; }
        .upi-apps .app-tile::after { top: -4px; right: 7px; width: 16px; height: 16px; font-size: 9px; }
        .brand-logo.phonepe { border-radius: 50%; background: #5f259f; }
        .brand-logo.phonepe img { padding: 8px; }
        .brand-logo.googlepay { border-radius: 50%; background: #fff; }
        .brand-logo.paytm { border-radius: 50%; background: #fff; }
        .bank-logo { width: 52px; height: 52px; border-radius: 50%; display: grid; place-items: center; color: #fff; font: 800 14px 'Bricolage Grotesque'; box-shadow: 0 6px 14px -6px rgba(23,18,31,.35); }
        .pay-panel .msg { margin-top: 12px; }
        .pay-panel.bad .msg { display: block; }

        /* cutlery toggle */
        .toggle { display: flex; align-items: center; gap: 12px; margin-top: 16px; cursor: pointer; user-select: none; font-size: 14.5px; font-weight: 700; }
        .toggle input { position: absolute; opacity: 0; }
        .toggle .box { width: 24px; height: 24px; border: 1.8px solid #b9b1c6; border-radius: 7px; display: grid; place-items: center; background: #fff; transition: .25s; }
        .toggle .box::after { content: "\2713"; color: #fff; font-size: 14px; font-weight: 800; transform: scale(0); transition: .25s cubic-bezier(.2,1.6,.4,1); }
        .toggle input:checked + .box { background: var(--pri); border-color: var(--pri); }
        .toggle input:checked + .box::after { transform: scale(1); }
        .toggle input:focus-visible + .box { outline: 3px solid var(--gold); outline-offset: 2px; }

        /* ---------- Summary ---------- */
        .summary { position: sticky; top: 98px; animation-delay: .15s; }
        .summary h3 { font-size: 22px; letter-spacing: -.6px; margin-bottom: 16px; display: flex; justify-content: space-between; align-items: center; }
        .summary h3 a { font: 700 13px 'DM Sans'; color: var(--pri); }
        .summary h3 a:hover { text-decoration: underline; }
        .sum-items { display: grid; gap: 14px; max-height: 300px; overflow-y: auto; padding-right: 4px; margin-bottom: 14px; scrollbar-width: thin; }
        .sum-item { display: grid; grid-template-columns: 52px minmax(0, 1fr) auto; gap: 12px; align-items: center; }
        .sum-thumb { width: 52px; height: 52px; border-radius: 14px; overflow: hidden; display: grid; place-items: center; font-size: 22px; background: linear-gradient(135deg, #ff7a3d, #ffb627); box-shadow: 0 8px 16px -8px rgba(23,18,31,.4); }
        .sum-thumb img { width: 100%; height: 100%; object-fit: cover; }
        .sum-name { font-size: 14.5px; font-weight: 700; line-height: 1.3; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }
        .sum-qty { font-size: 12.5px; color: var(--mut); margin-top: 2px; }
        .sum-price { font-size: 14.5px; font-weight: 700; }
        .row { display: flex; justify-content: space-between; font-size: 14.5px; color: #4a4653; padding: 8px 0; }
        .row.total { border-top: 1.5px dashed #ddd6e6; margin-top: 10px; padding-top: 16px; font-size: 20px; font-weight: 800; color: var(--ink); font-family: 'Bricolage Grotesque'; }
        .free { color: var(--green); font-weight: 700; }
        .place { position: relative; overflow: hidden; width: 100%; height: 60px; margin-top: 20px; border: 0; border-radius: 17px; background: linear-gradient(135deg, var(--pri), #ff7a3d); color: #fff; font-size: 16.5px; font-weight: 700; display: flex; align-items: center; justify-content: center; gap: 10px; box-shadow: 0 14px 28px -8px rgba(255,82,0,.6); transition: .3s; }
        .place::after { content: ""; position: absolute; top: 0; left: -70%; width: 40%; height: 100%; background: linear-gradient(100deg, transparent, rgba(255,255,255,.4), transparent); transform: skewX(-20deg); transition: left .7s; }
        .place:hover { transform: translateY(-3px); box-shadow: 0 20px 36px -8px rgba(255,82,0,.7); }
        .place:hover::after { left: 130%; }
        .place:disabled { opacity: .85; cursor: wait; transform: none; }
        .spinner { display: none; width: 18px; height: 18px; border: 3px solid rgba(255,255,255,.4); border-top-color: #fff; border-radius: 50%; animation: spin .7s linear infinite; }
        .place.loading .spinner { display: block; }
        .safe { text-align: center; font-size: 12px; color: var(--mut); margin-top: 14px; line-height: 1.6; }

        /* ---------- Guest / empty cards ---------- */
        .state { grid-column: 1 / -1; position: relative; overflow: hidden; min-height: 440px; border-radius: 28px; display: grid; place-items: center; text-align: center; color: #fff; padding: 40px 20px; background: #0d0a13 url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85') center/cover; box-shadow: 0 24px 60px -24px rgba(23,18,31,.5); animation: fadeUp .8s both; }
        .state::before { content: ""; position: absolute; inset: 0; background: radial-gradient(ellipse at center, rgba(13,10,19,.5), rgba(13,10,19,.92) 80%); }
        .state > div { position: relative; max-width: 440px; }
        .state .big { font-size: 70px; display: inline-block; animation: bob 3.5s ease-in-out infinite; }
        .state h2 { font-size: 32px; letter-spacing: -1.2px; margin: 10px 0; }
        .state p { color: #d9d2e4; font-size: 15px; line-height: 1.7; margin-bottom: 24px; }
        .state a { display: inline-block; background: linear-gradient(135deg, var(--pri), #ff7a3d); padding: 16px 32px; border-radius: 15px; font-weight: 700; box-shadow: 0 14px 28px -8px rgba(255,82,0,.6); transition: .3s; }
        .state a:hover { transform: translateY(-3px); }
        .state .sub { display: block; margin-top: 16px; font-size: 13.5px; color: #cfc6dd; }
        .state .sub a { display: inline; background: none; padding: 0; box-shadow: none; color: #ffb627; border-radius: 0; }

        .footer { background: #120e19; color: #85878c; text-align: center; padding: 26px 20px; font-size: 12px; }

        /* ==============================
           RESPONSIVE
        ============================== */
        @media (max-width: 1100px) {
            .navbar { padding: 0 22px; gap: 14px; }
            .nav-menu { gap: 14px; }
            .nav-item { font-size: 12px; }
        }
        @media (max-width: 960px) {
            .checkout { grid-template-columns: 1fr; }
            .summary { position: static; }
        }
        @media (max-width: 760px) {
            .navbar { flex-wrap: wrap; padding: 12px 17px; gap: 12px; }
            .food-ticker { max-width: none; margin-left: 0; }
            .nav-menu { width: 100%; margin-left: 0; justify-content: space-between; padding-top: 12px; border-top: 1px solid #eee; overflow-x: auto; }
            .banner { padding: 38px 0 88px; }
            .banner-in, .checkout { padding-left: 17px; padding-right: 17px; }
            .panel { padding: 20px 18px; }
            .row2 { grid-template-columns: 1fr; }
            .step-line { width: 22px; }
            .step span { display: none; }
            .step.now span { display: inline; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
            .slide:first-child { opacity: 1; }
        }
    </style>
</head>

<body>

    <!-- ==============================
         HEADER
    ============================== -->
    <header class="main-header">
        <nav class="navbar">

            <!-- QuickBite LOGO -->
            <a href="<%= ctx %>/restaurant" class="brand" aria-label="QuickBite home">
                <svg class="logo" viewBox="0 0 48 48" aria-hidden="true">
                    <defs>
                        <linearGradient id="lg" x1="0" y1="0" x2="1" y2="1">
                            <stop offset="0" stop-color="#ff8a3d"/>
                            <stop offset="1" stop-color="#e64000"/>
                        </linearGradient>
                    </defs>
                    <rect width="48" height="48" rx="15" fill="url(#lg)"/>
                    <circle cx="22" cy="22" r="10.5" fill="none" stroke="#fff" stroke-width="4.5"/>
                    <path d="M28 28.5 L37 37.5" stroke="#fff" stroke-width="4.5" stroke-linecap="round"/>
                    <path d="M25 11 L19 23 H25 L22 33 L32 19 H26 Z" fill="#ffd45a" stroke="#e64000" stroke-width="1.2" stroke-linejoin="round" transform="translate(-1 0)"/>
                </svg>
                <div class="brand-name">Quick<span>Bite</span></div>
            </a>

            <!-- FOOD TICKER -->
            <div class="food-ticker" aria-hidden="true">
                <div class="food-ticker-track">
                    <img src="https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1551024506-0bccd828d307?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1551024506-0bccd828d307?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                </div>
            </div>

            <div class="nav-menu">
                <a href="<%= ctx %>/restaurant" class="nav-item">Home</a>
                <a href="offers.jsp" class="nav-item">Offers</a>
                <a href="help.html" class="nav-item">Help</a>

                <a href="<%= cartUrl %>" class="nav-item">Cart<span class="cart-count"><%= totalQuantity %></span></a>

                <% if (loggedUser == null) { %>
                    <a href="login.html" class="signin-button">Sign In</a>
                <% } else { %>
                    <% if (loggedUser.getRole() == com.baluuu.quickbite.models.Role.ADMIN) { %>
                        <a href="<%= ctx %>/admin" class="nav-item">Admin dashboard</a>
                    <% } %>
                    <a href="profile.jsp" class="nav-item">Hi, <%= esc(loggedUser.getName()) %></a>
                    <a href="logout" class="signin-button">Logout</a>
                <% } %>
            </div>

        </nav>
    </header>


    <!-- ==============================
         CINEMATIC BANNER + PROGRESS STEPS
    ============================== -->
    <section class="banner">
        <div class="slide"></div><div class="slide"></div><div class="slide"></div>

        <div class="banner-in">
            <h1>Final step, <span>foodie.</span></h1>

            <div class="steps" aria-label="Order progress">
                <div class="step done"><i>&#10003;</i><span>Cart</span></div>
                <div class="step-line done"></div>
                <div class="step now"><i>2</i><span>Checkout</span></div>
                <div class="step-line"></div>
                <div class="step"><i>3</i><span>Order placed</span></div>
            </div>
        </div>
    </section>


    <!-- ==============================
         CHECKOUT
    ============================== -->
    <% if (loggedUser == null) { %>

        <!-- NOT LOGGED IN -->
        <main class="checkout">
            <section class="state">
                <div>
                    <span class="big">&#128274;</span>
                    <h2>Log in to checkout</h2>
                    <p>Please log in so we know where to deliver your order.</p>
                    <a href="login.html">Login &rarr;</a>
                    <span class="sub">New here? <a href="register.html">Create an account</a></span>
                </div>
            </section>
        </main>

    <% } else if (isCartEmpty) { %>

        <!-- EMPTY CART -->
        <main class="checkout">
            <section class="state">
                <div>
                    <span class="big">&#128722;</span>
                    <h2>Your cart is empty</h2>
                    <p>Add something delicious before you check out.</p>
                    <a href="<%= ctx %>/restaurant">Browse restaurants</a>
                </div>
            </section>
        </main>

    <% } else { %>

        <!-- CHECKOUT FORM: posts to the order servlet (PlaceOrderServlet, to be created) -->
        <form class="checkout" id="checkoutForm" method="post" action="<%= ctx %>/placeorder" novalidate>

            <div class="col">

                <!-- ==============================
                     DELIVERY ADDRESS
                ============================== -->
                <section class="panel">

                    <div class="sec-head">
                        <div class="sec-ico">&#8982;</div>
                        <div>
                            <h2>Delivery address</h2>
                            <small>Delivering to <%= esc(loggedUser.getName()) %></small>
                        </div>
                    </div>

                    <div class="alert" id="errorBox" role="alert" style="display:none"></div>

                    <input type="hidden" id="address" name="address" maxlength="255">

                    <div class="row2">
                        <div class="field" id="f-house">
                            <label class="l" for="house">House / flat / building</label>
                            <div class="control">
                                <input type="text" id="house" name="house" maxlength="50" autocomplete="address-line1" placeholder="e.g. Flat 204" required>
                            </div>
                            <div class="msg">Enter your house, flat, or building.</div>
                        </div>
                        <div class="field" id="f-area">
                            <label class="l" for="area">Street / area</label>
                            <div class="control">
                                <input type="text" id="area" name="area" maxlength="70" autocomplete="address-line2" placeholder="Street or locality" required>
                            </div>
                            <div class="msg">Enter your street or area.</div>
                        </div>
                    </div>

                    <div class="field" id="f-landmark">
                        <label class="l" for="landmark">Landmark <span style="color:var(--mut);font-weight:400">(optional)</span></label>
                        <div class="control">
                            <input type="text" id="landmark" name="landmark" maxlength="40" placeholder="Nearby landmark">
                        </div>
                    </div>

                    <div class="row2">
                        <div class="field" id="f-city">
                            <label class="l" for="city">City</label>
                            <div class="control">
                                <input type="text" id="city" name="city" maxlength="35" autocomplete="address-level2" required>
                            </div>
                            <div class="msg">Enter your city.</div>
                        </div>
                        <div class="field" id="f-state">
                            <label class="l" for="state">State</label>
                            <div class="control">
                                <input type="text" id="state" name="state" maxlength="35" autocomplete="address-level1" required>
                            </div>
                            <div class="msg">Enter your state.</div>
                        </div>
                    </div>

                    <div class="row2">
                        <div class="field" id="f-pincode">
                            <label class="l" for="pincode">PIN code</label>
                            <div class="control">
                                <input type="text" id="pincode" name="pincode" inputmode="numeric" maxlength="6" autocomplete="postal-code" placeholder="6-digit PIN code" required>
                            </div>
                            <div class="msg">Enter a valid 6-digit PIN code.</div>
                        </div>
                        <div class="field" id="f-phone">
                            <label class="l" for="phone">Contact number</label>
                            <div class="control">
                                <span class="pre">+91</span>
                                <input type="tel" id="phone" name="phone" inputmode="numeric" maxlength="10" placeholder="10-digit mobile number" autocomplete="tel-national" required>
                            </div>
                            <div class="msg">Enter a valid 10-digit mobile number.</div>
                        </div>
                    </div>

                </section>


                <!-- ==============================
                     DELIVERY TIME
                ============================== -->
                <section class="panel">

                    <div class="sec-head">
                        <div class="sec-ico">&#9889;</div>
                        <div>
                            <h2>Delivery time</h2>
                            <small>Freshly prepared and delivered fast</small>
                        </div>
                    </div>

                    <div class="eta">
                        <div>
                            <b>30&ndash;35 mins</b>
                            <small>Estimated arrival</small>
                        </div>
                        <div class="eta-track" aria-hidden="true"><span class="eta-rider">&#128757;</span></div>
                    </div>

                </section>


                <!-- ==============================
                     PAYMENT METHOD
                     paymentMethod values match your PaymentMethod enum:
                     UPI, CREDIT_CARD, DEBIT_CARD, NET_BANKING, COD
                ============================== -->
                <section class="panel">

                    <div class="sec-head">
                        <div class="sec-ico">&#128179;</div>
                        <div>
                            <h2>Payment method</h2>
                            <small>Choose how you'd like to pay</small>
                        </div>
                    </div>

                    <!-- METHOD TILES (horizontal) -->
                    <div class="methods" id="methods" role="radiogroup" aria-label="Payment method">

                        <label class="method">
                            <input type="radio" name="paymentMethod" value="UPI">
                            <div class="m-tile"><span class="m-ico"><span class="upi-badge">U<b>P</b>I</span></span>UPI</div>
                        </label>

                        <label class="method">
                            <input type="radio" name="paymentMethod" value="CREDIT_CARD">
                            <div class="m-tile"><span class="m-ico">&#128179;</span>Credit Card</div>
                        </label>

                        <label class="method">
                            <input type="radio" name="paymentMethod" value="DEBIT_CARD">
                            <div class="m-tile"><span class="m-ico">&#128179;</span>Debit Card</div>
                        </label>

                        <label class="method">
                            <input type="radio" name="paymentMethod" value="NET_BANKING">
                            <div class="m-tile"><span class="m-ico">&#127974;</span>Net Banking</div>
                        </label>

                        <label class="method">
                            <input type="radio" name="paymentMethod" value="COD" checked>
                            <div class="m-tile"><span class="m-ico">&#128181;</span>Cash on Delivery</div>
                        </label>

                    </div>


                    <!-- UPI PANEL: choose a compact app icon. -->
                    <div class="pay-panel" id="panel-UPI">
                        <h4>Pay using a UPI app</h4>
                        <div class="apps upi-apps" role="radiogroup" aria-label="Choose a UPI app">

                            <label class="app">
                                <input type="radio" name="upiApp" value="PHONEPE" disabled>
                                <div class="app-tile">
                                    <span class="brand-logo phonepe">
                                        <img src="https://cdn.simpleicons.org/phonepe/FFFFFF" alt="">
                                    </span>
                                    PhonePe
                                </div>
                            </label>

                            <label class="app">
                                <input type="radio" name="upiApp" value="GPAY" disabled>
                                <div class="app-tile">
                                    <span class="brand-logo googlepay">
                                        <img src="https://cdn.simpleicons.org/googlepay/4285F4" alt="">
                                    </span>
                                    Google Pay
                                </div>
                            </label>

                            <label class="app">
                                <input type="radio" name="upiApp" value="PAYTM" disabled>
                                <div class="app-tile">
                                    <span class="brand-logo paytm">
                                        <img src="https://cdn.simpleicons.org/paytm/00BAF2" alt="">
                                    </span>
                                    Paytm
                                </div>
                            </label>

                        </div>
                        <div class="msg">Please choose a UPI app.</div>
                    </div>


                    <!-- CREDIT CARD PANEL -->
                    <div class="pay-panel" id="panel-CREDIT_CARD">
                        <div class="pay-note"><span>&#128274;</span><div>Pay with any credit card. You'll enter your card details on a secure payment page after placing the order.
                            <div class="nets"><i>Visa</i><i>Mastercard</i><i>RuPay</i><i>Amex</i></div></div></div>
                    </div>

                    <!-- DEBIT CARD PANEL -->
                    <div class="pay-panel" id="panel-DEBIT_CARD">
                        <div class="pay-note"><span>&#128274;</span><div>Pay with any debit card. You'll enter your card details on a secure payment page after placing the order.
                            <div class="nets"><i>Visa</i><i>Mastercard</i><i>RuPay</i></div></div></div>
                    </div>


                    <!-- NET BANKING PANEL: pick a bank -->
                    <div class="pay-panel" id="panel-NET_BANKING">
                        <h4>Choose your bank</h4>
                        <div class="apps">

                            <label class="app">
                                <input type="radio" name="bank" value="SBI" disabled>
                                <div class="app-tile"><span class="bank-logo" style="background:#1c6fb5">SBI</span>SBI</div>
                            </label>
                            <label class="app">
                                <input type="radio" name="bank" value="HDFC" disabled>
                                <div class="app-tile"><span class="bank-logo" style="background:#1a3f7a">HDFC</span>HDFC Bank</div>
                            </label>
                            <label class="app">
                                <input type="radio" name="bank" value="ICICI" disabled>
                                <div class="app-tile"><span class="bank-logo" style="background:#e8710a">ICICI</span>ICICI Bank</div>
                            </label>
                            <label class="app">
                                <input type="radio" name="bank" value="AXIS" disabled>
                                <div class="app-tile"><span class="bank-logo" style="background:#97144d">AXIS</span>Axis Bank</div>
                            </label>
                            <label class="app">
                                <input type="radio" name="bank" value="KOTAK" disabled>
                                <div class="app-tile"><span class="bank-logo" style="background:#d6232a">KMB</span>Kotak</div>
                            </label>

                        </div>
                        <div class="msg">Please choose your bank.</div>
                    </div>


                    <!-- COD PANEL -->
                    <div class="pay-panel" id="panel-COD">
                        <div class="pay-note"><span>&#128181;</span><div>Pay in cash (or UPI) to the delivery partner when your food arrives. Please keep the exact amount ready.</div></div>
                    </div>

                </section>


                <!-- ==============================
                     COOKING REQUESTS + CUTLERY
                ============================== -->
                <section class="panel">

                    <div class="sec-head">
                        <div class="sec-ico">&#9998;</div>
                        <div>
                            <h2>Instructions</h2>
                            <small>Optional notes for the kitchen and rider</small>
                        </div>
                    </div>

                    <div class="field">
                        <label class="l" for="cookingRequest">Cooking requests</label>
                        <div class="control">
                            <textarea id="cookingRequest" name="cookingRequest" maxlength="200" placeholder="e.g. Less spicy, no onions, extra crispy..."></textarea>
                        </div>
                    </div>

                    <label class="toggle">
                        <input type="checkbox" name="cutlery" value="true">
                        <span class="box"></span>
                        Cutlery needed
                    </label>

                </section>

            </div>


            <!-- ==============================
                 ORDER SUMMARY
            ============================== -->
            <aside class="panel summary">

                <h3>Order summary <a href="<%= cartUrl %>">Edit cart</a></h3>

                <!-- SUMMARY ITEMS: one row per cart item -->
                <div class="sum-items">

                    <% for (CartItem item : cartItems.values()) {

                        String imagePath = item.getImagePath();
                        String imageUrl = (imagePath == null || imagePath.trim().isEmpty())
                                ? ""
                                : ctx + (imagePath.startsWith("/") ? "" : "/") + imagePath;
                    %>

                        <div class="sum-item">

                            <div class="sum-thumb">
                                &#127869;
                                <% if (!imageUrl.isEmpty()) { %>
                                    <img src="<%= esc(imageUrl) %>" alt="" onerror="this.remove()">
                                <% } %>
                            </div>

                            <div>
                                <div class="sum-name"><%= esc(item.getItemName()) %></div>
                                <div class="sum-qty">Qty <%= item.getQuantity() %></div>
                            </div>

                            <span class="sum-price">&#8377;<%= String.format("%.2f", item.getPrice() * item.getQuantity()) %></span>

                        </div>

                    <% } %>

                </div>

                <div class="row"><span>Item total</span><span>&#8377;<%= String.format("%.2f", itemTotal) %></span></div>

                <div class="row">
                    <span>Delivery fee</span>
                    <span>
                        <% if (deliveryFee == 0) { %>
                            <span class="free">FREE</span>
                        <% } else { %>
                            &#8377;<%= String.format("%.2f", deliveryFee) %>
                        <% } %>
                    </span>
                </div>

                <div class="row"><span>GST &amp; restaurant charges (5%)</span><span>&#8377;<%= String.format("%.2f", tax) %></span></div>

                <div class="row total"><span>To pay</span><span>&#8377;<%= String.format("%.2f", grandTotal) %></span></div>

                <button class="place" id="placeBtn" type="submit">
                    <span class="spinner"></span>
                    <span id="placeText">Place order &rarr;</span>
                </button>

                <p class="safe">
                    &#128274; Safe and secure checkout<br>
                    By placing your order you agree to our <a href="terms.html" style="color:var(--pri);font-weight:700">Terms</a>.
                </p>

            </aside>

        </form>

    <% } %>


    <footer class="footer">&copy; 2026 QuickBite. Made with &hearts; for food lovers.</footer>


    <!-- ==============================
         JAVASCRIPT
    ============================== -->
    <script>

        const form = document.getElementById("checkoutForm");

        if (form) {

            const $ = id => document.getElementById(id);

            // Error message from the server: checkout.jsp?error=...
            const err = new URLSearchParams(location.search).get("error");
            if (err) { $("errorBox").textContent = err; $("errorBox").style.display = "block"; }

            // Numeric delivery fields: digits only
            $("phone").addEventListener("input", e => { e.target.value = e.target.value.replace(/\D/g, ""); });
            $("pincode").addEventListener("input", e => { e.target.value = e.target.value.replace(/\D/g, ""); });

            // Validation rules
            const rules = {
                house:   v => v.trim().length >= 1,
                area:    v => v.trim().length >= 2,
                city:    v => v.trim().length >= 2,
                state:   v => v.trim().length >= 2,
                pincode: v => /^[1-9]\d{5}$/.test(v),
                phone:   v => /^[6-9]\d{9}$/.test(v)
            };

            function check(id) {
                const ok = rules[id]($(id).value);
                $("f-" + id).classList.toggle("bad", !ok);
                return ok;
            }

            Object.keys(rules).forEach(id => {
                $(id).addEventListener("blur", () => check(id));
                $(id).addEventListener("input", () => { if ($("f-" + id).classList.contains("bad")) check(id); });
            });

            // Payment: show the panel of the chosen method and only submit that panel's choice
            function syncPayment() {
                const method = form.querySelector('input[name="paymentMethod"]:checked').value;
                document.querySelectorAll(".pay-panel").forEach(p => {
                    const on = p.id === "panel-" + method;
                    p.classList.toggle("show", on);
                    p.classList.remove("bad");
                    p.querySelectorAll("input").forEach(i => { i.disabled = !on; });
                });
            }
            form.querySelectorAll('input[name="paymentMethod"]').forEach(r => r.addEventListener("change", syncPayment));
            form.addEventListener("change", e => { if (e.target.matches(".pay-panel input")) e.target.closest(".pay-panel").classList.remove("bad"); });
            syncPayment();

            function paymentOk() {
                const method = form.querySelector('input[name="paymentMethod"]:checked').value;
                const need = { UPI: "upiApp", NET_BANKING: "bank" }[method];
                if (!need) return true;
                const ok = !!form.querySelector('input[name="' + need + '"]:checked');
                document.getElementById("panel-" + method).classList.toggle("bad", !ok);
                return ok;
            }

            // Submit
            form.addEventListener("submit", e => {
                const results = Object.keys(rules).map(check);
                const payGood = paymentOk();
                if (results.includes(false) || !payGood) {
                    e.preventDefault();
                    const first = form.querySelector(".field.bad textarea, .field.bad input");
                    if (first) first.focus();
                    else { const p = form.querySelector(".pay-panel.bad"); if (p) p.scrollIntoView({ behavior: "smooth", block: "center" }); }
                    return;
                }
                $("address").value = [
                    $("house").value.trim(),
                    $("area").value.trim(),
                    $("landmark").value.trim(),
                    $("city").value.trim(),
                    $("state").value.trim(),
                    $("pincode").value.trim()
                ].filter(Boolean).join(", ");
                $("placeBtn").disabled = true;
                $("placeBtn").classList.add("loading");
                $("placeText").textContent = "Placing your order...";
            });
        }

    </script>

</body>
</html>
