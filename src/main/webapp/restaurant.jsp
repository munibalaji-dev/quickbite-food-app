
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" isELIgnored="true"%>
<%@ page import="com.baluuu.quickbite.models.User" %>
<% User loggedUser = (User) session.getAttribute("loggedUser"); %>
<%@ page import="com.baluuu.quickbite.models.Restaurant" %>
<%@ page import="java.util.List" %>

<%!
    /* Escapes text so names/addresses cannot break the HTML */
    private static String esc(Object o) {
        if (o == null) return "";
        return String.valueOf(o)
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    /* Safe image URL: handles null, full https URLs and leading slashes */
    private static String imageSrc(jakarta.servlet.http.HttpServletRequest req, String path) {
        if (path == null || path.trim().isEmpty()) return "";
        path = path.trim();
        if (path.startsWith("http://") || path.startsWith("https://")) return esc(path);
        return esc(req.getContextPath() + "/" + path.replaceFirst("^/+", ""));
    }

    /* Works whether your getter is isActive(), getIsActive() or isIsActive() */
    private static boolean active(Object r) {
        for (String n : new String[]{"isActive", "getIsActive", "isIsActive", "getActive"}) {
            try {
                Object v = r.getClass().getMethod(n).invoke(r);
                if (v instanceof Boolean) return (Boolean) v;
            } catch (Exception ignored) { }
        }
        return true;
    }

    /* deliveryTime is a Timestamp: minutes from now if it is in the near future, otherwise -1 */
    private static long minutesAway(java.sql.Timestamp t) {
        if (t == null) return -1;
        long m = (t.getTime() - System.currentTimeMillis()) / 60000;
        return (m > 0 && m <= 240) ? m : -1;
    }

    /* Text shown on the card: "35 mins" or the stored time, e.g. "7:30 PM" */
    private static String etaText(java.sql.Timestamp t) {
        if (t == null) return "--";
        long m = minutesAway(t);
        if (m > 0) return m + " mins";
        return t.toLocalDateTime().format(java.time.format.DateTimeFormatter.ofPattern("h:mm a"));
    }
%>

<%
    @SuppressWarnings("unchecked")
    List<Restaurant> allRestaurants = (List<Restaurant>) request.getAttribute("allRestaurants");
    int restaurantCount = (allRestaurants == null) ? 0 : allRestaurants.size();
    String home = request.getContextPath() + "/restaurant";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QuickBite | Restaurants</title>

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
        button, input { font-family: inherit; }
        button { cursor: pointer; }
        img { display: block; max-width: 100%; }
        :focus-visible { outline: 3px solid var(--gold); outline-offset: 3px; }
        ::selection { background: var(--pri); color: #fff; }
        .container { max-width: 1280px; margin: auto; padding: 0 28px; }

        @keyframes fadeUp { from { opacity: 0; transform: translateY(28px); } to { opacity: 1; transform: none; } }
        @keyframes slideFade { 0% { opacity: 0; } 6% { opacity: 1; } 25% { opacity: 1; } 31% { opacity: 0; } 100% { opacity: 0; } }
        @keyframes kenburns { 0% { transform: scale(1.02); } 100% { transform: scale(1.22) translate(-2%, -1.5%); } }
        @keyframes bob { 50% { transform: translateY(-16px) rotate(4deg); } }
        @keyframes spinSlow { to { transform: rotate(360deg); } }
        @keyframes ember { 0% { transform: translateY(0) scale(.6); opacity: 0; } 15% { opacity: .9; } 100% { transform: translateY(-110vh) translateX(var(--dx)) scale(1.2); opacity: 0; } }
        @keyframes wordIn { from { opacity: 0; transform: translateY(24px); filter: blur(6px); } to { opacity: 1; transform: none; filter: none; } }
        @keyframes pulse { 40% { transform: scale(1.5); } }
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
        .location-box { display: flex; align-items: center; gap: 10px; flex: 1; margin-left: 18px; min-width: 0; padding: 8px 10px; border: 0; border-radius: 12px; color: inherit; background: transparent; text-align: left; cursor: pointer; transition: background .2s; }
        .location-box:hover { background: var(--pri-l); }
        .location-icon { color: var(--pri); font-size: 23px; }
        .location-details { display: flex; flex: 1; flex-direction: column; gap: 3px; min-width: 0; }
        .location-details strong { font-size: 13px; border-bottom: 2px solid var(--pri); width: fit-content; }
        .location-details span { max-width: 230px; overflow: hidden; color: var(--mut); font-size: 12px; text-overflow: ellipsis; white-space: nowrap; }
        .location-chevron { color: var(--pri); font-size: 13px; }
        .location-overlay[hidden] { display: none; }
        .location-overlay { position: fixed; inset: 0; z-index: 2000; display: grid; place-items: center; padding: 20px; background: rgba(15,11,18,.62); backdrop-filter: blur(5px); }
        .location-dialog { width: min(100%, 500px); max-height: min(680px, calc(100vh - 40px)); overflow: auto; padding: 26px; border: 1px solid rgba(255,255,255,.65); border-radius: 22px; background: #fff; box-shadow: 0 30px 90px rgba(0,0,0,.32); animation: fadeUp .22s both; }
        .location-dialog-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16px; }
        .location-dialog h2 { margin: 0; font-size: 25px; letter-spacing: -.7px; }
        .location-dialog-intro { margin: 7px 0 19px; color: var(--mut); font-size: 13px; line-height: 1.6; }
        .location-close { width: 36px; height: 36px; flex: 0 0 auto; border: 1px solid var(--bd); border-radius: 11px; color: var(--ink); background: white; font-size: 21px; line-height: 1; }
        .location-close:hover { color: var(--pri); background: var(--pri-l); }
        .location-form { display: flex; gap: 9px; }
        .location-input-wrap { position: relative; flex: 1; min-width: 0; }
        .location-input-wrap::before { position: absolute; top: 50%; left: 14px; color: var(--mut); content: "⌕"; font-size: 20px; transform: translateY(-53%); }
        .location-input { width: 100%; height: 48px; padding: 0 13px 0 40px; border: 1px solid var(--bd); border-radius: 11px; color: var(--ink); background: #fff; outline: 0; font-size: 13px; }
        .location-input:focus { border-color: var(--pri); box-shadow: 0 0 0 3px rgba(255,82,0,.12); }
        .location-submit { flex: 0 0 auto; padding: 0 15px; border: 0; border-radius: 11px; color: white; background: var(--pri); font-size: 12px; font-weight: 700; }
        .location-submit:hover { background: #e84900; }
        .location-current { display: flex; align-items: center; gap: 11px; width: 100%; margin-top: 12px; padding: 13px; border: 1px solid #f3e7df; border-radius: 12px; color: var(--ink); background: #fffaf7; text-align: left; }
        .location-current:hover { border-color: #ffc9ad; background: #fff5ee; }
        .current-icon { width: 36px; height: 36px; display: grid; flex: 0 0 auto; place-items: center; border-radius: 11px; color: var(--pri); background: var(--pri-l); font-size: 19px; }
        .location-current strong, .location-current small { display: block; }
        .location-current strong { font-size: 13px; }
        .location-current small { margin-top: 3px; color: var(--mut); font-size: 11px; }
        .suggestion-heading { margin: 22px 0 9px; color: var(--mut); font-size: 11px; font-weight: 700; letter-spacing: .7px; text-transform: uppercase; }
        .location-suggestions { display: grid; gap: 5px; }
        .location-suggestion { display: flex; align-items: center; gap: 11px; width: 100%; padding: 11px 9px; border: 0; border-radius: 10px; color: var(--ink); background: white; text-align: left; }
        .location-suggestion:hover { background: #faf7f5; }
        .suggestion-pin { width: 30px; color: var(--pri); text-align: center; font-size: 17px; }
        .location-suggestion strong, .location-suggestion small { display: block; }
        .location-suggestion strong { font-size: 12px; }
        .location-suggestion small { margin-top: 3px; color: var(--mut); font-size: 10px; }
        .location-empty { display: none; padding: 13px 8px; color: var(--mut); font-size: 12px; }
        .location-status { min-height: 18px; margin: 12px 0 0; color: var(--mut); font-size: 11px; line-height: 1.5; }
        .location-status.error { color: #b42318; }
        body.location-open { overflow: hidden; }
        .nav-menu { display: flex; align-items: center; gap: 24px; }
        .nav-item { position: relative; font-size: 14px; font-weight: 700; color: #41434a; white-space: nowrap; transition: .25s; }
        .nav-item::after { content: ""; position: absolute; left: 0; bottom: -6px; width: 0; height: 2px; background: var(--pri); transition: .3s; }
        .nav-item:hover, .nav-item.active { color: var(--pri); }
        .nav-item:hover::after, .nav-item.active::after { width: 100%; }
        .cart-count { background: var(--pri); color: #fff; border-radius: 20px; font-size: 11px; padding: 2px 7px; margin-left: 3px; }
        .signin-button { background: var(--ink); color: #fff; padding: 12px 22px; border-radius: 12px; font-size: 13px; font-weight: 700; transition: .3s; }
        .signin-button:hover { background: var(--pri); transform: translateY(-3px); box-shadow: 0 10px 22px rgba(255,82,0,.3); }

        /* ==============================
           HERO SECTION (home page only)
        ============================== */
        .hero { position: relative; overflow: hidden; color: #fff; padding: 90px 0 100px; background: #0d0a13; }
        .slide { position: absolute; inset: -4%; background-size: cover; background-position: center; opacity: 0; animation: slideFade 32s infinite, kenburns 32s linear infinite; will-change: transform, opacity; }
        .slide:nth-child(1) { background-image: url('https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=2400&q=85'); }
        .slide:nth-child(2) { background-image: url('https://images.unsplash.com/photo-1504674900247-0877df9cc836?auto=format&fit=crop&w=2400&q=85'); animation-delay: 8s; }
        .slide:nth-child(3) { background-image: url('https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=2400&q=85'); animation-delay: 16s; }
        .slide:nth-child(4) { background-image: url('https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=2400&q=85'); animation-delay: 24s; }
        .hero::before { content: ""; position: absolute; inset: 0; z-index: 1; background: linear-gradient(90deg, rgba(13,10,19,.94) 15%, rgba(13,10,19,.55) 60%, rgba(13,10,19,.8)), linear-gradient(0deg, rgba(255,82,0,.22), transparent 45%); }
        .embers { position: absolute; inset: 0; z-index: 1; pointer-events: none; overflow: hidden; }
        .embers i { position: absolute; bottom: -20px; border-radius: 50%; background: radial-gradient(circle, #ffd27a, #ff5200 70%); box-shadow: 0 0 12px 3px rgba(255,120,40,.6); opacity: 0; animation: ember linear infinite; }
        .hero-content { position: relative; z-index: 2; max-width: 1280px; margin: auto; padding: 0 28px; display: flex; justify-content: space-between; align-items: center; gap: 40px; }
        .hero-left { flex: 1; animation: fadeUp 1s both; }
        .hero-tag { display: inline-flex; align-items: center; gap: 8px; background: rgba(255,255,255,.12); border: 1px solid rgba(255,255,255,.25); backdrop-filter: blur(12px); padding: 9px 17px; border-radius: 30px; font-size: 12px; font-weight: 700; letter-spacing: .5px; margin-bottom: 22px; }
        .hero-tag b { width: 8px; height: 8px; border-radius: 50%; background: #3ddc84; box-shadow: 0 0 0 4px rgba(61,220,132,.25); }
        .hero-left h1 { font-size: clamp(42px, 5.6vw, 86px); line-height: 1; letter-spacing: -3px; font-weight: 800; max-width: 720px; }
        .hero-left h1 .word { display: inline-block; background: linear-gradient(90deg,#ff7a3d,#ffb627); -webkit-background-clip: text; background-clip: text; color: transparent; animation: wordIn .7s both; }
        .hero-left p { margin-top: 20px; font-size: 16px; line-height: 1.8; color: #ddd5e8; max-width: 500px; }
        .hero-search { background: #fff; max-width: 620px; height: 66px; display: flex; align-items: center; margin-top: 30px; border-radius: 18px; box-shadow: 0 25px 55px rgba(0,0,0,.45); overflow: hidden; transition: .3s; }
        .hero-search:focus-within { box-shadow: 0 0 0 4px rgba(255,82,0,.45), 0 25px 55px rgba(0,0,0,.45); }
        .hero-search .si { padding-left: 20px; font-size: 22px; color: var(--pri); }
        .hero-search input { flex: 1; min-width: 0; height: 100%; border: 0; outline: 0; padding: 15px; font-size: 15px; color: var(--ink); }
        .hero-search button { height: 48px; margin-right: 9px; padding: 0 26px; border: 0; border-radius: 12px; background: linear-gradient(135deg,var(--pri),#ff7a3d); color: #fff; font-weight: 700; font-size: 14px; transition: .3s; }
        .hero-search button:hover { box-shadow: 0 8px 20px rgba(255,82,0,.5); transform: scale(1.04); }
        .stats { display: flex; gap: 38px; margin-top: 32px; }
        .stats b { display: block; font: 800 28px 'Bricolage Grotesque'; }
        .stats span { font-size: 12px; color: #c4bad3; }
        .hero-right { position: relative; width: 420px; height: 400px; flex-shrink: 0; }
        .dish { position: absolute; border-radius: 50%; background-size: cover; background-position: center; border: 5px solid rgba(255,255,255,.9); box-shadow: 0 30px 60px rgba(0,0,0,.6), 0 0 0 10px rgba(255,255,255,.06); animation: bob 6s ease-in-out infinite; }
        .dish::after { content: ""; position: absolute; inset: -14px; border-radius: 50%; border: 1.5px dashed rgba(255,255,255,.35); animation: spinSlow 18s linear infinite; }
        .d1 { width: 230px; height: 230px; right: 60px; top: 0; background-image: url('https://images.unsplash.com/photo-1589302168068-964664d93dc0?auto=format&fit=crop&w=600&q=80'); }
        .d2 { width: 130px; height: 130px; left: 10px; top: 190px; animation-delay: -2s; background-image: url('https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=400&q=80'); }
        .d3 { width: 150px; height: 150px; right: 0; bottom: 0; animation-delay: -4s; background-image: url('https://images.unsplash.com/photo-1565958011703-44f9829ba187?auto=format&fit=crop&w=400&q=80'); }

        /* ==============================
           CATEGORY SECTION (home page only)
        ============================== */
        .category-section { background: #fff; padding: 50px 0 46px; border-bottom: 1px solid var(--bd); }
        .section-title { font-size: 28px; font-weight: 800; letter-spacing: -1px; }
        .section-subtitle { color: var(--mut); font-size: 14px; margin-top: 7px; }
        .category-row { display: flex; gap: 26px; overflow-x: auto; padding: 26px 4px 8px; scrollbar-width: none; }
        .category-card { flex: 0 0 auto; display: flex; flex-direction: column; align-items: center; gap: 12px; background: none; border: 0; font-size: 13px; font-weight: 700; color: #393a40; }
        .category-image { width: 104px; height: 104px; border-radius: 50%; padding: 4px; background: #fff; border: 2px solid transparent; box-shadow: 0 8px 22px rgba(23,18,31,.14); transition: .4s; }
        .category-image img { width: 100%; height: 100%; object-fit: cover; border-radius: 50%; transition: transform .6s; }
        .category-card:hover .category-image, .category-card.on .category-image { transform: translateY(-8px); border-color: var(--pri); box-shadow: 0 16px 30px rgba(255,82,0,.28); }
        .category-card:hover img { transform: scale(1.14); }
        .category-card.on { color: var(--pri); }

        /* ==============================
           RESTAURANT SECTION
        ============================== */
        .restaurant-section { padding: 50px 0 90px; background: #fff; }
        .page-title { font-size: 40px; font-weight: 800; letter-spacing: -1.5px; }
        .page-sub { color: #55565d; font-size: 16px; margin-top: 8px; }

        /* FILTER CHIPS */
        .filter-container { display: flex; gap: 12px; flex-wrap: wrap; margin: 26px 0 30px; }
        .filter-chip { position: relative; display: inline-flex; align-items: center; gap: 9px; border: 1.5px solid #e3dde9; background: #fff; border-radius: 40px; padding: 12px 20px; font-size: 14px; font-weight: 500; color: #3c3846; transition: .3s; }
        .filter-chip:hover { border-color: var(--pri); color: var(--pri); transform: translateY(-2px); box-shadow: 0 8px 18px -8px rgba(255,82,0,.4); }
        .filter-chip.active { background: var(--ink); border-color: var(--ink); color: #fff; }
        .menu-wrap { position: relative; }
        .dropdown { position: absolute; top: calc(100% + 8px); left: 0; z-index: 20; min-width: 200px; background: #fff; border: 1px solid var(--bd); border-radius: 16px; padding: 8px; box-shadow: 0 24px 50px -12px rgba(23,18,31,.3); opacity: 0; visibility: hidden; transform: translateY(-8px); transition: .25s; }
        .menu-wrap.open .dropdown { opacity: 1; visibility: visible; transform: none; }
        .dropdown button { display: block; width: 100%; text-align: left; border: 0; background: none; padding: 11px 14px; border-radius: 10px; font-size: 14px; color: #3c3846; }
        .dropdown button:hover { background: var(--pri-l); color: var(--pri); }

        .grid-title { font-size: 26px; font-weight: 800; letter-spacing: -.8px; margin-bottom: 24px; display: flex; align-items: center; gap: 14px; flex-wrap: wrap; }
        .count { background: var(--pri-l); color: var(--pri); border-radius: 30px; padding: 6px 14px; font: 700 13px 'DM Sans'; letter-spacing: 0; }

        /* RESTAURANT GRID (cards repeat here) */
        .restaurant-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(260px, 1fr)); gap: 34px 26px; }

        /* RESTAURANT CARD */
        .restaurant-link { display: block; min-width: 0; perspective: 900px; animation: fadeUp .7s both; }
        .restaurant-card { position: relative; background: #fff; border-radius: 24px; padding: 8px 8px 14px; border: 1px solid transparent; transition: transform .25s ease-out, box-shadow .4s, border-color .4s; transform-style: preserve-3d; will-change: transform; }
        .restaurant-card:hover { box-shadow: 0 26px 55px -14px rgba(23,18,31,.3); border-color: #ffd9c6; }
        .restaurant-photo { position: relative; aspect-ratio: 3 / 2; overflow: hidden; border-radius: 20px; background: linear-gradient(135deg,#ff7a3d,#ffb627); }
        .restaurant-photo img { width: 100%; height: 100%; object-fit: cover; transition: transform .9s cubic-bezier(.2,.8,.2,1); }
        .restaurant-card:hover .restaurant-photo img { transform: scale(1.12); }
        .image-overlay { position: absolute; inset: 0; background: linear-gradient(to top, rgba(10,6,16,.88), rgba(10,6,16,.04) 58%, transparent); }
        .restaurant-photo::after { content: ""; position: absolute; top: 0; left: -70%; width: 40%; height: 100%; background: linear-gradient(100deg, transparent, rgba(255,255,255,.28), transparent); transform: skewX(-18deg); }
        .restaurant-card:hover .restaurant-photo::after { animation: shine .9s; }
        .promo-badge { position: absolute; top: 11px; left: 11px; z-index: 2; background: linear-gradient(135deg,#ffcf5a,#f5a623); color: #3a2600; font-size: 10.5px; font-weight: 700; padding: 5px 10px; border-radius: 30px; box-shadow: 0 4px 12px rgba(0,0,0,.25); }
        .heart-icon { position: absolute; top: 10px; right: 10px; z-index: 3; width: 34px; height: 34px; border-radius: 50%; border: 0; background: rgba(255,255,255,.95); color: #444; font-size: 18px; display: grid; place-items: center; box-shadow: 0 4px 12px rgba(0,0,0,.2); transition: .3s; }
        .heart-icon:hover { transform: scale(1.18); }
        .heart-icon.on { background: var(--pri); color: #fff; animation: pulse .5s; }
        .discount-label { position: absolute; left: 14px; bottom: 11px; z-index: 2; color: #fff; font: 800 19px 'Bricolage Grotesque'; letter-spacing: -.4px; text-transform: uppercase; line-height: 1.1; }
        .discount-label small { display: block; font: 700 10px 'DM Sans'; letter-spacing: .8px; margin-top: 3px; opacity: .85; }
        .restaurant-content { padding: 12px 8px 0; }
        .restaurant-name { font-size: 18px; font-weight: 800; letter-spacing: -.4px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; margin-bottom: 4px; }
        .delivery-details { display: flex; align-items: center; gap: 7px; font-size: 14px; font-weight: 700; color: #2b2b33; margin-bottom: 3px; white-space: nowrap; }
        .rating-badge { display: inline-grid; place-items: center; width: 19px; height: 19px; border-radius: 50%; background: var(--green); color: #fff; font-size: 10px; }
        .detail-dot { color: #aaa; }
        .cuisine-text, .location-text { font-size: 14px; color: #6a6577; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .location-text { color: #85858b; margin-top: 2px; }
        .restaurant-card::before { content: ""; position: absolute; inset: 0; z-index: 4; pointer-events: none; border-radius: 24px; background: radial-gradient(circle at var(--mx,50%) var(--my,0%), rgba(255,255,255,.35), transparent 45%); opacity: 0; transition: .3s; }
        .restaurant-card:hover::before { opacity: .45; }
        .restaurant-link.closed { pointer-events: none; }
        .restaurant-link.closed .restaurant-photo img { filter: grayscale(1); opacity: .55; }
        .closed-tag { background: #2b2b33; color: #fff; }

        /* EMPTY STATE */
        .empty-state { display: none; text-align: center; padding: 60px 20px; border: 1.5px dashed #e3dded; border-radius: 22px; background: #fffaf7; margin-top: 10px; }
        .empty-state.show { display: block; animation: fadeUp .4s; }
        .empty-state .ei { font-size: 52px; margin-bottom: 12px; }
        .empty-state h3 { font-size: 22px; margin-bottom: 8px; }
        .empty-state p { font-size: 14px; color: var(--mut); }
        .empty-state button { margin-top: 18px; border: 0; background: var(--pri); color: #fff; padding: 13px 24px; border-radius: 12px; font-weight: 700; }

        /* ==============================
           FOOTER
        ============================== */
        .footer { background: #120e19; color: #a6a7ab; padding: 44px 0 26px; }
        .footer-top { display: flex; justify-content: space-between; align-items: center; gap: 24px; flex-wrap: wrap; padding-bottom: 26px; border-bottom: 1px solid #2c2736; }
        .footer .brand-name { color: #fff; }
        .footer-links { display: flex; gap: 26px; flex-wrap: wrap; font-size: 13px; }
        .footer-links a:hover { color: #fff; }
        .footer-bottom { display: flex; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding-top: 22px; font-size: 12px; color: #85878c; }

        /* ==============================
           RESPONSIVE
        ============================== */
        @media (max-width: 1100px) {
            .navbar { padding: 0 22px; gap: 14px; }
            .nav-menu { gap: 14px; }
            .nav-item { font-size: 12px; }
            .hero-right { display: none; }
        }
        @media (max-width: 760px) {
            .container { padding: 0 17px; }
            .navbar { flex-wrap: wrap; padding: 12px 17px; gap: 12px; }
            .location-box { margin-left: auto; flex: initial; }
            .nav-menu { width: 100%; justify-content: space-between; padding-top: 12px; border-top: 1px solid #eee; overflow-x: auto; }
            .hero { padding: 54px 0 60px; }
            .hero-content { padding: 0 18px; }
            .hero-search { height: 58px; }
            .hero-search button { padding: 0 16px; }
            .stats { gap: 24px; }
            .category-image { width: 78px; height: 78px; }
            .page-title { font-size: 30px; }
            .filter-container { flex-wrap: nowrap; overflow-x: auto; scrollbar-width: none; padding-bottom: 6px; }
            .filter-chip { flex-shrink: 0; }
            .dropdown { position: fixed; left: 17px; right: 17px; top: auto; bottom: 20px; }
            .restaurant-grid { grid-template-columns: repeat(2, minmax(0,1fr)); gap: 24px 14px; }
        }
        @media (max-width: 480px) { .restaurant-grid { grid-template-columns: 1fr; } }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: .01ms !important; animation-iteration-count: 1 !important; transition-duration: .01ms !important; }
            .slide:first-child { opacity: 1; }
        }
    </style>
</head>

<body>

    <!-- ==============================
         HEADER (put this same block on menu / cart / profile pages)
    ============================== -->
    <header class="main-header">
        <nav class="navbar">

            <!-- QuickBite LOGO -->
            <a href="<%= home %>" class="brand" aria-label="QuickBite home">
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

            <!-- DELIVERY LOCATION -->
            <button type="button" class="location-box" id="locationTrigger"
                    aria-haspopup="dialog" aria-controls="locationDialog" aria-expanded="false">
                <span class="location-icon" aria-hidden="true">&#8982;</span>
                <span class="location-details">
                    <strong>Delivering to</strong>
                    <span id="deliveryLocation">Bengaluru, Karnataka</span>
                </span>
                <span class="location-chevron" aria-hidden="true">&#9662;</span>
            </button>

            <!-- NAVIGATION LINKS -->
            <div class="nav-menu">
                <a href="<%= home %>" class="nav-item active">Home</a>
                <a href="#restaurants" class="nav-item">Restaurants</a>
                <a href="offers.html" class="nav-item">Offers</a>
                <a href="help.html" class="nav-item">Help</a>
                <a href="cart.html" class="nav-item">Cart<span class="cart-count">0</span></a>
                <% if (loggedUser == null) { %>
                    <a href="login.html" class="signin-button">Sign In</a>
                <% } else { %>
                    <a href="profile.jsp" class="nav-item">Hi <%= loggedUser.getName() %></a>
                    <a href="logout" class="signin-button">Logout</a>
                <% } %>
            </div>

        </nav>
    </header>

    <div class="location-overlay" id="locationDialog" hidden>
        <section class="location-dialog" role="dialog" aria-modal="true" aria-labelledby="locationTitle">
            <div class="location-dialog-head">
                <div>
                    <h2 id="locationTitle">Choose your location</h2>
                    <p class="location-dialog-intro">Set a delivery area on this device. Choose a Bengaluru area or enter your location.</p>
                </div>
                <button type="button" class="location-close" id="locationClose" aria-label="Close location picker">&times;</button>
            </div>
            <form class="location-form" id="locationForm">
                <div class="location-input-wrap">
                    <input class="location-input" id="locationSearch" type="search" autocomplete="street-address"
                           placeholder="Search area, street or pincode" aria-label="Search or enter a delivery location">
                </div>
                <button class="location-submit" type="submit">Set location</button>
            </form>
            <button type="button" class="location-current" id="useCurrentLocation">
                <span class="current-icon" aria-hidden="true">&#10148;</span>
                <span><strong>Use my current location</strong><small>Uses your browser's location permission; coordinates stay on this device.</small></span>
            </button>
            <h3 class="suggestion-heading">Popular in Bengaluru</h3>
            <div class="location-suggestions" id="locationSuggestions">
                <button type="button" class="location-suggestion" data-location="Indiranagar, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>Indiranagar</strong><small>Bengaluru, Karnataka</small></span>
                </button>
                <button type="button" class="location-suggestion" data-location="Koramangala, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>Koramangala</strong><small>Bengaluru, Karnataka</small></span>
                </button>
                <button type="button" class="location-suggestion" data-location="Whitefield, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>Whitefield</strong><small>Bengaluru, Karnataka</small></span>
                </button>
                <button type="button" class="location-suggestion" data-location="Jayanagar, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>Jayanagar</strong><small>Bengaluru, Karnataka</small></span>
                </button>
                <button type="button" class="location-suggestion" data-location="HSR Layout, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>HSR Layout</strong><small>Bengaluru, Karnataka</small></span>
                </button>
                <button type="button" class="location-suggestion" data-location="Malleshwaram, Bengaluru">
                    <span class="suggestion-pin" aria-hidden="true">&#9906;</span><span><strong>Malleshwaram</strong><small>Bengaluru, Karnataka</small></span>
                </button>
            </div>
            <div class="location-empty" id="locationEmpty">No matching areas. Enter your full location and select “Set location”.</div>
            <p class="location-status" id="locationStatus" role="status" aria-live="polite"></p>
        </section>
    </div>

    <!-- ==============================
         HERO SECTION (shown ONLY on this home page)
    ============================== -->
    <section class="hero">

        <div class="slide"></div><div class="slide"></div><div class="slide"></div><div class="slide"></div>
        <div class="embers" id="embers" aria-hidden="true"></div>

        <div class="hero-content">

            <div class="hero-left">
                <span class="hero-tag"><b></b> 500+ RESTAURANTS DELIVERING NOW</span>
                <h1>Crave it. Order it. <br>Love your <span class="word" id="word">biryani.</span></h1>
                <p>Hot, fresh food from your favourite restaurants, delivered to your door in minutes.</p>

                <!-- RESTAURANT SEARCH -->
                <div class="hero-search">
                    <span class="si">&#8981;</span>
                    <input type="text" id="restaurantSearch" placeholder="Search restaurants or cuisines..." autocomplete="off" aria-label="Search restaurants or cuisines">
                    <button type="button" onclick="searchRestaurants(true)">Search</button>
                </div>

                <div class="stats">
                    <div><b>30 min</b><span>Avg. delivery</span></div>
                    <div><b>4.5&#9733;</b><span>Customer rating</span></div>
                    <div><b>10k+</b><span>Happy foodies</span></div>
                </div>
            </div>

            <div class="hero-right" aria-hidden="true">
                <div class="dish d1"></div>
                <div class="dish d2"></div>
                <div class="dish d3"></div>
            </div>

        </div>
    </section>


    <!-- ==============================
         CATEGORY SECTION (shown ONLY on this home page)
    ============================== -->
    <section class="category-section">
        <div class="container">
            <h2 class="section-title">What's on your mind?</h2>
            <p class="section-subtitle">Tap a category to find restaurants serving it.</p>
            <div class="category-row" id="categoryRow"></div>
        </div>
    </section>


    <!-- ==============================
         RESTAURANT SECTION
    ============================== -->
    <section class="restaurant-section" id="restaurants">
        <div class="container">

            <h1 class="page-title">Restaurants</h1>
            <p class="page-sub">Taste these delectable classics, handpicked to make your day.</p>

            <!-- FILTER CHIPS -->
            <div class="filter-container">

                <button class="filter-chip active" type="button" onclick="clearFilters(this)">All</button>

                <!-- SORT BY (dropdown) -->
                <div class="menu-wrap" id="sortMenu">
                    <button class="filter-chip" type="button" onclick="toggleMenu(event)">Sort By &#9662;</button>
                    <div class="dropdown">
                        <button type="button" onclick="sortBy('rating')">Rating: High to Low</button>
                        <button type="button" onclick="sortBy('delivery')">Delivery Time</button>
                        <button type="button" onclick="sortBy('name')">Name: A to Z</button>
                    </div>
                </div>

                <button class="filter-chip" type="button" onclick="filterRating(this)">&#9733; Ratings 4.0+</button>
                <button class="filter-chip" type="button" onclick="filterFast(this)">&#9889; Fast Delivery</button>

            </div>

            <h2 class="grid-title">Restaurants to explore <span class="count" id="restaurantCount"><%= restaurantCount %> <%= restaurantCount == 1 ? "restaurant" : "restaurants" %></span></h2>

            <!-- RESTAURANT GRID: the single card below is repeated for every restaurant -->
            <div class="restaurant-grid" id="restaurantGrid">

                <%
                    /* RESTAURANT LOOP: one card is generated for every restaurant sent by RestaurantServlet */
                    if (allRestaurants != null && !allRestaurants.isEmpty()) {

                        int order = 0;

                        for (Restaurant restaurant : allRestaurants) {

                            String name     = esc(restaurant.getName());
                            String cuisine  = esc(restaurant.getCuisineType());
                            String address  = esc(restaurant.getAddress());
                            double ratingNo = restaurant.getRating();
                            String rating   = String.format(java.util.Locale.US, "%.1f", ratingNo);
                            String imgSrc   = imageSrc(request, restaurant.getImagePath());
                            boolean open    = active(restaurant);
                            long minutes    = minutesAway(restaurant.getDeliveryTime());
                            String eta      = etaText(restaurant.getDeliveryTime());
                %>

                <!-- RESTAURANT CARD -->
                <a href="<%= request.getContextPath() %>/menu?restaurantId=<%= restaurant.getId() %>"
                   class="restaurant-link <%= open ? "" : "closed" %>"
                   data-id="<%= restaurant.getId() %>"
                   data-order="<%= order++ %>"
                   data-rating="<%= rating %>"
                   data-delivery="<%= minutes > 0 ? minutes : 9999 %>"
                   data-name="<%= name.toLowerCase() %>"
                   data-search="<%= (name + " " + cuisine + " " + address).toLowerCase() %>"
                   data-active="<%= open %>">

                    <article class="restaurant-card">

                        <!-- Card image -->
                        <div class="restaurant-photo">
                            <% if (!imgSrc.isEmpty()) { %>
                                <img src="<%= imgSrc %>" alt="<%= name %>" loading="lazy" onerror="this.remove()">
                            <% } %>
                            <div class="image-overlay"></div>

                            <% if (!open) { %>
                                <span class="promo-badge closed-tag">Currently closed</span>
                            <% } else if (ratingNo >= 4.5) { %>
                                <span class="promo-badge">Top rated</span>
                            <% } %>

                            <!-- Save (heart) button -->
                            <button class="heart-icon" type="button" aria-label="Save <%= name %>">&#9825;</button>

                            <!-- Offer text on the image (static for now: no offer field in Restaurant) -->
                            <span class="discount-label">50% OFF<small>UPTO &#8377;100</small></span>
                        </div>

                        <!-- Card details -->
                        <div class="restaurant-content">

                            <!-- name: restaurant.getName() -->
                            <h3 class="restaurant-name"><%= name %></h3>

                            <!-- rating: restaurant.getRating()  |  deliveryTime: restaurant.getDeliveryTime() -->
                            <div class="delivery-details">
                                <span class="rating-badge">&#9733;</span>
                                <span><%= rating %></span>
                                <span class="detail-dot">&bull;</span>
                                <span class="eta"><%= eta %></span>
                            </div>

                            <!-- cuisineType: restaurant.getCuisineType() -->
                            <p class="cuisine-text"><%= cuisine %></p>

                            <!-- address: restaurant.getAddress() -->
                            <p class="location-text"><%= address %></p>

                        </div>

                    </article>
                </a>
                <!-- END RESTAURANT CARD -->

                <%
                        }

                    } else {
                %>

                <!-- NO RESTAURANTS IN DATABASE -->
                <div class="empty-state show" id="noData" style="grid-column: 1 / -1;">
                    <div class="ei">&#127869;</div>
                    <h3>No restaurants available</h3>
                    <p>Please check back later for delicious restaurants.</p>
                </div>

                <%
                    }
                %>

            </div>

            <!-- SEARCH EMPTY STATE -->
            <div class="empty-state" id="emptyState">
                <div class="ei">&#127869;</div>
                <h3>No restaurants found</h3>
                <p>We couldn't find a restaurant matching your search. Try another name or cuisine.</p>
                <button type="button" onclick="clearFilters(document.querySelector('.filter-chip'))">View all restaurants</button>
            </div>

        </div>
    </section>


    <!-- ==============================
         FOOTER
    ============================== -->
    <footer class="footer">
        <div class="container">
            <div class="footer-top">
                <div class="brand-name">Quick<span>Bite</span></div>
                <div class="footer-links">
                    <a href="<%= home %>">Home</a>
                    <a href="offers.html">Offers</a>
                    <a href="help.html">Help</a>
                    <a href="privacy.html">Privacy</a>
                    <a href="terms.html">Terms</a>
                </div>
            </div>
            <div class="footer-bottom">
                <span>&copy; 2026 QuickBite. All rights reserved.</span>
                <span>Made with &hearts; for food lovers.</span>
            </div>
        </div>
    </footer>


    <!-- ==============================
         JAVASCRIPT
    ============================== -->
    <script>

        const $ = id => document.getElementById(id);
        const grid = $("restaurantGrid");
        const links = () => document.querySelectorAll(".restaurant-link");

        // DELIVERY LOCATION
        const locationTrigger = $("locationTrigger");
        const locationDialog = $("locationDialog");
        const locationInput = $("locationSearch");
        const locationStatus = $("locationStatus");
        const locationOptions = [...document.querySelectorAll(".location-suggestion")];
        const locationStorageKey = "quickbite.deliveryLocation";

        try {
            const savedLocation = localStorage.getItem(locationStorageKey);
            if (savedLocation) $("deliveryLocation").textContent = savedLocation;
        } catch (error) {
            console.warn("Could not restore the saved delivery location.", error);
        }

        function closeLocationPicker() {
            locationDialog.hidden = true;
            document.body.classList.remove("location-open");
            locationTrigger.setAttribute("aria-expanded", "false");
            locationTrigger.focus();
        }

        function saveDeliveryLocation(value) {
            const location = value.trim().replace(/\s+/g, " ");
            if (!location) {
                locationStatus.textContent = "Enter a location or choose one of the suggested areas.";
                locationStatus.classList.add("error");
                locationInput.focus();
                return;
            }

            $("deliveryLocation").textContent = location;
            try {
                localStorage.setItem(locationStorageKey, location);
                locationStatus.textContent = "Delivery location saved on this device.";
                locationStatus.classList.remove("error");
            } catch (error) {
                console.warn("Could not save the delivery location.", error);
                locationStatus.textContent = "Location selected for this visit, but could not be saved in this browser.";
                locationStatus.classList.add("error");
            }
            closeLocationPicker();
        }

        function filterLocationOptions() {
            const query = locationInput.value.trim().toLowerCase();
            let visible = 0;
            locationOptions.forEach(option => {
                const matches = !query || option.dataset.location.toLowerCase().includes(query);
                option.hidden = !matches;
                if (matches) visible++;
            });
            $("locationEmpty").style.display = visible ? "none" : "block";
        }

        locationTrigger.addEventListener("click", () => {
            locationStatus.textContent = "";
            locationStatus.classList.remove("error");
            locationInput.value = "";
            filterLocationOptions();
            locationDialog.hidden = false;
            document.body.classList.add("location-open");
            locationTrigger.setAttribute("aria-expanded", "true");
            locationInput.focus();
        });
        $("locationClose").addEventListener("click", closeLocationPicker);
        locationDialog.addEventListener("click", event => {
            if (event.target === locationDialog) closeLocationPicker();
        });
        document.addEventListener("keydown", event => {
            if (locationDialog.hidden) return;
            if (event.key === "Escape") {
                closeLocationPicker();
                return;
            }
            if (event.key === "Tab") {
                const focusable = [...locationDialog.querySelectorAll("button:not(:disabled), input:not(:disabled)")];
                const first = focusable[0];
                const last = focusable[focusable.length - 1];
                if (event.shiftKey && document.activeElement === first) {
                    event.preventDefault();
                    last.focus();
                } else if (!event.shiftKey && document.activeElement === last) {
                    event.preventDefault();
                    first.focus();
                }
            }
        });
        locationInput.addEventListener("input", filterLocationOptions);
        $("locationForm").addEventListener("submit", event => {
            event.preventDefault();
            saveDeliveryLocation(locationInput.value);
        });
        locationOptions.forEach(option => {
            option.addEventListener("click", () => saveDeliveryLocation(option.dataset.location));
        });
        $("useCurrentLocation").addEventListener("click", event => {
            const button = event.currentTarget;
            if (!navigator.geolocation) {
                locationStatus.textContent = "Your browser does not support current location. Enter an area or choose a suggestion.";
                locationStatus.classList.add("error");
                return;
            }
            button.disabled = true;
            locationStatus.textContent = "Requesting your location permission...";
            locationStatus.classList.remove("error");
            navigator.geolocation.getCurrentPosition(position => {
                button.disabled = false;
                const latitude = position.coords.latitude.toFixed(4);
                const longitude = position.coords.longitude.toFixed(4);
                saveDeliveryLocation("Near me (" + latitude + ", " + longitude + ")");
            }, error => {
                button.disabled = false;
                const messages = {
                    1: "Location permission was denied. You can enter an area or choose a suggestion instead.",
                    2: "Your location could not be determined. Try again or choose a suggested area.",
                    3: "Finding your location timed out. Try again or choose a suggested area."
                };
                locationStatus.textContent = messages[error.code] || "Could not get your location. Please choose or enter an area.";
                locationStatus.classList.add("error");
            }, { enableHighAccuracy: false, timeout: 12000, maximumAge: 60000 });
        });

        // HERO: floating embers
        for (let i = 0; i < 18; i++) {
            const e = document.createElement("i");
            e.style.left = Math.random() * 100 + "%";
            e.style.setProperty("--dx", (Math.random() * 120 - 60) + "px");
            e.style.animationDuration = (9 + Math.random() * 10) + "s";
            e.style.animationDelay = (-Math.random() * 18) + "s";
            e.style.width = e.style.height = (3 + Math.random() * 6) + "px";
            $("embers").appendChild(e);
        }

        // HERO: rotating headline word
        const words = ["biryani.", "pizza.", "burgers.", "desserts.", "dosa."];
        let w = 0;
        setInterval(() => {
            w = (w + 1) % words.length;
            const el = $("word");
            el.style.animation = "none"; void el.offsetWidth;
            el.textContent = words[w]; el.style.animation = "";
        }, 2600);

        // CATEGORY SECTION: build category circles (click = search that cuisine)
        const U = (id, w) => `https://images.unsplash.com/${id}?auto=format&fit=crop&w=${w}&q=75`;
        const cats = [
            ["Biryani", "photo-1589302168068-964664d93dc0"],
            ["Pizza", "photo-1579751626657-72bc17010498"],
            ["Burgers", "photo-1550547660-d9450f859349"],
            ["North Indian", "photo-1565557623262-b51c2513a641"],
            ["South Indian", "photo-1630384060421-cb20d0e0649d"],
            ["Chinese", "photo-1563245372-f21724e3856d"],
            ["Snacks", "photo-1601050690597-df0568f70950"],
            ["Desserts", "photo-1551024506-0bccd828d307"],
            ["Momos", "photo-1625220194771-7ebdea0b70b9"],
            ["Wraps", "photo-1626700051175-6818013e1d4f"],
            ["Pasta", "photo-1473093295043-cdd812d0e601"],
            ["Healthy", "photo-1512621776951-a57141f2eefd"],
            ["Thali", "photo-1546833999-b9f581a1996d"],
            ["Ice Cream", "photo-1563805042-7684c019e1cb"],
            ["Coffee", "photo-1509042239860-f550ce710b93"]
        ];
        $("categoryRow").innerHTML = cats.map(c => `
            <button class="category-card" type="button" data-q="${c[0]}">
                <div class="category-image"><img src="${U(c[1], 300)}" alt="${c[0]}" loading="lazy"></div>
                <span>${c[0]}</span>
            </button>`).join("");

        $("categoryRow").onclick = e => {
            const c = e.target.closest(".category-card");
            if (!c) return;
            const on = c.classList.contains("on");
            document.querySelectorAll(".category-card").forEach(x => x.classList.remove("on"));
            $("restaurantSearch").value = on ? "" : c.dataset.q;
            if (!on) c.classList.add("on");
            searchRestaurants(true);
        };

        // RESTAURANT CARD: heart (save) button - does not open the menu
        grid.addEventListener("click", e => {
            const b = e.target.closest(".heart-icon");
            if (!b) return;
            e.preventDefault();
            b.classList.toggle("on");
            b.textContent = b.classList.contains("on") ? "\u2665" : "\u2661";
        });

        // RESTAURANT CARD: 3D tilt + light follow
        if (matchMedia("(hover:hover)").matches && !matchMedia("(prefers-reduced-motion:reduce)").matches) {
            grid.addEventListener("mousemove", e => {
                const c = e.target.closest(".restaurant-card");
                if (!c) return;
                const r = c.getBoundingClientRect(), x = (e.clientX - r.left) / r.width, y = (e.clientY - r.top) / r.height;
                c.style.transform = `translateY(-10px) rotateX(${(.5 - y) * 6}deg) rotateY(${(x - .5) * 7}deg)`;
                c.style.setProperty("--mx", x * 100 + "%");
                c.style.setProperty("--my", y * 100 + "%");
            });
            grid.addEventListener("mouseout", e => {
                const c = e.target.closest(".restaurant-card");
                if (c && !c.contains(e.relatedTarget)) c.style.transform = "";
            });
        }

        // RESTAURANT SEARCH
        function searchRestaurants(scroll) {
            const v = $("restaurantSearch").value.toLowerCase().trim();
            let n = 0;
            links().forEach(l => {
                const m = (l.dataset.search || "").includes(v);
                l.style.display = m ? "block" : "none";
                if (m) n++;
            });
            updateEmptyState(n);
            if (scroll) $("restaurants").scrollIntoView({ behavior: "smooth" });
        }
        $("restaurantSearch").addEventListener("input", () => searchRestaurants(false));
        $("restaurantSearch").addEventListener("keydown", e => { if (e.key === "Enter") searchRestaurants(true); });

        // EMPTY STATE (only when restaurants exist but none match)
        function updateEmptyState(n) {
            $("emptyState").classList.toggle("show", n === 0 && links().length > 0);
        }

        // FILTERS: active chip + helpers
        function setActive(btn) {
            document.querySelectorAll(".filter-container > .filter-chip").forEach(c => c.classList.remove("active"));
            if (btn) btn.classList.add("active");
        }
        function showAll() {
            $("restaurantSearch").value = "";
            document.querySelectorAll(".category-card.on").forEach(x => x.classList.remove("on"));
            links().forEach(l => l.style.display = "block");
            updateEmptyState(1);
        }
        function reorder(fn) { [...links()].sort(fn).forEach(l => grid.appendChild(l)); }

        // FILTER: all restaurants (original order)
        const original = [...links()];  // keeps the database order for the "All" chip
        function clearFilters(btn) { showAll(); original.forEach(l => grid.appendChild(l)); setActive(btn); }

        // FILTER: rating 4.0+
        function filterRating(btn) {
            showAll(); let n = 0;
            links().forEach(l => { const m = parseFloat(l.dataset.rating) >= 4; l.style.display = m ? "block" : "none"; if (m) n++; });
            updateEmptyState(n); setActive(btn);
        }

        // FILTER: fast delivery (under 35 mins)
        function filterFast(btn) {
            showAll(); let n = 0;
            links().forEach(l => { const m = parseFloat(l.dataset.delivery) < 35; l.style.display = m ? "block" : "none"; if (m) n++; });
            updateEmptyState(n); setActive(btn);
        }

        // SORT BY (dropdown)
        function toggleMenu(e) { e.stopPropagation(); $("sortMenu").classList.toggle("open"); }
        document.addEventListener("click", () => $("sortMenu").classList.remove("open"));
        function sortBy(type) {
            showAll();
            if (type === "rating")   reorder((a, b) => b.dataset.rating - a.dataset.rating);
            if (type === "delivery") reorder((a, b) => a.dataset.delivery - b.dataset.delivery);
            if (type === "name")     reorder((a, b) => a.dataset.name.localeCompare(b.dataset.name));
            setActive($("sortMenu").querySelector(".filter-chip"));
        }

    </script>

</body>
</html>

