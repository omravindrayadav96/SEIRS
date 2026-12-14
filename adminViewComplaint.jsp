<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // --- AUTHENTICATION LOGIC (UNCHANGED) ---
    String adminEmail = (String) session.getAttribute("adminEmail");
    if (adminEmail == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin - All Reported Complaints</title>

<!-- External Libraries: Leaflet -->
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

<!-- Modern Typography -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">

<!-- FontAwesome 6 -->
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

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
        
        /* Status Badges */
        --status-pending-bg: #fffbeb;
        --status-pending-text: #b45309;
        --status-pending-border: #fde68a;
        
        --status-progress-bg: #eff6ff;
        --status-progress-text: #1d4ed8;
        --status-progress-border: #bfdbfe;
        
        --status-resolved-bg: #ecfdf5;
        --status-resolved-text: #047857;
        --status-resolved-border: #a7f3d0;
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
        padding-top: 50px;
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

    .main-container { 
        max-width: 1440px; 
        margin: 2rem auto; 
        padding: 0 2rem 4rem;
    }

    /* Header Section */
    .page-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 2rem;
        flex-wrap: wrap;
        gap: 20px;
    }
    .header-titles h1 {
        font-size: 2.2rem;
        font-weight: 800;
        letter-spacing: -0.8px;
        color: var(--text-dark);
        margin-bottom: 6px;
        display: flex;
        align-items: center;
        gap: 12px;
    }
    .header-titles h1 i {
        color: var(--primary);
    }
    .header-titles p {
        color: var(--text-muted);
        font-size: 0.95rem;
        font-weight: 500;
    }

    .back-link {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        padding: 10px 20px;
        background: #ffffff;
        color: var(--text-dark);
        text-decoration: none;
        border-radius: 50px;
        font-weight: 700;
        font-size: 0.9rem;
        border: 1.5px solid var(--border-color);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03);
        transition: all 0.25s ease;
    }
    .back-link:hover {
        background: #ecfdf5;
        color: var(--primary);
        border-color: var(--primary-light);
        transform: translateX(-3px);
        box-shadow: 0 6px 16px rgba(5, 150, 105, 0.15);
    }

    /* Filter Controls Card */
    .controls-card {
        background: var(--card-glass);
        backdrop-filter: blur(16px);
        padding: 1.5rem 1.8rem;
        border-radius: var(--radius-lg);
        box-shadow: var(--shadow-float);
        margin-bottom: 2.5rem;
        border: 1.5px solid rgba(226, 232, 240, 0.8);
    }
    .controls-card form {
        display: flex;
        gap: 16px;
        flex-wrap: wrap;
        align-items: center;
    }
    .input-group-search {
        position: relative;
        flex: 1;
        min-width: 280px;
    }
    .input-group-search i {
        position: absolute;
        left: 16px;
        top: 50%;
        transform: translateY(-50%);
        color: var(--primary);
        font-size: 1rem;
    }
    .controls-card input, .controls-card select {
        width: 100%;
        padding: 12px 18px 12px 46px;
        border: 1.5px solid var(--border-color);
        border-radius: 50px;
        font-size: 0.92rem;
        color: var(--text-dark);
        transition: all 0.25s ease;
        background: #ffffff;
        font-weight: 500;
        outline: none;
    }
    .controls-card select {
        padding-left: 20px;
        flex: 0 1 240px;
        cursor: pointer;
    }
    .controls-card input:focus, .controls-card select:focus {
        border-color: var(--primary);
        box-shadow: 0 0 0 4px rgba(5, 150, 105, 0.15);
    }
    .btn-submit-filter {
        padding: 12px 26px;
        background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
        color: white;
        border: none;
        border-radius: 50px;
        font-weight: 700;
        font-size: 0.92rem;
        cursor: pointer;
        transition: all 0.25s ease;
        display: flex;
        align-items: center;
        gap: 8px;
        box-shadow: 0 4px 12px rgba(5, 150, 105, 0.25);
    }
    .btn-submit-filter:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 20px rgba(5, 150, 105, 0.35);
        background: linear-gradient(135deg, #047857 0%, #0f766e 100%);
    }

    /* Grid & Complaints Cards */
    .complaint-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(420px, 1fr));
        gap: 2rem;
    }

    .complaint-card {
        background: var(--card-glass);
        backdrop-filter: blur(16px);
        border-radius: var(--radius-xl);
        box-shadow: 0 10px 25px -8px rgba(15, 23, 42, 0.04);
        border: 1.5px solid rgba(226, 232, 240, 0.9);
        overflow: hidden;
        transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
        display: flex;
        flex-direction: column;
        position: relative;
    }
    .complaint-card:hover {
        transform: translateY(-6px);
        box-shadow: var(--shadow-float);
        border-color: rgba(5, 150, 105, 0.25);
    }

    .card-header-row {
        background: #f8fafc;
        padding: 16px 22px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        border-bottom: 1.5px solid var(--border-color);
    }
    .complaint-id {
        font-weight: 800;
        color: var(--text-dark);
        font-size: 0.92rem;
        display: flex;
        align-items: center;
        gap: 6px;
    }
    .complaint-date {
        font-size: 0.8rem;
        color: var(--text-muted);
        font-weight: 500;
    }

    .status-badge {
        padding: 5px 14px;
        border-radius: 30px;
        font-size: 0.75rem;
        font-weight: 800;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        display: inline-flex;
        align-items: center;
        gap: 5px;
    }
    .status-pending { 
        background: var(--status-pending-bg); 
        color: var(--status-pending-text); 
        border: 1px solid var(--status-pending-border); 
    }
    .status-progress { 
        background: var(--status-progress-bg); 
        color: var(--status-progress-text); 
        border: 1px solid var(--status-progress-border); 
    }
    .status-resolved { 
        background: var(--status-resolved-bg); 
        color: var(--status-resolved-text); 
        border: 1px solid var(--status-resolved-border); 
    }

    .card-body { 
        padding: 22px; 
        flex-grow: 1;
        display: flex;
        flex-direction: column;
        gap: 16px;
    }

    .info-row {
        display: flex;
        flex-direction: column;
        gap: 6px;
    }
    .info-label {
        font-size: 0.75rem;
        text-transform: uppercase;
        color: var(--text-muted);
        font-weight: 800;
        letter-spacing: 0.6px;
        display: flex;
        align-items: center;
        gap: 6px;
    }
    .info-label i {
        color: var(--primary);
    }
    .info-value {
        font-size: 0.92rem;
        color: var(--text-dark);
        line-height: 1.5;
        background: #ffffff;
        padding: 10px 14px;
        border-radius: var(--radius-md);
        border: 1.5px solid var(--border-color);
        font-weight: 500;
    }

    .media-section {
        display: grid;
        grid-template-columns: 1fr;
        gap: 14px;
        margin-top: 4px;
    }
    .card-image img {
        width: 100%;
        height: 190px;
        object-fit: cover;
        border-radius: var(--radius-md);
        border: 1.5px solid var(--border-color);
        box-shadow: 0 4px 10px rgba(0,0,0,0.03);
    }
    .map-container {
        height: 190px;
        border-radius: var(--radius-md);
        border: 1.5px solid var(--border-color);
        z-index: 1;
    }

    /* Actions Footer */
    .card-actions {
        padding: 16px 22px;
        background: #f8fafc;
        border-top: 1.5px solid var(--border-color);
        display: flex;
        gap: 12px;
        flex-wrap: wrap;
    }
    .action-btn {
        flex: 1;
        text-align: center;
        padding: 10px 16px;
        border-radius: 50px;
        font-weight: 700;
        font-size: 0.88rem;
        text-decoration: none;
        transition: all 0.25s ease;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
    }
    .btn-update {
        background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
        color: white;
        box-shadow: 0 4px 12px rgba(5, 150, 105, 0.25);
    }
    .btn-update:hover {
        transform: translateY(-2px);
        box-shadow: 0 6px 16px rgba(5, 150, 105, 0.35);
        color: white;
    }
    .btn-view {
        background: white;
        color: var(--text-dark);
        border: 1.5px solid var(--border-color);
        box-shadow: 0 2px 6px rgba(0,0,0,0.02);
    }
    .btn-view:hover {
        background: #f1f5f9;
        border-color: #cbd5e1;
        color: var(--primary);
    }

    @media (max-width: 768px) {
        .page-header { flex-direction: column; align-items: flex-start; }
        .controls-card form { flex-direction: column; }
        .input-group-search, .controls-card select, .btn-submit-filter { width: 100%; max-width: 100%; flex: 1 1 100%; }
        .complaint-grid { grid-template-columns: 1fr; }
        .card-actions { flex-direction: column; }
        .main-container { padding: 0 1rem 3rem; }
    }
