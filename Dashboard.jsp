<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // --- AUTHENTICATION & SESSION LOGIC (UNCHANGED) ---
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userName == null || userEmail == null) {
        response.sendRedirect("userLogin.jsp");
        return;
    }

    userEmail = userEmail.trim();

    int totalComplaints = 0;
    int resolvedComplaints = 0;
    int pendingComplaints = 0;
    int thisMonthComplaints = 0;
    int thisYearComplaints = 0;
    String dbError = null;

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        // Try MySQL 8+ driver first, fallback to MySQL 5 driver if not found (UNCHANGED)
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException ex) {
            Class.forName("com.mysql.jdbc.Driver");
        }

        // DB Connection URL (capstone database) (UNCHANGED)
        String dbUrl = "jdbc:mysql://localhost:3306/capstone?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
        String dbUser = "root";
        String dbPass = "";

        conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

        // Case-insensitive, space-trimmed query (UNCHANGED)
        String sql = "SELECT " +
                     "  COALESCE(COUNT(*), 0) AS total, " +
                     "  COALESCE(SUM(CASE WHEN LOWER(TRIM(status)) IN ('resolved', 'solved', 'completed') THEN 1 ELSE 0 END), 0) AS resolved, " +
                     "  COALESCE(SUM(CASE WHEN LOWER(TRIM(status)) = 'pending' OR status IS NULL THEN 1 ELSE 0 END), 0) AS pending, " +
                     "  COALESCE(SUM(CASE WHEN MONTH(created_at) = MONTH(CURRENT_DATE()) AND YEAR(created_at) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END), 0) AS this_month, " +
                     "  COALESCE(SUM(CASE WHEN YEAR(created_at) = YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END), 0) AS this_year " +
                     "FROM complaints " +
                     "WHERE LOWER(TRIM(user_email)) = LOWER(TRIM(?))";

        ps = conn.prepareStatement(sql);
        ps.setString(1, userEmail);
        rs = ps.executeQuery();

        if (rs.next()) {
            totalComplaints = rs.getInt("total");
            resolvedComplaints = rs.getInt("resolved");
            pendingComplaints = rs.getInt("pending");
            thisMonthComplaints = rs.getInt("this_month");
            thisYearComplaints = rs.getInt("this_year");
        }
    } catch (Exception e) {
        dbError = e.getClass().getName() + ": " + e.getMessage();
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }

    String initial = (!userName.trim().isEmpty()) ? String.valueOf(userName.trim().charAt(0)).toUpperCase() : "U";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Village Clean & Green - Citizen Dashboard</title>

    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet" />
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />

    <style>
        :root {
            --primary: #059669;
            --primary-dark: #022c22;
            --primary-light: #10b981;
            --cyan-glow: #06b6d4;
            --blue-accent: #2563eb;
            --amber-accent: #f59e0b;
            --rose-accent: #e11d48;
            
            --bg-base: #f8fafc;
            --card-glass: rgba(255, 255, 255, 0.92);
            --border-color: #e2e8f0;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            
            --radius-xl: 24px;
            --radius-lg: 18px;
            --radius-md: 12px;
            --shadow-float: 0 20px 40px -15px rgba(6, 78, 59, 0.12);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Plus Jakarta Sans', 'Noto Sans Devanagari', sans-serif;
        }

        h1, h2, h3, h4, .font-heading {
            font-family: 'Outfit', 'Noto Sans Devanagari', sans-serif;
        }

        body {
            background-color: var(--bg-base);
            background-image: 
                radial-gradient(at 0% 0%, rgba(16, 185, 129, 0.12) 0px, transparent 50%),
                radial-gradient(at 100% 0%, rgba(6, 182, 212, 0.12) 0px, transparent 50%),
                radial-gradient(at 50% 100%, rgba(139, 92, 246, 0.08) 0px, transparent 50%),
                radial-gradient(#cbd5e1 0.75px, transparent 0.75px);
            background-size: 100% 100%, 100% 100%, 100% 100%, 24px 24px;
            color: var(--text-dark);
            min-height: 100vh;
            padding-top: 45px;
        }

        /* --- GLOWING TOP STATUS BAR --- */
        .topbar {
            background: linear-gradient(90deg, #022c22 0%, #064e3b 40%, #0f766e 70%, #1e1b4b 100%);
            color: #d1fae5;
            padding: 8px 0;
            font-size: 13px;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            z-index: 1002;
            border-bottom: 1px solid rgba(255, 255, 255, 0.12);
        }
        .topbar-container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .status-pulse {
            width: 8px;
            height: 8px;
            background: #34d399;
            border-radius: 50%;
            display: inline-block;
            margin-right: 8px;
            box-shadow: 0 0 10px #34d399;
            animation: pulseGlow 2s infinite;
        }
        @keyframes pulseGlow {
            0%, 100% { transform: scale(1); opacity: 1; }
            50% { transform: scale(1.4); opacity: 0.6; }
        }

        /* Language Switcher */
        .lang-switch-box {
            display: inline-flex;
            background: rgba(255, 255, 255, 0.12);
            padding: 3px;
            border-radius: 30px;
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .lang-btn {
            border: 0;
            background: transparent;
            color: #ecfdf5;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 12px;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.25s ease;
        }
        .lang-btn.active {
            background: #ffffff;
            color: var(--primary-dark);
            box-shadow: 0 2px 6px rgba(0,0,0,0.2);
        }

        /* --- FROSTED NAVBAR --- */
        .top-navbar {
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border-color);
            position: sticky;
            top: 36px;
            z-index: 1000;
            box-shadow: 0 4px 20px rgba(0,0,0,0.02);
            padding: 0 2rem;
            height: 76px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .logo-wrap {
            display: flex;
            align-items: center;
            gap: 12px;
            text-decoration: none;
            color: var(--text-dark);
        }
        .logo-icon-box {
            width: 44px;
            height: 44px;
            border-radius: 14px;
            background: linear-gradient(135deg, #059669, #022c22);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #ffffff;
            font-size: 1.3rem;
            box-shadow: 0 6px 14px rgba(5, 150, 105, 0.3);
        }
        .logo-text h1 {
            font-size: 1.25rem;
            font-weight: 800;
            margin: 0;
            letter-spacing: -0.4px;
            color: var(--text-dark);
        }
        .logo-text small {
            display: block;
            font-size: 0.72rem;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1.2px;
            font-weight: 700;
        }

        .navbar-actions {
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .user-capsule {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 6px 16px 6px 6px;
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: 50px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }
        .user-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: linear-gradient(135deg, #059669, #0d9488);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.95rem;
        }
        .user-details {
            font-size: 0.85rem;
            line-height: 1.2;
        }
        .user-details b {
            display: block;
            color: var(--text-dark);
        }
        .user-details small {
            color: var(--text-muted);
            font-size: 0.75rem;
        }

        .logout-btn-pill {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 8px 18px;
            border-radius: 50px;
            font-size: 0.88rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.25s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .logout-btn-pill:hover {
            background: #e11d48;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(225, 29, 72, 0.25);
        }

        /* --- MAIN CONTENT LAYOUT --- */
        .main-wrapper {
            max-width: 1440px;
            margin: 2rem auto 4rem;
            padding: 0 2rem;
        }

        /* Hero Banner */
        .hero-aurora {
            position: relative;
            border-radius: var(--radius-xl);
            background: linear-gradient(130deg, #022c22 0%, #064e3b 45%, #0e7490 80%, #312e81 100%);
            color: white;
            padding: 3rem 3.5rem;
            margin-bottom: 2.2rem;
            overflow: hidden;
            box-shadow: 0 25px 60px -15px rgba(2, 44, 34, 0.45);
            border: 1px solid rgba(255, 255, 255, 0.15);
        }
        .hero-badge-pill {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 6px 16px;
            border-radius: 30px;
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(255, 255, 255, 0.25);
            font-size: 0.85rem;
            font-weight: 700;
            color: #a7f3d0;
            margin-bottom: 1rem;
        }
        .hero-title {
            font-size: 2.6rem;
            font-weight: 900;
            letter-spacing: -1px;
            margin-bottom: 0.6rem;
            line-height: 1.2;
        }
        .hero-gradient-text {
            background: linear-gradient(120deg, #ffffff 30%, #6ee7b7 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .hero-desc {
            font-size: 1.05rem;
            color: #d1fae5;
            line-height: 1.6;
            margin: 0;
            max-width: 700px;
        }

        /* Error Banner */
        .error-banner {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 1rem 1.4rem;
            border-radius: var(--radius-md);
            margin-bottom: 2rem;
            font-size: 0.92rem;
            font-weight: 600;
        }

        /* --- STATS CARDS ROW --- */
        .stats-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.4rem;
            margin-bottom: 2.5rem;
        }
        .stat-card-glass {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-lg);
            padding: 1.8rem 1.4rem;
            text-align: center;
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            box-shadow: 0 10px 25px -8px rgba(15, 23, 42, 0.04);
            position: relative;
            overflow: hidden;
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .stat-card-glass::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--stat-color, #059669);
        }
        .stat-card-glass:hover {
            transform: translateY(-5px);
            box-shadow: 0 16px 32px -8px rgba(5, 150, 105, 0.2);
            border-color: rgba(5, 150, 105, 0.3);
        }
        .stat-number {
            font-size: 2.8rem;
            font-weight: 900;
            color: var(--stat-color, #059669);
            margin-bottom: 4px;
            line-height: 1;
            font-family: 'Outfit', sans-serif;
        }
        .stat-label {
            color: var(--text-muted);
            font-size: 0.82rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
        }

        /* --- DASHBOARD ACTION CARDS GRID --- */
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 1.8rem;
        }

        .action-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            padding: 2.2rem 1.8rem;
            text-align: left;
            cursor: pointer;
            box-shadow: 0 10px 25px -8px rgba(15, 23, 42, 0.04);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
            position: relative;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .action-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--card-color, #059669);
            transition: height 0.25s ease;
        }
        .action-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 20px 40px -10px var(--card-glow, rgba(5, 150, 105, 0.25));
            border-color: rgba(0,0,0,0.06);
        }
        .action-card:hover::before {
            height: 6px;
        }

        .card-top-flex {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1.2rem;
        }
        .card-icon-bubble {
            width: 58px;
            height: 58px;
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.6rem;
            color: var(--card-color);
            background: var(--card-light);
            border: 1.5px solid rgba(255, 255, 255, 0.8);
            box-shadow: 0 8px 18px -4px var(--card-light);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .action-card:hover .card-icon-bubble {
            transform: scale(1.12) rotate(6deg);
        }

        .action-card h3 {
            font-size: 1.25rem;
            font-weight: 800;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
            letter-spacing: -0.3px;
        }
        .action-card p {
            color: var(--text-muted);
            font-size: 0.92rem;
            line-height: 1.5;
            margin-bottom: 1.4rem;
        }

        .card-action-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-top: 1rem;
            border-top: 1px solid #f1f5f9;
            font-size: 0.88rem;
            font-weight: 700;
            color: var(--card-color);
        }
        .action-arrow {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--card-light);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: transform 0.3s ease;
        }
        .action-card:hover .action-arrow {
            transform: translateX(6px);
            background: var(--card-color);
            color: #ffffff;
        }

        /* Card Theming */
        .theme-emerald {
            --card-color: #059669;
            --card-light: #ecfdf5;
            --card-glow: rgba(5, 150, 105, 0.28);
        }
        .theme-blue {
            --card-color: #2563eb;
            --card-light: #eff6ff;
            --card-glow: rgba(37, 99, 235, 0.28);
        }
        .theme-amber {
            --card-color: #d97706;
            --card-light: #fffbeb;
            --card-glow: rgba(217, 119, 6, 0.28);
        }
        .theme-cyan {
            --card-color: #0284c7;
            --card-light: #f0f9ff;
            --card-glow: rgba(2, 132, 199, 0.28);
        }
        .theme-purple {
            --card-color: #7c3aed;
            --card-light: #f5f3ff;
            --card-glow: rgba(124, 58, 237, 0.28);
        }
        .theme-rose {
            --card-color: #e11d48;
            --card-light: #fff1f2;
            --card-glow: rgba(225, 29, 72, 0.28);
        }

        /* Footer */
        .govt-portal-footer {
            background: #022c22;
            color: #94a3b8;
            padding: 2.5rem 0;
            margin-top: 4rem;
            border-top: 4px solid var(--primary);
            font-size: 0.9rem;
        }

        @media (max-width: 992px) {
            .hero-aurora { padding: 2.2rem 1.8rem; }
            .hero-title { font-size: 2.1rem; }
            .top-navbar { padding: 0 1.2rem; }
            .main-wrapper { padding: 0 1.2rem 3rem; }
            .user-details { display: none; }
        }
    </style>
</head>
<body>

    <!-- GLOWING TOPBAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-leaf me-2 text-warning"></i>
                <span data-i18n="top_motto">Department of Village Sanitation & Greenery - Citizen Dashboard</span>
            </div>
            
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-sm-flex align-items-center gap-2 small text-light">
                    <i class="far fa-clock" style="color: #34d399;"></i>
                    <span id="liveClock">--:--:--</span>
                </div>

                <div class="lang-switch-box" role="group">
                    <button type="button" class="lang-btn" data-lang="en" onclick="setLanguage('en')">EN</button>
                    <button type="button" class="lang-btn" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
                </div>
            </div>
        </div>
    </div>

    <!-- FROSTED TOP NAVBAR -->
    <header class="top-navbar">
        <a href="index.jsp" class="logo-wrap">
            <div class="logo-icon-box">
                <i class="fas fa-landmark"></i>
            </div>
            <div class="logo-text">
                <h1>Village Clean & Green</h1>
                <small>Citizen Activity & Reports Portal</small>
            </div>
        </a>

        <div class="navbar-actions">
            <div class="user-capsule">
                <div class="user-avatar"><%= initial %></div>
                <div class="user-details">
                    <b><%= userName %></b>
                    <small><%= userEmail %></small>
                </div>
            </div>
            
            <!-- UNCHANGED LOGOUT LINK -->
            <a href="logout.jsp" class="logout-btn-pill">
                <i class="fas fa-power-off"></i> <span data-i18n="btn_logout">Logout</span>
            </a>
        </div>
    </header>

    <!-- MAIN CONTENT -->
    <main class="main-wrapper">
        
        <!-- DATABASE ERROR BANNER (UNCHANGED LOGIC) -->
        <% if (dbError != null) { %>
            <div class="error-banner">
                <strong>Database Connection Error:</strong> <%= dbError %><br/>
                <em>Make sure MySQL is running in XAMPP and <code>mysql-connector-j.jar</code> is inside <code>WEB-INF/lib</code>.</em>
            </div>
        <% } %>

        <!-- HERO AURORA EXECUTIVE BANNER -->
        <section class="hero-aurora">
            <div class="hero-badge-pill">
                <span class="status-pulse"></span>
                <span id="greetChip">Good Morning</span> &bull; <span>Verified Citizen Portal</span>
            </div>

            <h1 class="hero-title">
                <span data-i18n="hero_title">Welcome back,</span> <br />
                <span class="hero-gradient-text"><%= userName %>!</span>
            </h1>

            <p class="hero-desc" data-i18n="hero_sub">
                Here is your real-time activity summary for your village complaints and contributions.
            </p>
        </section>

        <!-- REAL TIME COUNTERS (UNCHANGED DYNAMIC COUNTS + PRESERVED DATA ATTRIBUTES) -->
        <section class="stats-row">
            <div class="stat-card-glass" style="--stat-color: #059669;">
                <div class="stat-number" data-target="<%= totalComplaints %>"><%= totalComplaints %></div>
                <div class="stat-label" data-i18n="stat_total">Total Reports</div>
            </div>
            <div class="stat-card-glass" style="--stat-color: #10b981;">
                <div class="stat-number" data-target="<%= resolvedComplaints %>"><%= resolvedComplaints %></div>
                <div class="stat-label" data-i18n="stat_resolved">Resolved Issues</div>
            </div>
            <div class="stat-card-glass" style="--stat-color: #f59e0b;">
                <div class="stat-number" data-target="<%= pendingComplaints %>"><%= pendingComplaints %></div>
                <div class="stat-label" data-i18n="stat_pending">Pending Issues</div>
            </div>
            <div class="stat-card-glass" style="--stat-color: #0284c7;">
                <div class="stat-number" data-target="<%= thisMonthComplaints %>"><%= thisMonthComplaints %></div>
                <div class="stat-label" data-i18n="stat_month">This Month</div>
            </div>
            <div class="stat-card-glass" style="--stat-color: #7c3aed;">
                <div class="stat-number" data-target="<%= thisYearComplaints %>"><%= thisYearComplaints %></div>
                <div class="stat-label" data-i18n="stat_year">This Year</div>
            </div>
        </section>

        <!-- QUICK ACTIONS GRID (UNCHANGED EXACT ONCLICK ROUTES) -->
        <section class="dashboard-grid">
            
            <article class="action-card theme-amber" onclick="location.href='complaintRegister.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-exclamation-triangle"></i></div>
                    </div>
                    <h3 data-i18n="act_report_title">Report Issue</h3>
                    <p data-i18n="act_report_desc">Report garbage, damaged roads, or any environmental concerns instantly.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

            <article class="action-card theme-emerald" onclick="location.href='myComplaints.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-list-check"></i></div>
                    </div>
                    <h3 data-i18n="act_my_reports_title">My Reports</h3>
                    <p data-i18n="act_my_reports_desc">Track the status and progress of all your submitted complaints.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

            <article class="action-card theme-cyan" onclick="location.href='clean-activity.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-broom"></i></div>
                    </div>
                    <h3 data-i18n="act_clean_title">Clean Activity</h3>
                    <p data-i18n="act_clean_desc">Share your cleanup efforts and inspire the community.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

            <article class="action-card theme-emerald" onclick="location.href='tree-plantation.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-seedling"></i></div>
                    </div>
                    <h3 data-i18n="act_tree_title">Tree Plantation</h3>
                    <p data-i18n="act_tree_desc">Participate in tree planting drives and green initiatives.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

            <article class="action-card theme-blue" onclick="location.href='community.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-users"></i></div>
                    </div>
                    <h3 data-i18n="act_community_title">Community Feed</h3>
                    <p data-i18n="act_community_desc">See what your neighbors are doing to keep the village clean.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

            <article class="action-card theme-purple" onclick="location.href='profile.jsp'">
                <div>
                    <div class="card-top-flex">
                        <div class="card-icon-bubble"><i class="fas fa-user-circle"></i></div>
                    </div>
                    <h3 data-i18n="act_profile_title">Your Profile</h3>
                    <p data-i18n="act_profile_desc">View your profile details, badges, and contribution history.</p>
                </div>
                <div class="card-action-bar">
                    <span data-i18n="proceed">Proceed</span>
                    <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                </div>
            </article>

        </section>
    </main>

    <!-- FOOTER -->
    <footer class="govt-portal-footer">
        <div class="container text-center" style="max-width: 1440px; margin: 0 auto; padding: 0 2rem; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 1rem;">
            <div>Village Clean & Green &copy; 2026. All rights reserved.</div>
            <div>Logged in as: <strong><%= userEmail %></strong></div>
        </div>
    </footer>

    <!-- ================= EMBEDDED JAVASCRIPT & MULTILINGUAL SYSTEM ================= -->
    <script>
        // --- 1. REAL-TIME CLOCK ---
        function updateClock() {
            const now = new Date();
            const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
            const clockEl = document.getElementById('liveClock');
            if (clockEl) clockEl.textContent = timeStr;
        }
        setInterval(updateClock, 1000);
        updateClock();

        // --- 2. PRESERVED NUMBER ANIMATION SCRIPT ---
        window.addEventListener('DOMContentLoaded', () => {
            const stats = document.querySelectorAll('.stat-number');
            stats.forEach(stat => {
                const target = parseInt(stat.getAttribute('data-target')) || 0;
                if (target <= 0) {
                    stat.textContent = '0';
                    return;
                }
                let count = 0;
                const step = Math.max(1, Math.ceil(target / 30));
                const timer = setInterval(() => {
                    count += step;
                    if (count >= target) {
                        count = target;
                        clearInterval(timer);
                    }
                    stat.textContent = count;
                }, 30);
            });
        });

        // --- 3. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_motto: "Department of Village Sanitation & Greenery - Citizen Dashboard",
                btn_logout: "Logout",
                hero_title: "Welcome back,",
                hero_sub: "Here is your real-time activity summary for your village complaints and contributions.",
                stat_total: "Total Reports",
                stat_resolved: "Resolved Issues",
                stat_pending: "Pending Issues",
                stat_month: "This Month",
                stat_year: "This Year",
                proceed: "Proceed",
                act_report_title: "Report Issue",
                act_report_desc: "Report garbage, damaged roads, or any environmental concerns instantly.",
                act_my_reports_title: "My Reports",
                act_my_reports_desc: "Track the status and progress of all your submitted complaints.",
                act_clean_title: "Clean Activity",
                act_clean_desc: "Share your cleanup efforts and inspire the community.",
                act_tree_title: "Tree Plantation",
                act_tree_desc: "Participate in tree planting drives and green initiatives.",
                act_community_title: "Community Feed",
                act_community_desc: "See what your neighbors are doing to keep the village clean.",
                act_profile_title: "Your Profile",
                act_profile_desc: "View your profile details, badges, and contribution history.",
                morning: "Good Morning",
                afternoon: "Good Afternoon",
                evening: "Good Evening",
                night: "Good Night"
            },
            mr: {
                top_motto: "ग्राम स्वच्छता व हरित अभियान - नागरिक डॅशबोर्ड",
                btn_logout: "लॉगआउट",
                hero_title: "पुन्हा स्वागत आहे,",
                hero_sub: "गावातील तक्रारी आणि योगदानाचा आपला थेट क्रियाकलाप सारांश.",
                stat_total: "एकूण तक्रारी",
                stat_resolved: "निवारण झालेल्या",
                stat_pending: "प्रलंबित तक्रारी",
                stat_month: "या महिन्यात",
                stat_year: "या वर्षात",
                proceed: "पुढे जा",
                act_report_title: "तक्रार नोंदवा",
                act_report_desc: "कचरा, रस्त्यांची दुर्दशा किंवा पर्यावरणीय समस्यांची त्वरित नोंद करा.",
                act_my_reports_title: "माझ्या तक्रारी",
                act_my_reports_desc: "आपल्या सर्व दाखल केलेल्या तक्रारींची सद्यस्थिती तपासा.",
                act_clean_title: "स्वच्छता उपक्रम",
                act_clean_desc: "आपल्या स्वच्छता प्रयत्नांची माहिती द्या आणि गावाला प्रेरणा द्या.",
                act_tree_title: "वृक्षारोपण",
                act_tree_desc: "वृक्षारोपण मोहीम आणि पर्यावरण उपक्रमांमध्ये सहभागी व्हा.",
                act_community_title: "समुदाय फीड",
                act_community_desc: "गाव स्वच्छ ठेवण्यासाठी नागरिक करत असलेले प्रयत्न पहा.",
                act_profile_title: "माझी प्रोफाइल",
                act_profile_desc: "आपली प्रोफाइल, बॅजेस आणि योगदानाचा इतिहास पहा.",
                morning: "शुभ प्रभात",
                afternoon: "शुभ दुपार",
                evening: "शुभ संध्याकाळ",
                night: "शुभ रात्री"
            }
        };

        // --- 4. LANGUAGE ENGINE ---
        function setLanguage(lang) {
            localStorage.setItem('portal_lang', lang);

            // Update all text elements
            document.querySelectorAll('[data-i18n]').forEach(el => {
                const key = el.getAttribute('data-i18n');
                if (i18n[lang] && i18n[lang][key]) {
                    el.textContent = i18n[lang][key];
                }
            });

            // Update greeting chip
            updateGreeting(lang);

            // Toggle active button style
            document.querySelectorAll('.lang-btn').forEach(btn => {
                btn.classList.toggle('active', btn.getAttribute('data-lang') === lang);
            });
        }

        function updateGreeting(lang) {
            const h = new Date().getHours();
            let key = 'morning';
            if (h >= 12 && h < 17) key = 'afternoon';
            else if (h >= 17 && h < 21) key = 'evening';
            else if (h >= 21 || h < 5) key = 'night';

            const greetEl = document.getElementById('greetChip');
            if (greetEl && i18n[lang]) {
                greetEl.textContent = i18n[lang][key];
            }
        }

        document.addEventListener('DOMContentLoaded', () => {
            const savedLang = localStorage.getItem('portal_lang') || 'en';
            setLanguage(savedLang);
        });
    </script>
</body>
</html>