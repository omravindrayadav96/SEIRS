<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    // --- AUTHENTICATION & ROLE HANDLING (UNCHANGED) ---
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    String userName = (String) session.getAttribute("userName");
    if (userName == null) userName = (String) session.getAttribute("adminName");
    if (userName == null) userName = "User";

    String currentRole = (session.getAttribute("adminId") != null) ? "ADMIN" : 
                         (session.getAttribute("userId") != null) ? "USER" : null;

    if (currentRole == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }

    String successParam = request.getParameter("success");
%>
<%!
    // --- SMARTCOMP DATA CLASS (UNCHANGED) ---
    public static class SmartComp {
        public int id;
        public String title;
        public String category;
        public String level;
        public int durationMonths;
        public String award;
        public String frequency;
        public String requiredProof;
        public String guidelines;

        public SmartComp(int id, String title, String category, String level, int durationMonths, String award, String frequency, String requiredProof, String guidelines) {
            this.id = id;
            this.title = title;
            this.category = category;
            this.level = level;
            this.durationMonths = durationMonths;
            this.award = award;
            this.frequency = frequency;
            this.requiredProof = requiredProof;
            this.guidelines = guidelines;
        }

        public String getBadgeColor() {
            if ("ORGANIC_FARMING".equals(category)) return "badge-organic";
            if ("CHILD_STUDY".equals(category)) return "badge-study";
            if ("PARENT_CARE".equals(category)) return "badge-care";
            if ("TREE_NURTURE".equals(category)) return "badge-tree";
            return "badge-swachhta";
        }

        public String getIcon() {
            if ("ORGANIC_FARMING".equals(category)) return "fa-seedling";
            if ("CHILD_STUDY".equals(category)) return "fa-book-open-reader";
            if ("PARENT_CARE".equals(category)) return "fa-hands-holding-child";
            if ("TREE_NURTURE".equals(category)) return "fa-tree";
            return "fa-broom";
        }
    }
