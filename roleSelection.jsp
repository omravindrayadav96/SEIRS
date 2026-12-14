<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Select Login Role - Gram Panchayat Portal</title>
    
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
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            --card-glass: rgba(255, 255, 255, 0.92);
            --radius-xl: 28px;
            --radius-lg: 20px;
            --radius-md: 14px;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Plus Jakarta Sans', 'Noto Sans Devanagari', sans-serif;
        }

        h1, h2, h3, .font-heading {
            font-family: 'Outfit', 'Noto Sans Devanagari', sans-serif;
        }

        body {
            background-color: #f8fafc;
            background-image: 
                radial-gradient(at 0% 0%, rgba(16, 185, 129, 0.15) 0px, transparent 50%),
                radial-gradient(at 100% 0%, rgba(6, 182, 212, 0.12) 0px, transparent 50%),
                radial-gradient(at 50% 100%, rgba(139, 92, 246, 0.08) 0px, transparent 50%),
                radial-gradient(#cbd5e1 0.75px, transparent 0.75px);
            background-size: 100% 100%, 100% 100%, 100% 100%, 24px 24px;
            color: var(--text-dark);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            overflow-x: hidden;
        }

        /* --- GLOWING TOP STATUS BAR --- */
        .topbar {
            background: linear-gradient(90deg, #022c22 0%, #064e3b 40%, #0f766e 70%, #1e1b4b 100%);
            color: #d1fae5;
            padding: 10px 0;
            font-size: 13px;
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

        /* Language Toggle with Glass Style */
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
            padding: 4px 14px;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .lang-btn.active {
            background: #ffffff;
            color: var(--primary-dark);
            box-shadow: 0 4px 12px rgba(0,0,0,0.25);
            transform: scale(1.03);
        }

        /* --- MAIN SELECTION WRAPPER --- */
        .selection-container {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 3.5rem 1.5rem;
            position: relative;
        }

        .card-wrapper {
            background: var(--card-glass);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            padding: 3.5rem 3rem;
            border-radius: var(--radius-xl);
            box-shadow: 0 25px 60px -15px rgba(6, 78, 59, 0.15), 0 0 0 1px rgba(255, 255, 255, 0.9);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            text-align: center;
            max-width: 960px;
            width: 100%;
            position: relative;
            overflow: hidden;
        }

        /* Glowing Top Line */
        .card-wrapper::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #059669, #0d9488, #3b82f6);
        }

        .badge-pill-gov {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 14px;
            border-radius: 30px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
            font-size: 0.75rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            margin-bottom: 1.2rem;
        }

        .main-title {
            font-size: 2.5rem;
            font-weight: 900;
            letter-spacing: -1px;
            color: var(--text-dark);
            margin-bottom: 0.6rem;
            line-height: 1.2;
        }

        .sub-title {
            color: var(--text-muted);
            font-size: 1.05rem;
            margin-bottom: 3rem;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
            line-height: 1.5;
        }

        /* --- ROLE CARDS GRID --- */
        .role-options {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 2rem;
            text-align: left;
        }

        .role-card {
            background: #ffffff;
            border: 1.5px solid #edf2f7;
            border-radius: var(--radius-lg);
            padding: 2.4rem;
            cursor: pointer;
            text-decoration: none;
            color: inherit;
            transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
            overflow: hidden;
            box-shadow: 0 10px 25px -8px rgba(15, 23, 42, 0.04);
        }

        /* Top Glowing Line per card */
        .role-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--card-color);
            transition: height 0.25s ease;
        }

        .role-card:hover {
            transform: translateY(-8px);
            border-color: rgba(0, 0, 0, 0.06);
            box-shadow: 0 20px 40px -10px var(--card-glow);
        }

        .role-card:hover::before {
            height: 6px;
        }

        .card-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 1.5rem;
        }

        .icon-box {
            width: 68px;
            height: 68px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: var(--card-color);
            background: var(--card-light);
            border: 1.5px solid rgba(255, 255, 255, 0.8);
            box-shadow: 0 8px 20px -4px var(--card-light);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }

        .role-card:hover .icon-box {
            transform: scale(1.12) rotate(6deg);
        }

        .role-badge-tag {
            font-size: 0.72rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            padding: 4px 12px;
            border-radius: 30px;
            background: #f1f5f9;
            color: #64748b;
        }

        .role-card h3 {
            font-size: 1.45rem;
            font-weight: 800;
            color: var(--text-dark);
            letter-spacing: -0.4px;
            margin-bottom: 0.6rem;
        }

        .role-card p {
            color: var(--text-muted);
            font-size: 0.95rem;
            line-height: 1.5;
            margin-bottom: 1.8rem;
        }

        .action-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-top: 1.2rem;
            border-top: 1px solid #f1f5f9;
            font-size: 0.92rem;
            font-weight: 700;
            color: var(--card-color);
        }

        .action-arrow {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: var(--card-light);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .role-card:hover .action-arrow {
            transform: translateX(6px);
            background: var(--card-color);
            color: #ffffff;
        }

        /* Card Color Themes */
        .user-card {
            --card-color: #059669;
            --card-light: #ecfdf5;
            --card-glow: rgba(5, 150, 105, 0.28);
        }

        .admin-card {
            --card-color: #2563eb;
            --card-light: #eff6ff;
            --card-glow: rgba(37, 99, 235, 0.28);
        }

        /* --- FOOTER --- */
        .govt-portal-footer {
            background: #022c22;
            color: #94a3b8;
            padding: 2.2rem 0;
            border-top: 4px solid var(--primary);
            text-align: center;
            font-size: 0.9rem;
        }

        @media (max-width: 768px) {
            .role-options {
                grid-template-columns: 1fr;
                gap: 1.5rem;
            }
            .card-wrapper {
                padding: 2.5rem 1.5rem;
            }
            .main-title {
                font-size: 2rem;
            }
        }
    </style>
</head>
<body>

    <!-- TOP IDENTIFIER BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-landmark me-2 text-warning"></i>
                <span data-i18n="top_title">Gram Panchayat Village Sanitation & Green Development Mission</span>
            </div>
            
            <!-- Language Toggle Header -->
            <div class="lang-switch-box" role="group">
                <button type="button" class="lang-btn" data-lang="en" onclick="setLanguage('en')">EN</button>
                <button type="button" class="lang-btn" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
            </div>
        </div>
    </div>

    <!-- MAIN ROLE SELECTION -->
    <div class="selection-container">
        <div class="card-wrapper">
            
            <span class="badge-pill-gov">
                <i class="fas fa-shield-alt"></i>
                <span data-i18n="badge_gateway">Secure Access Gateway</span>
            </span>

            <h1 class="main-title" data-i18n="main_title">Select Login Role</h1>
            <p class="sub-title" data-i18n="sub_title">Please choose your authorized portal role to proceed to your dedicated workspace.</p>

            <div class="role-options">
                
                <!-- USER OPTION (Untouched href) -->
                <a href="userLogin.jsp" class="role-card user-card">
                    <div>
                        <div class="card-top">
                            <div class="icon-box"><i class="fas fa-users"></i></div>
                            <span class="role-badge-tag" data-i18n="citizen_badge">Citizen Services</span>
                        </div>
                        <h3 data-i18n="citizen_title">Citizen / User</h3>
                        <p data-i18n="citizen_desc">Report civic issues, track complaint resolution, register vital certificates, and join green community initiatives.</p>
                    </div>
                    <div class="action-footer">
                        <span data-i18n="citizen_btn">Continue as Citizen</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- ADMIN OPTION (Untouched href) -->
                <a href="adminLogin.jsp" class="role-card admin-card">
                    <div>
                        <div class="card-top">
                            <div class="icon-box"><i class="fas fa-user-shield"></i></div>
                            <span class="role-badge-tag" data-i18n="admin_badge">Official Governance</span>
                        </div>
                        <h3 data-i18n="admin_title">Admin / Official</h3>
                        <p data-i18n="admin_desc">Manage village grievances, review & approve vital certificates, coordinate field staff, and organize challenges.</p>
                    </div>
                    <div class="action-footer">
                        <span data-i18n="admin_btn">Continue as Admin</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

            </div>
        </div>
    </div>

    <!-- FOOTER -->
    <footer class="govt-portal-footer">
        <div class="container text-center">
            <p class="mb-1 text-white-50" data-i18n="footer_text">&copy; 2026 Gram Panchayat Integrated E-Governance System</p>
            <small class="text-secondary">Designed for transparency, citizen trust, and rapid civic processing.</small>
        </div>
    </footer>

    <!-- ================= EMBEDDED JAVASCRIPT & MULTILINGUAL SYSTEM ================= -->
    <script>
        // --- 1. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_title: "Gram Panchayat Village Sanitation & Green Development Mission",
                badge_gateway: "Secure Access Gateway",
                main_title: "Select Login Role",
                sub_title: "Please choose your authorized portal role to proceed to your dedicated workspace.",
                citizen_badge: "Citizen Services",
                citizen_title: "Citizen / User",
                citizen_desc: "Report civic issues, track complaint resolution, register vital certificates, and join green community initiatives.",
                citizen_btn: "Continue as Citizen",
                admin_badge: "Official Governance",
                admin_title: "Admin / Official",
                admin_desc: "Manage village grievances, review & approve vital certificates, coordinate field staff, and organize challenges.",
                admin_btn: "Continue as Admin",
                footer_text: "© 2026 Gram Panchayat Integrated E-Governance System"
            },
            mr: {
                top_title: "ग्रामपंचायत ग्राम स्वच्छता व हरित समृद्धी महाअभियान",
                badge_gateway: "सुरक्षित प्रवेश प्रणाली",
                main_title: "लॉगिन भूमिका निवडा",
                sub_title: "आपल्या अधिकृत कार्यक्षेत्रात प्रवेश करण्यासाठी कृपया योग्य भूमिका निवडा.",
                citizen_badge: "नागरिक सेवा",
                citizen_title: "नागरिक / वापरकर्ता",
                citizen_desc: "नागरी समस्यांची तक्रार नोंदवा, दाखल्यांसाठी अर्ज करा आणि गावातील विकास उपक्रमांत सहभागी व्हा.",
                citizen_btn: "नागरिक म्हणून पुढे जा",
                admin_badge: "प्रशासकीय नियंत्रण",
                admin_title: "प्रशासक / अधिकारी",
                admin_desc: "तक्रारींचे निवारण करा, प्रमाणपत्रे मंजूर करा, कर्मचारी नियोजन करा आणि स्पर्धांचे आयोजन करा.",
                admin_btn: "प्रशासक म्हणून पुढे जा",
                footer_text: "© २०२६ ग्रामपंचायत एकात्मिक ई-प्रशासन प्रणाली"
            }
        };

        // --- 2. LANGUAGE ENGINE ---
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

        // Initialize saved language
        document.addEventListener('DOMContentLoaded', () => {
            const savedLang = localStorage.getItem('portal_lang') || 'en';
            setLanguage(savedLang);
        });
    </script>
</body>
</html>