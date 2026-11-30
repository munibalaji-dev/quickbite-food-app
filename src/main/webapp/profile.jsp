<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>

<%@ page import="com.baluuu.quickbite.models.User" %>

<%!
    /* Escapes text so a name or address typed by a user cannot break the page */
    private static String esc(Object o) {
        if (o == null) return "";
        return String.valueOf(o)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<%
    /* Set by RegisterServlet / LoginServlet. null means nobody is logged in. */
    User loggedUser = (User) session.getAttribute("loggedUser");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile | QuickBite</title>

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
            --bg: #faf8fb;
            --bd: #e6e0ec;
            --green: #198754;
            --gold: #f5a623;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        html { scroll-behavior: smooth; }
        body { font-family: 'DM Sans', sans-serif; background: var(--bg); color: var(--ink); overflow-x: hidden; }
        h1, h2, h3, .brand-name { font-family: 'Bricolage Grotesque', sans-serif; }
        a { text-decoration: none; color: inherit; }
        button { font-family: inherit; cursor: pointer; }
        :focus-visible { outline: 3px solid var(--gold); outline-offset: 3px; }
        ::selection { background: var(--pri); color: #fff; }

        @keyframes fadeUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: none; } }
        @keyframes slideFade { 0% { opacity: 0; } 8% { opacity: 1; } 33% { opacity: 1; } 41% { opacity: 0; } 100% { opacity: 0; } }
        @keyframes kenburns { 0% { transform: scale(1.02); } 100% { transform: scale(1.2) translate(-2%, -1.5%); } }
        @keyframes ember { 0% { transform: translateY(0) scale(.6); opacity: 0; } 15% { opacity: .9; } 100% { transform: translateY(-110vh) translateX(var(--dx)) scale(1.2); opacity: 0; } }
        @keyframes borderFlow { to { background-position: 200% 0; } }
        @keyframes bob { 50% { transform: translateY(-12px) rotate(4deg); } }
        @keyframes ring { 0% { box-shadow: 0 0 0 0 rgba(255,82,0,.5); } 100% { box-shadow: 0 0 0 22px rgba(255,82,0,0); } }
        @keyframes shine { to { left: 140%; } }

        /* ==============================
           HEADER (same on every page)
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
        .food-ticker:hover .food-ticker-track { animation-play-state: paused; }
        .food-ticker img { width: 48px; height: 44px; flex: 0 0 auto; border: 1px solid rgba(255,82,0,.15); border-radius: 11px; object-fit: cover; box-shadow: 0 4px 12px rgba(23,18,31,.12); }
        @keyframes foodTicker { to { transform: translateX(-50%); } }
        .nav-menu { display: flex; align-items: center; gap: 24px; margin-left: auto; }
        .nav-item { position: relative; font-size: 14px; font-weight: 700; color: #41434a; white-space: nowrap; transition: .25s; }
        .nav-item::after { content: ""; position: absolute; left: 0; bottom: -6px; width: 0; height: 2px; background: var(--pri); transition: .3s; }
        .nav-item:hover, .nav-item.active { color: var(--pri); }
        .nav-item:hover::after, .nav-item.active::after { width: 100%; }
        .cart-count { background: var(--pri); color: #fff; border-radius: 20px; font-size: 11px; padding: 2px 7px; margin-left: 3px; }
        .signin-button { background: var(--ink); color: #fff; padding: 12px 22px; border-radius: 12px; font-size: 13px; font-weight: 700; transition: .3s; }
        .signin-button:hover { background: var(--pri); transform: translateY(-3px); box-shadow: 0 10px 22px rgba(255,82,0,.3); }

        /* ==============================
           CINEMATIC BACKGROUND (shared)
        ============================== */
        .slide { position: absolute; inset: -4%; background-size: cover; background-position: center; opacity: 0; animation: slideFade 24s infinite, kenburns 24s linear infinite; will-change: transform, opacity; }
        .slide:nth-child(1) { background-image: url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85'); }
        .slide:nth-child(2) { background-image: url('https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=2400&q=85'); animation-delay: 8s; }
        .slide:nth-child(3) { background-image: url('https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=2400&q=85'); animation-delay: 16s; }
        .embers { position: absolute; inset: 0; z-index: 1; pointer-events: none; overflow: hidden; }
        .embers i { position: absolute; bottom: -20px; border-radius: 50%; background: radial-gradient(circle, #ffd27a, #ff5200 70%); box-shadow: 0 0 12px 3px rgba(255,120,40,.6); opacity: 0; animation: ember linear infinite; }

        /* ==============================
           GUEST: NOT LOGGED IN (login prompt in the middle)
        ============================== */
        .guest { position: relative; overflow: hidden; min-height: calc(100vh - 78px); display: grid; place-items: center; padding: 40px 20px; background: #0d0a13; }
        .guest::before { content: ""; position: absolute; inset: 0; z-index: 1; background: radial-gradient(ellipse at center, rgba(13,10,19,.45), rgba(13,10,19,.9) 75%), linear-gradient(0deg, rgba(255,82,0,.2), transparent 50%); }
        .guest-wrap { position: relative; z-index: 2; width: 100%; max-width: 440px; padding: 2px; border-radius: 30px; background: linear-gradient(110deg, #ff5200, #ffb627, #ff5200, #ffb627); background-size: 200% 100%; animation: borderFlow 6s linear infinite, fadeUp .9s both; box-shadow: 0 40px 90px -20px rgba(0,0,0,.75), 0 0 80px -10px rgba(255,82,0,.35); }
        .guest-card { background: rgba(255,255,255,.95); backdrop-filter: blur(24px); border-radius: 28px; padding: 40px 34px 32px; text-align: center; }
        .lock { width: 84px; height: 84px; margin: 0 auto 20px; border-radius: 50%; display: grid; place-items: center; font-size: 38px; background: linear-gradient(135deg, #ff7a3d, #e64700); box-shadow: 0 16px 30px -8px rgba(255,82,0,.6); animation: ring 2s infinite, bob 4s ease-in-out infinite; }
        .guest-card h1 { font-size: 30px; letter-spacing: -1px; }
        .guest-card p { color: var(--mut); font-size: 14.5px; line-height: 1.7; margin: 10px 0 26px; }
        .login-btn { position: relative; overflow: hidden; display: flex; align-items: center; justify-content: center; gap: 10px; width: 100%; height: 56px; border-radius: 16px; background: linear-gradient(135deg, var(--pri), #ff7a3d); color: #fff; font-size: 16px; font-weight: 700; box-shadow: 0 14px 28px -8px rgba(255,82,0,.6); transition: .3s; }
        .login-btn::after { content: ""; position: absolute; top: 0; left: -70%; width: 40%; height: 100%; background: linear-gradient(100deg, transparent, rgba(255,255,255,.4), transparent); transform: skewX(-20deg); transition: left .7s; }
        .login-btn:hover { transform: translateY(-3px); box-shadow: 0 20px 36px -8px rgba(255,82,0,.7); }
        .login-btn:hover::after { left: 130%; }
        .guest-foot { margin-top: 20px; font-size: 13.5px; color: var(--mut); }
        .guest-foot a { color: var(--pri); font-weight: 700; }

        /* ==============================
           LOGGED IN: PROFILE
        ============================== */
        .cover { position: relative; overflow: hidden; height: 230px; background: #0d0a13; }
        .cover::before { content: ""; position: absolute; inset: 0; z-index: 1; background: linear-gradient(180deg, rgba(13,10,19,.4), rgba(13,10,19,.85)), linear-gradient(100deg, rgba(255,82,0,.3), transparent 60%); }

        .profile { max-width: 1000px; margin: -86px auto 0; padding: 0 28px 80px; position: relative; z-index: 5; }

        .who { display: flex; align-items: flex-end; gap: 24px; flex-wrap: wrap; animation: fadeUp .8s both; }
        .avatar { width: 150px; height: 150px; border-radius: 50%; display: grid; place-items: center; font: 800 64px 'Bricolage Grotesque'; color: #fff; background: linear-gradient(135deg, #ff7a3d, #e64700); border: 6px solid #fff; box-shadow: 0 24px 50px -12px rgba(255,82,0,.6); animation: ring 2.4s infinite; }
        .who-info { padding-bottom: 14px; flex: 1; min-width: 220px; }
        .who-info h1 { font-size: 40px; letter-spacing: -1.5px; line-height: 1.1; color: #fff; text-shadow: 0 4px 16px rgba(0,0,0,.5); }
        .role-badge { display: inline-flex; align-items: center; gap: 7px; margin-top: 10px; background: linear-gradient(135deg, #ffcf5a, #f5a623); color: #3a2600; font-size: 12.5px; font-weight: 700; padding: 7px 15px; border-radius: 30px; box-shadow: 0 6px 16px rgba(0,0,0,.25); }

        .grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 22px; margin-top: 36px; }
        .info-card { position: relative; overflow: hidden; background: #fff; border: 1px solid var(--bd); border-radius: 24px; padding: 24px; display: flex; gap: 18px; align-items: flex-start; transition: transform .4s, box-shadow .4s, border-color .4s; animation: fadeUp .8s both; }
        .info-card:nth-child(1) { animation-delay: .1s; } .info-card:nth-child(2) { animation-delay: .2s; }
        .info-card:nth-child(3) { animation-delay: .3s; } .info-card:nth-child(4) { animation-delay: .4s; }
        .info-card:hover { transform: translateY(-6px); box-shadow: 0 26px 55px -14px rgba(23,18,31,.3); border-color: #ffd9c6; }
        .info-card.wide { grid-column: 1 / -1; }
        .info-ico { flex-shrink: 0; width: 52px; height: 52px; border-radius: 16px; display: grid; place-items: center; font-size: 24px; background: var(--pri-l); transition: .4s; }
        .info-card:hover .info-ico { transform: rotate(-8deg) scale(1.1); background: #ffe1d1; }
        .info-text { min-width: 0; }
        .info-text small { display: block; font-size: 12px; font-weight: 700; color: var(--mut); letter-spacing: .6px; text-transform: uppercase; margin-bottom: 6px; }
        .info-text b { display: block; font-size: 17px; line-height: 1.5; word-break: break-word; }

        .actions { display: flex; gap: 14px; flex-wrap: wrap; margin-top: 30px; animation: fadeUp .8s .5s both; }
        .btn { display: inline-flex; align-items: center; gap: 9px; padding: 15px 26px; border-radius: 15px; font-size: 14.5px; font-weight: 700; transition: .3s; }
        .btn.primary { background: linear-gradient(135deg, var(--pri), #ff7a3d); color: #fff; box-shadow: 0 14px 28px -8px rgba(255,82,0,.55); }
        .btn.primary:hover { transform: translateY(-3px); box-shadow: 0 20px 36px -8px rgba(255,82,0,.7); }
        .btn.ghost { background: #fff; border: 1.5px solid var(--bd); color: var(--ink); }
        .btn.ghost:hover { border-color: var(--pri); color: var(--pri); transform: translateY(-3px); }
        .btn.dark { background: var(--ink); color: #fff; }
        .btn.dark:hover { background: #c0392b; transform: translateY(-3px); }

        /* ==============================
           FOOTER
        ============================== */
        .footer { background: #120e19; color: #85878c; text-align: center; padding: 26px 20px; font-size: 12px; }

        /* ==============================
           RESPONSIVE
        ============================== */
        @media (max-width: 1100px) {
            .navbar { padding: 0 22px; gap: 14px; }
            .nav-menu { gap: 14px; }
            .nav-item { font-size: 12px; }
        }
        @media (max-width: 760px) {
            .navbar { flex-wrap: wrap; padding: 12px 17px; gap: 12px; }
            .food-ticker { max-width: none; margin-left: 0; }
            .nav-menu { width: 100%; margin-left: 0; justify-content: space-between; padding-top: 12px; border-top: 1px solid #eee; overflow-x: auto; }
            .guest { min-height: calc(100vh - 130px); }
            .guest-card { padding: 32px 22px 26px; }
            .cover { height: 190px; }
            .profile { padding: 0 17px 60px; margin-top: -70px; }
            .avatar { width: 116px; height: 116px; font-size: 48px; }
            .who { flex-direction: column; align-items: flex-start; gap: 14px; }
            .who-info h1 { font-size: 30px; color: var(--ink); text-shadow: none; }
            .grid { grid-template-columns: 1fr; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
            .slide:first-child { opacity: 1; }
        }
    </style>
</head>

<body>

    <!-- ==============================
         HEADER (same block as other pages)
    ============================== -->
    <header class="main-header">
        <nav class="navbar">

            <!-- QuickBite LOGO -->
            <a href="<%= request.getContextPath() %>/restaurant" class="brand" aria-label="QuickBite home">
                <svg class="logo" viewBox="0 0 48 48" aria-hidden="true">
                    <defs>
                        <linearGradient id="lg" x1="0" y1="0" x2="1" y2="1">
                            <stop offset="0" stop-color="#ff8a3d"/><stop offset="1" stop-color="#e64000"/>
                        </linearGradient>
                    </defs>
                    <rect width="48" height="48" rx="15" fill="url(#lg)"/>
                    <circle cx="22" cy="22" r="10.5" fill="none" stroke="#fff" stroke-width="4.5"/>
                    <path d="M28 28.5 L37 37.5" stroke="#fff" stroke-width="4.5" stroke-linecap="round"/>
                    <path d="M25 11 L19 23 H25 L22 33 L32 19 H26 Z" fill="#ffd45a" stroke="#e64000" stroke-width="1.2" stroke-linejoin="round" transform="translate(-1 0)"/>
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
                <a href="cart.html" class="nav-item">Cart<span class="cart-count" id="navCount">0</span></a>

                <% if (loggedUser == null) { %>
                    <a href="login.html" class="signin-button">Sign In</a>
                <% } else { %>
                    <% if (loggedUser.getRole() == com.baluuu.quickbite.models.Role.ADMIN) { %>
                        <a href="<%= request.getContextPath() %>/admin" class="nav-item">Admin dashboard</a>
                    <% } %>
                    <a href="profile.jsp" class="nav-item active">Hi, <%= esc(loggedUser.getName()) %></a>
                    <a href="logout" class="signin-button">Logout</a>
                <% } %>
            </div>

        </nav>
    </header>


<% if (loggedUser == null) { %>

    <!-- ==============================
         NOT LOGGED IN: login prompt in the middle of the page
    ============================== -->
    <section class="guest">

        <div class="slide"></div><div class="slide"></div><div class="slide"></div>
        <div class="embers" id="embers" aria-hidden="true"></div>

        <div class="guest-wrap">
            <div class="guest-card">
                <div class="lock" aria-hidden="true">&#128274;</div>
                <h1>You're not logged in</h1>
                <p>Log in to view your profile, manage your details and order your favourite food.</p>

                <a href="login.html" class="login-btn">Login &rarr;</a>

                <p class="guest-foot">New to QuickBite? <a href="register.html">Create an account</a></p>
            </div>
        </div>

    </section>

<% } else { %>

    <!-- ==============================
         LOGGED IN: PROFILE
    ============================== -->
    <section class="cover">
        <div class="slide"></div><div class="slide"></div><div class="slide"></div>
        <div class="embers" id="embers" aria-hidden="true"></div>
    </section>

    <main class="profile">

        <!-- USER HEADER: avatar, name, role -->
        <div class="who">
            <div class="avatar" id="avatar" aria-hidden="true">?</div>
            <div class="who-info">
                <!-- name: loggedUser.getName() -->
                <h1 id="userName"><%= esc(loggedUser.getName()) %></h1>
                <!-- role: loggedUser.getRole() -->
                <span class="role-badge" id="roleBadge" data-role="<%= esc(loggedUser.getRole()) %>">&#9733; Member</span>
            </div>
        </div>

        <!-- USER DETAILS -->
        <div class="grid">

            <!-- EMAIL CARD -->
            <div class="info-card">
                <div class="info-ico">&#9993;</div>
                <div class="info-text">
                    <small>Email</small>
                    <b><%= esc(loggedUser.getEmail()) %></b>
                </div>
            </div>

            <!-- ROLE CARD -->
            <div class="info-card">
                <div class="info-ico">&#128081;</div>
                <div class="info-text">
                    <small>Account type</small>
                    <b id="roleText"><%= esc(loggedUser.getRole()) %></b>
                </div>
            </div>

            <!-- ADDRESS CARD -->
            <div class="info-card wide">
                <div class="info-ico">&#8982;</div>
                <div class="info-text">
                    <small>Delivery address</small>
                    <b><%= esc(loggedUser.getAddress()) %></b>
                </div>
            </div>

            <!-- MEMBER SINCE CARD -->
            <div class="info-card">
                <div class="info-ico">&#127881;</div>
                <div class="info-text">
                    <small>Member since</small>
                    <b class="date" data-date="<%= esc(loggedUser.getCreatedAt()) %>">--</b>
                </div>
            </div>

            <!-- LAST LOGIN CARD -->
            <div class="info-card">
                <div class="info-ico">&#9201;</div>
                <div class="info-text">
                    <small>Last login</small>
                    <b class="date" data-date="<%= esc(loggedUser.getLastLoginDate()) %>">--</b>
                </div>
            </div>

        </div>

        <!-- ACTION BUTTONS -->
        <div class="actions">
            <a href="<%= request.getContextPath() %>/restaurant" class="btn primary">Browse restaurants</a>
            <a href="<%= request.getContextPath() %>/orders.jsp" class="btn ghost">Your orders</a>
            <a href="cart.html" class="btn ghost">My cart</a>
            <a href="logout" class="btn dark">Logout</a>
        </div>

    </main>

<% } %>


    <!-- ==============================
         FOOTER
    ============================== -->
    <footer class="footer">&copy; 2026 QuickBite. Made with &hearts; for food lovers.</footer>


    <!-- ==============================
         JAVASCRIPT
    ============================== -->
    <script>

        const $ = id => document.getElementById(id);

        // HEADER: cart count from the cart saved by the menu page
        try {
            const cart = JSON.parse(sessionStorage.getItem("qbCart") || "{}");
            $("navCount").textContent = Object.values(cart).reduce((s, i) => s + i.q, 0);
        } catch (e) {}

        // BACKGROUND: floating embers
        const embers = $("embers");
        if (embers) {
            for (let i = 0; i < 16; i++) {
                const e = document.createElement("i");
                e.style.left = Math.random() * 100 + "%";
                e.style.setProperty("--dx", (Math.random() * 120 - 60) + "px");
                e.style.animationDuration = (9 + Math.random() * 10) + "s";
                e.style.animationDelay = (-Math.random() * 18) + "s";
                e.style.width = e.style.height = (3 + Math.random() * 6) + "px";
                embers.appendChild(e);
            }
        }

        // PROFILE: avatar initial, role label and formatted dates
        if ($("userName")) {

            $("avatar").textContent = ($("userName").textContent.trim().charAt(0) || "?").toUpperCase();

            const roles = {
                USER: ["Customer", "\uD83C\uDF7D\uFE0F"],
                DELIVERY_AGENT: ["Delivery Partner", "\uD83D\uDEF5"],
                ADMIN: ["Admin", "\uD83D\uDC51"]
            };
            const role = roles[$("roleBadge").dataset.role] || ["Member", "\u2605"];
            $("roleBadge").textContent = role[1] + " " + role[0];
            $("roleText").textContent = role[0];

            document.querySelectorAll(".date").forEach(el => {
                const raw = (el.dataset.date || "").trim();
                const d = raw ? new Date(raw.replace(" ", "T")) : null;
                el.textContent = (d && !isNaN(d))
                    ? d.toLocaleDateString("en-IN", { day: "numeric", month: "long", year: "numeric" })
                    : "Not available";
            });
        }

    </script>

</body>
</html>
