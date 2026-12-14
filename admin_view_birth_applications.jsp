<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Birth Applications</title>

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
            
            --status-approved-bg: #ecfdf5;
            --status-approved-text: #047857;
            --status-approved-border: #a7f3d0;
            
            --status-rejected-bg: #fff1f2;
            --status-rejected-text: #e11d48;
            --status-rejected-border: #fecdd3;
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
            max-width: 1540px;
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

        .dashboard-container { 
            max-width: 1540px; 
            margin: 2rem auto 4rem; 
            padding: 0 1.5rem;
        }

        /* Frosted Header Section */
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
            background: linear-gradient(90deg, #059669, #0d9488, #7c3aed);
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

        .btn-home {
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
        }
        .btn-home:hover {
            background-color: #ecfdf5;
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateY(-2px);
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

        .data-table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            text-align: left;
            white-space: nowrap;
        }

        .data-table thead {
            background-color: #f8fafc;
            border-bottom: 1.5px solid var(--border-color);
        }
        .data-table th {
            padding: 16px 22px;
            font-size: 0.78rem;
            font-weight: 800;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 1px;
            border-bottom: 1.5px solid var(--border-color);
        }

        .data-table tbody tr {
            border-bottom: 1px solid #f1f5f9;
            transition: background-color 0.2s ease;
        }
        .data-table tbody tr:hover {
            background-color: #f0fdf4;
        }
        .data-table tbody tr:last-child td {
            border-bottom: none;
        }
        .data-table td {
            padding: 16px 22px;
            font-size: 0.92rem;
            vertical-align: middle;
            color: var(--text-dark);
            border-bottom: 1px solid #f1f5f9;
        }

        /* Typography Inside Cells */
        .cell-main {
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 3px;
            display: block;
        }
        .cell-sub {
            font-size: 0.82rem;
            color: var(--text-muted);
            display: block;
            font-weight: 500;
        }
        .text-danger-custom {
            color: var(--rose-accent);
            font-style: italic;
            font-weight: 600;
        }

        /* Status Badges */
        .badge-status {
            display: inline-flex;
            align-items: center;
            padding: 5px 14px;
            border-radius: 30px;
            font-size: 0.75rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
        }
        .badge-pending { 
            background: var(--status-pending-bg); 
            color: var(--status-pending-text); 
            border: 1px solid var(--status-pending-border); 
        }
        .badge-approved { 
            background: var(--status-approved-bg); 
            color: var(--status-approved-text); 
            border: 1px solid var(--status-approved-border); 
        }
        .badge-rejected, .badge-denied { 
            background: var(--status-rejected-bg); 
            color: var(--status-rejected-text); 
            border: 1px solid var(--status-rejected-border); 
        }

        /* Document Links */
        .doc-stack {
            display: flex;
            flex-direction: column;
            gap: 6px;
        }
        .doc-link {
            font-size: 0.78rem;
            font-weight: 700;
            color: var(--blue-accent);
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 10px;
            background: #eff6ff;
            border: 1px solid #bfdbfe;
            border-radius: 20px;
            transition: all 0.2s ease;
            width: fit-content;
        }
        .doc-link:hover { 
            background: #dbeafe; 
            transform: translateY(-1px);
        }
        .doc-link.father { 
            color: #047857; 
            background: #ecfdf5; 
            border-color: #a7f3d0; 
        }
        .doc-link.father:hover { background: #d1fae5; }
        .doc-link.mother { 
            color: #b45309; 
            background: #fffbeb; 
            border-color: #fde68a; 
        }
        .doc-link.mother:hover { background: #fef3c7; }

        /* Action Buttons */
        .action-stack {
            display: flex;
            gap: 8px;
            align-items: center;
        }
        .btn-action {
            padding: 7px 14px;
            border-radius: 50px;
            font-size: 0.82rem;
            font-weight: 700;
            text-decoration: none;
            border: none;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.25s ease;
        }
        .btn-approve { 
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%); 
            color: white; 
            box-shadow: 0 4px 10px rgba(5, 150, 105, 0.25);
        }
        .btn-approve:hover { 
            transform: translateY(-2px); 
            box-shadow: 0 6px 14px rgba(5, 150, 105, 0.35);
            color: white;
        }
        .btn-reject { 
            background: #fff1f2; 
            color: #e11d48; 
            border: 1px solid #fecdd3; 
        }
        .btn-reject:hover { 
            background: #e11d48; 
            color: white; 
            transform: translateY(-2px);
        }
        .btn-view { 
            background: #eff6ff; 
            color: var(--blue-accent); 
            border: 1px solid #bfdbfe; 
        }
        .btn-view:hover { 
            background: var(--blue-accent); 
            color: white; 
            transform: translateY(-2px);
        }
        .btn-disabled { 
            background: #f1f5f9; 
            color: #94a3b8; 
            cursor: not-allowed; 
            border: 1px solid #cbd5e1;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 70px 20px;
            color: var(--text-muted);
        }
        .empty-state i {
            font-size: 52px;
            color: #cbd5e1;
            margin-bottom: 16px;
        }
    </style>
</head>
<body>

    <!-- GLOWING TOP STATUS BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-baby me-2 text-warning"></i>
                <span data-i18n="top_admin_motto">Department of Village Sanitation & Greenery - Vital Records Desk</span>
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

    <div class="dashboard-container">
        
        <!-- TOP HEADER CARD -->
        <div class="page-header-card">
            <div class="header-left">
                <h1><i class="fa-solid fa-building-columns"></i> <span data-i18n="page_title">Birth Certificate Applications</span></h1>
                <p data-i18n="page_sub">Review documents, authorize approvals, and generate digital birth certificates</p>
            </div>
            <div class="header-right">
                <!-- UNCHANGED HOME BUTTON ROUTE -->
                <a href="index1.jsp" class="btn-home">
                    <i class="fa-solid fa-house"></i> <span data-i18n="btn_home">Go to Home Page</span>
                </a>
            </div>
        </div>

        <!-- HORIZONTAL DATA TABLE -->
        <div class="table-wrapper">
            <table class="data-table">
                <thead>
                    <tr>
                        <th data-i18n="th_app">App No. & Date</th>
                        <th data-i18n="th_child">Child Details</th>
                        <th data-i18n="th_parents">Parents Details</th>
                        <th data-i18n="th_address">Address & Contact</th>
                        <th data-i18n="th_docs">Submitted Documents</th>
                        <th data-i18n="th_status">Status</th>
                        <th data-i18n="th_action">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        // Database connection details (UNCHANGED)
                        String DB_URL = "jdbc:mysql://localhost:3306/capstone";
                        String DB_USER = "root";
                        String DB_PASS = "";
                        
                        Connection conn = null;
                        PreparedStatement pstmt = null;
                        ResultSet rs = null;

                        try {
                            Class.forName("com.mysql.jdbc.Driver");
                            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                            
                            // Fetch all applications ordered by newest first (UNCHANGED)
                            String sql = "SELECT * FROM birth_applications ORDER BY applied_on DESC";
                            pstmt = conn.prepareStatement(sql);
                            rs = pstmt.executeQuery();

                            boolean hasData = false;

                            while(rs.next()) {
                                hasData = true;
                                
                                String appId = rs.getString("application_id"); 
                                String appNo = rs.getString("application_number");
                                String appliedOn = rs.getString("applied_on");
                                
                                String childName = rs.getString("child_name");
                                if(childName == null || childName.trim().isEmpty()) {
                                    childName = "<span class='text-danger-custom'>Not Named</span>";
                                }
                                
                                String dob = rs.getString("dob");
                                String time = rs.getString("time_of_birth");
                                String gender = rs.getString("gender");
                                
                                String fatherName = rs.getString("father_name");
                                String motherName = rs.getString("mother_name");
                                
                                String village = rs.getString("gram_panchayat");
                                String mobile = rs.getString("mobile");
                                String status = rs.getString("status");

                                // Document Paths (UNCHANGED)
                                String birthProof = rs.getString("doc_birth_proof_path");
                                String fatherId = rs.getString("doc_father_id_path");
                                String motherId = rs.getString("doc_mother_id_path");
                                
                                String badgeClass = status != null ? "badge-" + status.toLowerCase() : "";
                    %>
                    <tr>
                        <!-- Column 1: Application Info -->
                        <td>
                            <span class="cell-main"><i class="fa-solid fa-hashtag" style="color:#059669; font-size: 12px;"></i> <%= appNo %></span>
                            <span class="cell-sub"><i class="fa-regular fa-calendar" style="margin-right:4px;"></i> <%= appliedOn %></span>
                        </td>

                        <!-- Column 2: Child Details -->
                        <td>
                            <span class="cell-main"><%= childName %></span>
                            <span class="cell-sub">Born: <%= dob %> (<%= time %>)</span>
                            <span class="cell-sub">Gender: <%= gender %></span>
                        </td>

                        <!-- Column 3: Parents -->
                        <td>
                            <span class="cell-sub"><b>F:</b> <%= fatherName %></span>
                            <span class="cell-sub"><b>M:</b> <%= motherName %></span>
                        </td>

                        <!-- Column 4: Location & Contact -->
                        <td>
                            <span class="cell-main"><%= village %></span>
                            <span class="cell-sub"><i class="fa-solid fa-phone" style="font-size: 11px; margin-right:4px; color:#059669;"></i> <%= mobile %></span>
                        </td>

                        <!-- Column 5: Documents Stack (UNCHANGED LINKS) -->
                        <td>
                            <div class="doc-stack">
                                <a href="<%= request.getContextPath() %>/<%= birthProof %>" target="_blank" class="doc-link">
                                    <i class="fa-solid fa-file-pdf"></i> <span data-i18n="doc_birth">Birth Proof</span>
                                </a>
                                <a href="<%= request.getContextPath() %>/<%= fatherId %>" target="_blank" class="doc-link father">
                                    <i class="fa-solid fa-id-card"></i> <span data-i18n="doc_father">Father ID</span>
                                </a>
                                <a href="<%= request.getContextPath() %>/<%= motherId %>" target="_blank" class="doc-link mother">
                                    <i class="fa-solid fa-id-card"></i> <span data-i18n="doc_mother">Mother ID</span>
                                </a>
                            </div>
                        </td>

                        <!-- Column 6: Status -->
                        <td>
                            <span class="badge-status <%= badgeClass %>"><%= status %></span>
                        </td>

                        <!-- Column 7: Actions (UNCHANGED LOGIC & ROUTES) -->
                        <td>
                            <div class="action-stack">
                                <% if("Pending".equalsIgnoreCase(status)) { %>
                                    <a href="birth_certificate.jsp?id=<%= appId %>" class="btn-action btn-approve">
                                        <i class="fa-solid fa-check"></i> <span data-i18n="btn_approve">Approve</span>
                                    </a>
                                    <button class="btn-action btn-reject">
                                        <i class="fa-solid fa-xmark"></i> <span data-i18n="btn_reject">Reject</span>
                                    </button>
                                <% } else if("Approved".equalsIgnoreCase(status)) { %>
                                    <a href="birth_certificate.jsp?id=<%= appId %>" class="btn-action btn-view">
                                        <i class="fa-solid fa-certificate"></i> <span data-i18n="btn_view_cert">View Certificate</span>
                                    </a>
                                <% } else { %>
                                    <button class="btn-action btn-disabled" disabled>
                                        <i class="fa-solid fa-ban"></i> <span data-i18n="btn_denied">Denied</span>
                                    </button>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <%
                            }
                            
                            if(!hasData) {
                    %>
                            <tr>
                                <td colspan="7">
                                    <div class="empty-state">
                                        <i class="fa-regular fa-folder-open"></i>
                                        <h3 data-i18n="no_apps_found">No applications found</h3>
                                        <p data-i18n="no_apps_sub">There are currently no birth certificate applications available.</p>
                                    </div>
                                </td>
                            </tr>
                    <%
                            }

                        } catch(Exception e) {
                    %>
                            <tr>
                                <td colspan="7">
                                    <div class="empty-state" style="color: var(--rose-accent);">
                                        <i class="fa-solid fa-triangle-exclamation" style="color: var(--rose-accent);"></i>
                                        <h3>Error Loading Data</h3>
                                        <p><%= e.getMessage() %></p>
                                    </div>
                                </td>
                            </tr>
                    <%
                        } finally {
                            try { if(rs != null) rs.close(); } catch(Exception e) {}
                            try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
                            try { if(conn != null) conn.close(); } catch(Exception e) {}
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
                top_admin_motto: "Department of Village Sanitation & Greenery - Vital Records Desk",
                page_title: "Birth Certificate Applications",
                page_sub: "Review documents, authorize approvals, and generate digital birth certificates",
                btn_home: "Go to Home Page",
                th_app: "App No. & Date",
                th_child: "Child Details",
                th_parents: "Parents Details",
                th_address: "Address & Contact",
                th_docs: "Submitted Documents",
                th_status: "Status",
                th_action: "Action",
                btn_approve: "Approve",
                btn_reject: "Reject",
                btn_view_cert: "View Certificate",
                btn_denied: "Denied",
                doc_birth: "Birth Proof",
                doc_father: "Father ID",
                doc_mother: "Mother ID",
                no_apps_found: "No applications found",
                no_apps_sub: "There are currently no birth certificate applications available."
            },
            mr: {
                top_admin_motto: "ग्राम स्वच्छता व हरित अभियान - जन्म दाखला विभाग",
                page_title: "जन्म प्रमाणपत्र अर्ज",
                page_sub: "कागदपत्रांची पडताळणी करा, मंजुरी द्या आणि डिजिटल जन्म दाखले जारी करा",
                btn_home: "मुख्यपृष्ठावर जा",
                th_app: "अर्ज क्र. व तारीख",
                th_child: "बालकाचा तपशील",
                th_parents: "पालकांचा तपशील",
                th_address: "पत्ता व संपर्क",
                th_docs: "सादर केलेले पुरावे",
                th_status: "सद्यस्थिती",
                th_action: "कृती",
                btn_approve: "मंजूर करा",
                btn_reject: "नाकारा",
                btn_view_cert: "प्रमाणपत्र पहा",
                btn_denied: "नाकारले",
                doc_birth: "जन्म पुरावा",
                doc_father: "वडिलांचे ओळखपत्र",
                doc_mother: "आईचे ओळखपत्र",
                no_apps_found: "कोणतेही अर्ज आढळले नाहीत",
                no_apps_sub: "सध्या कोणतेही जन्म प्रमाणपत्र अर्ज प्रलंबित किंवा उपलब्ध नाहीत."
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