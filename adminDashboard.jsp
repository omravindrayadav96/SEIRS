<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // --- AUTHENTICATION LOGIC (UNCHANGED) ---
    if (session.getAttribute("adminId") == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String adminName = (String) session.getAttribute("adminName");
    String adminEmail = (String) session.getAttribute("adminEmail");
    String state = (String) session.getAttribute("state");
    String district = (String) session.getAttribute("district");
    String village = (String) session.getAttribute("village");

    String avatar = adminName != null ? adminName.substring(0,1).toUpperCase() : "A";

    // --- DATABASE CONNECTION & ANALYTICS LOGIC (UNCHANGED) ---
    int totalComplaints = 0;
    int pendingComplaints = 0;
    
    // Variables for Chart.js
    StringBuilder monthLabels = new StringBuilder();
    StringBuilder totalData = new StringBuilder();
    StringBuilder pendingData = new StringBuilder();
    StringBuilder solvedData = new StringBuilder();

    try {
        Class.forName("com.mysql.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
        Statement stmt = conn.createStatement();

        // 1. Get Overall Stats for the Top Cards
        ResultSet rsStats = stmt.executeQuery("SELECT COUNT(*) AS total, SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) AS pending FROM complaints");
        if(rsStats.next()){
            totalComplaints = rsStats.getInt("total");
            pendingComplaints = rsStats.getInt("pending");
        }

        // 2. Get Month-wise Analytics for the Chart (Current Year)
        String chartQuery = "SELECT MONTHNAME(created_at) AS month_name, " +
                            "COUNT(*) AS t_count, " +
                            "SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) AS p_count, " +
                            "SUM(CASE WHEN status='Solved' OR status='Resolved' THEN 1 ELSE 0 END) AS s_count " +
                            "FROM complaints " +
                            "WHERE YEAR(created_at) = YEAR(CURRENT_DATE) " +
                            "GROUP BY MONTH(created_at), MONTHNAME(created_at) " +
                            "ORDER BY MONTH(created_at)";
                            
        ResultSet rsChart = stmt.executeQuery(chartQuery);
        while(rsChart.next()){
            monthLabels.append("\"").append(rsChart.getString("month_name")).append("\",");
            totalData.append(rsChart.getInt("t_count")).append(",");
            pendingData.append(rsChart.getInt("p_count")).append(",");
            solvedData.append(rsChart.getInt("s_count")).append(",");
        }
        
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }

    // Remove trailing commas for JSON array formatting
    if(monthLabels.length() > 0) {
        monthLabels.setLength(monthLabels.length() - 1);
        totalData.setLength(totalData.length() - 1);
        pendingData.setLength(pendingData.length() - 1);
        solvedData.setLength(solvedData.length() - 1);
    }
    
    int resolvedComplaints = (totalComplaints >= pendingComplaints) ? (totalComplaints - pendingComplaints) : 0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Analytics Dashboard - Gram Panchayat Portal</title>
    
    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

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
            
            --sidebar-width: 270px;
            --header-height: 76px;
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
            max-width: 100%;
            padding: 0 1.8rem;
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

        /* Language Toggle */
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

        /* --- MODERN SIDEBAR --- */
        .sidebar {
            width: var(--sidebar-width);
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            position: fixed;
            top: 36px;
            bottom: 0;
            left: 0;
            border-right: 1px solid var(--border-color);
            z-index: 1000;
            display: flex;
            flex-direction: column;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            box-shadow: 4px 0 24px rgba(0,0,0,0.02);
        }
        .sidebar-logo {
            height: var(--header-height);
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 0 1.8rem;
            border-bottom: 1px solid var(--border-color);
        }
        .sidebar-logo-icon {
            width: 42px;
            height: 42px;
            border-radius: 12px;
            background: linear-gradient(135deg, #059669, #022c22);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #ffffff;
            font-size: 1.25rem;
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.3);
        }
        .sidebar-logo-text {
            font-size: 1.15rem;
            font-weight: 800;
            color: var(--text-dark);
            letter-spacing: -0.4px;
        }
        .sidebar-logo-text small {
            display: block;
            font-size: 0.7rem;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1.2px;
            font-weight: 700;
        }

        .sidebar-menu {
            padding: 1.4rem 1rem;
            display: flex;
            flex-direction: column;
            gap: 0.45rem;
            overflow-y: auto;
            flex-grow: 1;
        }
        .sidebar-menu a {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 16px;
            color: var(--text-muted);
            text-decoration: none;
            border-radius: var(--radius-md);
            font-weight: 600;
            font-size: 0.92rem;
            transition: all 0.25s ease;
            border: 1px solid transparent;
        }
        .sidebar-menu a i {
            width: 24px;
            font-size: 1.1rem;
            color: #94a3b8;
            transition: transform 0.2s;
        }
        .sidebar-menu a:hover {
            background: #ecfdf5;
            color: var(--primary);
            border-color: #a7f3d0;
            transform: translateX(4px);
        }
        .sidebar-menu a:hover i {
            color: var(--primary);
            transform: scale(1.15);
        }
        .sidebar-menu a.active {
            background: linear-gradient(135deg, #059669, #0d9488);
            color: #ffffff;
            font-weight: 700;
            box-shadow: 0 8px 18px rgba(5, 150, 105, 0.25);
        }
        .sidebar-menu a.active i {
            color: #ffffff;
        }

        /* --- HEADER NAVIGATION --- */
        .header {
            height: var(--header-height);
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(20px);
            position: fixed;
            top: 36px;
            left: var(--sidebar-width);
            right: 0;
            z-index: 999;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 2.2rem;
            border-bottom: 1px solid var(--border-color);
            box-shadow: 0 4px 15px rgba(0,0,0,0.02);
            transition: all 0.3s ease;
        }
        .header-title-box {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .header-title-box h1 {
            font-size: 1.45rem;
            font-weight: 800;
            letter-spacing: -0.5px;
            color: var(--text-dark);
            margin: 0;
        }
        .mobile-sidebar-toggle {
            display: none;
            background: #ecfdf5;
            border: none;
            padding: 8px 12px;
            border-radius: 8px;
            color: var(--primary);
            font-size: 1.2rem;
            cursor: pointer;
        }

        .admin-controls {
            display: flex;
            align-items: center;
            gap: 16px;
        }
        .admin-capsule {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 5px 14px 5px 6px;
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: 50px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.03);
        }
        .admin-avatar {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background: linear-gradient(135deg, #059669, #0d9488);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            box-shadow: 0 4px 10px rgba(5, 150, 105, 0.3);
        }
        .admin-text b {
            font-size: 0.9rem;
            color: var(--text-dark);
            display: block;
            line-height: 1.2;
        }
        .admin-text small {
            font-size: 0.75rem;
            color: var(--text-muted);
            font-weight: 600;
        }
        .logout-btn-pill {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 8px 16px;
            border-radius: 30px;
            font-size: 0.88rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.25s ease;
            display: flex;
            align-items: center;
            gap: 7px;
        }
        .logout-btn-pill:hover {
            background: #e11d48;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(225, 29, 72, 0.25);
        }

        /* --- MAIN CONTENT LAYOUT --- */
        .main-wrapper {
            margin-left: var(--sidebar-width);
            margin-top: calc(var(--header-height) + 36px);
            padding: 2.2rem;
            transition: all 0.3s ease;
        }

        /* --- GLASS CARDS --- */
        .glass-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            border-radius: var(--radius-xl);
            padding: 2rem;
            box-shadow: var(--shadow-float);
            margin-bottom: 2rem;
            position: relative;
            overflow: hidden;
        }
        .glass-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #059669, #0d9488, #3b82f6);
        }

        .card-header-flex {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 1.5px dashed var(--border-color);
        }
        .card-header-flex h2 {
            font-size: 1.35rem;
            font-weight: 800;
            color: var(--text-dark);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* Location Details Grid */
        .jurisdiction-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 1.2rem;
        }
        .jurisdiction-box {
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            padding: 1.2rem 1.4rem;
            border-radius: var(--radius-md);
            box-shadow: 0 4px 12px rgba(0,0,0,0.02);
            transition: all 0.25s ease;
        }
        .jurisdiction-box:hover {
            border-color: var(--primary-light);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(5, 150, 105, 0.1);
        }
        .jurisdiction-box small {
            font-size: 0.75rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--primary);
            display: block;
            margin-bottom: 4px;
        }
        .jurisdiction-box span {
            font-size: 1.15rem;
            font-weight: 700;
            color: var(--text-dark);
            display: block;
        }

        /* STATS CARDS GRID (Pure Dynamic Real Data) */
        .stats-grid-row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        .stat-card-modern {
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: var(--radius-lg);
            padding: 1.8rem;
            display: flex;
            align-items: center;
            gap: 1.4rem;
            box-shadow: 0 8px 20px -5px rgba(15, 23, 42, 0.04);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
            position: relative;
            overflow: hidden;
        }
        .stat-card-modern::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            bottom: 0;
            width: 5px;
            background: var(--stat-accent, #059669);
            transition: width 0.25s ease;
        }
        .stat-card-modern:hover {
            transform: translateY(-6px);
            box-shadow: 0 16px 32px -8px var(--stat-glow, rgba(5, 150, 105, 0.25));
        }
        .stat-card-modern:hover::before {
            width: 8px;
        }

        .stat-icon-bubble {
            width: 62px;
            height: 62px;
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.6rem;
            color: var(--stat-accent);
            background: var(--stat-light);
            border: 1.5px solid rgba(255, 255, 255, 0.8);
            box-shadow: 0 8px 18px -4px var(--stat-light);
            flex-shrink: 0;
            transition: transform 0.3s ease;
        }
        .stat-card-modern:hover .stat-icon-bubble {
            transform: scale(1.1) rotate(5deg);
        }

        .stat-info-text h3 {
            font-size: 2.2rem;
            font-weight: 900;
            letter-spacing: -1px;
            color: var(--text-dark);
            line-height: 1;
            margin-bottom: 4px;
        }
        .stat-info-text p {
            font-size: 0.92rem;
            color: var(--text-muted);
            font-weight: 600;
            margin: 0;
        }

        /* Stat Accents */
        .stat-blue {
            --stat-accent: #0ea5e9;
            --stat-light: #f0f9ff;
            --stat-glow: rgba(14, 165, 233, 0.25);
        }
        .stat-amber {
            --stat-accent: #f59e0b;
            --stat-light: #fffbeb;
            --stat-glow: rgba(245, 158, 11, 0.25);
        }
        .stat-emerald {
            --stat-accent: #059669;
            --stat-light: #ecfdf5;
            --stat-glow: rgba(5, 150, 105, 0.25);
        }

        /* Chart Canvas Container */
        .chart-box-container {
            position: relative;
            height: 380px;
            width: 100%;
        }

        @media (max-width: 992px) {
            .sidebar {
                left: -280px;
            }
            .sidebar.open {
                left: 0;
            }
            .header {
                left: 0;
                padding: 0 1.2rem;
            }
            .main-wrapper {
                margin-left: 0;
                padding: 1.5rem 1.2rem;
            }
            .mobile-sidebar-toggle {
                display: block;
            }
            .admin-text {
                display: none;
            }
        }
    </style>
</head>

<body>

    <!-- GLOWING TOPBAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-chart-line me-2 text-warning"></i>
                <span data-i18n="top_admin_motto">Department of Village Sanitation & Greenery - Analytics Desk</span>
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

    <!-- SIDEBAR -->
    <div class="sidebar" id="adminSidebar">
        <div class="sidebar-logo">
            <div class="sidebar-logo-icon">
                <i class="fas fa-landmark"></i>
            </div>
            <div class="sidebar-logo-text">
                <span data-i18n="sidebar_title">Admin Portal</span>
                <small data-i18n="sidebar_badge">Executive Control</small>
            </div>
        </div>

        <div class="sidebar-menu">
            <!-- UNCHANGED EXACT LINKS -->
            <a href="index1.jsp" class="active">
                <i class="fas fa-chart-pie"></i> <span data-i18n="nav_dashboard">Dashboard</span>
            </a>
            <a href="adminViewComplaint.jsp">
                <i class="fas fa-clipboard-list"></i> <span data-i18n="nav_complaints">Manage Complaints</span>
            </a>
            <a href="monthlyComplaintsReport.jsp">
                <i class="fas fa-calendar-alt"></i> <span data-i18n="nav_monthly">Monthly Report</span>
            </a>
            <a href="admin_view_birth_applications.jsp">
                <i class="fas fa-baby"></i> <span data-i18n="nav_birth">Birth Certificates</span>
            </a>
            <a href="admin_view_death_certificates.jsp">
                <i class="fas fa-book-dead"></i> <span data-i18n="nav_death">Death Certificates</span>
            </a>
            <a href="admin_view_marriage_certificates.jsp">
                <i class="fas fa-heart"></i> <span data-i18n="nav_marriage">Marriage Certificates</span>
            </a>
            <a href="community.jsp">
                <i class="fas fa-users"></i> <span data-i18n="nav_community">Community</span>
            </a>
        </div>
    </div>

    <!-- HEADER -->
    <header class="header">
        <div class="header-title-box">
            <button class="mobile-sidebar-toggle" onclick="toggleSidebar()">
                <i class="fas fa-bars"></i>
            </button>
            <h1 data-i18n="header_title">Dashboard Analytics Overview</h1>
        </div>
        
        <div class="admin-controls">
            <div class="admin-capsule">
                <div class="admin-avatar"><%= avatar %></div>
                <div class="admin-text">
                    <b><%= (adminName != null ? adminName : "Admin") %></b>
                    <small data-i18n="admin_role">Administrator</small>
                </div>
            </div>
            
            <!-- UNCHANGED LOGOUT ACTION -->
            <button class="logout-btn-pill" onclick="location.href='AdminLogoutServlet'">
                <i class="fas fa-sign-out-alt"></i> 
                <span data-i18n="btn_logout">Logout</span>
            </button>
        </div>
    </header>

    <!-- MAIN BODY -->
    <div class="main-wrapper">
        
        <!-- JURISDICTION DETAILS CARD -->
        <div class="glass-card">
            <div class="card-header-flex">
                <h2>
                    <i class="fas fa-map-marked-alt text-success"></i> 
                    <span data-i18n="location_title">Gram Panchayat Jurisdiction Details</span>
                </h2>
                <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-1 rounded-pill small" data-i18n="verified_hub">Verified Official Station</span>
            </div>

            <div class="jurisdiction-grid">
                <div class="jurisdiction-box">
                    <small data-i18n="lbl_state">State</small>
                    <span><%= (state != null ? state : "Maharashtra") %></span>
                </div>
                <div class="jurisdiction-box">
                    <small data-i18n="lbl_district">District</small>
                    <span><%= (district != null ? district : "Pune") %></span>
                </div>
                <div class="jurisdiction-box">
                    <small data-i18n="lbl_village">Village</small>
                    <span><%= (village != null ? village : "Gram Panchayat") %></span>
                </div>
                <div class="jurisdiction-box">
                    <small data-i18n="lbl_email">Official Email</small>
                    <span><%= (adminEmail != null ? adminEmail : "admin@govt.in") %></span>
                </div>
            </div>
        </div>

        <!-- REAL DATABASE STATS CARDS -->
        <div class="stats-grid-row">
            <!-- Total Complaints (Pure Dynamic Database Count) -->
            <div class="stat-card-modern stat-blue">
                <div class="stat-icon-bubble">
                    <i class="fas fa-folder-open"></i>
                </div>
                <div class="stat-info-text">
                    <h3><%= totalComplaints %></h3>
                    <p data-i18n="stat_total">Total Complaints</p>
                </div>
            </div>

            <!-- Pending Complaints (Pure Dynamic Database Count) -->
            <div class="stat-card-modern stat-amber">
                <div class="stat-icon-bubble">
                    <i class="fas fa-hourglass-half"></i>
                </div>
                <div class="stat-info-text">
                    <h3><%= pendingComplaints %></h3>
                    <p data-i18n="stat_pending">Pending Complaints</p>
                </div>
            </div>

            <!-- Solved / Resolved Complaints (Computed from Real DB Counts) -->
            <div class="stat-card-modern stat-emerald">
                <div class="stat-icon-bubble">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-info-text">
                    <h3><%= resolvedComplaints %></h3>
                    <p data-i18n="stat_resolved">Resolved Complaints</p>
                </div>
            </div>
        </div>

        <!-- MONTH-WISE ANALYTICS CHART CARD -->
        <div class="glass-card">
            <div class="card-header-flex">
                <h2>
                    <i class="fas fa-chart-bar text-primary"></i> 
                    <span data-i18n="chart_title">Month-wise Complaints Analytics</span> 
                    <span class="text-muted fw-normal" style="font-size: 1.1rem;">(<%= java.time.Year.now().getValue() %>)</span>
                </h2>
                <small class="text-muted fw-semibold" data-i18n="chart_sub">Real-time database records aggregation</small>
            </div>
            
            <div class="chart-box-container">
                <canvas id="complaintsChart"></canvas>
            </div>
        </div>

    </div>

    <!-- ================= EMBEDDED JAVASCRIPT & MULTILINGUAL SCRIPT ================= -->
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

        // --- 2. MOBILE SIDEBAR TOGGLE ---
        function toggleSidebar() {
            const sidebar = document.getElementById('adminSidebar');
            sidebar.classList.toggle('open');
        }

        // --- 3. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_admin_motto: "Department of Village Sanitation & Greenery - Analytics Desk",
                sidebar_title: "Admin Portal",
                sidebar_badge: "Executive Control",
                nav_dashboard: "Dashboard",
                nav_complaints: "Manage Complaints",
                nav_monthly: "Monthly Report",
                nav_birth: "Birth Certificates",
                nav_death: "Death Certificates",
                nav_marriage: "Marriage Certificates",
                nav_community: "Community",
                header_title: "Dashboard Analytics Overview",
                admin_role: "Administrator",
                btn_logout: "Logout",
                location_title: "Gram Panchayat Jurisdiction Details",
                verified_hub: "Verified Official Station",
                lbl_state: "State",
                lbl_district: "District",
                lbl_village: "Village",
                lbl_email: "Official Email",
                stat_total: "Total Complaints",
                stat_pending: "Pending Complaints",
                stat_resolved: "Resolved Complaints",
                chart_title: "Month-wise Complaints Analytics",
                chart_sub: "Real-time database records aggregation"
            },
            mr: {
                top_admin_motto: "ग्राम स्वच्छता व हरित अभियान - विश्लेषण कक्ष",
                sidebar_title: "प्रशासकीय कक्ष",
                sidebar_badge: "कार्यकारी नियंत्रण",
                nav_dashboard: "डॅशबोर्ड",
                nav_complaints: "तक्रार निवारण",
                nav_monthly: "मासिक अहवाल",
                nav_birth: "जन्म दाखले",
                nav_death: "मृत्यू दाखले",
                nav_marriage: "विवाह दाखले",
                nav_community: "समुदाय",
                header_title: "डॅशबोर्ड विश्लेषण व आढावा",
                admin_role: "प्रशासक",
                btn_logout: "लॉगआउट",
                location_title: "ग्रामपंचायत कार्यक्षेत्र तपशील",
                verified_hub: "प्रमाणित शासकीय केंद्र",
                lbl_state: "राज्य",
                lbl_district: "जिल्हा",
                lbl_village: "गाव",
                lbl_email: "अधिकृत ईमेल",
                stat_total: "एकूण तक्रारी",
                stat_pending: "प्रलंबित तक्रारी",
                stat_resolved: "निवारण झालेल्या तक्रारी",
                chart_title: "महिनानिहाय तक्रार विश्लेषण",
                chart_sub: "थेट डेटाबेस नोंदींचे संकलन"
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

            // Toggle active button style
            document.querySelectorAll('.lang-btn').forEach(btn => {
                btn.classList.toggle('active', btn.getAttribute('data-lang') === lang);
            });
        }

        document.addEventListener('DOMContentLoaded', () => {
            const savedLang = localStorage.getItem('portal_lang') || 'en';
            setLanguage(savedLang);
        });

        // --- 5. ENHANCED CHART.JS SCRIPT (EXACT UNTOUCHED DATA INJECTION) ---
        const ctx = document.getElementById('complaintsChart').getContext('2d');
        const complaintsChart = new Chart(ctx, {
            type: 'bar',
            data: {
                labels: [<%= monthLabels.toString() %>],
                datasets: [
                    {
                        label: 'Total Complaints',
                        data: [<%= totalData.toString() %>],
                        backgroundColor: 'rgba(14, 165, 233, 0.75)',
                        borderColor: 'rgba(14, 165, 233, 1)',
                        borderWidth: 1.5,
                        borderRadius: 8
                    },
                    {
                        label: 'Solved / Resolved',
                        data: [<%= solvedData.toString() %>],
                        backgroundColor: 'rgba(16, 185, 129, 0.75)',
                        borderColor: 'rgba(16, 185, 129, 1)',
                        borderWidth: 1.5,
                        borderRadius: 8
                    },
                    {
                        label: 'Pending',
                        data: [<%= pendingData.toString() %>],
                        backgroundColor: 'rgba(245, 158, 11, 0.75)',
                        borderColor: 'rgba(245, 158, 11, 1)',
                        borderWidth: 1.5,
                        borderRadius: 8
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'top',
                        labels: {
                            font: { family: "'Plus Jakarta Sans', sans-serif", weight: '600' },
                            padding: 20
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        ticks: { 
                            precision: 0,
                            font: { family: "'Plus Jakarta Sans', sans-serif" }
                        },
                        grid: { color: 'rgba(226, 232, 240, 0.6)' }
                    },
                    x: {
                        ticks: { font: { family: "'Plus Jakarta Sans', sans-serif", weight: '600' } },
                        grid: { display: false }
                    }
                }
            }
        });
    </script>
</body>
</html>