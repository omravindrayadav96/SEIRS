<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Resolution Updates - Gram Panchayat Portal</title>
    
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
            max-width: 1240px; 
            margin: 2rem auto 4rem; 
            padding: 0 1.5rem;
        }

        /* Page Header Card */
        .page-header-card {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            padding: 1.8rem 2.2rem;
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-float);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            position: relative;
            overflow: hidden;
            flex-wrap: wrap;
            gap: 1.2rem;
        }
        .page-header-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #059669, #0d9488, #3b82f6);
        }

        .header-left h1 {
            font-size: 1.8rem;
            font-weight: 800;
            color: var(--text-dark);
            display: flex;
            align-items: center;
            gap: 12px;
            margin: 0 0 4px;
            letter-spacing: -0.5px;
        }
        .header-left h1 i {
            color: var(--primary);
        }
        .header-left p {
            color: var(--text-muted);
            font-size: 0.95rem;
            margin: 0;
            font-weight: 500;
        }

        .complaint-id-tag {
            background: #ecfdf5;
            color: #047857;
            padding: 3px 12px;
            border-radius: 30px;
            font-weight: 800;
            border: 1px solid #a7f3d0;
            font-size: 0.88rem;
        }

        .btn-back {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 22px;
            background-color: #ffffff;
            color: var(--text-dark);
            border: 1.5px solid var(--border-color);
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.9rem;
            text-decoration: none;
            transition: all 0.25s ease;
            box-shadow: 0 2px 8px rgba(0,0,0,0.03);
            cursor: pointer;
        }
        .btn-back:hover {
            background-color: #ecfdf5;
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateX(-3px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.15);
        }

        /* Glassmorphic Table Container */
        .table-wrapper {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-float);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            overflow: hidden;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            text-align: left;
        }

        thead {
            background-color: #f8fafc;
            border-bottom: 1.5px solid var(--border-color);
        }

        th {
            padding: 16px 22px;
            font-size: 0.8rem;
            font-weight: 800;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1px;
            border-bottom: 1.5px solid var(--border-color);
        }

        td {
            padding: 20px 22px;
            font-size: 0.95rem;
            color: var(--text-dark);
            border-bottom: 1px solid #f1f5f9;
            vertical-align: middle;
            line-height: 1.6;
        }

        tbody tr {
            transition: background-color 0.2s ease;
            background: #ffffff;
        }
        tbody tr:hover {
            background-color: #f0fdf4;
        }
        tbody tr:last-child td {
            border-bottom: none;
        }

        .message-content {
            font-weight: 500;
            color: var(--text-dark);
            max-width: 480px;
        }

        .image-cell {
            padding: 18px 22px;
        }

        .admin-image-box {
            position: relative;
            display: inline-block;
        }
        .admin-image {
            max-width: 260px;
            height: auto;
            border-radius: var(--radius-md);
            box-shadow: 0 6px 18px rgba(0,0,0,0.08);
            border: 2px solid var(--border-color);
            transition: transform 0.3s ease;
        }
        .admin-image:hover {
            transform: scale(1.04);
            border-color: var(--primary-light);
        }

        .evidence-chip {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 0.72rem;
            font-weight: 800;
            color: #047857;
            background: #ecfdf5;
            border: 1px solid #a7f3d0;
            padding: 3px 10px;
            border-radius: 20px;
            margin-bottom: 8px;
        }

        .no-image-text {
            color: var(--text-muted);
            font-size: 0.85rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 8px 14px;
            background: #f8fafc;
            border-radius: var(--radius-md);
            border: 1.5px dashed var(--border-color);
        }

        .time-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-weight: 700;
            font-size: 0.88rem;
            color: var(--blue-accent);
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            padding: 6px 14px;
            border-radius: 30px;
            white-space: nowrap;
        }

        .no-data-cell {
            text-align: center;
            padding: 70px 20px;
            color: var(--text-muted);
        }
        .no-data-cell i {
            font-size: 48px;
            color: #cbd5e1;
            margin-bottom: 16px;
            display: block;
        }

        .error-msg-box {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 1.2rem 1.6rem;
            border-radius: var(--radius-md);
            margin: 1.5rem;
            font-weight: 600;
        }

        @media (max-width: 768px) {
            .page-header-card { flex-direction: column; align-items: flex-start; }
            .main-container { padding: 0 1rem 3rem; }
            td { font-size: 0.88rem; }
        }
    </style>
