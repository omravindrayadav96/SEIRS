<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat, com.servlet.DBConnection" %>
<%
    // --- AUTHENTICATION & SESSION LOGIC (UNCHANGED) ---
    String adminName = (String) session.getAttribute("adminName");
    if (adminName == null) adminName = "Administrator";

    if (session.getAttribute("adminId") == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }
%>
<%!
    // --- CONTENDER STATIC CLASS (UNCHANGED) ---
    public static class Contender {
        public String name;
        public int totalLogs;
        public int totalPoints;

        public Contender(String name, int totalLogs, int totalPoints) {
            this.name = name;
            this.totalLogs = totalLogs;
            this.totalPoints = totalPoints;
        }
    }
%>
<%
    // --- DATABASE LEADERBOARD EXTRACTION LOGIC (UNCHANGED) ---
    List<Contender> leaderboard = new ArrayList<>();
    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT u.name, COUNT(l.log_id) AS total_logs " +
                     "FROM users u " +
                     "JOIN tree_weekly_logs l ON u.email = l.user_email " +
                     "GROUP BY u.name ORDER BY total_logs DESC";
        ResultSet rs = con.createStatement().executeQuery(sql);
        while (rs.next()) {
            int logs = rs.getInt("total_logs");
            leaderboard.add(new Contender(rs.getString("name"), logs, logs * 25 + 50));
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin - Create Competition & Challenges</title>
    
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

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

        /* --- HEADER NAVIGATION --- */
        .main-header {
            background: rgba(255, 255, 255, 0.88);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid var(--border-color);
            position: sticky;
            top: 36px;
            z-index: 1000;
            box-shadow: 0 4px 20px rgba(0,0,0,0.02);
        }
        .header-container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 0 2rem;
            height: 76px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .header-brand {
            display: flex;
            align-items: center;
            gap: 12px;
            text-decoration: none;
            color: var(--text-dark);
        }
        .brand-icon-box {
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
        .brand-text h1 {
            font-size: 1.25rem;
            font-weight: 800;
            margin: 0;
            letter-spacing: -0.4px;
            color: var(--text-dark);
        }
        .brand-text small {
            display: block;
            font-size: 0.72rem;
            color: var(--primary);
            text-transform: uppercase;
            letter-spacing: 1.2px;
            font-weight: 700;
        }

        .header-actions {
            display: flex;
            align-items: center;
            gap: 14px;
        }
        .admin-badge-pill {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 6px 16px 6px 6px;
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: 50px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
        }
        .admin-avatar {
            width: 34px;
            height: 34px;
            border-radius: 50%;
            background: linear-gradient(135deg, #059669, #0d9488);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 0.9rem;
        }
        .catalog-btn {
            background: #ffffff;
            color: var(--text-dark);
            border: 1.5px solid var(--border-color);
            padding: 8px 18px;
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.88rem;
            text-decoration: none;
            transition: all 0.25s ease;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .catalog-btn:hover {
            background: #ecfdf5;
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateY(-2px);
        }
        .logout-btn-pill {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 8px 16px;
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

        /* --- MAIN GLASS CONTAINER --- */
        .content-container {
            max-width: 1440px;
            margin: 2.2rem auto 4rem;
            padding: 0 2rem;
        }

        .glass-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            border-radius: var(--radius-xl);
            padding: 2.4rem;
            box-shadow: var(--shadow-float);
            position: relative;
            overflow: hidden;
            height: 100%;
        }
        .glass-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #059669, #0d9488, #f59e0b);
        }

        .card-header-box {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 1.8rem;
            padding-bottom: 1.2rem;
            border-bottom: 1.5px dashed var(--border-color);
        }
        .card-header-icon {
            width: 48px;
            height: 48px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
        }
        .card-header-box h2 {
            font-size: 1.45rem;
            font-weight: 800;
            color: var(--text-dark);
            margin: 0;
        }
        .card-header-box p {
            margin: 0;
            font-size: 0.85rem;
            color: var(--text-muted);
        }

        /* Form Controls */
        .form-label-custom {
            font-size: 0.82rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            color: var(--text-dark);
            margin-bottom: 6px;
            display: block;
        }
        .form-control-custom {
            width: 100%;
            padding: 11px 16px;
            border: 1.5px solid var(--border-color);
            border-radius: var(--radius-md);
            font-size: 0.95rem;
            color: var(--text-dark);
            background-color: #ffffff;
            transition: all 0.25s ease;
            outline: none;
            font-weight: 500;
        }
        .form-control-custom:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(5, 150, 105, 0.15);
        }

        .btn-publish {
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: white;
            border: none;
            padding: 13px 24px;
            border-radius: 50px;
            font-size: 1rem;
            font-weight: 800;
            cursor: pointer;
            transition: all 0.25s ease;
            box-shadow: 0 6px 18px rgba(5, 150, 105, 0.3);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            width: 100%;
        }
        .btn-publish:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 24px rgba(5, 150, 105, 0.4);
            background: linear-gradient(135deg, #047857 0%, #0f766e 100%);
        }

        /* Leaderboard Table */
        .table-responsive-box {
            overflow-x: auto;
            border-radius: var(--radius-md);
            border: 1.5px solid var(--border-color);
            background: #ffffff;
        }
        .modern-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
        }
        .modern-table th {
            background: #f8fafc;
            color: var(--text-muted);
            font-size: 0.8rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            padding: 14px 18px;
            border-bottom: 1.5px solid var(--border-color);
            text-align: left;
        }
        .modern-table td {
            padding: 16px 18px;
            font-size: 0.95rem;
            color: var(--text-dark);
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
        }
        .modern-table tbody tr:hover {
            background-color: #f0fdf4;
        }
        .modern-table tbody tr:last-child td {
            border-bottom: none;
        }

        .points-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 12px;
            border-radius: 30px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
            font-weight: 800;
            font-size: 0.82rem;
        }
        .logs-badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 12px;
            border-radius: 30px;
            background: #eff6ff;
            color: #2563eb;
            border: 1px solid #bfdbfe;
            font-weight: 700;
            font-size: 0.82rem;
        }

        @media (max-width: 992px) {
            .header-container { padding: 0 1.2rem; }
            .content-container { padding: 0 1.2rem; }
            .admin-badge-pill { display: none; }
        }
    </style>