</style>
</head>

<body>

    <!-- GLOWING TOP STATUS BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-tasks me-2 text-warning"></i>
                <span data-i18n="top_admin_motto">Department of Village Sanitation & Greenery - Complaints Management Desk</span>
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

    <!-- MAIN CONTAINER -->
    <div class="main-container">

        <!-- PAGE HEADER -->
        <div class="page-header">
            <div class="header-titles">
                <h1><i class="fa-solid fa-layer-group"></i> <span data-i18n="page_title">All Reported Complaints</span></h1>
                <p data-i18n="page_subtitle">Admin Control Panel • Viewing and managing complaints from all citizens</p>
            </div>
            <!-- UNCHANGED EXACT BACK LINK -->
            <a href="index1.jsp" class="back-link">
                <i class="fa-solid fa-arrow-left"></i> <span data-i18n="back_dashboard">Back to Dashboard</span>
            </a>
        </div>

        <%
            // UNCHANGED PARAMETER PROCESSING LOGIC
            String searchAddress = request.getParameter("searchAddress");
            String sortBy = request.getParameter("sortBy");

            String orderBy = "created_at DESC";
            if ("oldest".equals(sortBy)) orderBy = "created_at ASC";
            else if ("address".equals(sortBy)) orderBy = "address ASC";
        %>

        <!-- FILTER CONTROLS -->
        <div class="controls-card">
            <form method="get">
                <div class="input-group-search">
                    <i class="fa-solid fa-magnifying-glass"></i>
                    <input type="text" name="searchAddress" id="searchAddressInput" placeholder="Search by exact or partial address..."
                           value="<%= searchAddress != null ? searchAddress : "" %>">
                </div>

                <select name="sortBy" id="sortSelect">
                    <option value="" data-i18n="sort_newest">Sort by: Newest First</option>
                    <option value="oldest" <%= "oldest".equals(sortBy) ? "selected" : "" %> data-i18n="sort_oldest">Sort by: Oldest First</option>
                    <option value="address" <%= "address".equals(sortBy) ? "selected" : "" %> data-i18n="sort_address">Sort by: Address (A-Z)</option>
                </select>

                <button type="submit" class="btn-submit-filter">
                    <i class="fa-solid fa-filter"></i> <span data-i18n="btn_filter">Apply Filters</span>
                </button>
            </form>
        </div>

        <%
            // UNCHANGED DATABASE CONNECTION & QUERY LOGIC
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                Class.forName("com.mysql.jdbc.Driver");
                con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/capstone?useSSL=false&serverTimezone=UTC",
                        "root", "");

                String sql = "SELECT * FROM complaints WHERE 1=1";
                if (searchAddress != null && !searchAddress.trim().isEmpty()) {
                    sql += " AND address LIKE ?";
                }
                sql += " ORDER BY " + orderBy;

                ps = con.prepareStatement(sql);

                if (searchAddress != null && !searchAddress.trim().isEmpty()) {
                    ps.setString(1, "%" + searchAddress + "%");
                }

                rs = ps.executeQuery();
        %>

        <div class="complaint-grid">
        <%
            boolean hasRecords = false;
            while (rs.next()) {
                hasRecords = true;

                String id = rs.getString("id");
                String userEmail = rs.getString("user_email");
                String description = rs.getString("description");
                String latitude = rs.getString("latitude");
                String longitude = rs.getString("longitude");
                String address = rs.getString("address");
                String imageName = rs.getString("image_name");
                String createdAt = rs.getString("created_at");
                String status = rs.getString("status");

                String imagePath = (imageName != null && !imageName.trim().isEmpty()) ? "images/" + imageName : null;
                String statusClass = (status != null) ? "status-" + status.toLowerCase() : "";
        %>

        <div class="complaint-card">
            <div class="card-header-row">
                <div class="complaint-id">
                    <i class="fa-solid fa-hashtag"></i> <%= id %>
                    <span class="complaint-date">• <%= createdAt %></span>
                </div>
                <span class="status-badge <%= statusClass %>"><%= status %></span>
            </div>

            <div class="card-body">
                <div class="info-row">
                    <span class="info-label"><i class="fa-solid fa-envelope"></i> <span data-i18n="lbl_user_email">User Email</span></span>
                    <span class="info-value"><%= userEmail %></span>
                </div>

                <div class="info-row">
                    <span class="info-label"><i class="fa-solid fa-location-dot"></i> <span data-i18n="lbl_address">Address Location</span></span>
                    <span class="info-value"><%= address %></span>
                </div>

                <div class="info-row">
                    <span class="info-label"><i class="fa-solid fa-align-left"></i> <span data-i18n="lbl_description">Description</span></span>
                    <span class="info-value"><%= description %></span>
                </div>

                <div class="media-section">
                    <% if (imagePath != null) { %>
                        <div class="card-image">
                            <img src="<%= imagePath %>" alt="Complaint Evidence">
                        </div>
                    <% } %>

                    <div class="map-container" id="map-<%= id %>"></div>
                </div>
            </div>

            <!-- UNCHANGED EXACT ACTION BUTTONS LOGIC -->
            <div class="card-actions">
                <% if ("pending".equalsIgnoreCase(status)) { %>
                    <a href="updateStatus.jsp?id=<%= id %>" class="action-btn btn-update">
                        <i class="fa-solid fa-pen-to-square"></i> <span data-i18n="btn_update_status">Update Status</span>
                    </a>
                <% } else if ("progress".equalsIgnoreCase(status)) { %>
                    <a href="updateStatus.jsp?id=<%= id %>" class="action-btn btn-update">
                        <i class="fa-solid fa-pen-to-square"></i> <span data-i18n="btn_update_status">Update Status</span>
                    </a>
                    <a href="viewAdminResponse.jsp?id=<%= id %>" class="action-btn btn-view">
                        <i class="fa-solid fa-eye"></i> <span data-i18n="btn_view_response">View Response</span>
                    </a>
                <% } else if ("resolved".equalsIgnoreCase(status)) { %>
                    <a href="viewAdminResponse.jsp?id=<%= id %>" class="action-btn btn-view">
                        <i class="fa-solid fa-eye"></i> <span data-i18n="btn_view_resolution">View Resolution</span>
                    </a>
                <% } %>
            </div>
        </div>

        <script>
            // UNCHANGED LEAFLET INITIALIZATION SCRIPT PER CARD
            (function() {
                const map<%= id %> = L.map('map-<%= id %>').setView([<%= latitude %>, <%= longitude %>], 15);
                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                    attribution: '© OpenStreetMap'
                }).addTo(map<%= id %>);
                
                var customIcon<%= id %> = L.icon({
                    iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-red.png',
                    shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
                    iconSize: [25, 41],
                    iconAnchor: [12, 41],
                    popupAnchor: [1, -34],
                    shadowSize: [41, 41]
                });
                
                L.marker([<%= latitude %>, <%= longitude %>], {icon: customIcon<%= id %>}).addTo(map<%= id %>);
            })();
        </script>

        <%
            }
            if (!hasRecords) {
        %>
            <div style="grid-column: 1 / -1; text-align: center; padding: 3.5rem; background: #ffffff; border-radius: 18px; border: 1.5px solid var(--border-color); color: var(--text-muted);">
                <i class="fa-solid fa-folder-open fa-3x mb-3" style="color: #cbd5e1; display: block;"></i>
                <h3 style="font-weight: 700; color: var(--text-dark);" data-i18n="no_complaints_found">No complaints found</h3>
                <p data-i18n="no_complaints_sub">Try searching with a different address or reset the filter.</p>
            </div>
        <%
            }
        } catch (Exception e) {
            out.println("<div style='color:#e11d48; padding:20px; text-align:center; font-weight:600;'>Error occurred: " + e.getMessage() + "</div>");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
        %>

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

        // --- 2. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_admin_motto: "Department of Village Sanitation & Greenery - Complaints Management Desk",
                page_title: "All Reported Complaints",
                page_subtitle: "Admin Control Panel • Viewing and managing complaints from all citizens",
                back_dashboard: "Back to Dashboard",
                sort_newest: "Sort by: Newest First",
                sort_oldest: "Sort by: Oldest First",
                sort_address: "Sort by: Address (A-Z)",
                btn_filter: "Apply Filters",
                search_placeholder: "Search by exact or partial address...",
                lbl_user_email: "User Email",
                lbl_address: "Address Location",
                lbl_description: "Description",
                btn_update_status: "Update Status",
                btn_view_response: "View Response",
                btn_view_resolution: "View Resolution",
                no_complaints_found: "No complaints found",
                no_complaints_sub: "Try searching with a different address or reset the filter."
            },
            mr: {
                top_admin_motto: "ग्राम स्वच्छता व हरित अभियान - तक्रार निवारण कक्ष",
                page_title: "नोंदवलेल्या सर्व तक्रारी",
                page_subtitle: "प्रशासकीय नियंत्रण कक्ष • सर्व नागरिकांच्या तक्रारींचे निवारण व व्यवस्थापन",
                back_dashboard: "डॅशबोर्डवर परत जा",
                sort_newest: "क्रमवारी: नवीन प्रथम",
                sort_oldest: "क्रमवारी: जुनी प्रथम",
                sort_address: "क्रमवारी: पत्ता (A-Z)",
                btn_filter: "फिल्टर लागू करा",
                search_placeholder: "पत्ता टाकून तक्रार शोधा...",
                lbl_user_email: "वापरकर्ता ईमेल",
                lbl_address: "पत्ता व ठिकाण",
                lbl_description: "तक्रारीचे वर्णन",
                btn_update_status: "स्थिती बदला",
                btn_view_response: "प्रतिसाद पहा",
                btn_view_resolution: "निवारण पहा",
                no_complaints_found: "कोणतीही तक्रार आढळली नाही",
                no_complaints_sub: "दुसरा पत्ता शोधून पहा किंवा फिल्टर रीसेट करा."
            }
        };

        // --- 3. LANGUAGE ENGINE ---
        function setLanguage(lang) {
            localStorage.setItem('portal_lang', lang);

            // Update all text elements
            document.querySelectorAll('[data-i18n]').forEach(el => {
                const key = el.getAttribute('data-i18n');
                if (i18n[lang] && i18n[lang][key]) {
                    el.textContent = i18n[lang][key];
                }
            });

            // Update input placeholder
            const searchInput = document.getElementById('searchAddressInput');
            if (searchInput && i18n[lang].search_placeholder) {
                searchInput.placeholder = i18n[lang].search_placeholder;
            }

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