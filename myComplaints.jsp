<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // --- AUTHENTICATION LOGIC (UNCHANGED) ---
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("userLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Reported Complaints - Gram Panchayat Portal</title>

    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
    <!-- Leaflet CSS & JS (UNCHANGED) -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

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

        .main-container { 
            max-width: 1080px; 
            margin: 2rem auto 4rem; 
            padding: 0 1.5rem;
        }

        /* --- FROSTED NAVIGATION BAR --- */
        .top-action-bar {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            padding: 1.2rem 1.8rem;
            border-radius: var(--radius-xl);
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: var(--shadow-float);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
        }

        .user-identity {
            font-weight: 700;
            color: var(--text-dark);
            font-size: 0.95rem;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .user-icon-circle {
            background: linear-gradient(135deg, #ecfdf5, #d1fae5);
            color: var(--primary);
            width: 42px;
            height: 42px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.1rem;
            border: 1.5px solid #a7f3d0;
            box-shadow: 0 4px 10px rgba(5, 150, 105, 0.2);
        }
        .user-email-chip {
            background: #eff6ff;
            color: var(--blue-accent);
            padding: 3px 12px;
            border-radius: 30px;
            font-weight: 700;
            font-size: 0.85rem;
            border: 1px solid #bfdbfe;
        }

        .top-actions {
            display: flex;
            gap: 12px;
        }
        .btn-nav-glass {
            padding: 8px 18px;
            background: #ffffff;
            color: var(--text-dark);
            text-decoration: none;
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.88rem;
            transition: all 0.25s ease;
            border: 1.5px solid var(--border-color);
            display: inline-flex;
            align-items: center;
            gap: 8px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.02);
        }
        .btn-nav-glass:hover {
            background: #f8fafc;
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateY(-2px);
        }
        .btn-nav-primary {
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: #ffffff !important;
            border: none;
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.25);
        }
        .btn-nav-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.35);
            background: linear-gradient(135deg, #047857 0%, #0f766e 100%);
        }

        /* --- COMPLAINT CARDS --- */
        .complaint-card-glass {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            padding: 2.2rem;
            border-radius: var(--radius-xl);
            margin-bottom: 2rem;
            box-shadow: var(--shadow-float);
            border: 1.5px solid rgba(226, 232, 240, 0.9);
            position: relative;
            overflow: hidden;
            transition: transform 0.3s cubic-bezier(0.34, 1.56, 0.64, 1), box-shadow 0.3s ease;
        }
        .complaint-card-glass::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            bottom: 0;
            width: 5px;
            background: linear-gradient(180deg, #059669, #0d9488);
        }
        .complaint-card-glass:hover {
            transform: translateY(-4px);
            box-shadow: 0 20px 40px -10px rgba(5, 150, 105, 0.18);
            border-color: rgba(5, 150, 105, 0.25);
        }

        .card-header-flex {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.6rem;
            padding-bottom: 1.2rem;
            border-bottom: 1.5px dashed var(--border-color);
        }
        .card-header-flex h3 {
            color: var(--text-dark);
            font-size: 1.35rem;
            font-weight: 800;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .card-header-flex .date {
            color: var(--text-muted);
            font-size: 0.85rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .info-table { 
            width: 100%; 
            border-collapse: separate; 
            border-spacing: 0;
            margin-bottom: 1.6rem;
        }
        .info-table th, .info-table td { 
            padding: 0.85rem 0; 
            border-bottom: 1px solid #f1f5f9; 
            text-align: left;
            vertical-align: top;
        }
        .info-table th {
            color: var(--text-muted);
            font-weight: 800;
            width: 25%;
            font-size: 0.82rem;
            text-transform: uppercase;
            letter-spacing: 0.6px;
        }
        .info-table th i {
            color: var(--primary);
            margin-right: 6px;
        }
        .info-table td {
            color: var(--text-dark);
            font-size: 0.95rem;
            line-height: 1.5;
            font-weight: 500;
        }
        .info-table tr:last-child th,
        .info-table tr:last-child td {
            border-bottom: none;
        }

        /* Status Badges */
        .status-badge {
            font-weight: 800;
            padding: 6px 14px;
            border-radius: 30px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.6px;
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

        /* Media Layout (Image + Map) */
        .media-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
            margin-top: 1rem;
        }
        .media-box {
            border-radius: var(--radius-md);
            overflow: hidden;
            border: 1.5px solid var(--border-color);
            box-shadow: 0 4px 12px rgba(0,0,0,0.03);
            height: 250px;
            background: #ffffff;
        }
        .complaint-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.4s ease;
        }
        .complaint-img:hover {
            transform: scale(1.03);
        }
        .map {
            height: 100%;
            width: 100%;
            z-index: 1;
        }

        /* Admin Response Button */
        .admin-response-btn {
            margin-top: 1.5rem;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: #ffffff;
            color: var(--primary);
            text-decoration: none;
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.88rem;
            border: 1.5px solid var(--primary);
            box-shadow: 0 2px 8px rgba(0,0,0,0.02);
            transition: all 0.25s ease;
        }
        .admin-response-btn:hover {
            background: var(--primary);
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.25);
        }

        /* Empty State */
        .empty-state-box {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            border: 2px dashed var(--border-color);
            padding: 4.5rem 2rem;
            text-align: center;
            box-shadow: var(--shadow-float);
        }

        @media (max-width: 768px) {
            .top-action-bar {
                flex-direction: column;
                gap: 16px;
                align-items: flex-start;
                padding: 1.2rem;
            }
            .top-actions {
                width: 100%;
                flex-direction: column;
            }
            .btn-nav-glass {
                width: 100%;
                justify-content: center;
            }
            .media-grid {
                grid-template-columns: 1fr;
            }
            .complaint-card-glass {
                padding: 1.5rem;
            }
            .main-container {
                padding: 0 1rem 3rem;
            }
        }
    </style>
