
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>

<%@ page import="java.util.List" %>
<%@ page import="com.baluuu.quickbite.models.Menu" %>
<%@ page import="com.baluuu.quickbite.models.User" %>
<%@ page import="com.baluuu.quickbite.models.Cart" %>
<%@ page import="com.baluuu.quickbite.models.CartItem" %>

<%
    User loggedUser = (User) session.getAttribute("loggedUser");

    Cart cart = (Cart) session.getAttribute("cart");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu | QuickBite</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,800&family=DM+Sans:wght@400;500;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --pri: #ff5200;
            --pri-l: #fff1e9;
            --ink: #17121f;
            --mut: #7d7886;
            --bg: #faf8fb;
            --bd: #e6e0ec;
            --green: #198754;
            --gold: #f5a623;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--ink); overflow-x: hidden; padding-bottom: 120px; }
        h1, h2, h3, .brand-name { font-family: 'Bricolage Grotesque', sans-serif; }
        a { text-decoration: none; color: inherit; }
        button, input { font-family: inherit; }
        button { cursor: pointer; }
        img { display: block; max-width: 100%; }
        :focus-visible { outline: 3px solid var(--gold); outline-offset: 3px; }
        ::selection { background: var(--pri); color: #fff; }
        .container { max-width: 1180px; margin: auto; padding: 0 28px; }

        @keyframes fadeUp { from { opacity: 0; transform: translateY(26px); } to { opacity: 1; transform: none; } }
        @keyframes slideFade { 0% { opacity: 0; } 8% { opacity: 1; } 33% { opacity: 1; } 41% { opacity: 0; } 100% { opacity: 0; } }
        @keyframes kenburns { 0% { transform: scale(1.02); } 100% { transform: scale(1.2) translate(-2%, -1.5%); } }
        @keyframes ember { 0% { transform: translateY(0) scale(.6); opacity: 0; } 15% { opacity: .9; } 100% { transform: translateY(-60vh) translateX(var(--dx)) scale(1.2); opacity: 0; } }
        @keyframes shine { to { left: 140%; } }
        @keyframes bump { 50% { transform: scale(1.5); } }
        @keyframes bob { 50% { transform: translateY(-12px) rotate(4deg); } }

        /* HEADER */
        .main-header { position: sticky; top: 0; z-index: 1000; background: rgba(255,255,255,.9); backdrop-filter: blur(18px); border-bottom: 1px solid var(--bd); }
        .navbar { max-width: 1350px; margin: auto; min-height: 78px; padding: 0 35px; display: flex; align-items: center; gap: 24px; }
        .brand { display: flex; align-items: center; gap: 11px; flex-shrink: 0; }
        .logo { width: 46px; height: 46px; transition: .4s; filter: drop-shadow(0 8px 14px rgba(255,82,0,.4)); }
        .brand:hover .logo { transform: rotate(-12deg) scale(1.08); }
        .brand-name { font-size: 27px; font-weight: 800; letter-spacing: -1.3px; }
        .brand-name span { color: var(--pri); }
        .location-box { display: flex; align-items: center; gap: 10px; flex: 1; margin-left: 18px; min-width: 0; }
        .location-icon { color: var(--pri); font-size: 23px; }
        .location-details { display: flex; flex-direction: column; gap: 3px; }
        .location-details strong { font-size: 13px; border-bottom: 2px solid var(--pri); width: fit-content; }
        .location-details span { font-size: 12px; color: var(--mut); }
        .nav-menu { display: flex; align-items: center; gap: 24px; }
        .nav-item { position: relative; font-size: 14px; font-weight: 700; color: #41434a; white-space: nowrap; transition: .25s; }
        .nav-item::after { content: ""; position: absolute; left: 0; bottom: -6px; width: 0; height: 2px; background: var(--pri); transition: .3s; }
        .nav-item:hover { color: var(--pri); }
        .nav-item:hover::after { width: 100%; }
        .cart-count { background: var(--pri); color: #fff; border-radius: 20px; font-size: 11px; padding: 2px 7px; margin-left: 3px; }
        .signin-button { background: var(--ink); color: #fff; padding: 12px 22px; border-radius: 12px; font-size: 13px; font-weight: 700; transition: .3s; }
        .signin-button:hover { background: var(--pri); transform: translateY(-3px); box-shadow: 0 10px 22px rgba(255,82,0,.3); }

        /* BANNER */
        .banner { position: relative; overflow: hidden; color: #fff; background: #0d0a13; padding: 70px 0 64px; }
        .slide { position: absolute; inset: -4%; background-size: cover; background-position: center; opacity: 0; animation: slideFade 24s infinite, kenburns 24s linear infinite; will-change: transform, opacity; }
        .slide:nth-child(1) { background-image: url('https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=2400&q=85'); }
        .slide:nth-child(2) { background-image: url('https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=2400&q=85'); animation-delay: 8s; }
        .slide:nth-child(3) { background-image: url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85'); animation-delay: 16s; }
        .banner::before { content: ""; position: absolute; inset: 0; z-index: 1; background: linear-gradient(90deg, rgba(13,10,19,.95) 10%, rgba(13,10,19,.55) 65%, rgba(13,10,19,.8)), linear-gradient(0deg, rgba(255,82,0,.25), transparent 50%); }
        .embers { position: absolute; inset: 0; z-index: 1; pointer-events: none; overflow: hidden; }
        .embers i { position: absolute; bottom: -20px; border-radius: 50%; background: radial-gradient(circle, #ffd27a, #ff5200 70%); box-shadow: 0 0 12px 3px rgba(255,120,40,.6); opacity: 0; animation: ember linear infinite; }
        .banner-in { position: relative; z-index: 2; max-width: 1180px; margin: auto; padding: 0 28px; animation: fadeUp .9s both; }
        .back { display: inline-flex; align-items: center; gap: 8px; background: rgba(255,255,255,.14); border: 1px solid rgba(255,255,255,.28); backdrop-filter: blur(12px); padding: 9px 18px; border-radius: 30px; font-size: 13px; font-weight: 700; margin-bottom: 22px; transition: .3s; }
        .back:hover { background: #fff; color: var(--ink); transform: translateX(-4px); }
        .banner h1 { font-size: clamp(38px, 5.4vw, 74px); line-height: 1; letter-spacing: -2.5px; font-weight: 800; max-width: 760px; }
        .banner h1 span { background: linear-gradient(90deg,#ff7a3d,#ffb627); -webkit-background-clip: text; background-clip: text; color: transparent; }
        .banner p { margin-top: 16px; color: #ddd5e8; font-size: 16px; max-width: 480px; line-height: 1.7; }
        .chips { display: flex; gap: 12px; flex-wrap: wrap; margin-top: 26px; }
        .chip { background: rgba(255,255,255,.12); border: 1px solid rgba(255,255,255,.25); backdrop-filter: blur(12px); padding: 10px 17px; border-radius: 14px; font-size: 13px; font-weight: 700; }
        .chip b { color: #ffb627; }

        /* OFFER STRIP */
        .offer-strip { position: relative; overflow: hidden; margin-top: -34px; z-index: 5; background: linear-gradient(110deg, var(--ink), #3a1f4d); color: #fff; border-radius: 22px; padding: 20px 26px; display: flex; align-items: center; gap: 16px; box-shadow: 0 24px 50px -16px rgba(23,18,31,.6); }
        .offer-strip::after { content: ""; position: absolute; top: 0; left: -60%; width: 35%; height: 100%; background: linear-gradient(100deg, transparent, rgba(255,255,255,.16), transparent); animation: shine 4s infinite; }
        .offer-strip .em { font-size: 30px; animation: bob 3s ease-in-out infinite; }
        .offer-strip b { font-family: 'Bricolage Grotesque'; font-size: 19px; display: block; }
        .offer-strip small { opacity: .8; font-size: 13px; }

        /* TOOLBAR */
        .toolbar { position: sticky; top: 78px; z-index: 40; background: rgba(250,248,251,.92); backdrop-filter: blur(16px); border-bottom: 1px solid var(--bd); margin-top: 28px; }
        .toolbar-in { max-width: 1180px; margin: auto; padding: 14px 28px; display: flex; gap: 12px; align-items: center; flex-wrap: wrap; }
        .menu-search { flex: 1; min-width: 220px; display: flex; align-items: center; background: #fff; border: 1.5px solid #e2dde8; border-radius: 40px; padding: 0 18px; height: 48px; transition: .3s; }
        .menu-search:focus-within { border-color: var(--pri); box-shadow: 0 0 0 4px rgba(255,82,0,.12); }
        .menu-search span { color: var(--pri); font-size: 20px; }
        .menu-search input { flex: 1; border: 0; outline: 0; background: none; padding: 0 12px; font-size: 14px; color: var(--ink); min-width: 0; }
        .filter-chip { border: 1.5px solid #e2dde8; background: #fff; color: #44454c; border-radius: 40px; padding: 12px 18px; font-size: 13px; font-weight: 700; transition: .3s; white-space: nowrap; }
        .filter-chip:hover { border-color: var(--pri); color: var(--pri); transform: translateY(-2px); }
        .filter-chip.active { background: var(--ink); border-color: var(--ink); color: #fff; }

        /* MENU SECTION */
        .menu-head { display: flex; justify-content: space-between; align-items: end; gap: 16px; padding: 36px 0 22px; }
        .menu-head h2 { font-size: 32px; letter-spacing: -1px; }
        .menu-count { background: var(--pri-l); color: var(--pri); border-radius: 30px; padding: 9px 16px; font-size: 13px; font-weight: 700; }
        .menu-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 24px; }

        /* MENU CARD */
        .menu-card { position: relative; display: grid; grid-template-columns: minmax(0, 1fr) 150px; gap: 18px; align-items: stretch; background: #fff; border: 1px solid var(--bd); border-radius: 24px; padding: 16px; overflow: hidden; opacity: 1; transform: none; transition: opacity .7s, transform .7s cubic-bezier(.2,.9,.2,1), box-shadow .4s, border-color .4s; }
        .menu-card:hover { transform: translateY(-8px); box-shadow: 0 26px 55px -14px rgba(23,18,31,.3); border-color: #ffd9c6; }
        .menu-card::before { content: ""; position: absolute; left: 0; top: 18px; bottom: 18px; width: 4px; border-radius: 0 4px 4px 0; background: linear-gradient(180deg, var(--pri), #ffb627); transform: scaleY(0); transition: .4s; }
        .menu-card:hover::before { transform: scaleY(1); }
        .card-info { display: flex; flex-direction: column; min-width: 0; padding: 4px 4px 4px 8px; }
        .card-info h3 { font-size: 20px; letter-spacing: -.5px; line-height: 1.2; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }
        .price-row { display: flex; align-items: center; gap: 10px; margin: 8px 0 10px; }
        .price { font-family: 'Bricolage Grotesque'; font-weight: 800; font-size: 20px; }
        .rating-tag { display: inline-flex; align-items: center; gap: 5px; background: #e8f6ee; color: var(--green); border-radius: 30px; padding: 3px 10px; font-size: 11.5px; font-weight: 700; }
        .desc { color: var(--mut); font-size: 13.5px; line-height: 1.6; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; }
        .stock-tag { margin-top: auto; padding-top: 10px; }
        .stock-tag span { display: inline-block; background: #fdecec; color: #c0392b; font-size: 12px; font-weight: 700; padding: 5px 11px; border-radius: 20px; }

        .card-pic { position: relative; min-height: 150px; border-radius: 18px; overflow: hidden; background: linear-gradient(135deg, #ff7a3d, #ffb627); display: grid; place-items: center; font-size: 44px; box-shadow: 0 14px 28px -10px rgba(23,18,31,.45); }
        .card-pic img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; transition: transform .9s cubic-bezier(.2,.8,.2,1); }
        .menu-card:hover .card-pic img { transform: scale(1.12); }
        .card-pic::after { content: ""; position: absolute; inset: 0; background: linear-gradient(to top, rgba(10,6,16,.55), transparent 55%); pointer-events: none; }
        .menu-card.sold .card-pic { filter: grayscale(1); opacity: .65; }

        /* ADD BUTTON */
        .add-box { position: absolute; left: 50%; bottom: 10px; z-index: 3; transform: translateX(-50%); width: 112px; height: 40px; background: transparent; border-radius: 0; box-shadow: none; display: flex; align-items: center; justify-content: center; overflow: visible; }
        .cart-form { width: 100%; }
        .add-btn { display: block; width: 100%; height: 40px; border: 1px solid var(--green); border-radius: 10px; background: #fff; color: var(--green); font-size: 14px; font-weight: 800; cursor: pointer; box-shadow: 0 5px 15px rgba(0,0,0,.18); transition: .2s; }
        .add-btn:hover { background: var(--green); color: #fff; }

        /* QUANTITY CONTROLS */
        .quantity-controls {
            display: flex;
            align-items: center;
            justify-content: space-between;
            width: 100%;
            height: 40px;
            background: white;
            border: 1px solid var(--green);
            border-radius: 10px;
            color: var(--green);
            box-shadow: 0 5px 15px rgba(0,0,0,.18);
            overflow: hidden;
        }

        .quantity-controls form {
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100%;
            margin: 0;
        }

        .quantity-controls button {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 32px;
            height: 100%;
            padding: 0;
            border: 0;
            background: white;
            color: var(--green);
            font-size: 22px;
            font-weight: bold;
            line-height: 1;
            cursor: pointer;
        }

        .quantity-controls button:hover {
            background: var(--pri-l);
        }

        .quantity-value {
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100%;
            min-width: 24px;
            font-size: 15px;
            font-weight: 800;
            line-height: 1;
        }

        /* EMPTY STATES */
        .empty-state { display: none; text-align: center; padding: 64px 20px; border: 1.5px dashed #e3dded; border-radius: 22px; background: #fffaf7; margin: 10px 0 30px; grid-column: 1 / -1; }
        .empty-state .ei { font-size: 52px; margin-bottom: 12px; }
        .empty-state h3 { font-size: 22px; margin-bottom: 8px; }
        .empty-state p { font-size: 14px; color: var(--mut); }

        /* CART BAR */
        .cart-bar { position: fixed; left: 50%; bottom: 22px; transform: translate(-50%, 0); z-index: 90; width: min(720px, 92vw); background: var(--green); color: #fff; border: 0; border-radius: 18px; padding: 17px 26px; display: flex; justify-content: space-between; align-items: center; font-size: 15px; box-shadow: 0 24px 50px -10px rgba(25,135,84,.65); transition: transform .55s; }
        .cart-bar b { font-family: 'Bricolage Grotesque'; font-size: 18px; }

        /* RESPONSIVE */
        @media (max-width: 1100px) {
            .navbar { padding: 0 22px; gap: 14px; }
            .nav-menu { gap: 14px; }
            .nav-item { font-size: 12px; }
        }

        @media (max-width: 900px) {
            .menu-grid { grid-template-columns: 1fr; }
        }

        @media (max-width: 760px) {
            .container, .banner-in { padding: 0 17px; }
            .navbar { flex-wrap: wrap; padding: 12px 17px; gap: 12px; }
            .location-box { margin-left: auto; flex: initial; }
            .nav-menu { width: 100%; justify-content: space-between; padding-top: 12px; border-top: 1px solid #eee; overflow-x: auto; }
            .banner { padding: 48px 0 56px; }
            .toolbar { top: 0; position: relative; }
            .toolbar-in { padding: 12px 17px; flex-wrap: nowrap; overflow-x: auto; scrollbar-width: none; }
            .menu-search { min-width: 190px; }
            .filter-chip { flex-shrink: 0; }
            .menu-head h2 { font-size: 25px; }
        }

        @media (max-width: 430px) {
            .menu-card { grid-template-columns: minmax(0, 1fr) 118px; gap: 12px; padding: 12px; }
            .card-pic { min-height: 128px; }
            .add-box { width: 96px; height: 36px; }
            .add-btn { height: 36px; }
            .quantity-controls { height: 36px; }
            .quantity-controls button { width: 28px; }
            .card-info h3 { font-size: 17px; }
        }

        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
            .menu-card { opacity: 1; transform: none; }
            .slide:first-child { opacity: 1; }
        }
    </style>
</head>

<body>

    <!-- HEADER -->
    <header class="main-header">
        <nav class="navbar">

            <a href="restaurant" class="brand" aria-label="QuickBite home">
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

            <div class="location-box">
                <div class="location-icon">&#8982;</div>
                <div class="location-details">
                    <strong>Delivering to</strong>
                    <span>Bengaluru, Karnataka</span>
                </div>
            </div>

            <div class="nav-menu">
                <a href="restaurant" class="nav-item">Home</a>
                <a href="offers.html" class="nav-item">Offers</a>
                <a href="help.html" class="nav-item">Help</a>
                <a href="cart.jsp" class="nav-item">Cart</a>

                <% if(loggedUser == null) { %>
                    <a href="login.html" class="signin-button">Sign In</a>
                <% } else { %>
                    <a href="profile.jsp" class="nav-item">
                        Hi <%= loggedUser.getName() %>
                    </a>
                    <a href="logout" class="signin-button">Logout</a>
                <% } %>
            </div>

        </nav>
    </header>

    <!-- MENU BANNER -->
    <section class="banner">
        <div class="slide"></div>
        <div class="slide"></div>
        <div class="slide"></div>

        <div class="embers" aria-hidden="true"></div>

        <div class="banner-in">
            <a href="restaurant" class="back">&larr; All restaurants</a>
            <h1>Pick your <span>favourites.</span></h1>
            <p>Freshly prepared dishes, packed hot and delivered to your door in minutes.</p>

            <div class="chips">
                <span class="chip"><b>&#9889;</b> Fast delivery</span>
                <span class="chip"><b>&#9733;</b> Top quality</span>
                <span class="chip"><b>&#127873;</b> Daily offers</span>
            </div>
        </div>
    </section>

    <div class="container">

        <!-- OFFER STRIP -->
        <div class="offer-strip">
            <span class="em">&#127881;</span>
            <div>
                <b>50% OFF up to &#8377;100</b>
                <small>Applied automatically at checkout</small>
            </div>
        </div>

    </div>

    <!-- TOOLBAR -->
    <div class="toolbar">
        <div class="toolbar-in">

            <div class="menu-search">
                <span>&#8981;</span>
                <input type="text" placeholder="Search dishes..." autocomplete="off" aria-label="Search dishes">
            </div>

            <button class="filter-chip active" type="button">All Items</button>
            <button class="filter-chip" type="button">Price: Low to High</button>
            <button class="filter-chip" type="button">Price: High to Low</button>
            <button class="filter-chip" type="button">Available Only</button>

        </div>
    </div>

    <!-- MENU SECTION -->
    <main class="container">

        <div class="menu-head">
            <h2>Recommended for you</h2>
            <span class="menu-count">
                <%
                    List<Menu> allMenusById =
                        (List<Menu>) request.getAttribute("allMenusById");

                    out.print(allMenusById != null ? allMenusById.size() : 0);
                %>
                Items
            </span>
        </div>

        <div class="menu-grid">

            <%
                if (allMenusById != null && !allMenusById.isEmpty()) {

                    for(Menu menu : allMenusById){

                        int menuId = menu.getId();
                        int restaurantId = menu.getRestaurantId();
                        String itemName = menu.getItemName();
                        String description = menu.getDescription();
                        double price = menu.getPrice();
                        boolean isAvailable = menu.isAvailable();
                        String imagePath = menu.getImagePath();
            %>

                <!-- SINGLE MENU CARD -->
                <article class="menu-card"
                         data-id="<%= menuId %>"
                         data-restaurant-id="<%= restaurantId %>"
                         data-order="0"
                         data-name="<%= itemName %>"
                         data-desc="<%= description %>"
                         data-price="<%= price %>"
                         data-available="<%= isAvailable %>">

                    <div class="card-info">

                        <h3><%= itemName %></h3>

                        <div class="price-row">
                            <span class="price">&#8377;<span class="price-val"><%= price %></span></span>
                            <span class="rating-tag">&#9733; Fresh</span>
                        </div>

                        <p class="desc"><%= description %></p>

                    </div>

                    <div class="card-pic">
                        &#127869;

                        <img src="<%= request.getContextPath() %>/<%= imagePath %>"
                             alt="<%= itemName %>"
                             loading="lazy"
                             onerror="this.remove()">

                        <% if (isAvailable) {

                            CartItem cartItem = null;

                            if (cart != null) {
                                cartItem = cart.getItems().get(menuId);
                            }

                        %>

                            <div class="add-box">

                                <% if (cartItem == null) { %>

                                    <!-- ADD TO CART BUTTON -->

                                    <form class="cart-form"
                                          action="cart"
                                          method="post">

                                        <input type="hidden"
                                               name="menuId"
                                               value="<%= menuId %>">

                                        <input type="hidden"
                                               name="restaurantId"
                                               value="<%= restaurantId %>">

                                        <input type="hidden"
                                               name="quantity"
                                               value="1">

                                        <input type="hidden"
                                               name="action"
                                               value="add">

                                        <button class="add-btn" type="submit">
                                            ADD TO CART
                                        </button>

                                    </form>

                                <% } else { %>

                                    <!-- QUANTITY CONTROLS -->

                                    <div class="quantity-controls">

                                        <!-- MINUS -->

                                        <form action="cart" method="post">

                                            <input type="hidden"
                                                   name="menuId"
                                                   value="<%= menuId %>">

                                            <input type="hidden"
                                                   name="restaurantId"
                                                   value="<%= restaurantId %>">

                                            <input type="hidden"
                                                   name="quantity"
                                                   value="-1">

                                            <input type="hidden"
                                                   name="action"
                                                   value="update">

                                            <input type="hidden"
                                                   name="returnTo"
                                                   value="menu">

                                            <button type="submit">
                                                −
                                            </button>

                                        </form>

                                        <!-- CURRENT QUANTITY -->

                                        <span class="quantity-value">
                                            <%= cartItem.getQuantity() %>
                                        </span>

                                        <!-- PLUS -->

                                        <form action="cart" method="post">

                                            <input type="hidden"
                                                   name="menuId"
                                                   value="<%= menuId %>">

                                            <input type="hidden"
                                                   name="restaurantId"
                                                   value="<%= restaurantId %>">

                                            <input type="hidden"
                                                   name="quantity"
                                                   value="1">

                                            <input type="hidden"
                                                   name="action"
                                                   value="add">

                                            <input type="hidden"
                                                   name="returnTo"
                                                   value="menu">

                                            <button type="submit">
                                                +
                                            </button>

                                        </form>

                                    </div>

                                <% } %>

                            </div>

                        <% } else { %>

                            <div class="add-box off">
                                <span>Sold Out</span>
                            </div>

                        <% } %>

                    </div>

                </article>

            <%
                    }

                } else {
            %>

                <div class="empty-state" style="display:block;">
                    <div class="ei">&#127869;</div>
                    <h3>No menu items found</h3>
                    <p>There are currently no dishes available for this restaurant.</p>
                </div>

            <%
                }
            %>

        </div>

    </main>

    <!-- VIEW CART -->
    <a href="cart.jsp" class="cart-bar">
        <span>Ready to order?</span>
        <b>View Cart &rarr;</b>
    </a>

</body>
</html>