</head>
<body>

    <!-- GLOWING TOP STATUS BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-comments me-2 text-warning"></i>
                <span data-i18n="top_motto">Department of Village Sanitation & Greenery - Official Resolution Desk</span>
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

    <%
        // 1. Get the Complaint ID passed from the previous page's URL (UNCHANGED)
        String complaintId = request.getParameter("id"); 
    %>

    <div class="main-container">
        
        <!-- PAGE HEADER CARD -->
        <div class="page-header-card">
            <div class="header-left">
                <h1>
                    <i class="fa-solid fa-clipboard-check"></i> 
                    <span data-i18n="page_title">Admin Resolution Logs & Messages</span>
                </h1>
                <p>
                    <span data-i18n="page_sub">Official administrative responses and progress evidence for Complaint</span>
                    <% if (complaintId != null && !complaintId.trim().isEmpty()) { %>
                        <span class="complaint-id-tag">#<%= complaintId %></span>
                    <% } %>
                </p>
            </div>
            
            <!-- BACK BUTTON -->
            <button onclick="window.history.back()" class="btn-back">
                <i class="fa-solid fa-arrow-left"></i> <span data-i18n="btn_back">Go Back</span>
            </button>
        </div>

        <!-- TABLE CONTAINER -->
        <div class="table-wrapper">
            <table>
                <thead>
                    <tr>
                        <th data-i18n="th_message"><i class="fas fa-comment-dots text-primary me-1"></i> Administrative Message</th>
                        <th data-i18n="th_evidence"><i class="fas fa-image text-primary me-1"></i> Resolution Evidence</th>
                        <th data-i18n="th_updated_at"><i class="far fa-clock text-primary me-1"></i> Timestamp</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    String url = "jdbc:mysql://localhost:3306/capstone?useSSL=false&serverTimezone=Asia/Kolkata&allowPublicKeyRetrieval=true";
                    String user = "root";
                    String password = "";

                    Connection conn = null;
                    PreparedStatement ps = null;
                    ResultSet rs = null;

                    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");

                    try {
                        // 2. Check if an ID was passed (UNCHANGED)
                        if (complaintId == null || complaintId.trim().isEmpty()) {
                %>
                            <tr>
                                <td colspan="3" class="no-data-cell">
                                    <i class="fa-regular fa-folder-open"></i>
                                    <span data-i18n="no_id_selected">No specific complaint was selected. Please go back and choose a complaint.</span>
                                </td>
                            </tr>
                <%
                        } else {
                            Class.forName("com.mysql.jdbc.Driver");
                            conn = DriverManager.getConnection(url, user, password);

                            // 3. Exact SQL Query (UNCHANGED)
                            String sql = "SELECT admin_message, admin_image, updated_at FROM admin_updates WHERE complaint_id = ? ORDER BY updated_at DESC";
                            
                            ps = conn.prepareStatement(sql);
                            ps.setString(1, complaintId);
                            
                            rs = ps.executeQuery();

                            boolean hasData = false;

                            while(rs.next()) {
                                hasData = true;
                                String message = rs.getString("admin_message");
                                String imageName = rs.getString("admin_image");
                                Timestamp timestamp = rs.getTimestamp("updated_at");

                                if (message == null) message = "(No message)";
                %>
                                <tr>
                                    <!-- Message -->
                                    <td>
                                        <div class="message-content">
                                            <%= message.replace("\n", "<br>") %>
                                        </div>
                                    </td>

                                    <!-- Image / Evidence -->
                                    <td class="image-cell">
                                        <% if (imageName != null && !imageName.trim().isEmpty()) { %>
                                            <div class="admin-image-box">
                                                <div class="evidence-chip">
                                                    <i class="fas fa-check-circle"></i> <span data-i18n="verified_photo">Verified Photo</span>
                                                </div>
                                                <br/>
                                                <img src="adminImages/<%= imageName.trim() %>"
                                                     alt="Admin uploaded image"
                                                     class="admin-image"
                                                     onerror="this.onerror=null; this.src='images/placeholder.jpg'; this.alt='Image not found';">
                                            </div>
                                        <% } else { %>
                                            <span class="no-image-text">
                                                <i class="fas fa-camera-slash text-muted"></i> 
                                                <span data-i18n="no_image">No photo evidence attached</span>
                                            </span>
                                        <% } %>
                                    </td>

                                    <!-- Timestamp -->
                                    <td>
                                        <span class="time-badge">
                                            <i class="far fa-calendar-alt"></i> 
                                            <%= timestamp != null ? sdf.format(timestamp) : "—" %>
                                        </span>
                                    </td>
                                </tr>
                <%
                            }

                            if (!hasData) {
                %>
                                <tr>
                                    <td colspan="3" class="no-data-cell">
                                        <i class="fa-regular fa-comments"></i>
                                        <span data-i18n="no_updates_found">No admin updates found for this specific complaint.</span>
                                    </td>
                                </tr>
                <%
                            }
                        }
                    } catch(Exception e) {
                %>
                    <tr>
                        <td colspan="3">
                            <div class="error-msg-box">
                                <strong>Database Error:</strong> <%= e.getMessage() %>
                            </div>
                        </td>
                    </tr>
                <%
                        e.printStackTrace();
                    } finally {
                        try { if(rs != null) rs.close(); } catch(Exception ignored){}
                        try { if(ps != null) ps.close(); } catch(Exception ignored){}
                        try { if(conn != null) conn.close(); } catch(Exception ignored){}
                    }
                %>
                </tbody>
            </table>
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
                top_motto: "Department of Village Sanitation & Greenery - Official Resolution Desk",
                page_title: "Admin Resolution Logs & Messages",
                page_sub: "Official administrative responses and progress evidence for Complaint",
                btn_back: "Go Back",
                th_message: "Administrative Message",
                th_evidence: "Resolution Evidence",
                th_updated_at: "Timestamp",
                verified_photo: "Verified Photo",
                no_image: "No photo evidence attached",
                no_id_selected: "No specific complaint was selected. Please go back and choose a complaint.",
                no_updates_found: "No admin updates found for this specific complaint."
            },
            mr: {
                top_motto: "ग्राम स्वच्छता व हरित अभियान - अधिकृत तक्रार निवारण नोंद कक्ष",
                page_title: "प्रशासकीय निवारण नोंदी व संदेश",
                page_sub: "तक्रारीवरील अधिकृत प्रशासकीय प्रतिसाद व प्रगती पुरावा",
                btn_back: "मागे जा",
                th_message: "प्रशासकीय संदेश",
                th_evidence: "निवारण पुरावा फोटो",
                th_updated_at: "वेळ व तारीख",
                verified_photo: "प्रमाणित फोटो",
                no_image: "कोणताही फोटो जोडलेला नाही",
                no_id_selected: "कोणतीही तक्रार निवडलेली नाही. कृपया मागे जाऊन तक्रार निवडा.",
                no_updates_found: "या तक्रारीसाठी अद्याप कोणतीही प्रशासकीय नोंद आढळली नाही."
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