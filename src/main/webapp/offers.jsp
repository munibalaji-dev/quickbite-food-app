<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>
<%@ page import="com.baluuu.quickbite.models.User" %>
<%!
    private static String escapeHtml(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<% User loggedUser = (User) session.getAttribute("loggedUser"); %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="theme-color" content="#faf8fb">
    <title>Offers | QuickBite</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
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
        body { font-family: "DM Sans", sans-serif; background: var(--bg); color: var(--ink); overflow-x: hidden; }
        h1, h2, h3, .brand-name { font-family: "Bricolage Grotesque", sans-serif; }
        a { color: inherit; text-decoration: none; }
        button { font: inherit; cursor: pointer; }
        img { display: block; max-width: 100%; }
        :focus-visible { outline: 3px solid var(--gold); outline-offset: 3px; }
        ::selection { background: var(--pri); color: #fff; }
        .container { max-width: 1280px; margin: auto; padding: 0 28px; }

        @keyframes fadeUp { from { opacity: 0; transform: translateY(24px); } to { opacity: 1; transform: none; } }
        @keyframes slideFade { 0%, 5% { opacity: 0; } 9%, 26% { opacity: 1; } 32%, 100% { opacity: 0; } }
        @keyframes kenburns { from { transform: scale(1.02); } to { transform: scale(1.18) translate(-2%, -1.5%); } }
        @keyframes foodTicker { to { transform: translateX(-50%); } }

        /* Shared QuickBite header */
        .main-header { position: sticky; top: 0; z-index: 1000; background: rgba(255,255,255,.92); backdrop-filter: blur(18px); border-bottom: 1px solid var(--bd); }
        .navbar { max-width: 1350px; min-height: 78px; margin: auto; padding: 0 35px; display: flex; align-items: center; gap: 24px; }
        .brand { display: flex; align-items: center; gap: 11px; flex-shrink: 0; }
        .logo { width: 46px; height: 46px; filter: drop-shadow(0 8px 14px rgba(255,82,0,.35)); transition: transform .4s; }
        .brand:hover .logo { transform: rotate(-12deg) scale(1.08); }
        .brand-name { font-size: 27px; font-weight: 800; letter-spacing: -1.3px; }
        .brand-name span { color: var(--pri); }
        .food-ticker { flex: 1; min-width: 90px; max-width: 290px; margin-left: 12px; overflow: hidden; mask-image: linear-gradient(90deg, transparent, #000 8%, #000 92%, transparent); }
        .food-ticker-track { display: flex; width: max-content; gap: 8px; animation: foodTicker 28s linear infinite; }
        .food-ticker:hover .food-ticker-track { animation-play-state: paused; }
        .food-ticker img { width: 48px; height: 44px; flex: 0 0 auto; border: 1px solid rgba(255,82,0,.15); border-radius: 11px; object-fit: cover; box-shadow: 0 4px 12px rgba(23,18,31,.12); }
        .nav-menu { display: flex; align-items: center; gap: 24px; margin-left: auto; }
        .nav-item { position: relative; color: #41434a; font-size: 14px; font-weight: 700; white-space: nowrap; transition: color .25s; }
        .nav-item::after { position: absolute; right: 0; bottom: -6px; left: 0; width: 0; height: 2px; content: ""; background: var(--pri); transition: width .3s; }
        .nav-item:hover, .nav-item.active { color: var(--pri); }
        .nav-item:hover::after, .nav-item.active::after { width: 100%; }
        .signin-button { padding: 12px 22px; border-radius: 12px; color: #fff; background: var(--ink); font-size: 13px; font-weight: 700; transition: .3s; }
        .signin-button:hover { background: var(--pri); transform: translateY(-3px); box-shadow: 0 10px 22px rgba(255,82,0,.3); }

        /* Shared photographic hero treatment */
        .hero { position: relative; min-height: 420px; overflow: hidden; color: #fff; background: #0d0a13; }
        .hero-slides, .hero-shade { position: absolute; inset: 0; }
        .hero-slide { position: absolute; inset: -4%; background-position: center; background-size: cover; opacity: 0; animation: slideFade 32s infinite, kenburns 32s linear infinite; }
        .hero-slide:nth-child(1) { background-image: url("https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85"); }
        .hero-slide:nth-child(2) { background-image: url("https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=2400&q=85"); animation-delay: 8s; }
        .hero-slide:nth-child(3) { background-image: url("https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=2400&q=85"); animation-delay: 16s; }
        .hero-slide:nth-child(4) { background-image: url("https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=2400&q=85"); animation-delay: 24s; }
        .hero-shade { background: linear-gradient(90deg, rgba(13,10,19,.94) 12%, rgba(13,10,19,.65) 58%, rgba(13,10,19,.42)), linear-gradient(0deg, rgba(255,82,0,.2), transparent 55%); }
        .hero-content { position: relative; z-index: 1; max-width: 1280px; min-height: 420px; margin: auto; padding: 58px 28px 66px; display: flex; align-items: center; }
        .hero-copy { max-width: 720px; animation: fadeUp .8s both; }
        .hero-tag { display: inline-flex; align-items: center; gap: 9px; padding: 8px 14px; border: 1px solid rgba(255,255,255,.26); border-radius: 30px; color: #fff; background: rgba(255,255,255,.12); backdrop-filter: blur(10px); font-size: 12px; font-weight: 700; }
        .hero-tag span { width: 8px; height: 8px; border-radius: 50%; background: #48d597; box-shadow: 0 0 0 4px rgba(72,213,151,.17); }
        .hero h1 { max-width: 680px; margin: 20px 0 14px; font-size: clamp(42px, 5.6vw, 72px); font-weight: 800; line-height: 1; letter-spacing: -2.8px; }
        .hero h1 span { color: #ffb627; }
        .hero-copy p { max-width: 490px; color: #e1dce7; font-size: 15px; line-height: 1.75; }
        .hero-actions { display: flex; align-items: center; gap: 18px; flex-wrap: wrap; margin-top: 24px; }
        .hero-button { display: inline-flex; align-items: center; gap: 10px; padding: 13px 20px; border-radius: 12px; color: #fff; background: linear-gradient(135deg, var(--pri), #ff7a3d); box-shadow: 0 12px 26px rgba(255,82,0,.28); font-size: 13px; font-weight: 700; transition: transform .25s, box-shadow .25s; }
        .hero-button:hover { transform: translateY(-3px); box-shadow: 0 17px 32px rgba(255,82,0,.4); }
        .hero-note { color: #e1dce7; font-size: 12px; }
        .hero-note strong { color: #ffcf5a; }

        /* Offers */
        .offers-section { padding: 48px 0 76px; }
        .section-head { display: flex; align-items: end; justify-content: space-between; gap: 18px; margin-bottom: 24px; }
        .section-head h2 { font-size: 32px; letter-spacing: -1px; }
        .section-head p { margin-top: 6px; color: var(--mut); font-size: 14px; }
        .offer-count { display: inline-flex; align-items: center; gap: 8px; padding: 8px 13px; border-radius: 24px; color: var(--green); background: #e8f6ee; font-size: 12px; font-weight: 700; white-space: nowrap; }
        .count-dot { width: 7px; height: 7px; border-radius: 50%; background: var(--green); }
        .filters { display: flex; gap: 10px; margin-bottom: 20px; overflow-x: auto; scrollbar-width: none; }
        .filters::-webkit-scrollbar { display: none; }
        .filter { flex: 0 0 auto; padding: 10px 16px; border: 1.5px solid var(--bd); border-radius: 30px; color: #41434a; background: #fff; font-size: 13px; font-weight: 700; transition: .25s; }
        .filter:hover { border-color: var(--pri); color: var(--pri); transform: translateY(-2px); }
        .filter.active { border-color: var(--ink); color: #fff; background: var(--ink); }
        .offer-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px; }
        .offer-card { position: relative; min-width: 0; padding: 24px; overflow: hidden; border: 1px solid var(--bd); border-radius: 22px; background: #fff; box-shadow: 0 12px 30px -22px rgba(23,18,31,.35); transition: transform .3s, box-shadow .3s, border-color .3s; animation: fadeUp .5s both; }
        .offer-card:hover { transform: translateY(-5px); border-color: #ffd9c6; box-shadow: 0 22px 40px -22px rgba(23,18,31,.35); }
        .offer-card[hidden] { display: none; }
        .offer-top { display: flex; align-items: center; justify-content: space-between; gap: 10px; }
        .offer-type { color: var(--pri); font-size: 11px; font-weight: 800; letter-spacing: .8px; text-transform: uppercase; }
        .offer-status { padding: 6px 10px; border-radius: 20px; color: #8a5700; background: #fff5d9; font-size: 10px; font-weight: 700; white-space: nowrap; }
        .offer-status.green { color: var(--green); background: #e8f6ee; }
        .offer-value { margin: 22px 0 4px; color: var(--pri); font-family: "Bricolage Grotesque", sans-serif; font-size: 48px; font-weight: 800; line-height: 1; letter-spacing: -2px; }
        .offer-value small { margin-left: 7px; color: var(--mut); font-family: "DM Sans", sans-serif; font-size: 12px; font-weight: 700; letter-spacing: .5px; }
        .offer-card h3 { margin: 9px 0 7px; font-size: 21px; letter-spacing: -.5px; }
        .offer-card p { color: var(--mut); font-size: 13px; line-height: 1.65; }
        .coupon-bar { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-top: 20px; padding: 12px 13px; border: 1px dashed #ffc4a5; border-radius: 14px; background: #fff8f4; }
        .coupon-label { display: block; margin-bottom: 3px; color: var(--mut); font-size: 9px; font-weight: 700; letter-spacing: 1px; }
        .coupon-code { color: var(--ink); font-size: 16px; font-weight: 800; letter-spacing: 1.2px; }
        .copy-btn, .browse-link { display: inline-flex; align-items: center; justify-content: center; gap: 8px; padding: 10px 14px; border: 0; border-radius: 10px; color: #fff; background: var(--pri); font-size: 12px; font-weight: 700; transition: background .2s, transform .2s; }
        .copy-btn:hover, .browse-link:hover { background: #e64900; transform: translateY(-2px); }
        .copy-btn.copied { background: var(--green); }
        .browse-link { margin-top: 20px; }
        .offer-terms { display: block; margin-top: 13px; color: #96909d; font-size: 11px; }
        .details { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; margin-top: 30px; }
        .detail { padding: 18px; border: 1px solid var(--bd); border-radius: 16px; background: rgba(255,255,255,.72); }
        .detail strong { display: block; margin-bottom: 5px; font-size: 13px; }
        .detail p { color: var(--mut); font-size: 12px; line-height: 1.6; }
        .detail a { color: var(--pri); font-weight: 700; }
        .help-line { display: flex; align-items: center; justify-content: space-between; gap: 15px; margin-top: 28px; padding-top: 20px; border-top: 1px solid var(--bd); }
        .help-line p { color: var(--mut); font-size: 13px; }
        .help-line a { color: var(--pri); font-size: 13px; font-weight: 700; }
        .help-line a:hover { text-decoration: underline; }
        .toast { position: fixed; right: 22px; bottom: 22px; z-index: 10; padding: 13px 17px; border-radius: 12px; color: #fff; background: var(--ink); box-shadow: 0 10px 30px rgba(0,0,0,.2); font-size: 13px; opacity: 0; pointer-events: none; transform: translateY(8px); transition: .2s; }
        .toast.show { opacity: 1; transform: none; }
        .footer { padding: 24px 0; color: #85878c; background: #120e19; font-size: 12px; }
        .footer-in { display: flex; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
        .footer a { color: #fff; font-weight: 700; }

        @media (max-width: 900px) {
            .offer-grid { grid-template-columns: 1fr; }
            .details { grid-template-columns: 1fr; gap: 10px; }
        }
        @media (max-width: 760px) {
            .navbar { flex-wrap: wrap; padding: 12px 17px; gap: 12px; }
            .food-ticker { max-width: none; margin-left: 0; }
            .nav-menu { width: 100%; margin-left: 0; justify-content: space-between; gap: 16px; padding-top: 12px; border-top: 1px solid #eee; overflow-x: auto; }
            .nav-item { font-size: 12px; }
            .container, .hero-content { padding-right: 17px; padding-left: 17px; }
            .hero, .hero-content { min-height: 390px; }
            .hero-content { padding-top: 45px; padding-bottom: 48px; }
            .hero h1 { font-size: clamp(40px, 10vw, 58px); letter-spacing: -2px; }
            .hero-copy p { font-size: 14px; }
            .offers-section { padding: 36px 0 55px; }
            .section-head { align-items: flex-start; }
            .section-head h2 { font-size: 27px; }
            .section-head p { max-width: 300px; line-height: 1.5; }
            .offer-count { padding: 7px 9px; font-size: 10px; }
            .offer-card { padding: 20px; }
        }
        @media (max-width: 480px) {
            .brand-name { font-size: 24px; }
            .hero { min-height: 410px; }
            .hero-content { min-height: 410px; }
            .hero h1 { font-size: 42px; }
            .hero-actions { align-items: flex-start; flex-direction: column; gap: 12px; }
            .section-head { flex-direction: column; }
            .offer-count { display: none; }
            .offer-value { font-size: 42px; }
            .coupon-bar { align-items: flex-start; flex-direction: column; }
            .copy-btn { width: 100%; }
            .help-line { align-items: flex-start; flex-direction: column; }
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { scroll-behavior: auto !important; animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
            .hero-slide:first-child { opacity: 1; }
        }
    </style>
</head>
<body>
    <header class="main-header">
        <nav class="navbar" aria-label="Main navigation">
            <a href="restaurant" class="brand" aria-label="QuickBite home">
                <svg class="logo" viewBox="0 0 48 48" aria-hidden="true">
                    <defs>
                        <linearGradient id="logoGradient" x1="0" y1="0" x2="1" y2="1">
                            <stop offset="0" stop-color="#ff8a3d"/>
                            <stop offset="1" stop-color="#e64000"/>
                        </linearGradient>
                    </defs>
                    <rect width="48" height="48" rx="15" fill="url(#logoGradient)"/>
                    <circle cx="22" cy="22" r="10.5" fill="none" stroke="#fff" stroke-width="4.5"/>
                    <path d="M28 28.5 L37 37.5" stroke="#fff" stroke-width="4.5" stroke-linecap="round"/>
                    <path d="M25 11 L19 23 H25 L22 33 L32 19 H26 Z" fill="#ffd45a" stroke="#e64000" stroke-width="1.2" stroke-linejoin="round" transform="translate(-1 0)"/>
                </svg>
                <span class="brand-name">Quick<span>Bite</span></span>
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
                    <img src="https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1473093295043-cdd812d0e601?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1551024506-0bccd828d307?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1625220194771-7ebdea0b70b9?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                    <img src="https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&amp;fit=crop&amp;w=120&amp;q=70" alt="">
                </div>
            </div>
            <div class="nav-menu">
                <a href="restaurant" class="nav-item">Home</a>
                <a href="offers.jsp" class="nav-item active" aria-current="page">Offers</a>
                <a href="help.html" class="nav-item">Help</a>
                <a href="cart.jsp" class="nav-item">Cart</a>
                <% if (loggedUser == null) { %>
                    <a href="login.html" class="signin-button">Sign In</a>
                <% } else { %>
                    <% if (loggedUser.getRole() == com.baluuu.quickbite.models.Role.ADMIN) { %>
                        <a href="<%= request.getContextPath() %>/admin" class="nav-item">Admin dashboard</a>
                    <% } %>
                    <a href="profile.jsp" class="nav-item">Hi, <%= escapeHtml(loggedUser.getName()) %></a>
                    <a href="logout" class="signin-button">Logout</a>
                <% } %>
            </div>
        </nav>
    </header>

    <main>
        <section class="hero">
            <div class="hero-slides" aria-hidden="true">
                <div class="hero-slide"></div>
                <div class="hero-slide"></div>
                <div class="hero-slide"></div>
                <div class="hero-slide"></div>
            </div>
            <div class="hero-shade" aria-hidden="true"></div>
            <div class="hero-content">
                <div class="hero-copy">
                    <div class="hero-tag"><span></span> GOOD FOOD, BETTER VALUE</div>
                    <h1>Your favourites,<br><span>for a little less.</span></h1>
                    <p>Find a deal for your next meal, copy the code, and enjoy something delicious for less.</p>
                    <div class="hero-actions">
                        <a class="hero-button" href="#offers">Explore offers <span aria-hidden="true">&rarr;</span></a>
                        <span class="hero-note">Use <strong>QUICK50</strong> for 50% off up to &#8377;100</span>
                    </div>
                </div>
            </div>
        </section>

        <section class="offers-section container" id="offers">
            <div class="section-head">
                <div>
                    <h2>Offers for your next order</h2>
                    <p>Simple ways to make a good meal even better.</p>
                </div>
                <span class="offer-count" id="offerCount" aria-live="polite"><span class="count-dot"></span> 2 offers available</span>
            </div>

            <div class="filters" role="group" aria-label="Filter offers">
                <button class="filter active" type="button" data-filter="all">All offers</button>
                <button class="filter" type="button" data-filter="coupon">Coupon codes</button>
                <button class="filter" type="button" data-filter="restaurant">Restaurant picks</button>
            </div>

            <div class="offer-grid" id="offerGrid">
                <article class="offer-card" data-category="coupon">
                    <div class="offer-top">
                        <span class="offer-type">QuickBite special</span>
                        <span class="offer-status">Limited-time deal</span>
                    </div>
                    <div class="offer-value">50%<small>OFF UP TO &#8377;100</small></div>
                    <h3>A little something off your order</h3>
                    <p>Add your favourite meal and apply this code at checkout to save on your order.</p>
                    <div class="coupon-bar">
                        <div><span class="coupon-label">YOUR COUPON CODE</span><strong class="coupon-code">QUICK50</strong></div>
                        <button class="copy-btn" type="button" data-code="QUICK50">Copy code</button>
                    </div>
                    <small class="offer-terms">Terms apply. Check your final total at checkout.</small>
                </article>
                <article class="offer-card" data-category="restaurant">
                    <div class="offer-top">
                        <span class="offer-type">Restaurant specials</span>
                        <span class="offer-status green">Fresh picks</span>
                    </div>
                    <div class="offer-value">Local<small>RESTAURANT DEALS</small></div>
                    <h3>Find something delicious nearby</h3>
                    <p>Browse restaurants for featured dishes and local promotions. Offers may vary by restaurant.</p>
                    <a class="browse-link" href="restaurant">Browse restaurants <span aria-hidden="true">&rarr;</span></a>
                    <small class="offer-terms">New picks are waiting in the restaurant listings.</small>
                </article>
            </div>

            <div class="details">
                <article class="detail">
                    <strong>How to use a code</strong>
                    <p>Copy QUICK50, add your meal, and enter it in the coupon field in your <a href="cart.jsp">cart</a>.</p>
                </article>
                <article class="detail">
                    <strong>Find local specials</strong>
                    <p>Look for featured offers on restaurant listings and menus. Promotions can vary by restaurant.</p>
                </article>
                <article class="detail">
                    <strong>Before you order</strong>
                    <p>Offer availability may vary. Check the final total in your cart before placing an order.</p>
                </article>
            </div>
            <div class="help-line">
                <p>Need a hand with an offer? We’re happy to help.</p>
                <a href="help.html">Visit Help &amp; Support &nbsp;&rarr;</a>
            </div>
        </section>
    </main>

    <div class="toast" id="copyToast" role="status" aria-live="polite">Coupon code copied</div>
    <footer class="footer">
        <div class="container footer-in">
            <span>&copy; QuickBite. Good food, right on time.</span>
            <span><a href="restaurant">Home</a> &nbsp;&middot;&nbsp; <a href="offers.jsp">Offers</a> &nbsp;&middot;&nbsp; <a href="help.html">Help</a></span>
        </div>
    </footer>
    <script>
        (function () {
            var filters = Array.prototype.slice.call(document.querySelectorAll(".filter"));
            var cards = Array.prototype.slice.call(document.querySelectorAll(".offer-card"));
            var count = document.getElementById("offerCount");
            var toast = document.getElementById("copyToast");
            var toastTimer;

            filters.forEach(function (button) {
                button.addEventListener("click", function () {
                    var selected = button.dataset.filter;
                    var visible = 0;
                    filters.forEach(function (item) { item.classList.toggle("active", item === button); });
                    cards.forEach(function (card) {
                        card.hidden = selected !== "all" && card.dataset.category !== selected;
                        if (!card.hidden) visible++;
                    });
                    count.innerHTML = '<span class="count-dot"></span> ' + visible + (visible === 1 ? " offer available" : " offers available");
                });
            });

            document.querySelectorAll(".copy-btn").forEach(function (button) {
                button.addEventListener("click", function () {
                    var code = button.dataset.code;
                    function showCopied() {
                        button.textContent = "Copied";
                        button.classList.add("copied");
                        toast.textContent = code + " copied to clipboard";
                        toast.classList.add("show");
                        window.clearTimeout(toastTimer);
                        toastTimer = window.setTimeout(function () {
                            button.textContent = "Copy code";
                            button.classList.remove("copied");
                            toast.classList.remove("show");
                        }, 2200);
                    }
                    if (navigator.clipboard && window.isSecureContext) {
                        navigator.clipboard.writeText(code).then(showCopied, function () {
                            window.prompt("Copy this coupon code:", code);
                        });
                    } else {
                        window.prompt("Copy this coupon code:", code);
                    }
                });
            });
        }());
    </script>
</body>
</html>