%>
<%
    // --- DATABASE EXTRACTION LOGIC (UNCHANGED) ---
    List<SmartComp> compList = new ArrayList<>();
    String errorMessage = null;

    Connection con = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");

        // Create table if not exists so it never throws a query error
        Statement st = con.createStatement();
        st.executeUpdate("CREATE TABLE IF NOT EXISTS smart_competitions (" +
                "comp_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "title VARCHAR(255) NOT NULL, " +
                "category VARCHAR(100) NOT NULL, " +
                "comp_level VARCHAR(100) NOT NULL, " +
                "duration_months INT DEFAULT 1, " +
                "award_title VARCHAR(255) NOT NULL, " +
                "submission_frequency VARCHAR(100) NOT NULL, " +
                "required_proof VARCHAR(255) NOT NULL, " +
                "guidelines_steps TEXT, " +
                "status VARCHAR(50) DEFAULT 'ACTIVE', " +
                "created_by VARCHAR(100), " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");

        String sql = "SELECT * FROM smart_competitions ORDER BY comp_id DESC";
        ResultSet rs = st.executeQuery(sql);

        while (rs.next()) {
            compList.add(new SmartComp(
                rs.getInt("comp_id"),
                rs.getString("title"),
                rs.getString("category"),
                rs.getString("comp_level"),
                rs.getInt("duration_months"),
                rs.getString("award_title"),
                rs.getString("submission_frequency"),
                rs.getString("required_proof"),
                rs.getString("guidelines_steps")
            ));
        }

        con.close();

    } catch (Exception e) {
        errorMessage = e.getMessage();
        e.printStackTrace();
    } finally {
        try { if (con != null) con.close(); } catch(Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Smart Village Initiatives - Gram Panchayat Portal</title>
    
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

        h1, h2, h3, h4, h5, .font-heading {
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

        /* --- FROSTED HEADER --- */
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
            gap: 12px;
        }
        .user-badge-pill {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 6px 16px;
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.85rem;
            color: var(--text-dark);
        }
        .user-role-tag {
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
            padding: 2px 8px;
            border-radius: 20px;
            font-size: 0.72rem;
            font-weight: 800;
        }
        .btn-action-hub {
            background: #ffffff;
            color: var(--primary);
            border: 1.5px solid var(--primary);
            padding: 7px 18px;
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.88rem;
            text-decoration: none;
            transition: all 0.25s ease;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .btn-action-hub:hover {
            background: var(--primary);
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.3);
        }
        .logout-btn-pill {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 7px 16px;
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

        /* --- MAIN WRAPPER --- */
        .main-container {
            max-width: 1440px;
            margin: 2.5rem auto 4rem;
            padding: 0 2rem;
        }

        /* Filter Pills */
        .filter-scroll-wrapper {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 2rem;
        }
        .filter-btn-pill {
            border-radius: 50px;
            font-size: 0.85rem;
            font-weight: 700;
            padding: 8px 20px;
            border: 1.5px solid var(--border-color);
            background: #ffffff;
            color: var(--text-muted);
            cursor: pointer;
            transition: all 0.25s ease;
            box-shadow: 0 2px 6px rgba(0,0,0,0.02);
        }
        .filter-btn-pill:hover, .filter-btn-pill.active {
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: #ffffff;
            border-color: transparent;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.25);
        }

        /* Initiative Cards */
        .comp-card-glass {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            border: 1.5px solid rgba(226, 232, 240, 0.9);
            padding: 1.8rem;
            box-shadow: var(--shadow-float);
            transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
            position: relative;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            height: 100%;
        }
        .comp-card-glass::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #059669, #0d9488, #f59e0b);
        }
        .comp-card-glass:hover {
            transform: translateY(-6px);
            box-shadow: 0 20px 40px -10px rgba(5, 150, 105, 0.2);
            border-color: rgba(5, 150, 105, 0.3);
        }

        .category-badge-pill {
            font-size: 0.75rem;
            font-weight: 800;
            padding: 5px 12px;
            border-radius: 30px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .badge-organic { background: #ecfdf5; color: #047857; border: 1px solid #a7f3d0; }
        .badge-study { background: #fffbeb; color: #b45309; border: 1px solid #fde68a; }
        .badge-care { background: #fff1f2; color: #e11d48; border: 1px solid #fecdd3; }
        .badge-tree { background: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; }
        .badge-swachhta { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; }

        .level-badge-tag {
            font-size: 0.72rem;
            font-weight: 800;
            padding: 4px 10px;
            border-radius: 20px;
            background: #f1f5f9;
            color: #475569;
            border: 1px solid var(--border-color);
        }

        .initiative-title {
            font-size: 1.28rem;
            font-weight: 800;
            letter-spacing: -0.4px;
            color: var(--text-dark);
            margin: 1rem 0 0.4rem;
            line-height: 1.35;
        }

        .award-banner-strip {
            background: #fffbeb;
            border: 1px solid #fef08a;
            color: #b45309;
            padding: 8px 12px;
            border-radius: var(--radius-md);
            font-size: 0.85rem;
            font-weight: 700;
            margin-bottom: 1.2rem;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .spec-box-container {
            background: #ffffff;
            border: 1.5px solid var(--border-color);
            border-radius: var(--radius-md);
            padding: 12px 14px;
            margin-bottom: 1.2rem;
        }
        .spec-row {
            display: flex;
            justify-content: space-between;
            font-size: 0.82rem;
            color: var(--text-muted);
            margin-bottom: 4px;
        }
        .spec-row:last-child { margin-bottom: 0; }
        .spec-row strong { color: var(--text-dark); }

        .proof-box-section {
            background: #f8fafc;
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            padding: 10px 12px;
            margin-bottom: 1.5rem;
        }
        .proof-label {
            font-size: 0.7rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--text-muted);
            display: block;
            margin-bottom: 2px;
        }
        .proof-content {
            font-size: 0.85rem;
            color: var(--text-dark);
            line-height: 1.4;
            font-weight: 600;
        }

        .btn-card-action {
            width: 100%;
            padding: 10px 16px;
            border-radius: 50px;
            font-size: 0.88rem;
            font-weight: 700;
            text-align: center;
            text-decoration: none;
            transition: all 0.25s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        .btn-user-participate {
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: #ffffff;
            border: none;
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.25);
        }
        .btn-user-participate:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.35);
            color: #ffffff;
        }
        .btn-admin-manage {
            background: #ffffff;
            color: var(--primary);
            border: 1.5px solid var(--primary);
        }
        .btn-admin-manage:hover {
            background: #ecfdf5;
            color: var(--primary);
            transform: translateY(-2px);
        }

        /* Empty State */
        .empty-state-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            border: 2px dashed var(--border-color);
            padding: 4.5rem 2rem;
            text-align: center;
            box-shadow: var(--shadow-float);
        }

        @media (max-width: 992px) {
            .header-container { padding: 0 1.2rem; }
            .main-container { padding: 0 1.2rem 3rem; }
            .user-badge-pill { display: none; }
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
                <span data-i18n="top_motto">Department of Village Sanitation & Greenery - Smart Initiatives Catalog</span>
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

    <!-- FROSTED MAIN HEADER -->
    <header class="main-header">
        <div class="header-container">
            <a href="index.jsp" class="header-brand">
                <div class="brand-icon-box">
                    <i class="fas fa-award"></i>
                </div>
                <div class="brand-text">
                    <h1 data-i18n="portal_title">Gram Panchayat E-Portal</h1>
                    <small data-i18n="portal_sub">Smart Village Initiatives</small>
                </div>
            </a>

            <div class="header-actions">
                <div class="user-badge-pill">
                    <i class="fas fa-user-circle text-muted"></i>
                    <span><%= userName %></span>
                    <span class="user-role-tag"><%= currentRole %></span>
                </div>

                <!-- UNCHANGED ROLE-BASED HEADER BUTTONS -->
                <% if ("ADMIN".equals(currentRole)) { %>
                    <a href="admin_competition.jsp" class="btn-action-hub">
                        <i class="fas fa-plus-circle"></i> <span data-i18n="nav_create">Create Initiative</span>
                    </a>
                <% } else { %>
                    <a href="user_nurture_hub.jsp" class="btn-action-hub">
                        <i class="fas fa-tree"></i> <span data-i18n="nav_plant_hub">My Plant Hub</span>
                    </a>
                <% } %>
                
                <a href="logout.jsp" class="logout-btn-pill">
                    <i class="fas fa-power-off"></i> <span data-i18n="nav_logout">Logout</span>
                </a>
            </div>
        </div>
    </header>

    <!-- MAIN BODY -->
    <main class="main-container">

        <!-- SUCCESS & ERROR BANNERS (UNCHANGED LOGIC) -->
        <% if ("created".equals(successParam)) { %>
            <div class="alert alert-success alert-dismissible fade show mb-4 border-0 shadow-sm" style="border-radius: 14px; background: #ecfdf5; color: #047857;" role="alert">
                <i class="fas fa-check-circle me-2"></i> <strong>Success!</strong> Competition was successfully saved into MySQL and published!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <% if (errorMessage != null) { %>
            <div class="alert alert-danger alert-dismissible fade show mb-4 border-0 shadow-sm" style="border-radius: 14px; background: #fff1f2; color: #e11d48;" role="alert">
                <i class="fas fa-exclamation-circle me-2"></i> <strong>Error reading database:</strong> <%= errorMessage %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <!-- SECTION HEADER -->
        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-3">
            <div>
                <h2 class="fw-bold mb-1" style="font-size: 2rem;" data-i18n="catalog_title">Panchayat Smart Village Initiatives</h2>
                <p class="text-muted small mb-0" data-i18n="catalog_sub">Explore challenges to elect the Best Gram Person of the Month.</p>
            </div>
            <% if ("ADMIN".equals(currentRole)) { %>
                <a href="admin_competition.jsp" class="btn-action-hub" style="background: var(--primary); color: white;">
                    <i class="fas fa-plus-circle me-1"></i> <span data-i18n="btn_launch">Launch Competition</span>
                </a>
            <% } %>
        </div>

        <% if (!compList.isEmpty()) { %>
            
            <!-- FILTER BUTTON PILLS -->
            <div class="filter-scroll-wrapper">
                <button class="filter-btn-pill active" onclick="filterCategory('ALL', this)" data-i18n="filter_all">All Initiatives</button>
                <button class="filter-btn-pill" onclick="filterCategory('ORGANIC_FARMING', this)" data-i18n="filter_organic">Zero-Pesticide Farming</button>
                <button class="filter-btn-pill" onclick="filterCategory('CHILD_STUDY', this)" data-i18n="filter_study">7 PM Child Study</button>
                <button class="filter-btn-pill" onclick="filterCategory('PARENT_CARE', this)" data-i18n="filter_parent">Parent Care</button>
                <button class="filter-btn-pill" onclick="filterCategory('TREE_NURTURE', this)" data-i18n="filter_tree">Tree Nurture</button>
                <button class="filter-btn-pill" onclick="filterCategory('SWACHHTA', this)" data-i18n="filter_swachhta">Swachhta</button>
            </div>

            <!-- INITIATIVE CARDS GRID -->
            <div class="row g-4" id="competitionsContainer">
                <% for (SmartComp comp : compList) { %>
                    <div class="col-md-6 col-lg-4 comp-card" data-category="<%= comp.category %>">
                        <div class="comp-card-glass">
                            <div>
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="category-badge-pill <%= comp.getBadgeColor() %>">
                                        <i class="fas <%= comp.getIcon() %>"></i> <%= comp.category.replace("_", " ") %>
                                    </span>
                                    <span class="level-badge-tag"><%= comp.level %></span>
                                </div>

                                <h3 class="initiative-title"><%= comp.title %></h3>
                                
                                <div class="award-banner-strip">
                                    <i class="fas fa-trophy text-warning"></i>
                                    <span><span data-i18n="lbl_award">Award:</span> <strong><%= comp.award %></strong></span>
                                </div>

                                <div class="spec-box-container">
                                    <div class="spec-row">
                                        <span data-i18n="lbl_duration">Duration:</span>
                                        <strong><%= comp.durationMonths %> Month(s)</strong>
                                    </div>
                                    <div class="spec-row">
                                        <span data-i18n="lbl_checkin">Check-in:</span>
                                        <strong class="text-success"><%= comp.frequency %></strong>
                                    </div>
                                </div>

                                <div class="proof-box-section">
                                    <span class="proof-label" data-i18n="lbl_proof_required">MANDATORY PROOF REQUIRED:</span>
                                    <div class="proof-content"><%= comp.requiredProof %></div>
                                </div>
                            </div>

                            <!-- UNCHANGED ROLE-BASED CARD ACTION BUTTONS -->
                            <div class="pt-2">
                                <% if ("ADMIN".equals(currentRole)) { %>
                                    <a href="admin_competition.jsp" class="btn-card-action btn-admin-manage">
                                        <i class="fas fa-list-ol"></i> <span data-i18n="btn_view_scores">View Scores & Leaderboard</span>
                                    </a>
                                <% } else { %>
                                    <a href="user_nurture_hub.jsp" class="btn-card-action btn-user-participate">
                                        <i class="fas fa-hand-holding-heart"></i> <span data-i18n="btn_participate">Participate Now</span>
                                    </a>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>

        <% } else { %>
            
            <!-- EMPTY STATE -->
            <div class="empty-state-card my-4">
                <i class="fas fa-folder-open text-muted fa-4x opacity-50 mb-3"></i>
                <h4 class="fw-bold" data-i18n="empty_title">No Competitions Created Yet</h4>
                <p class="text-muted small mb-3" data-i18n="empty_desc">Currently, there are no active competitions in the database.</p>
                <% if ("ADMIN".equals(currentRole)) { %>
                    <a href="admin_competition.jsp" class="btn-action-hub" style="background: var(--primary); color: white; margin: 0 auto;">
                        <i class="fas fa-plus-circle me-1"></i> <span data-i18n="btn_create_first">Create First Competition Now</span>
                    </a>
                <% } %>
            </div>

        <% } %>
    </main>

    <!-- BOOTSTRAP 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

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

        // --- 2. UNCHANGED FILTER FUNCTION ---
        function filterCategory(cat, btn) {
            document.querySelectorAll('.filter-btn-pill').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            document.querySelectorAll('.comp-card').forEach(card => {
                card.style.display = (cat === 'ALL' || card.getAttribute('data-category') === cat) ? 'block' : 'none';
            });
        }

        // --- 3. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_motto: "Department of Village Sanitation & Greenery - Smart Initiatives Catalog",
                portal_title: "Gram Panchayat E-Portal",
                portal_sub: "Smart Village Initiatives",
                nav_create: "Create Initiative",
                nav_plant_hub: "My Plant Hub",
                nav_logout: "Logout",
                catalog_title: "Panchayat Smart Village Initiatives",
                catalog_sub: "Explore challenges to elect the Best Gram Person of the Month.",
                btn_launch: "Launch Competition",
                filter_all: "All Initiatives",
                filter_organic: "Zero-Pesticide Farming",
                filter_study: "7 PM Child Study",
                filter_parent: "Parent Care",
                filter_tree: "Tree Nurture",
                filter_swachhta: "Swachhta",
                lbl_award: "Award:",
                lbl_duration: "Duration:",
                lbl_checkin: "Check-in:",
                lbl_proof_required: "MANDATORY PROOF REQUIRED:",
                btn_view_scores: "View Scores & Leaderboard",
                btn_participate: "Participate Now",
                empty_title: "No Competitions Created Yet",
                empty_desc: "Currently, there are no active competitions in the database.",
                btn_create_first: "Create First Competition Now"
            },
            mr: {
                top_motto: "ग्राम स्वच्छता व हरित अभियान - स्मार्ट उपक्रम कॅटलॉग",
                portal_title: "ग्रामपंचायत ई-पोर्टल",
                portal_sub: "स्मार्ट ग्राम उपक्रम",
                nav_create: "उपक्रम सुरू करा",
                nav_plant_hub: "माझे वृक्ष केंद्र",
                nav_logout: "लॉगआउट",
                catalog_title: "ग्रामपंचायत स्मार्ट ग्राम उपक्रम",
                catalog_sub: "महिन्याचा आदर्श ग्राम नागरिक निवडण्यासाठी उपक्रमांमध्ये सहभागी व्हा.",
                btn_launch: "स्पर्धा सुरू करा",
                filter_all: "सर्व उपक्रम",
                filter_organic: "सेंद्रिय शेती",
                filter_study: "सायं. ७ वाजता अभ्यास वेळ",
                filter_parent: "ज्येष्ठ पालक सेवा",
                filter_tree: "वृक्ष संवर्धन",
                filter_swachhta: "स्वच्छता अभियान",
                lbl_award: "पुरस्कार:",
                lbl_duration: "कालावधी:",
                lbl_checkin: "नोंदणी:",
                lbl_proof_required: "आवश्यक पुरावा:",
                btn_view_scores: "गुण व रँकिंग पहा",
                btn_participate: "सहभागी व्हा",
                empty_title: "अद्याप कोणतीही स्पर्धा सुरू केलेली नाही",
                empty_desc: "सध्या डेटाबेसमध्ये कोणतेही सक्रिय उपक्रम उपलब्ध नाहीत.",
                btn_create_first: "पहिली स्पर्धा सुरू करा"
            }
        };

        // --- 4. LANGUAGE ENGINE ---
        function setLanguage(lang) {
            localStorage.setItem('portal_lang', lang);

            // Update all translated elements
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