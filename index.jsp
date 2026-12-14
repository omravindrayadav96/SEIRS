<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat" %>
<%
    // --- AUTHENTICATION & ROLE HANDLING LOGIC (UNTOUCHED) ---
    String userName = null;
    String userEmail = null;
    String currentRole = null; 

    // 1. Check if it is a Regular User
    if (session.getAttribute("userId") != null) {
        currentRole = "USER";
        userName = (String) session.getAttribute("userName");
        userEmail = (String) session.getAttribute("userEmail");
    } 
    // 2. Check if it is an Admin (if not a User)
    else if (session.getAttribute("adminId") != null) {
        currentRole = "ADMIN";
        String admName = (String) session.getAttribute("adminName");
        userName = (admName != null) ? admName : "Administrator";
        
        String admEmail = (String) session.getAttribute("adminEmail");
        userEmail = (admEmail != null) ? admEmail : "admin@grampanchayat.gov.in";
    }

    // 3. If NEITHER is logged in, Redirect to Role Selection
    if (currentRole == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }

    if(userName == null) userName = "User";
    if(userEmail == null) userEmail = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>NextGen Citizen Dashboard | Gram Panchayat Digital Portal</title>
    
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <!-- Ultra Modern Typography: Outfit (Display) + Plus Jakarta Sans + Noto Sans Devanagari -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@400;500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
    
    <style>
        :root {
            /* Futuristic Civic Palette */
            --primary: #059669;
            --primary-dark: #022c22;
            --primary-light: #10b981;
            --cyan-glow: #06b6d4;
            --blue-accent: #3b82f6;
            --purple-accent: #8b5cf6;
            --rose-accent: #f43f5e;
            --amber-accent: #f59e0b;
            
            --bg-base: #f0fdf4;
            --card-glass: rgba(255, 255, 255, 0.88);
            --card-border: rgba(255, 255, 255, 0.9);
            --text-dark: #0f172a;
            --text-muted: #64748b;
            
            --shadow-float: 0 20px 40px -15px rgba(6, 78, 59, 0.12);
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

        h1, h2, h3, h4, .font-heading {
            font-family: 'Outfit', 'Noto Sans Devanagari', sans-serif;
        }

        body {
            background-color: #f8fafc;
            background-image: 
                radial-gradient(at 0% 0%, rgba(16, 185, 129, 0.12) 0px, transparent 50%),
                radial-gradient(at 100% 0%, rgba(6, 182, 212, 0.12) 0px, transparent 50%),
                radial-gradient(at 50% 100%, rgba(139, 92, 246, 0.08) 0px, transparent 50%),
                radial-gradient(#cbd5e1 0.75px, transparent 0.75px);
            background-size: 100% 100%, 100% 100%, 100% 100%, 24px 24px;
            color: var(--text-dark);
            min-height: 100vh;
            overflow-x: hidden;
        }

        /* --- GLOWING TOP STATUS BAR --- */
        .topbar {
            background: linear-gradient(90deg, #022c22 0%, #064e3b 40%, #0f766e 70%, #1e1b4b 100%);
            color: #d1fae5;
            padding: 9px 0;
            font-size: 13px;
            position: relative;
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
            padding: 4px 14px;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .lang-btn.active {
            background: #ffffff;
            color: var(--primary-dark);
            box-shadow: 0 4px 12px rgba(0,0,0,0.25);
            transform: scale(1.03);
        }

        /* --- FROSTED GLASS HEADER --- */
        .main-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(226, 232, 240, 0.8);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.03);
            transition: all 0.3s;
        }
        .header-container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            height: 84px;
        }
        .logo-wrap {
            display: flex;
            align-items: center;
            gap: 1.1rem;
            text-decoration: none;
        }
        .govt-emblem-badge {
            width: 54px;
            height: 54px;
            border-radius: 16px;
            background: linear-gradient(135deg, #059669, #022c22);
            padding: 3px;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 10px 20px rgba(5, 150, 105, 0.25);
            position: relative;
        }
        .govt-emblem-badge img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 13px;
        }
        .logo-heading {
            font-size: 1.4rem;
            font-weight: 800;
            background: linear-gradient(135deg, #022c22 0%, #059669 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            letter-spacing: -0.5px;
            line-height: 1.15;
        }
        .logo-tag {
            font-size: 0.72rem;
            color: #0d9488;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 2px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .main-nav {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            background: rgba(241, 245, 249, 0.7);
            padding: 5px 8px;
            border-radius: 50px;
            border: 1px solid rgba(226, 232, 240, 0.8);
        }
        .nav-link-btn {
            text-decoration: none;
            color: #475569;
            font-weight: 600;
            font-size: 0.92rem;
            padding: 8px 18px;
            border-radius: 30px;
            transition: all 0.25s ease;
            display: flex;
            align-items: center;
            gap: 7px;
        }
        .nav-link-btn:hover {
            color: var(--primary);
            background: rgba(255, 255, 255, 0.9);
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .nav-link-btn.active {
            background: #ffffff;
            color: var(--primary);
            font-weight: 700;
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.15);
        }

        /* User Capsule */
        .user-capsule {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 6px 16px 6px 6px;
            background: #ffffff;
            border: 1.5px solid #e2e8f0;
            border-radius: 60px;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
            box-shadow: 0 4px 12px rgba(0,0,0,0.03);
        }
        .user-capsule:hover {
            border-color: var(--primary-light);
            transform: translateY(-2px);
            box-shadow: 0 10px 24px rgba(16, 185, 129, 0.15);
        }
        .capsule-avatar {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: linear-gradient(135deg, #059669 0%, #3b82f6 100%);
            color: #ffffff;
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.15rem;
            box-shadow: 0 4px 10px rgba(5, 150, 105, 0.3);
        }

        /* --- HERO AURORA BANNER --- */
        .hero-aurora {
            position: relative;
            border-radius: var(--radius-xl);
            background: linear-gradient(130deg, #022c22 0%, #064e3b 45%, #0e7490 80%, #312e81 100%);
            color: white;
            padding: 3.5rem;
            margin: 2.2rem auto 2.5rem;
            max-width: 1440px;
            overflow: hidden;
            box-shadow: 0 25px 60px -15px rgba(2, 44, 34, 0.45);
            border: 1px solid rgba(255, 255, 255, 0.15);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 2rem;
        }
        .hero-aurora::before {
            content: '';
            position: absolute;
            width: 500px;
            height: 500px;
            top: -150px;
            right: -100px;
            background: radial-gradient(circle, rgba(52, 211, 153, 0.35) 0%, rgba(6, 182, 212, 0.1) 60%, transparent 80%);
            border-radius: 50%;
            filter: blur(40px);
            animation: orbFloat 10s ease-in-out infinite alternate;
        }
        @keyframes orbFloat {
            0% { transform: translateY(0px) rotate(0deg); }
            100% { transform: translateY(50px) rotate(45deg); }
        }
        .hero-content {
            position: relative;
            z-index: 2;
            max-width: 62%;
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
            margin-bottom: 1.2rem;
        }
        .hero-title {
            font-size: 2.85rem;
            font-weight: 900;
            letter-spacing: -1.2px;
            line-height: 1.15;
            margin-bottom: 1rem;
        }
        .hero-gradient-text {
            background: linear-gradient(120deg, #ffffff 30%, #6ee7b7 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .hero-desc {
            font-size: 1.12rem;
            color: #d1fae5;
            line-height: 1.6;
            margin: 0;
            font-weight: 400;
        }
        .hero-image {
            position: relative;
            z-index: 2;
            width: 32%;
            max-width: 380px;
        }
        .hero-image img {
            width: 100%;
            height: auto;
            border-radius: var(--radius-lg);
            box-shadow: 0 16px 36px rgba(0,0,0,0.3);
            border: 3px solid rgba(255, 255, 255, 0.2);
            transition: transform 0.4s ease;
        }
        .hero-image img:hover {
            transform: scale(1.02);
        }

        /* --- COMMAND SEARCH BAR --- */
        .search-container {
            max-width: 680px;
            margin: -1.5rem auto 3.5rem;
            position: relative;
            z-index: 20;
        }
        .search-glass {
            background: #ffffff;
            border: 2px solid transparent;
            border-radius: 60px;
            padding: 8px 10px 8px 24px;
            display: flex;
            align-items: center;
            box-shadow: 0 16px 40px -10px rgba(15, 23, 42, 0.12), 0 0 0 1px rgba(226, 232, 240, 0.8);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .search-glass:focus-within {
            border-color: var(--primary-light);
            box-shadow: 0 20px 45px -8px rgba(16, 185, 129, 0.25), 0 0 0 4px rgba(16, 185, 129, 0.15);
            transform: translateY(-2px);
        }
        .search-input {
            border: none;
            outline: none;
            flex-grow: 1;
            font-size: 1.05rem;
            padding: 10px 14px;
            background: transparent;
            font-weight: 500;
            color: var(--text-dark);
        }
        .search-kbd {
            background: #f1f5f9;
            color: #64748b;
            font-size: 0.75rem;
            padding: 4px 8px;
            border-radius: 8px;
            font-weight: 700;
            border: 1px solid #cbd5e1;
            margin-right: 8px;
        }

        /* --- SECTION CONTAINERS --- */
        .dashboard-section {
            background: var(--card-glass);
            backdrop-filter: blur(12px);
            border-radius: var(--radius-xl);
            padding: 2.8rem;
            margin-bottom: 3rem;
            border: 1px solid var(--card-border);
            box-shadow: var(--shadow-float);
            position: relative;
        }
        .section-headline {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 2.2rem;
            padding-bottom: 1.2rem;
            border-bottom: 1.5px dashed #e2e8f0;
        }
        .section-headline-left {
            display: flex;
            align-items: center;
            gap: 1.2rem;
        }
        .section-icon-badge {
            width: 56px;
            height: 56px;
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            box-shadow: 0 8px 20px -5px currentColor;
        }
        .section-title {
            font-size: 1.65rem;
            font-weight: 800;
            letter-spacing: -0.6px;
            margin: 0;
            color: #0f172a;
        }

        /* --- MODERN SERVICE CARDS --- */
        .services-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(330px, 1fr));
            gap: 1.8rem;
        }

        .service-card {
            background: #ffffff;
            border-radius: var(--radius-lg);
            padding: 2rem;
            text-decoration: none;
            color: inherit;
            position: relative;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            min-height: 220px;
            border: 1.5px solid #edf2f7;
            box-shadow: 0 10px 25px -8px rgba(15, 23, 42, 0.04);
            transition: all 0.35s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .service-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--card-color, #10b981);
            transition: height 0.25s ease;
        }
        .service-card:hover {
            transform: translateY(-8px);
            border-color: rgba(0,0,0,0.06);
            box-shadow: 0 20px 35px -10px var(--card-glow, rgba(16, 185, 129, 0.25));
        }
        .service-card:hover::before {
            height: 6px;
        }

        .card-top-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1.4rem;
        }
        .card-icon-bubble {
            width: 60px;
            height: 60px;
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.7rem;
            color: var(--card-color);
            background: var(--card-light);
            border: 1.5px solid rgba(255,255,255,0.8);
            box-shadow: 0 8px 18px -4px var(--card-light);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        .service-card:hover .card-icon-bubble {
            transform: scale(1.12) rotate(6deg);
        }

        .card-badge-chip {
            font-size: 0.72rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            padding: 4px 10px;
            border-radius: 30px;
            background: #f1f5f9;
            color: #64748b;
        }

        .card-title {
            font-size: 1.25rem;
            font-weight: 800;
            color: #0f172a;
            letter-spacing: -0.4px;
            margin-bottom: 0.5rem;
        }
        .card-desc {
            font-size: 0.92rem;
            color: #64748b;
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
        .service-card:hover .action-arrow {
            transform: translateX(6px);
            background: var(--card-color);
            color: #ffffff;
        }

        /* CARD THEMES */
        .theme-orange {
            --card-color: #ea580c;
            --card-light: #fff7ed;
            --card-glow: rgba(234, 88, 12, 0.28);
        }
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
        .theme-purple {
            --card-color: #7c3aed;
            --card-light: #f5f3ff;
            --card-glow: rgba(124, 58, 237, 0.28);
        }
        .theme-indigo {
            --card-color: #4f46e5;
            --card-light: #eef2ff;
            --card-glow: rgba(79, 70, 229, 0.28);
        }
        .theme-pink {
            --card-color: #db2777;
            --card-light: #fdf2f8;
            --card-glow: rgba(219, 39, 119, 0.28);
        }
        .theme-rose {
            --card-color: #e11d48;
            --card-light: #fff1f2;
            --card-glow: rgba(225, 29, 72, 0.28);
        }
        .theme-slate {
            --card-color: #475569;
            --card-light: #f8fafc;
            --card-glow: rgba(71, 85, 105, 0.28);
        }
        .theme-cyan {
            --card-color: #0284c7;
            --card-light: #f0f9ff;
            --card-glow: rgba(2, 132, 199, 0.28);
        }

        /* --- SIDEBAR DRAWER --- */
        #sidePanel {
            position: fixed;
            top: 0;
            right: -450px;
            width: 400px;
            height: 100%;
            background: #ffffff;
            box-shadow: -15px 0 50px rgba(0,0,0,0.25);
            z-index: 2001;
            transition: right 0.35s cubic-bezier(0.4, 0, 0.2, 1);
            padding: 2.8rem 2.2rem;
            display: flex;
            flex-direction: column;
        }
        #sidePanel.open { right: 0; }
        #overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(15, 23, 42, 0.65);
            backdrop-filter: blur(8px);
            z-index: 2000;
            display: none;
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        .profile-hero-card {
            background: linear-gradient(135deg, #022c22, #065f46);
            border-radius: var(--radius-lg);
            padding: 2rem 1.5rem;
            color: #ffffff;
            text-align: center;
            margin-bottom: 1.5rem;
            position: relative;
            overflow: hidden;
        }
        .profile-avatar-big {
            width: 84px;
            height: 84px;
            border-radius: 50%;
            background: linear-gradient(135deg, #10b981, #06b6d4);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.2rem;
            font-weight: 800;
            margin: 0 auto 1rem;
            border: 4px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
        }
        .role-pill-fancy {
            background: rgba(16, 185, 129, 0.25);
            color: #6ee7b7;
            border: 1px solid rgba(110, 231, 183, 0.4);
            padding: 4px 14px;
            border-radius: 30px;
            font-size: 0.75rem;
            font-weight: 800;
            letter-spacing: 1px;
            display: inline-block;
        }

        .panel-nav-list {
            list-style: none;
            margin-top: 1.5rem;
            flex-grow: 1;
        }
        .panel-nav-item {
            text-decoration: none;
            color: #334155;
            display: flex;
            align-items: center;
            padding: 14px 18px;
            font-weight: 600;
            border-radius: var(--radius-md);
            margin-bottom: 10px;
            background: #f8fafc;
            border: 1px solid #edf2f7;
            transition: all 0.25s ease;
        }
        .panel-nav-item i {
            width: 32px;
            font-size: 1.2rem;
            color: #64748b;
            transition: transform 0.2s;
        }
        .panel-nav-item:hover {
            background: #ecfdf5;
            color: var(--primary);
            border-color: #a7f3d0;
            transform: translateX(6px);
        }
        .panel-nav-item:hover i {
            color: var(--primary);
            transform: scale(1.15);
        }
        .panel-logout-btn {
            background: #fff1f2 !important;
            color: #e11d48 !important;
            border-color: #fecdd3 !important;
        }
        .panel-logout-btn i { color: #e11d48 !important; }

        /* FOOTER */
        .govt-portal-footer {
            background: #022c22;
            color: #94a3b8;
            padding: 3rem 0;
            margin-top: 5rem;
            border-top: 4px solid var(--primary);
        }

        /* BACK TO TOP */
        #backToTop {
            position: fixed;
            right: 30px;
            bottom: 30px;
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: linear-gradient(135deg, #059669, #0d9488);
            color: #fff;
            border: none;
            box-shadow: 0 10px 25px rgba(5, 150, 105, 0.4);
            cursor: pointer;
            z-index: 1000;
            opacity: 0;
            visibility: hidden;
            transform: translateY(15px);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        #backToTop.show { opacity: 1; visibility: visible; transform: none; }
        #backToTop:hover { transform: scale(1.1); }

        .mobile-toggle-btn { display: none; }

        @media (max-width: 992px) {
            .hero-aurora { 
                flex-direction: column; 
                padding: 2.5rem 1.8rem; 
                text-align: center;
            }
            .hero-content { max-width: 100%; }
            .hero-title { font-size: 2.2rem; }
            .hero-image { width: 100%; max-width: 280px; }
            .main-nav { display: none; }
            .mobile-toggle-btn { display: block; }
            .header-container { padding: 0 1.2rem; }
            .dashboard-section { padding: 1.8rem 1.2rem; }
        }
    </style>
</head>
<body>

    <!-- OVERLAY -->
    <div id="overlay" onclick="closeSidebar()"></div>

    <!-- ADVANCED SLIDING SIDEBAR -->
    <div id="sidePanel">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <span class="text-uppercase fw-bold text-muted small" data-i18n="citizen_profile">Citizen Profile</span>
            <button class="btn btn-sm btn-light rounded-circle" onclick="closeSidebar()" aria-label="Close">
                <i class="fas fa-times"></i>
            </button>
        </div>

        <div class="profile-hero-card">
            <div class="profile-avatar-big">
                <%= (userName.length() > 0) ? userName.substring(0,1).toUpperCase() : "U" %>
            </div>
            <h4 class="fw-bold mb-1"><%= userName %></h4>
            <p class="text-white-50 small mb-2"><%= userEmail %></p>
            <span class="role-pill-fancy"><%= currentRole %> ACCOUNT</span>
        </div>

        <!-- Drawer Language Switch -->
        <div class="text-center mb-4">
            <small class="text-muted d-block fw-bold mb-2"><i class="fas fa-globe me-1"></i> <span data-i18n="switch_lang">Switch Language</span></small>
            <div class="lang-switch-box bg-light border">
                <button type="button" class="lang-btn text-dark" data-lang="en" onclick="setLanguage('en')">English</button>
                <button type="button" class="lang-btn text-dark" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
            </div>
        </div>

        <ul class="panel-nav-list">
            <li class="d-lg-none"><a href="index.jsp" class="panel-nav-item"><i class="fas fa-home"></i> <span data-i18n="nav_home">Home</span></a></li>
            <li class="d-lg-none"><a href="community.jsp" class="panel-nav-item"><i class="fas fa-users"></i> <span data-i18n="nav_community">Community</span></a></li>
            <li class="d-lg-none"><a href="complaintRegister.jsp" class="panel-nav-item"><i class="fas fa-edit"></i> <span data-i18n="nav_report">Report Issue</span></a></li>
            <hr class="d-lg-none my-2">
            <li><a href="Dashboard.jsp" class="panel-nav-item"><i class="fas fa-id-card"></i> <span data-i18n="menu_profile">Profile Settings</span></a></li>
            <li><a href="myComplaints.jsp" class="panel-nav-item"><i class="fas fa-tasks"></i> <span data-i18n="menu_contributions">My Contributions</span></a></li>
            <li><a href="logout.jsp" class="panel-nav-item panel-logout-btn"><i class="fas fa-power-off"></i> <span data-i18n="menu_logout">Secure Logout</span></a></li>
        </ul>

        <div class="mt-auto text-center text-muted small">
            Gram Panchayat Digital ID System v2.6
        </div>
    </div>

    <!-- GLOWING TOP STATUS BAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <span class="fw-bold me-2 text-warning" data-i18n="top_portal_badge">Panchayat 2.0</span>
                <span class="d-none d-md-inline text-white-50">|</span>
                <span class="ms-2 d-none d-md-inline" data-i18n="top_motto">Village Sanitation & Green Development Mission</span>
            </div>
            
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-sm-flex align-items-center gap-2 small text-light">
                    <i class="far fa-clock" style="color: #34d399;"></i>
                    <span id="liveClock">--:--:--</span>
                </div>

                <!-- Language Toggle Header -->
                <div class="lang-switch-box" role="group">
                    <button type="button" class="lang-btn" data-lang="en" onclick="setLanguage('en')">EN</button>
                    <button type="button" class="lang-btn" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
                </div>
            </div>
        </div>
    </div>

    <!-- MAIN NAVIGATION HEADER -->
    <header class="main-header">
        <div class="header-container">
            <a href="index.jsp" class="logo-wrap">
                <div class="govt-emblem-badge">
                    <img src="images/Gemini_Generated_Image_k9rvjmk9rvjmk9rv.png" alt="Govt Emblem" onerror="this.src='https://cdn-icons-png.flaticon.com/512/924/924514.png'">
                </div>
                <div>
                    <div class="logo-heading" data-i18n="logo_title">Gram Panchayat Portal</div>
                    <div class="logo-tag">
                        <i class="fas fa-check-circle text-success"></i>
                        <span data-i18n="logo_subtitle">Verified Digital Governance</span>
                    </div>
                </div>
            </a>

            <!-- Nav Capsule -->
            <nav class="main-nav">
                <a href="index.jsp" class="nav-link-btn active"><i class="fas fa-home"></i> <span data-i18n="nav_home">Home</span></a>
                <a href="community.jsp" class="nav-link-btn"><i class="fas fa-globe-americas"></i> <span data-i18n="nav_community">Community</span></a>
                <a href="complaintRegister.jsp" class="nav-link-btn"><i class="fas fa-bullhorn"></i> <span data-i18n="nav_report">Report Issue</span></a>
                <a href="about.jsp" class="nav-link-btn" data-i18n="nav_about">About</a>
                <a href="contact.jsp" class="nav-link-btn" data-i18n="nav_contact">Contact</a>
            </nav>

            <div class="d-flex align-items-center gap-2">
                <button class="btn btn-light rounded-pill d-lg-none mobile-toggle-btn px-3" onclick="openSidebar()">
                    <i class="fas fa-bars"></i>
                </button>

                <div class="user-capsule" onclick="openSidebar()" tabindex="0" role="button" title="View Profile">
                    <div class="capsule-avatar">
                        <%= (userName.length() > 0) ? userName.substring(0,1).toUpperCase() : "U" %>
                    </div>
                    <div class="d-none d-md-block text-start pe-2">
                        <div class="fw-bold lh-sm text-dark"><%= userName %></div>
                        <div class="text-muted small" style="font-size: 0.72rem;" data-i18n="active_citizen">Verified Citizen</div>
                    </div>
                    <i class="fas fa-chevron-down text-muted small d-none d-md-inline ms-1"></i>
                </div>
            </div>
        </div>
    </header>

    <!-- MAIN BODY -->
    <main class="container-fluid px-lg-5 px-3">
        
        <!-- HERO BANNER (Clean Dual-Column Layout) -->
        <section class="hero-aurora">
            <div class="hero-content">
                <div class="hero-badge-pill">
                    <span class="status-pulse"></span>
                    <span id="greetChip">Good Morning</span> &bull; <span data-i18n="swachh_bharat">Swachh Bharat 2.0</span>
                </div>
                
                <h1 class="hero-title">
                    <span data-i18n="welcome_back">Welcome back</span>, <br />
                    <span class="hero-gradient-text"><%= userName %></span>
                </h1>
                
                <p class="hero-desc" data-i18n="hero_description">
                    Empowering our village with instant e-governance, automated grievance tracking, and verified certificates. Join hands to build a digital, green, and self-reliant Gram Panchayat.
                </p>
            </div>

            <div class="hero-image d-none d-lg-block">
                <img src="images/Gemini_Generated_Image_zf5l61zf5l61zf5l.png" alt="Village Greenery" onerror="this.style.display='none'">
            </div>
        </section>

        <!-- COMMAND SEARCH BAR -->
        <div class="search-container">
            <div class="search-glass">
                <i class="fas fa-search text-emerald fa-lg ms-2 me-3" style="color: #059669;"></i>
                <input type="text" id="serviceSearch" class="search-input" placeholder="Search any service... (e.g. Birth, Complaint, Marriage, Death)" autocomplete="off">
                <span class="search-kbd d-none d-sm-inline">Ctrl + K</span>
                <button type="button" id="searchClear" class="btn btn-sm btn-light rounded-circle" style="display: none;">
                    <i class="fas fa-times text-muted"></i>
                </button>
            </div>
        </div>

        <!-- NO RESULTS MESSAGE -->
        <div id="noResults" class="text-center py-5" style="display: none;">
            <i class="fas fa-search-minus fa-3x text-muted mb-3"></i>
            <h3 class="fw-bold" data-i18n="no_services_found">No matching services found</h3>
            <p class="text-muted" data-i18n="try_another_search">Try searching for keywords like "birth certificate", "complaint", or "marriage".</p>
        </div>

        <!-- SECTION 1: CITIZEN GRIEVANCE & PARTICIPATION -->
        <div class="dashboard-section">
            <div class="section-headline">
                <div class="section-headline-left">
                    <div class="section-icon-badge" style="background: #fff7ed; color: #ea580c;">
                        <i class="fas fa-bullhorn"></i>
                    </div>
                    <div>
                        <h2 class="section-title" data-i18n="section1_heading">Citizen Grievance & Community Action</h2>
                        <small class="text-muted" data-i18n="section1_sub">Submit concerns, track ongoing fixes, and participate in village campaigns</small>
                    </div>
                </div>
                <span class="badge bg-light text-dark border px-3 py-2 rounded-pill d-none d-md-inline" data-i18n="direct_action">4 Direct Services</span>
            </div>

            <div class="services-grid">
                <!-- CARD 1: Register Complaint -->
                <a href="complaintRegister.jsp" class="service-card theme-orange">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-feather-alt"></i></div>
                            <span class="card-badge-chip" data-i18n="priority_action">Priority Action</span>
                        </div>
                        <h3 class="card-title" data-i18n="card_complaint_title">Register Grievance</h3>
                        <p class="card-desc" data-i18n="card_complaint_desc">File sanitation, drainage, water, or civic concerns straight to the Sarpanch and Panchayat desk.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="file_now">File Issue Now</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- CARD 2: View Complaints -->
                <a href="myComplaints.jsp" class="service-card theme-emerald">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-tasks-alt"></i></div>
                            <span class="card-badge-chip" data-i18n="live_tracking">Live Tracking</span>
                        </div>
                        <h3 class="card-title" data-i18n="card_view_complaint_title">Track Grievances</h3>
                        <p class="card-desc" data-i18n="card_view_complaint_desc">Real-time status updates, officer remarks, and resolution certificates for reported issues.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="view_status">View Progress</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- CARD 3: Community Portal -->
                <a href="community.jsp" class="service-card theme-blue">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-users-crown"></i></div>
                            <span class="card-badge-chip" data-i18n="village_hub">Village Hub</span>
                        </div>
                        <h3 class="card-title" data-i18n="card_community_title">Community Portal</h3>
                        <p class="card-desc" data-i18n="card_community_desc">Connect with neighbors, review green drives, submit suggestions, and see community rankings.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="enter_community">Enter Portal</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- CARD 4: Competitions -->
                <a href="all_competitions.jsp" class="service-card theme-amber">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-trophy-star"></i></div>
                            <span class="card-badge-chip" data-i18n="earn_badges">Earn Badges</span>
                        </div>
                        <h3 class="card-title" data-i18n="card_competitions_title">Green Challenges & Competitions</h3>
                        <p class="card-desc" data-i18n="card_competitions_desc">Tree nurture drives, organic farming rewards, and village cleanliness awards with certificates.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="participate">Participate</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>
            </div>
        </div>

        <!-- SECTION 2: E-CERTIFICATES PORTAL -->
        <div class="dashboard-section">
            <div class="section-headline">
                <div class="section-headline-left">
                    <div class="section-icon-badge" style="background: #f5f3ff; color: #7c3aed;">
                        <i class="fas fa-stamp"></i>
                    </div>
                    <div>
                        <h2 class="section-title" data-i18n="section2_heading">E-Panchayat Official Certificates</h2>
                        <small class="text-muted" data-i18n="section2_sub">Digitally signed, QR-verified vital event documentation and status checking</small>
                    </div>
                </div>
                <span class="badge bg-light text-dark border px-3 py-2 rounded-pill d-none d-md-inline" data-i18n="digital_sign">Verified by Govt of Maharashtra</span>
            </div>

            <div class="services-grid">
                <!-- BIRTH: Apply -->
                <a href="birth_registration.jsp" class="service-card theme-purple">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-baby-carriage"></i></div>
                            <span class="card-badge-chip" data-i18n="registration">Registration</span>
                        </div>
                        <h3 class="card-title" data-i18n="birth_apply_title">Apply Birth Certificate</h3>
                        <p class="card-desc" data-i18n="birth_apply_desc">Submit newborn vital details, hospital records, and parent identity for official registry.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="apply_now">New Application</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- BIRTH: Track -->
                <a href="birth_status.jsp" class="service-card theme-indigo">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-cloud-download-alt"></i></div>
                            <span class="card-badge-chip" data-i18n="instant_download">Download</span>
                        </div>
                        <h3 class="card-title" data-i18n="birth_track_title">Track & Download Birth Cert</h3>
                        <p class="card-desc" data-i18n="birth_track_desc">Enter application number to fetch real-time approval status or download signed PDF.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="check_status">Check Status</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- MARRIAGE: Apply -->
                <a href="marriage_registration.jsp" class="service-card theme-pink">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-heart"></i></div>
                            <span class="card-badge-chip" data-i18n="registration">Registration</span>
                        </div>
                        <h3 class="card-title" data-i18n="marriage_apply_title">Apply Marriage Certificate</h3>
                        <p class="card-desc" data-i18n="marriage_apply_desc">Official registration under Maharashtra Regulation of Marriage Bureau Act.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="apply_now">New Application</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- MARRIAGE: Track -->
                <a href="user_view_marriage_certificate.jsp" class="service-card theme-rose">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-search-location"></i></div>
                            <span class="card-badge-chip" data-i18n="instant_download">Download</span>
                        </div>
                        <h3 class="card-title" data-i18n="marriage_track_title">Track Marriage Certificate</h3>
                        <p class="card-desc" data-i18n="marriage_track_desc">Verify registrar review status, verify documents, and download certified e-copy.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="check_status">Check Status</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- DEATH: Apply -->
                <a href="death_registration.jsp" class="service-card theme-slate">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-book-dead"></i></div>
                            <span class="card-badge-chip" data-i18n="registration">Registration</span>
                        </div>
                        <h3 class="card-title" data-i18n="death_apply_title">Apply Death Certificate</h3>
                        <p class="card-desc" data-i18n="death_apply_desc">Submit medical cause certificates and undertaker records for vital death documentation.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="apply_now">New Application</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>

                <!-- DEATH: Track -->
                <a href="user_view_death_certificate.jsp" class="service-card theme-cyan">
                    <div>
                        <div class="card-top-row">
                            <div class="card-icon-bubble"><i class="fas fa-file-check"></i></div>
                            <span class="card-badge-chip" data-i18n="instant_download">Download</span>
                        </div>
                        <h3 class="card-title" data-i18n="death_track_title">Track Death Certificate</h3>
                        <p class="card-desc" data-i18n="death_track_desc">Check approval workflow and download digitally authorized legal death certificates.</p>
                    </div>
                    <div class="card-action-bar">
                        <span data-i18n="check_status">Check Status</span>
                        <div class="action-arrow"><i class="fas fa-arrow-right"></i></div>
                    </div>
                </a>
            </div>
        </div>

    </main>

    <!-- BACK TO TOP BUTTON -->
    <button type="button" id="backToTop" aria-label="Back to Top"><i class="fas fa-arrow-up"></i></button>

    <!-- FOOTER -->
    <footer class="govt-portal-footer">
        <div class="container text-center">
            <div class="d-flex justify-content-center gap-3 mb-3">
                <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 rounded-pill">Digital India</span>
                <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-3 py-2 rounded-pill">Swachh Bharat 2.0</span>
                <span class="badge bg-warning-subtle text-warning border border-warning-subtle px-3 py-2 rounded-pill">E-Panchayat Mission</span>
            </div>
            <p class="mb-1 text-white-50">&copy; 2026 Gram Panchayat Integrated E-Governance Service System</p>
            <small class="text-secondary">Designed for transparency, citizen engagement, and high-speed digital delivery.</small>
        </div>
    </footer>

    <!-- BOOTSTRAP 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <!-- ================= EMBEDDED ENGINE & MULTILINGUAL SCRIPT ================= -->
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

        // --- 2. SIDE PANEL DRAWER CONTROLS ---
        function openSidebar() {
            const overlay = document.getElementById('overlay');
            const sidePanel = document.getElementById('sidePanel');
            overlay.style.display = 'block';
            setTimeout(() => {
                overlay.style.opacity = '1';
                sidePanel.classList.add('open');
            }, 10);
            document.body.style.overflow = 'hidden';
        }

        function closeSidebar() {
            const overlay = document.getElementById('overlay');
            const sidePanel = document.getElementById('sidePanel');
            sidePanel.classList.remove('open');
            overlay.style.opacity = '0';
            setTimeout(() => {
                overlay.style.display = 'none';
            }, 300);
            document.body.style.overflow = 'auto';
        }

        // --- 3. BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
        const i18n = {
            en: {
                top_portal_badge: "Panchayat 2.0",
                top_motto: "Village Sanitation & Green Development Mission",
                logo_title: "Gram Panchayat Portal",
                logo_subtitle: "Verified Digital Governance",
                nav_home: "Home",
                nav_community: "Community",
                nav_report: "Report Issue",
                nav_about: "About",
                nav_contact: "Contact",
                active_citizen: "Verified Citizen",
                swachh_bharat: "Swachh Bharat 2.0",
                welcome_back: "Welcome back",
                hero_description: "Empowering our village with instant e-governance, automated grievance tracking, and verified certificates. Join hands to build a digital, green, and self-reliant Gram Panchayat.",
                section1_heading: "Citizen Grievance & Community Action",
                section1_sub: "Submit concerns, track ongoing fixes, and participate in village campaigns",
                direct_action: "4 Direct Services",
                priority_action: "Priority Action",
                live_tracking: "Live Tracking",
                village_hub: "Village Hub",
                earn_badges: "Earn Badges",
                card_complaint_title: "Register Grievance",
                card_complaint_desc: "File sanitation, drainage, water, or civic concerns straight to the Sarpanch and Panchayat desk.",
                file_now: "File Issue Now",
                card_view_complaint_title: "Track Grievances",
                card_view_complaint_desc: "Real-time status updates, officer remarks, and resolution certificates for reported issues.",
                view_status: "View Progress",
                card_community_title: "Community Portal",
                card_community_desc: "Connect with neighbors, review green drives, submit suggestions, and see community rankings.",
                enter_community: "Enter Portal",
                card_competitions_title: "Green Challenges & Competitions",
                card_competitions_desc: "Tree nurture drives, organic farming rewards, and village cleanliness awards with certificates.",
                participate: "Participate",
                section2_heading: "E-Panchayat Official Certificates",
                section2_sub: "Digitally signed, QR-verified vital event documentation and status checking",
                digital_sign: "Verified by Govt of Maharashtra",
                registration: "Registration",
                instant_download: "Download",
                birth_apply_title: "Apply Birth Certificate",
                birth_apply_desc: "Submit newborn vital details, hospital records, and parent identity for official registry.",
                apply_now: "New Application",
                birth_track_title: "Track & Download Birth Cert",
                birth_track_desc: "Enter application number to fetch real-time approval status or download signed PDF.",
                check_status: "Check Status",
                marriage_apply_title: "Apply Marriage Certificate",
                marriage_apply_desc: "Official registration under Maharashtra Regulation of Marriage Bureau Act.",
                marriage_track_title: "Track Marriage Certificate",
                marriage_track_desc: "Verify registrar review status, verify documents, and download certified e-copy.",
                death_apply_title: "Apply Death Certificate",
                death_apply_desc: "Submit medical cause certificates and undertaker records for vital death documentation.",
                death_track_title: "Track Death Certificate",
                death_track_desc: "Check approval workflow and download digitally authorized legal death certificates.",
                no_services_found: "No matching services found",
                try_another_search: "Try searching for keywords like 'birth certificate', 'complaint', or 'marriage'.",
                citizen_profile: "Citizen Profile",
                switch_lang: "Switch Language",
                menu_profile: "Profile Settings",
                menu_contributions: "My Contributions",
                menu_logout: "Secure Logout",
                morning: "Good Morning",
                afternoon: "Good Afternoon",
                evening: "Good Evening",
                night: "Good Night"
            },
            mr: {
                top_portal_badge: "पंचायत २.०",
                top_motto: "ग्राम स्वच्छता व हरित समृद्धी महाअभियान",
                logo_title: "ग्रामपंचायत ई-पोर्टल",
                logo_subtitle: "प्रमाणित डिजिटल प्रशासन",
                nav_home: "मुख्यपृष्ठ",
                nav_community: "समुदाय",
                nav_report: "तक्रार नोंदवा",
                nav_about: "माहिती",
                nav_contact: "संपर्क",
                active_citizen: "सक्रिय नागरिक",
                swachh_bharat: "स्वच्छ भारत अभियान २.०",
                welcome_back: "पुन्हा स्वागत आहे",
                hero_description: "आपल्या गावाला डिजिटल सेवा, तक्रार निवारण व अधिकृत प्रमाणपत्रांसह सक्षम करा. एक स्वच्छ, हरित आणि डिजिटल ग्रामपंचायत घडवण्यासाठी हातभार लावा.",
                section1_heading: "नागरी तक्रार व समुदाय सहभाग",
                section1_sub: "समस्या नोंदवा, स्थिती तपासा आणि गावातील विकास उपक्रमांत सहभागी व्हा",
                direct_action: "४ थेट सेवा",
                priority_action: "तातडीची कृती",
                live_tracking: "थेट ट्रॅकिंग",
                village_hub: "ग्राम केंद्र",
                earn_badges: "पुरस्कार मिळवा",
                card_complaint_title: "तक्रार नोंदवा",
                card_complaint_desc: "स्वच्छता, पाणीपुरवठा, गटारे किंवा रस्त्यांच्या समस्या थेट ग्रामपंचायत प्रशासनाकडे नोंदवा.",
                file_now: "तक्रार दाखल करा",
                card_view_complaint_title: "तक्रारींची सद्यस्थिती",
                card_view_complaint_desc: "नोंदवलेल्या तक्रारींवर अधिकाऱ्यांच्या नोंदी, कामाची प्रगती व निवारण प्रमाणपत्र पहा.",
                view_status: "प्रगती पहा",
                card_community_title: "समुदाय पोर्टल",
                card_community_desc: "गावातील उपक्रमांची माहिती मिळवा, सूचना द्या आणि हरित रँकिंगमध्ये योगदान द्या.",
                enter_community: "पोर्टलमध्ये जा",
                card_competitions_title: "पर्यावरण व ग्राम स्पर्धा",
                card_competitions_desc: "वृक्षसंवर्धन, सेंद्रिय शेती व स्वच्छता स्पर्धांमध्ये भाग घेऊन अधिकृत प्रमाणपत्रे जिंका.",
                participate: "सहभागी व्हा",
                section2_heading: "ई-ग्रामपंचायत अधिकृत प्रमाणपत्रे",
                section2_sub: "डिजिटल स्वाक्षरी आणि QR कोडयुक्त अधिकृत शासकीय प्रमाणपत्रे व सेवा",
                digital_sign: "महाराष्ट्र शासन मान्यताप्राप्त",
                registration: "नोंदणी अर्ज",
                instant_download: "डाउनलोड",
                birth_apply_title: "जन्म प्रमाणपत्र अर्ज",
                birth_apply_desc: "नवजात बालकाची माहिती, रुग्णालय दाखला व पालकांचे कागदपत्रे जोडून नवीन अर्ज करा.",
                apply_now: "नवीन अर्ज करा",
                birth_track_title: "जन्म दाखला स्थिती व डाउनलोड",
                birth_track_desc: "अर्ज क्रमांक टाकून मंजुरी तपासा किंवा थेट डिजिटल स्वाक्षरी असलेला दाखला मिळवा.",
                check_status: "स्थिती तपासा",
                marriage_apply_title: "विवाह प्रमाणपत्र अर्ज",
                marriage_apply_desc: "महाराष्ट्र विवाह नोंदणी नियमांनुसार अधिकृत विवाह प्रमाणपत्रासाठी अर्ज करा.",
                marriage_track_title: "विवाह दाखला स्थिती",
                marriage_track_desc: "विवाह नोंदणीची पडताळणी तपासा आणि अधिकृत ई-प्रत डाउनलोड करा.",
                death_apply_title: "मृत्यू प्रमाणपत्र अर्ज",
                death_apply_desc: "वैद्यकीय दाखल्यासह मृत्यूची अधिकृत नोंद ग्रामपंचायत दप्तरी सुरक्षितपणे करा.",
                death_track_title: "मृत्यू दाखला स्थिती",
                death_track_desc: "मृत्यू प्रमाणपत्राच्या मंजुरीची स्थिती तपासा आणि कायदेशीर डिजिटल दाखला डाउनलोड करा.",
                no_services_found: "कोणतीही सेवा आढळली नाही",
                try_another_search: "'जन्म', 'तक्रार' किंवा 'विवाह' यांसारखे शब्द शोधून पहा.",
                citizen_profile: "नागरिक प्रोफाइल",
                switch_lang: "भाषा बदला",
                menu_profile: "माझी प्रोफाइल",
                menu_contributions: "माझे योगदान",
                menu_logout: "सुरक्षित बाहेर पडा",
                morning: "शुभ प्रभात",
                afternoon: "शुभ दुपार",
                evening: "शुभ संध्याकाळ",
                night: "शुभ रात्री"
            }
        };

        // --- 4. LANGUAGE SWITCH ENGINE ---
        function setLanguage(lang) {
            localStorage.setItem('portal_lang', lang);

            // Update all translated elements
            document.querySelectorAll('[data-i18n]').forEach(el => {
                const key = el.getAttribute('data-i18n');
                if (i18n[lang] && i18n[lang][key]) {
                    el.textContent = i18n[lang][key];
                }
            });

            // Update Dynamic Greeting
            updateGreeting(lang);

            // Update Search placeholder
            const s = document.getElementById('serviceSearch');
            if (s) {
                s.placeholder = (lang === 'mr')
                    ? "कोणतीही सेवा शोधा... (उदा. जन्म दाखला, तक्रार, विवाह नोंदणी)"
                    : "Search any service... (e.g. Birth, Complaint, Marriage, Death)";
            }

            // Sync toggle button styles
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

        // --- 5. SEARCH & SHORTCUT CONTROLS ---
        document.addEventListener('DOMContentLoaded', function () {
            // Restore Language Preference
            const savedLang = localStorage.getItem('portal_lang') || 'en';
            setLanguage(savedLang);

            const searchInput = document.getElementById('serviceSearch');
            const clearBtn = document.getElementById('searchClear');
            const noResults = document.getElementById('noResults');
            const cards = Array.from(document.querySelectorAll('.service-card'));
            const sections = Array.from(document.querySelectorAll('.dashboard-section'));

            function doFilter() {
                const val = searchInput.value.trim().toLowerCase();
                clearBtn.style.display = val ? 'inline-block' : 'none';
                let matchCount = 0;

                cards.forEach(card => {
                    const haystack = (card.textContent + ' ' + (card.getAttribute('href') || '')).toLowerCase();
                    const match = !val || haystack.includes(val);
                    card.style.display = match ? 'flex' : 'none';
                    if (match) matchCount++;
                });

                sections.forEach(sec => {
                    const hasVisible = Array.from(sec.querySelectorAll('.service-card')).some(c => c.style.display !== 'none');
                    sec.style.display = hasVisible ? 'block' : 'none';
                });

                noResults.style.display = (matchCount === 0) ? 'block' : 'none';
            }

            searchInput.addEventListener('input', doFilter);
            clearBtn.addEventListener('click', function () {
                searchInput.value = '';
                doFilter();
                searchInput.focus();
            });

            // Keyboard Shortcut: Ctrl + K or '/' focuses search
            document.addEventListener('keydown', function (e) {
                if ((e.ctrlKey && e.key === 'k') || (e.key === '/' && document.activeElement !== searchInput)) {
                    e.preventDefault();
                    searchInput.focus();
                }
                if (e.key === 'Escape') {
                    closeSidebar();
                    searchInput.blur();
                }
            });

            // Back to Top Logic
            const btt = document.getElementById('backToTop');
            window.addEventListener('scroll', function () {
                btt.classList.toggle('show', window.scrollY > 400);
            }, { passive: true });

            btt.addEventListener('click', function () {
                window.scrollTo({ top: 0, behavior: 'smooth' });
            });
        });
    </script>
</body>
</html>