</head>

<body>

    <!-- GLOWING TOPBAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-trophy me-2 text-warning"></i>
                <span data-i18n="top_admin_motto">Department of Village Sanitation & Greenery - Competitions & Citizen Honors Desk</span>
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

    <!-- MAIN HEADER -->
    <header class="main-header">
        <div class="header-container">
            <a href="adminDashboard.jsp" class="header-brand">
                <div class="brand-icon-box">
                    <i class="fas fa-landmark"></i>
                </div>
                <div class="brand-text">
                    <h1 data-i18n="header_brand">Gram Panchayat Admin Console</h1>
                    <small data-i18n="header_sub">Smart Initiatives & Honors</small>
                </div>
            </a>

            <div class="header-actions">
                <div class="admin-badge-pill">
                    <div class="admin-avatar"><%= adminName.substring(0, 1).toUpperCase() %></div>
                    <span class="fw-bold small text-dark"><%= adminName %></span>
                </div>
                <!-- UNCHANGED EXACT LINKS -->
                <a href="all_competitions.jsp" class="catalog-btn">
                    <i class="fas fa-compass text-primary"></i> <span data-i18n="nav_catalog">View Public Catalog</span>
                </a>
                <a href="logout.jsp" class="logout-btn-pill">
                    <i class="fas fa-power-off"></i> <span data-i18n="nav_logout">Logout</span>
                </a>
            </div>
        </div>
    </header>

    <!-- CONTENT BODY -->
    <div class="content-container">
        <div class="row g-4">
            
            <!-- LEFT COLUMN: CREATE COMPETITION FORM -->
            <div class="col-lg-6">
                <div class="glass-card">
                    <div class="card-header-box">
                        <div class="card-header-icon" style="background: #ecfdf5; color: #059669;">
                            <i class="fas fa-plus-circle"></i>
                        </div>
                        <div>
                            <h2 data-i18n="form_title">Launch Smart Initiative</h2>
                            <p data-i18n="form_sub">Create civic, ecological, and educational challenges for citizens</p>
                        </div>
                    </div>

                    <!-- UNCHANGED ACTION & FORM FIELDS -->
                    <form action="SaveCompetitionServlet" method="post">
                        
                        <div class="mb-3">
                            <label class="form-label-custom" data-i18n="lbl_title">Initiative Title</label>
                            <input type="text" name="title" id="titleInput" required class="form-control-custom" value="Zero-Pesticide Organic Farming Challenge">
                        </div>

                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label-custom" data-i18n="lbl_category">Category</label>
                                <select name="category" id="catSelect" class="form-control-custom" onchange="autoFill()">
                                    <option value="ORGANIC_FARMING">Zero-Pesticide Farming</option>
                                    <option value="CHILD_STUDY">7 PM Child Study Hour</option>
                                    <option value="PARENT_CARE">Elder Parent Care</option>
                                    <option value="TREE_NURTURE">Tree Nurture</option>
                                    <option value="SWACHHTA">Waste Segregation</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label-custom" data-i18n="lbl_level">Jurisdiction Level</label>
                                <select name="level" class="form-control-custom">
                                    <option value="Ward Level">Ward Level</option>
                                    <option value="Village Level" selected>Village Level</option>
                                    <option value="Gram Championship">Gram Championship</option>
                                </select>
                            </div>
                        </div>

                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label-custom" data-i18n="lbl_duration">Duration</label>
                                <select name="durationMonths" class="form-control-custom">
                                    <option value="1">1 Month</option>
                                    <option value="2">2 Months</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label-custom" data-i18n="lbl_award">Award / Honor Name</label>
                                <input type="text" name="awardTitle" id="awardInput" required class="form-control-custom" value="Adarsh Krishi Ratna (कृषीरत्न)">
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label-custom" data-i18n="lbl_frequency">Check-in Frequency</label>
                            <select name="frequency" class="form-control-custom">
                                <option value="Weekly Check-in">Weekly Check-in</option>
                                <option value="Daily (Evening Log)">Daily (Evening Log)</option>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label class="form-label-custom" data-i18n="lbl_proof">Proof Required</label>
                            <input type="text" name="requiredProof" id="proofInput" required class="form-control-custom" value="Crop Photo, Natural Compost Type, Zero Chemical Pledge">
                        </div>

                        <div class="mb-4">
                            <label class="form-label-custom" data-i18n="lbl_guidelines">Instructions & Guidelines</label>
                            <textarea name="guidelines" id="guideInput" rows="3" required class="form-control-custom">Step 1: Dedicate field to natural farming. Step 2: Upload weekly crop health photo. Step 3: Soil test validation.</textarea>
                        </div>

                        <button type="submit" class="btn-publish">
                            <i class="fas fa-check-circle"></i> <span data-i18n="btn_publish">Publish to Database</span>
                        </button>
                    </form>
                </div>
            </div>

            <!-- RIGHT COLUMN: LEADERBOARD -->
            <div class="col-lg-6">
                <div class="glass-card">
                    <div class="card-header-box">
                        <div class="card-header-icon" style="background: #fffbeb; color: #d97706;">
                            <i class="fas fa-medal"></i>
                        </div>
                        <div>
                            <h2 data-i18n="leaderboard_title">Contenders for Best Citizen</h2>
                            <p data-i18n="leaderboard_sub">Citizens actively logging green & civic activities</p>
                        </div>
                    </div>

                    <div class="table-responsive-box">
                        <table class="modern-table">
                            <thead>
                                <tr>
                                    <th data-i18n="th_citizen">Citizen</th>
                                    <th data-i18n="th_logs">Activity Logs</th>
                                    <th data-i18n="th_points">Total Points</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (!leaderboard.isEmpty()) { 
                                    for (Contender c : leaderboard) { %>
                                        <tr>
                                            <td class="fw-bold text-dark">
                                                <i class="fas fa-user-circle text-muted me-2"></i><%= c.name %>
                                            </td>
                                            <td>
                                                <span class="logs-badge">
                                                    <i class="fas fa-calendar-check"></i> <%= c.totalLogs %> logs
                                                </span>
                                            </td>
                                            <td>
                                                <span class="points-badge">
                                                    <i class="fas fa-star text-warning"></i> <%= c.totalPoints %> pts
                                                </span>
                                            </td>
                                        </tr>
                                <% } } else { %>
                                    <tr>
                                        <td colspan="3" class="text-center py-4 text-muted fw-semibold" data-i18n="no_contenders">
                                            No contender logs submitted yet.
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </div>
    </div>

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

        // --- 2. UNCHANGED AUTO-FILL SCRIPT ---
        function autoFill() {
            const cat = document.getElementById('catSelect').value;
            const t = document.getElementById('titleInput');
            const a = document.getElementById('awardInput');
            const p = document.getElementById('proofInput');
            const g = document.getElementById('guideInput');

            if (cat === 'CHILD_STUDY') {
                t.value = "Post-7 PM Child Study & Digital Detox Hour";
                a.value = "Best Gram Parent of the Month (आदर्श पालक)";
                p.value = "Photo of Parent & Child studying after 7 PM, Homework Log";
                g.value = "Step 1: Switch off TV/phones after 7 PM. Step 2: Guide child homework. Step 3: Daily homework signature.";
            } else if (cat === 'PARENT_CARE') {
                t.value = "Elder Parent Care & Health Commitment";
                a.value = "Best Gram Citizen of the Month (आदर्श नागरिक)";
                p.value = "Daily Meal/Health Log with Aging Parents, Medicine Verification";
                g.value = "Step 1: Spend 1 hour daily with parents. Step 2: Assist nutrition. Step 3: Monthly well-being certificate.";
            } else if (cat === 'ORGANIC_FARMING') {
                t.value = "Zero-Pesticide Organic Farming Challenge";
                a.value = "Adarsh Krishi Ratna (कृषीरत्न)";
                p.value = "Crop Photo, Natural Compost Type, Zero Chemical Pledge";
                g.value = "Step 1: Dedicate field to natural farming. Step 2: Upload weekly crop health photo. Step 3: Soil test validation.";
            }
        }

        // --- 3. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_admin_motto: "Department of Village Sanitation & Greenery - Competitions & Citizen Honors Desk",
                header_brand: "Gram Panchayat Admin Console",
                header_sub: "Smart Initiatives & Honors",
                nav_catalog: "View Public Catalog",
                nav_logout: "Logout",
                form_title: "Launch Smart Initiative",
                form_sub: "Create civic, ecological, and educational challenges for citizens",
                lbl_title: "Initiative Title",
                lbl_category: "Category",
                lbl_level: "Jurisdiction Level",
                lbl_duration: "Duration",
                lbl_award: "Award / Honor Name",
                lbl_frequency: "Check-in Frequency",
                lbl_proof: "Proof Required",
                lbl_guidelines: "Instructions & Guidelines",
                btn_publish: "Publish to Database",
                leaderboard_title: "Contenders for Best Citizen",
                leaderboard_sub: "Citizens actively logging green & civic activities",
                th_citizen: "Citizen",
                th_logs: "Activity Logs",
                th_points: "Total Points",
                no_contenders: "No contender logs submitted yet."
            },
            mr: {
                top_admin_motto: "ग्राम स्वच्छता व हरित अभियान - स्पर्धा व नागरिक सन्मान कक्ष",
                header_brand: "ग्रामपंचायत प्रशासकीय नियंत्रण कक्ष",
                header_sub: "स्मार्ट उपक्रम व पुरस्कार",
                nav_catalog: "सार्वजनिक स्पर्धा कॅटलॉग",
                nav_logout: "लॉगआउट",
                form_title: "स्मार्ट उपक्रम सुरू करा",
                form_sub: "नागरिकांसाठी सामाजिक, पर्यावरण आणि शैक्षणिक स्पर्धांचे नियोजन करा",
                lbl_title: "उपक्रमाचे नाव",
                lbl_category: "वर्गवारी",
                lbl_level: "कार्यक्षेत्र पातळी",
                lbl_duration: "कालावधी",
                lbl_award: "पुरस्कार / सन्मानाचे नाव",
                lbl_frequency: "नोंदणी वारंवारता",
                lbl_proof: "आवश्यक पुरावा",
                lbl_guidelines: "सूचना व नियमावली",
                btn_publish: "डेटाबेसमध्ये प्रकाशित करा",
                leaderboard_title: "आदर्श नागरिक दावेदार",
                leaderboard_sub: "पर्यावरण व ग्राम उपक्रमात सर्वाधिक सक्रिय नागरिक",
                th_citizen: "नागरिक",
                th_logs: "नोंदणी नोंदी",
                th_points: "एकूण गुण",
                no_contenders: "अद्याप कोणतीही नोंद आढळली नाही."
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
    </script>
</body>
</html>