</head>

<body>

    <!-- GLOWING TOP STATUS BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-clipboard-list me-2 text-warning"></i>
                <span data-i18n="top_motto">Department of Village Sanitation & Greenery - Citizen Grievance Tracking</span>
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

    <!-- MAIN WRAPPER -->
    <div class="main-container">

        <!-- FROSTED TOP ACTION BAR -->
        <div class="top-action-bar">
            <div class="user-identity">
                <div class="user-icon-circle"><i class="fas fa-user"></i></div>
                <div>
                    <span class="text-muted small d-block" data-i18n="logged_in_as">Logged in as:</span>
                    <span class="user-email-chip"><%= userEmail %></span>
                </div>
            </div>
            <!-- UNCHANGED EXACT LINKS -->
            <div class="top-actions">
                <a href="Dashboard.jsp" class="btn-nav-glass">
                    <i class="fas fa-home"></i> <span data-i18n="nav_dashboard">Dashboard</span>
                </a>
                <a href="complaintRegister.jsp" class="btn-nav-glass btn-nav-primary">
                    <i class="fas fa-plus"></i> <span data-i18n="nav_report">Report Issue</span>
                </a>
            </div>
        </div>

    <%
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            Class.forName("com.mysql.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/capstone?useSSL=false",
                "root", "");

            ps = con.prepareStatement(
                "SELECT * FROM complaints WHERE user_email=? ORDER BY created_at DESC");
            ps.setString(1, userEmail);
            rs = ps.executeQuery();

            boolean hasComplaints = false;

            while (rs.next()) {
                hasComplaints = true;

                String id = rs.getString("id");
                String description = rs.getString("description");
                String latitude = rs.getString("latitude");
                String longitude = rs.getString("longitude");
                String address = rs.getString("address");
                String imageName = rs.getString("image_name");
                String status = rs.getString("status");
                String createdAt = rs.getString("created_at");

                // Status Styling Logic (UNCHANGED)
                String statusClass = "status-pending";
                String statusIcon = "fa-clock";
                
                if ("In Progress".equalsIgnoreCase(status)) {
                    statusClass = "status-progress";
                    statusIcon = "fa-spinner fa-spin";
                }
                if ("Resolved".equalsIgnoreCase(status)) {
                    statusClass = "status-resolved";
                    statusIcon = "fa-check-circle";
                }
    %>

        <div class="complaint-card-glass">
            
            <div class="card-header-flex">
                <h3>
                    <i class="fas fa-hashtag text-primary"></i> 
                    <span data-i18n="card_complaint_id">Complaint</span> #<%= id %>
                </h3>
                <div class="date"><i class="far fa-calendar-alt text-primary"></i> <%= createdAt %></div>
            </div>

            <table class="info-table">
                <tr>
                    <th><i class="fas fa-location-dot"></i> <span data-i18n="th_address">Address</span></th>
                    <td><%= address %></td>
                </tr>
                <tr>
                    <th><i class="fas fa-align-left"></i> <span data-i18n="th_description">Description</span></th>
                    <td><%= description %></td>
                </tr>
                <tr>
                    <th><i class="fas fa-info-circle"></i> <span data-i18n="th_status">Status</span></th>
                    <td>
                        <span class="status-badge <%= statusClass %>">
                            <i class="fas <%= statusIcon %>"></i> <%= status %>
                        </span>
                    </td>
                </tr>
            </table>

            <!-- UNCHANGED MEDIA LAYOUT (Image + Map) -->
            <div class="media-grid">
                <% if (imageName != null && !imageName.isEmpty()) { %>
                    <div class="media-box">
                        <img src="images/<%= imageName %>" class="complaint-img" alt="Complaint Evidence">
                    </div>
                <% } %>
                
                <div class="media-box">
                    <div id="map-<%= id %>" class="map"></div>
                </div>
            </div>

            <!-- UNCHANGED ADMIN RESPONSE LINK BUTTON -->
            <% if ("In Progress".equalsIgnoreCase(status) || "Resolved".equalsIgnoreCase(status)) { %>
                <div>
                    <a href="adminResponses.jsp?complaintId=<%= id %>" class="admin-response-btn">
                        <i class="fas fa-comments"></i> <span data-i18n="btn_view_response">View Admin Response</span>
                    </a>
                </div>
            <% } %>
        </div>

        <!-- UNCHANGED MAP INITIALIZER PER CARD -->
        <script>
            (function() {
                const map_<%= id %> = L.map('map-<%= id %>').setView([<%= latitude %>, <%= longitude %>], 15);
                L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
                    attribution: '© OpenStreetMap'
                }).addTo(map_<%= id %>);
                
                var customIcon<%= id %> = L.icon({
                    iconUrl: 'https://raw.githubusercontent.com/pointhi/leaflet-color-markers/master/img/marker-icon-2x-red.png',
                    shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/0.7.7/images/marker-shadow.png',
                    iconSize: [25, 41],
                    iconAnchor: [12, 41],
                    popupAnchor: [1, -34],
                    shadowSize: [41, 41]
                });

                L.marker([<%= latitude %>, <%= longitude %>], {icon: customIcon<%= id %>}).addTo(map_<%= id %>);
            })();
        </script>

    <%
            }

            if (!hasComplaints) {
    %>
            <div class="empty-state-box my-4">
                <i class="fas fa-folder-open text-muted fa-4x opacity-50 mb-3" style="color: #cbd5e1;"></i>
                <h4 class="fw-bold" data-i18n="no_complaints">No Complaints Submitted Yet</h4>
                <p class="text-muted small mb-3" data-i18n="no_complaints_sub">You have not registered any civic complaints yet. Report an issue to track it here.</p>
                <a href="complaintRegister.jsp" class="btn-nav-glass btn-nav-primary" style="margin: 0 auto;">
                    <i class="fas fa-plus"></i> <span data-i18n="nav_report">Report Issue</span>
                </a>
            </div>
    <%
            }

        } catch (Exception e) {
            out.println("<div style='color:#e11d48; background:#fff1f2; padding:18px; border-radius:14px; border:1px solid #fecdd3; font-weight:600;'>Error: " + e.getMessage() + "</div>");
        } finally {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        }
    %>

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
                top_motto: "Department of Village Sanitation & Greenery - Citizen Grievance Tracking",
                logged_in_as: "Logged in as:",
                nav_dashboard: "Dashboard",
                nav_report: "Report Issue",
                card_complaint_id: "Complaint",
                th_address: "Address",
                th_description: "Description",
                th_status: "Status",
                btn_view_response: "View Admin Response",
                no_complaints: "No Complaints Submitted Yet",
                no_complaints_sub: "You have not registered any civic complaints yet. Report an issue to track it here."
            },
            mr: {
                top_motto: "ग्राम स्वच्छता व हरित अभियान - नागरी तक्रार ट्रॅकिंग",
                logged_in_as: "लॉगिन खाते:",
                nav_dashboard: "डॅशबोर्ड",
                nav_report: "तक्रार नोंदवा",
                card_complaint_id: "तक्रार क्रमांक",
                th_address: "पत्ता व ठिकाण",
                th_description: "तक्रारीचे वर्णन",
                th_status: "सद्यस्थिती",
                btn_view_response: "प्रशासकीय प्रतिसाद पहा",
                no_complaints: "अद्याप कोणतीही तक्रार नोंदवलेली नाही",
                no_complaints_sub: "तुम्ही अद्याप कोणतीही तक्रार दाखल केलेली नाही. नवीन तक्रार नोंदवून येथे ट्रॅक करा."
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