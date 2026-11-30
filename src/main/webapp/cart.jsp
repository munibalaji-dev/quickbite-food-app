
<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" isELIgnored="true" %>

<%@ page import="com.baluuu.quickbite.models.User" %>
<%@ page import="com.baluuu.quickbite.models.Cart" %>
<%@ page import="com.baluuu.quickbite.models.CartItem" %>
<%@ page import="java.util.HashMap" %>

<%
    // Get the logged-in user from the session.
    User loggedUser = (User) session.getAttribute("loggedUser");

    // Get the Cart object created by CartServlet.
    Cart cart = (Cart) session.getAttribute("cart");

    // Get the restaurant ID stored in the session.
    Integer restaurantId = (Integer) session.getAttribute("restaurantId");

    // Get all CartItems from the Cart.
    HashMap<Integer, CartItem> cartItems = null;

    int totalQuantity = 0;
    double itemTotal = 0;

    if (cart != null) {
        cartItems = cart.getItems();

        if (cartItems != null) {
            for (CartItem item : cartItems.values()) {
                totalQuantity += item.getQuantity();
                itemTotal += item.getPrice() * item.getQuantity();
            }
        }
    }

    // Check whether the cart is empty.
    boolean isCartEmpty = cartItems == null || cartItems.isEmpty();

    // Calculate bill values.
    double deliveryFee = itemTotal >= 299 ? 0 : 35;
    double tax = itemTotal * 0.05;
    double grandTotal = itemTotal + deliveryFee + tax;

    // Free delivery progress.
    double progress = Math.min(100, (itemTotal / 299) * 100);

    // Return to the same restaurant's menu.
    String menuUrl = restaurantId != null
            ? request.getContextPath() + "/menu?restaurantId=" + restaurantId
            : request.getContextPath() + "/restaurant";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Cart | QuickBite</title>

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

        body {
            font-family: 'DM Sans', sans-serif;
            background: var(--bg);
            color: var(--ink);
            overflow-x: hidden;
        }

        h1, h2, h3, .brand-name {
            font-family: 'Bricolage Grotesque', sans-serif;
        }

        a { text-decoration: none; color: inherit; }
        button, input, textarea { font-family: inherit; }
        button { cursor: pointer; }
        img { display: block; max-width: 100%; }

        :focus-visible {
            outline: 3px solid var(--gold);
            outline-offset: 3px;
        }

        ::selection { background: var(--pri); color: #fff; }

        @keyframes fadeUp {
            from { opacity: 0; transform: translateY(26px); }
            to { opacity: 1; transform: none; }
        }

        @keyframes slideFade {
            0% { opacity: 0; }
            8% { opacity: 1; }
            33% { opacity: 1; }
            41% { opacity: 0; }
            100% { opacity: 0; }
        }

        @keyframes kenburns {
            0% { transform: scale(1.02); }
            100% { transform: scale(1.2) translate(-2%, -1.5%); }
        }

        @keyframes bob {
            50% { transform: translateY(-14px) rotate(4deg); }
        }

        @keyframes ride {
            0%,100% { transform: translateX(0); }
            50% { transform: translateX(8px); }
        }

        @keyframes pop {
            0% { transform: scale(.8); opacity: 0; }
            100% { transform: scale(1); opacity: 1; }
        }

        /* ==============================
           HEADER
        ============================== */
        .main-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: rgba(255,255,255,.9);
            backdrop-filter: blur(18px);
            border-bottom: 1px solid var(--bd);
        }

        .navbar {
            max-width: 1350px;
            margin: auto;
            min-height: 78px;
            padding: 0 35px;
            display: flex;
            align-items: center;
            gap: 24px;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 11px;
            flex-shrink: 0;
        }

        .logo {
            width: 46px;
            height: 46px;
            transition: .4s;
            filter: drop-shadow(0 8px 14px rgba(255,82,0,.4));
        }

        .brand:hover .logo {
            transform: rotate(-12deg) scale(1.08);
        }

        .brand-name {
            font-size: 27px;
            font-weight: 800;
            letter-spacing: -1.3px;
        }

        .brand-name span { color: var(--pri); }

        .food-ticker { flex: 1; min-width: 90px; max-width: 290px; margin-left: 12px; overflow: hidden; mask-image: linear-gradient(90deg, transparent, #000 8%, #000 92%, transparent); }
        .food-ticker-track { display: flex; width: max-content; gap: 8px; animation: foodTicker 28s linear infinite; will-change: transform; }
        .food-ticker:hover .food-ticker-track { animation-play-state: paused; }
        .food-ticker img { width: 48px; height: 44px; flex: 0 0 auto; border: 1px solid rgba(255,82,0,.15); border-radius: 11px; object-fit: cover; box-shadow: 0 4px 12px rgba(23,18,31,.12); }
        @keyframes foodTicker { to { transform: translateX(-50%); } }

        .nav-menu {
            display: flex;
            align-items: center;
            gap: 24px;
            margin-left: auto;
        }

        .nav-item {
            position: relative;
            font-size: 14px;
            font-weight: 700;
            color: #41434a;
            white-space: nowrap;
            transition: .25s;
        }

        .nav-item::after {
            content: "";
            position: absolute;
            left: 0;
            bottom: -6px;
            width: 0;
            height: 2px;
            background: var(--pri);
            transition: .3s;
        }

        .nav-item:hover,
        .nav-item.active { color: var(--pri); }

        .nav-item:hover::after,
        .nav-item.active::after { width: 100%; }

        .cart-count {
            background: var(--pri);
            color: #fff;
            border-radius: 20px;
            font-size: 11px;
            padding: 2px 7px;
            margin-left: 3px;
        }

        .signin-button {
            background: var(--ink);
            color: #fff;
            padding: 12px 22px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 700;
            transition: .3s;
        }

        .signin-button:hover {
            background: var(--pri);
            transform: translateY(-3px);
            box-shadow: 0 10px 22px rgba(255,82,0,.3);
        }

        /* ==============================
           CINEMATIC BANNER
        ============================== */
        .banner {
            position: relative;
            overflow: hidden;
            color: #fff;
            background: #0d0a13;
            padding: 54px 0 100px;
        }

        .slide {
            position: absolute;
            inset: -4%;
            background-size: cover;
            background-position: center;
            opacity: 0;
            animation: slideFade 24s infinite, kenburns 24s linear infinite;
            will-change: transform, opacity;
        }

        .slide:nth-child(1) {
            background-image: url('https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=2400&q=85');
        }

        .slide:nth-child(2) {
            background-image: url('https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=2400&q=85');
            animation-delay: 8s;
        }

        .slide:nth-child(3) {
            background-image: url('https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=2400&q=85');
            animation-delay: 16s;
        }

        .banner::before {
            content: "";
            position: absolute;
            inset: 0;
            z-index: 1;
            background:
                linear-gradient(90deg, rgba(13,10,19,.95) 10%, rgba(13,10,19,.6) 65%, rgba(13,10,19,.85)),
                linear-gradient(0deg, rgba(255,82,0,.25), transparent 50%);
        }

        .banner-in {
            position: relative;
            z-index: 2;
            max-width: 1180px;
            margin: auto;
            padding: 0 28px;
            animation: fadeUp .9s both;
        }

        .banner h1 {
            font-size: clamp(36px, 5vw, 66px);
            letter-spacing: -2.2px;
            line-height: 1;
            font-weight: 800;
        }

        .banner h1 span {
            background: linear-gradient(90deg,#ff7a3d,#ffb627);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }

        .banner p {
            margin-top: 14px;
            color: #ddd5e8;
            font-size: 15.5px;
        }

        /* ==============================
           CART LAYOUT
        ============================== */
        .cart-page {
            position: relative;
            z-index: 5;
            max-width: 1180px;
            margin: -64px auto 0;
            padding: 0 28px 90px;
            display: grid;
            grid-template-columns: minmax(0, 1fr) 390px;
            gap: 26px;
            align-items: start;
        }

        .panel {
            background: #fff;
            border-radius: 28px;
            box-shadow: 0 24px 60px -24px rgba(23,18,31,.35);
            animation: fadeUp .8s both;
        }

        /* ---------- Items card ---------- */
        .items-card { padding: 22px 26px 26px; }

        .cart-top {
            display: flex;
            align-items: center;
            gap: 14px;
            padding-bottom: 16px;
            border-bottom: 1px dashed #ddd6e6;
            margin-bottom: 6px;
        }

        .back-arrow {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            display: grid;
            place-items: center;
            border: 1.5px solid var(--bd);
            font-size: 20px;
            transition: .3s;
        }

        .back-arrow:hover {
            background: var(--pri);
            border-color: var(--pri);
            color: #fff;
            transform: translateX(-4px);
        }

        .cart-top h2 {
            font-size: 24px;
            letter-spacing: -.8px;
        }

        .cart-top small {
            display: block;
            color: var(--mut);
            font-size: 13px;
            margin-top: 2px;
        }

        /* ---------- Free delivery progress ---------- */
        .free-bar {
            margin: 16px 0 8px;
            background: linear-gradient(110deg, #fff6ee, #fff);
            border: 1px solid #ffe1cf;
            border-radius: 18px;
            padding: 14px 18px;
        }

        .free-bar p {
            font-size: 13.5px;
            font-weight: 700;
            margin-bottom: 14px;
        }

        .free-bar p b { color: var(--pri); }

        .track {
            position: relative;
            height: 7px;
            border-radius: 7px;
            background: #f0e6df;
        }

        .track-fill {
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            border-radius: 7px;
            background: linear-gradient(90deg, var(--pri), #ffb627);
            transition: width .8s cubic-bezier(.2,.9,.2,1);
        }

        .rider {
            position: absolute;
            top: -17px;
            font-size: 22px;
            transition: left .8s cubic-bezier(.2,.9,.2,1);
            animation: ride .8s ease-in-out infinite;
        }

        .free-bar.done .track-fill { background: var(--green); }

        /* ---------- Item rows ---------- */
        .item {
            display: grid;
            grid-template-columns: 64px minmax(0, 1fr) auto;
            gap: 16px;
            align-items: center;
            padding: 20px 0;
            border-bottom: 1px solid #f0ecf4;
            animation: pop .45s both;
            transition: .4s;
        }

        .thumb {
            width: 64px;
            height: 64px;
            border-radius: 16px;
            overflow: hidden;
            display: grid;
            place-items: center;
            font-size: 28px;
            background: linear-gradient(135deg, #ff7a3d, #ffb627);
            box-shadow: 0 10px 20px -8px rgba(23,18,31,.4);
        }

        .item-name {
            font-size: 17.5px;
            font-weight: 700;
            letter-spacing: -.3px;
            display: flex;
            align-items: center;
            gap: 9px;
        }

        .veg-dot {
            flex-shrink: 0;
            width: 17px;
            height: 17px;
            border: 2px solid var(--red);
            border-radius: 4px;
            display: grid;
            place-items: center;
        }

        .veg-dot::after {
            content: "";
            border-left: 4px solid transparent;
            border-right: 4px solid transparent;
            border-bottom: 6px solid var(--red);
        }

        .item-right {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .stepper {
            display: flex;
            align-items: center;
            border: 1.5px solid #d9d2e4;
            border-radius: 12px;
            overflow: hidden;
            background: #fff;
        }

        .stepper button {
            width: 36px;
            height: 38px;
            border: 0;
            background: none;
            font-size: 19px;
            font-weight: 700;
            color: var(--green);
            transition: .2s;
        }

        .stepper button:hover {
            background: var(--green);
            color: #fff;
        }

        .stepper .q {
            min-width: 26px;
            text-align: center;
            font-weight: 800;
            font-size: 15px;
        }

        .line-price {
            min-width: 64px;
            text-align: right;
            font-size: 16px;
            font-weight: 700;
        }

        /* Forms inside quantity stepper */
        .stepper form {
            display: flex;
            margin: 0;
        }

        .stepper form button { display: block; }

        /* ---------- Action chips ---------- */
        .chips {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 22px;
        }

        .chip {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            background: #fff;
            border: 1.5px solid #ddd6e6;
            border-radius: 14px;
            padding: 14px 20px;
            font-size: 14.5px;
            font-weight: 700;
            color: #3c3846;
            transition: .3s;
            user-select: none;
        }

        .chip:hover {
            border-color: var(--pri);
            color: var(--pri);
            transform: translateY(-2px);
            box-shadow: 0 10px 20px -10px rgba(255,82,0,.5);
        }

        .chip .box {
            width: 22px;
            height: 22px;
            border: 1.8px solid #b9b1c6;
            border-radius: 6px;
            display: grid;
            place-items: center;
            background: #fff;
        }

        /* ---------- Delivery address ---------- */
        .deliver {
            margin-top: 24px;
            display: flex;
            gap: 16px;
            align-items: flex-start;
            border: 1.5px dashed #ddd6e6;
            border-radius: 20px;
            padding: 18px 20px;
        }

        .deliver .ic {
            flex-shrink: 0;
            width: 48px;
            height: 48px;
            border-radius: 15px;
            background: var(--pri-l);
            display: grid;
            place-items: center;
            font-size: 22px;
        }

        .deliver small {
            display: block;
            font-size: 11.5px;
            font-weight: 700;
            color: var(--mut);
            letter-spacing: .6px;
            text-transform: uppercase;
            margin-bottom: 4px;
        }

        .deliver b {
            display: block;
            font-size: 15.5px;
            line-height: 1.5;
            word-break: break-word;
        }

        .deliver a { color: var(--pri); font-weight: 700; }

        /* ---------- Bill card ---------- */
        .bill {
            padding: 26px;
            position: sticky;
            top: 98px;
            animation-delay: .15s;
        }

        .bill h3 {
            font-size: 22px;
            letter-spacing: -.6px;
            margin-bottom: 18px;
        }

        .coupon {
            display: flex;
            gap: 10px;
            margin-bottom: 8px;
        }

        .coupon input {
            flex: 1;
            min-width: 0;
            border: 1.5px dashed #cfc7da;
            border-radius: 12px;
            padding: 12px 14px;
            font-size: 14px;
            font-weight: 700;
            text-transform: uppercase;
            outline: 0;
            transition: .25s;
        }

        .coupon input:focus {
            border-color: var(--pri);
            border-style: solid;
        }

        .coupon button {
            border: 0;
            border-radius: 12px;
            background: var(--ink);
            color: #fff;
            padding: 0 18px;
            font-size: 13.5px;
            font-weight: 700;
            transition: .3s;
        }

        .coupon button:hover { background: var(--pri); }

        .coupon-msg {
            min-height: 20px;
            font-size: 12.5px;
            font-weight: 700;
            margin-bottom: 14px;
        }

        .row {
            display: flex;
            justify-content: space-between;
            font-size: 14.5px;
            color: #4a4653;
            padding: 8px 0;
        }

        .row.total {
            border-top: 1.5px dashed #ddd6e6;
            margin-top: 10px;
            padding-top: 16px;
            font-size: 19px;
            font-weight: 800;
            color: var(--ink);
            font-family: 'Bricolage Grotesque';
        }

        .free { color: var(--green); font-weight: 700; }

        .pay {
            position: relative;
            overflow: hidden;
            width: 100%;
            height: 58px;
            margin-top: 20px;
            border: 0;
            border-radius: 16px;
            background: linear-gradient(135deg, var(--pri), #ff7a3d);
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            box-shadow: 0 14px 28px -8px rgba(255,82,0,.6);
            transition: .3s;
        }

        .pay:hover {
            transform: translateY(-3px);
            box-shadow: 0 20px 36px -8px rgba(255,82,0,.7);
        }

        .safe {
            text-align: center;
            font-size: 12px;
            color: var(--mut);
            margin-top: 14px;
        }

        /* ---------- Empty cart ---------- */
        .empty {
            grid-column: 1 / -1;
            position: relative;
            overflow: hidden;
            min-height: 440px;
            border-radius: 28px;
            display: grid;
            place-items: center;
            text-align: center;
            color: #fff;
            padding: 40px 20px;
            background: #0d0a13 url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85') center/cover;
            box-shadow: 0 24px 60px -24px rgba(23,18,31,.5);
            animation: fadeUp .8s both;
        }

        .empty::before {
            content: "";
            position: absolute;
            inset: 0;
            background: radial-gradient(ellipse at center, rgba(13,10,19,.5), rgba(13,10,19,.92) 80%);
        }

        .empty > div { position: relative; max-width: 440px; }

        .empty .big {
            font-size: 74px;
            display: inline-block;
            animation: bob 3.5s ease-in-out infinite;
        }

        .empty h2 {
            font-size: 34px;
            letter-spacing: -1.2px;
            margin: 10px 0;
        }

        .empty p {
            color: #d9d2e4;
            font-size: 15px;
            line-height: 1.7;
            margin-bottom: 26px;
        }

        .empty a {
            display: inline-block;
            background: linear-gradient(135deg, var(--pri), #ff7a3d);
            padding: 16px 32px;
            border-radius: 15px;
            font-weight: 700;
            box-shadow: 0 14px 28px -8px rgba(255,82,0,.6);
            transition: .3s;
        }

        .empty a:hover { transform: translateY(-3px); }

        .footer {
            background: #120e19;
            color: #85878c;
            text-align: center;
            padding: 26px 20px;
            font-size: 12px;
        }

        /* ==============================
           RESPONSIVE
        ============================== */
        @media (max-width: 1100px) {
            .navbar { padding: 0 22px; gap: 14px; }
            .nav-menu { gap: 14px; }
            .nav-item { font-size: 12px; }
        }

        @media (max-width: 960px) {
            .cart-page { grid-template-columns: 1fr; }
            .bill { position: static; }
        }

        @media (max-width: 760px) {
            .navbar {
                flex-wrap: wrap;
                padding: 12px 17px;
                gap: 12px;
            }

            .food-ticker { max-width: none; margin-left: 0; }

            .nav-menu {
                width: 100%;
                margin-left: 0;
                justify-content: space-between;
                padding-top: 12px;
                border-top: 1px solid #eee;
                overflow-x: auto;
            }

            .banner { padding: 40px 0 90px; }

            .banner-in, .cart-page {
                padding-left: 17px;
                padding-right: 17px;
            }

            .items-card { padding: 18px 16px 22px; }

            .item { grid-template-columns: 54px minmax(0, 1fr); }

            .thumb { width: 54px; height: 54px; }

            .item-right {
                grid-column: 2;
                justify-content: space-between;
            }
        }

        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after {
                animation-duration: .01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: .01ms !important;
            }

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
            <a href="<%= request.getContextPath() %>/restaurant"
               class="brand" aria-label="QuickBite home">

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
                    <path d="M25 11 L19 23 H25 L22 33 L32 19 H26 Z"
                          fill="#ffd45a" stroke="#e64000" stroke-width="1.2"
                          stroke-linejoin="round" transform="translate(-1 0)"/>
                </svg>

                <div class="brand-name">Quick<span>Bite</span></div>
            </a>

            <div class="food-ticker" aria-hidden="true">
                <div class="food-ticker-track">
                    <img src="https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1551024506-0bccd828d307?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1625220194771-7ebdea0b70b9?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1551024506-0bccd828d307?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1625220194771-7ebdea0b70b9?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                </div>
            </div>

            <div class="nav-menu">
                <a href="<%= request.getContextPath() %>/restaurant" class="nav-item">Home</a>
                <a href="offers.jsp" class="nav-item">Offers</a>
                <a href="help.html" class="nav-item">Help</a>

                <a href="<%= request.getContextPath() %>/cart.jsp" class="nav-item active">
                    Cart<span class="cart-count"><%= totalQuantity %></span>
                </a>

                <% if (loggedUser == null) { %>

                    <a href="login.html" class="signin-button">Sign In</a>

                <% } else { %>

                    <% if (loggedUser.getRole() == com.baluuu.quickbite.models.Role.ADMIN) { %>
                        <a href="<%= request.getContextPath() %>/admin" class="nav-item">Admin dashboard</a>
                    <% } %>
                    <a href="profile.jsp" class="nav-item">
                        Hi, <%= loggedUser.getName() %>
                    </a>

                    <a href="logout" class="signin-button">Logout</a>

                <% } %>
            </div>

        </nav>
    </header>


    <!-- ==============================
         CINEMATIC BANNER
    ============================== -->
    <section class="banner">

        <div class="slide"></div>
        <div class="slide"></div>
        <div class="slide"></div>

        <div class="banner-in">
            <h1>Almost there, <span>foodie.</span></h1>
            <p>Review your order, add anything you missed and we'll get cooking.</p>
        </div>

    </section>


    <!-- ==============================
         CART PAGE
    ============================== -->
    <main class="cart-page" id="cartPage">

        <% if (!isCartEmpty) { %>

            <!-- ==============================
                 ITEMS CARD
            ============================== -->
            <section class="panel items-card">

                <div class="cart-top">

                    <a href="<%= menuUrl %>" class="back-arrow" aria-label="Back to menu">
                        &larr;
                    </a>

                    <div>
                        <h2>Your cart</h2>
                        <small><%= totalQuantity %>
                            <%= totalQuantity == 1 ? "item" : "items" %>
                        </small>
                    </div>

                </div>


                <!-- ==============================
                     FREE DELIVERY PROGRESS
                ============================== -->
                <div class="free-bar <%= deliveryFee == 0 ? "done" : "" %>">

                    <p>
                        <% if (deliveryFee == 0) { %>

                            &#127881; Yay! You get <b>free delivery</b> on this order.

                        <% } else { %>

                            Add <b>&#8377;<%= String.format("%.2f", 299 - itemTotal) %></b>
                            more for <b>free delivery</b>.

                        <% } %>
                    </p>

                    <div class="track">

                        <div class="track-fill"
                             style="width: <%= progress %>%;">
                        </div>

                        <span class="rider"
                              style="left: calc(<%= progress %>% - <%= progress / 100 * 26 %>px);">
                            &#128757;
                        </span>

                    </div>

                </div>


                <!-- ==============================
                     CART ITEMS

                     IMPORTANT:
                     Write your FOR LOOP in this section.

                     Loop through cart.getItems().values()

                     For every iteration, retrieve one CartItem
                     and display its details in the item row below.
                ============================== -->

                <div id="itemList">

                    <%
                        // Keep this CartItem variable for your loop.
                        CartItem cartItem = null;
                    %>

                    <%-- START: ONE CART ITEM --%>

                    <% for (CartItem item : cartItems.values()) { %>

                        <div class="item">

                            <!-- Item image placeholder -->
                            <%
                                String imagePath = item.getImagePath();

                                String imageUrl = request.getContextPath()
                                        + (imagePath.startsWith("/") ? "" : "/")
                                        + imagePath;
                            %>

                            <img src="<%= imageUrl %>"
                                 alt="<%= item.getItemName() %>"
                                 style="width:80px;
                                        height:80px;
                                        object-fit:cover;
                                        border-radius:12px;"
                                 onerror="this.style.display='none'">


                            <!-- Item name -->
                            <div>
                                <div class="item-name">
                                    <span class="veg-dot"></span>
                                    <%= item.getItemName() %>
                                </div>
                            </div>


                            <!-- Quantity stepper and line price -->
                            <div class="item-right">

                                <div class="stepper">

                                    <!-- DECREASE QUANTITY -->
                                    <form action="<%= request.getContextPath() %>/cart"
                                          method="post">

                                        <input type="hidden" name="action" value="update">

                                        <input type="hidden" name="menuId"
                                               value="<%= item.getMenuId() %>">

                                        <input type="hidden" name="restaurantId"
                                               value="<%= item.getRestaurantId() %>">

                                        <input type="hidden" name="quantity" value="-1">

                                        <button type="submit" aria-label="Remove one">
                                            &minus;
                                        </button>

                                    </form>


                                    <!-- CURRENT QUANTITY -->
                                    <span class="q">
                                        <%= item.getQuantity() %>
                                    </span>


                                    <!-- INCREASE QUANTITY -->
                                    <form action="<%= request.getContextPath() %>/cart"
                                          method="post">

                                        <input type="hidden" name="action" value="update">

                                        <input type="hidden" name="menuId"
                                               value="<%= item.getMenuId() %>">

                                        <input type="hidden" name="restaurantId"
                                               value="<%= item.getRestaurantId() %>">

                                        <input type="hidden" name="quantity" value="1">

                                        <button type="submit" aria-label="Add one">
                                            +
                                        </button>

                                    </form>

                                </div>


                                <!-- Price for this item's quantity -->
                                <span class="line-price">
                                    &#8377;<%= String.format("%.2f",
                                            item.getPrice() * item.getQuantity()) %>
                                </span>


                                <!-- DELETE ITEM -->
                                <form action="<%= request.getContextPath() %>/cart"
                                      method="post">

                                    <input type="hidden" name="action" value="delete">

                                    <input type="hidden" name="menuId"
                                           value="<%= item.getMenuId() %>">

                                    <input type="hidden" name="restaurantId"
                                           value="<%= item.getRestaurantId() %>">

                                    <button type="submit"
                                            title="Remove item"
                                            style="border:0;background:none;color:#d63a2f;font-size:18px;">
                                        &#10005;
                                    </button>

                                </form>

                            </div>

                        </div>

                    <% } %>

                    <%-- END: ONE CART ITEM --%>

                </div>


                <!-- ==============================
                     ACTION CHIPS
                ============================== -->
                <div class="chips">

                    <a class="chip" href="<%= menuUrl %>">
                        + Add Items
                    </a>

                    <button class="chip" type="button">
                        &#9998; Cooking requests
                    </button>

                    <button class="chip" type="button">
                        <span class="box"></span>
                        Cutlery Needed
                    </button>

                </div>


                <!-- ==============================
                     DELIVERY ADDRESS
                ============================== -->
                <% if (loggedUser != null) { %>

                    <div class="deliver">

                        <div class="ic">&#8982;</div>

                        <div>
                            <small>
                                Delivering to <%= loggedUser.getName() %>
                            </small>

                            <b><%= loggedUser.getAddress() %></b>
                        </div>

                    </div>

                <% } else { %>

                    <div class="deliver">

                        <div class="ic">&#128274;</div>

                        <div>
                            <small>Delivery address</small>

                            <b>
                                <a href="login.html">Log in</a>
                                to place your order and choose where to deliver.
                            </b>
                        </div>

                    </div>

                <% } %>

            </section>


            <!-- ==============================
                 BILL CARD
            ============================== -->
            <aside class="panel bill">

                <h3>Bill summary</h3>


                <!-- Coupon UI (functionality can be added later) -->
                <div class="coupon">

                    <input type="text"
                           placeholder="COUPON CODE"
                           maxlength="15"
                           aria-label="Coupon code">

                    <button type="button">Apply</button>

                </div>

                <div class="coupon-msg">
                    Try <b>QUICK50</b> for 50% off up to &#8377;100
                </div>


                <!-- ITEM TOTAL -->
                <div class="row">
                    <span>Item total</span>
                    <span>&#8377;<%= String.format("%.2f", itemTotal) %></span>
                </div>


                <!-- DELIVERY FEE -->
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


                <!-- GST AND RESTAURANT CHARGES -->
                <div class="row">
                    <span>GST &amp; restaurant charges (5%)</span>
                    <span>&#8377;<%= String.format("%.2f", tax) %></span>
                </div>


                <!-- GRAND TOTAL -->
                <div class="row total">
                    <span>To pay</span>
                    <span>&#8377;<%= String.format("%.2f", grandTotal) %></span>
                </div>


                <!-- PLACE ORDER -->
                <!--
                    This is the future order-submission endpoint.
                    The PlaceOrder servlet must read the Cart object
                    from the session instead of expecting cart JSON.
                -->
                <form method="post"
                      action="<%= request.getContextPath() %>/checkout.jsp">

                    <button class="pay" type="submit">
                        Proceed to checkout &rarr;
                    </button>

                </form>


                <p class="safe">
                    &#128274; Safe and secure checkout
                </p>

            </aside>


        <% } else { %>


            <!-- ==============================
                 EMPTY CART
            ============================== -->
            <section class="empty">

                <div>

                    <span class="big">&#128722;</span>

                    <h2>Your cart is empty</h2>

                    <p>
                        Good food is always cooking. Add something delicious
                        from your favourite restaurant.
                    </p>

                    <a href="<%= request.getContextPath() %>/restaurant">
                        Browse restaurants
                    </a>

                </div>

            </section>


        <% } %>

    </main>


    <!-- ==============================
         FOOTER
    ============================== -->
    <footer class="footer">
        &copy; 2026 QuickBite. Made with &hearts; for food lovers.
    </footer>

</body>
</html>
