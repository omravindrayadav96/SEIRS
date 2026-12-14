<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Get Application ID
    String appId = request.getParameter("appId");
    if(appId == null) { 
        response.sendRedirect("user_view_death_certificate.jsp"); 
        return; 
    }
    
    String dName="", mDate="", mTime="", mPlace="", issueDate="", age="", relationName="";
    
    try {
        // Database Connection
        Class.forName("com.mysql.jdbc.Driver"); 
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
        
        // Fetch only if status is 'Approved'
        PreparedStatement ps = con.prepareStatement("SELECT * FROM death_applications WHERE application_number=? AND status='Approved'");
        ps.setString(1, appId); 
        ResultSet rs = ps.executeQuery();
        
        if(rs.next()) {
            dName        = rs.getString("deceased_name"); 
            age          = rs.getString("age"); 
            relationName = rs.getString("father_husband_name");
            mDate        = rs.getString("death_date"); 
            mTime        = rs.getString("time_of_death"); 
            mPlace       = rs.getString("death_place");
            issueDate    = rs.getDate("application_date").toString();
        } else { 
            // If application is not found or not approved
            out.println("<div style='text-align:center; margin-top:50px; font-family: Arial;'>");
            out.println("<h3 style='color:red;'>Certificate not found or not yet approved by the Registrar.</h3>");
            out.println("<a href='index.jsp' style='text-decoration:none; color:blue;'>Go Back to Dashboard</a>");
            out.println("</div>");
            return; 
        }
        con.close();
    } catch(Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Death Certificate - <%= appId %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --charcoal:       #1c1c1c;
            --charcoal-mid:   #2d2d2d;
            --charcoal-light: #4a4a4a;
            --silver:         #8a8a8a;
            --silver-light:   #d4d4d4;
            --silver-pale:    #f2f2f0;
            --warm-white:     #fafaf8;
            --accent:         #4a4a6a;
        }

        body {
            background: linear-gradient(160deg, #111114 0%, #1e1e22 50%, #111114 100%);
            min-height: 100vh;
            font-family: 'Times New Roman', Times, serif;
            padding: 0 0 50px;
        }

        /* ── Top nav ── */
        .top-nav {
            background: rgba(10,10,12,0.75);
            backdrop-filter: blur(6px);
            padding: 13px 0;
            border-bottom: 1px solid rgba(100,100,110,0.35);
            margin-bottom: 32px;
        }
        .top-nav .btn-back {
            color: #ccc;
            border: 1.5px solid rgba(200,200,200,0.3);
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            text-decoration: none;
            transition: background .2s, border-color .2s;
        }
        .top-nav .btn-back:hover {
            background: rgba(255,255,255,0.08);
            border-color: #aaa;
            color: #fff;
        }
        .top-nav .btn-print {
            background: var(--charcoal-mid);
            color: #ddd;
            border: 1px solid var(--silver);
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            cursor: pointer;
            transition: background .2s;
        }
        .top-nav .btn-print:hover {
            background: var(--charcoal-light);
            color: #fff;
        }
        .top-nav .portal-label {
            color: var(--silver-light);
            font-family: Arial, sans-serif;
            font-size: 15px;
            letter-spacing: 1.5px;
        }

        /* ── Certificate wrapper ── */
        .cert-wrapper {
            max-width: 860px;
            margin: 0 auto;
            padding: 0 15px;
        }

        /* ── Main certificate card ── */
        .certificate-container {
            background: var(--warm-white);
            position: relative;
            padding: 50px 56px;
            box-shadow:
                0 0 0 12px var(--charcoal),
                0 0 0 18px var(--silver),
                0 0 0 24px var(--charcoal),
                0 16px 60px rgba(0,0,0,0.7);
            border-radius: 2px;
            overflow: hidden;
        }

        /* Subtle cross watermark */
        .certificate-container::before {
            content: "✦";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-size: 420px;
            color: rgba(30,30,30,0.035);
            pointer-events: none;
            line-height: 1;
        }

        /* ── Inner silver border ── */
        .cert-inner {
            border: 2px solid var(--silver-light);
            padding: 36px 40px;
            position: relative;
        }
        /* thin inner inset line */
        .cert-inner::before,
        .cert-inner::after {
            content: "✦";
            position: absolute;
            font-size: 16px;
            color: var(--silver);
            line-height: 1;
        }
        .cert-inner::before { top: 8px;  left: 10px; }
        .cert-inner::after  { top: 8px;  right: 10px; }
        .corner-bl, .corner-br {
            position: absolute;
            font-size: 16px;
            color: var(--silver);
            line-height: 1;
        }
        .corner-bl { bottom: 8px; left: 10px; }
        .corner-br { bottom: 8px; right: 10px; }

        /* ── Header ── */
        .cert-header { text-align: center; margin-bottom: 10px; }
        .emblem-ring {
            width: 80px;
            height: 80px;
            border: 2.5px solid var(--silver);
            border-radius: 50%;
            margin: 0 auto 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--silver-pale);
            box-shadow: 0 0 0 5px rgba(100,100,100,0.12);
        }
        .emblem-ring i { font-size: 30px; color: var(--charcoal-mid); }
        .cert-header h2 {
            font-size: 16px;
            font-weight: 900;
            letter-spacing: 3px;
            margin: 4px 0;
            color: var(--charcoal);
        }
        .cert-header h3 {
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 1.5px;
            margin: 2px 0;
            color: var(--silver);
            font-family: Arial, sans-serif;
        }

        /* Dividers */
        .silver-divider {
            border: none;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--silver) 20%, var(--silver) 80%, transparent);
            margin: 16px 0;
        }
        .thin-divider {
            border: none;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--charcoal-light) 30%, var(--charcoal-light) 70%, transparent);
            margin: 10px 0 18px;
            opacity: .25;
        }

        /* ── Certificate Title ── */
        .cert-title {
            font-size: 44px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 5px;
            color: var(--charcoal);
            text-align: center;
            margin: 8px 0 2px;
            text-shadow: 1px 2px 0 rgba(0,0,0,0.12);
        }
        .cert-title-sub {
            text-align: center;
            font-size: 11px;
            font-family: Arial, sans-serif;
            letter-spacing: 3px;
            color: var(--silver);
            margin-bottom: 20px;
            text-transform: uppercase;
        }

        /* ── Certificate body ── */
        .cert-body {
            font-size: 17px;
            text-align: center;
            line-height: 1.9;
            color: #222;
            margin-top: 24px;
        }
        .cert-body p { margin: 0; }

        .intro-text {
            font-size: 15px;
            font-family: Arial, sans-serif;
            color: #555;
            padding: 12px 20px;
            border-left: 4px solid var(--silver-light);
            border-right: 4px solid var(--silver-light);
            background: var(--silver-pale);
            border-radius: 2px;
            margin-bottom: 24px;
            text-align: center;
            line-height: 1.7;
        }

        /* Deceased name */
        .name-highlight {
            font-size: 30px;
            font-weight: 900;
            color: var(--charcoal);
            text-decoration: none;
            letter-spacing: .5px;
            display: inline-block;
            padding: 4px 12px;
            border-bottom: 2.5px solid var(--silver);
            border-top: 2.5px solid var(--silver);
            margin: 10px 0;
        }

        /* ── Details grid ── */
        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr 1fr;
            gap: 1px;
            background: var(--silver-light);
            border: 1px solid var(--silver-light);
            border-radius: 4px;
            overflow: hidden;
            margin: 24px 0;
        }
        .detail-cell {
            background: var(--warm-white);
            padding: 14px 16px;
            text-align: center;
        }
        .detail-cell .label {
            font-size: 10px;
            font-family: Arial, sans-serif;
            letter-spacing: 1.5px;
            color: var(--silver);
            text-transform: uppercase;
            display: block;
            margin-bottom: 4px;
        }
        .detail-cell .value {
            font-size: 15px;
            font-weight: 700;
            color: var(--charcoal);
        }

        /* Relation row full-width */
        .relation-row {
            background: var(--silver-pale);
            border: 1px solid var(--silver-light);
            border-radius: 4px;
            padding: 12px 20px;
            display: flex;
            justify-content: center;
            gap: 12px;
            font-size: 15px;
            margin-bottom: 18px;
            font-family: Arial, sans-serif;
        }
        .relation-row span { color: var(--silver); font-size: 13px; }
        .relation-row strong { color: var(--charcoal); }

        /* ── Legal note ── */
        .legal-note {
            margin-top: 18px;
            padding: 12px 20px;
            font-size: 13px;
            font-family: Arial, sans-serif;
            text-align: center;
            color: #555;
            border: 1px dashed var(--silver-light);
            border-radius: 3px;
            font-style: italic;
            line-height: 1.65;
        }

        /* ── Meta info ── */
        .meta-info {
            display: flex;
            justify-content: space-between;
            margin-top: 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            color: #444;
        }
        .meta-info span strong { color: var(--charcoal); }

        /* ── Signatures ── */
        .footer-signatures {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-top: 44px;
            padding-top: 20px;
            border-top: 1px dashed rgba(100,100,100,.3);
        }
        .sign-block { text-align: center; }
        .sign-line {
            border-top: 2px solid #333;
            width: 190px;
            padding-top: 6px;
            font-size: 13px;
            font-weight: 700;
            font-family: Arial, sans-serif;
            color: #222;
            margin-top: 40px;
        }

        /* Seal */
        .official-seal {
            width: 100px;
            height: 100px;
            border: 3px dashed var(--charcoal-light);
            border-radius: 50%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            font-size: 10px;
            font-family: Arial, sans-serif;
            font-weight: 700;
            color: var(--charcoal-light);
            opacity: .65;
            transform: rotate(-10deg);
            padding: 8px;
            line-height: 1.5;
        }

        /* ── Bottom registration strip ── */
        .reg-strip {
            margin-top: 26px;
            padding: 10px 18px;
            background: var(--charcoal);
            color: #ccc;
            border-radius: 3px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-family: Arial, sans-serif;
            font-size: 12px;
        }
        .reg-strip span { opacity: .75; }
        .reg-strip strong { opacity: 1; color: #fff; }

        /* ── Print ── */
        @media print {
            .top-nav { display: none !important; }
            body { background: #fff; padding: 0; }
            .cert-wrapper { max-width: 100%; padding: 0; }
            .certificate-container { box-shadow: none; padding: 36px 44px; }
        }
    </style>
</head>
<body>

<!-- Top Navigation -->
<div class="top-nav no-print">
    <div class="container d-flex justify-content-between align-items-center">
        <a href="index.jsp" class="btn-back">
            <i class="fas fa-arrow-left me-2"></i>Back to Dashboard
        </a>
        <span class="portal-label">
            <i class="fas fa-scroll me-2" style="color:#aaa;"></i>Death Certificate Portal
        </span>
        <button class="btn-print" onclick="window.print()">
            <i class="fas fa-print me-2"></i>Print / Save PDF
        </button>
    </div>
</div>

<!-- Certificate -->
<div class="cert-wrapper">
    <div class="certificate-container">
        <div class="cert-inner">

            <!-- Corner ornaments -->
            <span class="corner-bl">✦</span>
            <span class="corner-br">✦</span>

            <!-- Header -->
            <div class="cert-header">
                <div class="emblem-ring">
                    <i class="fas fa-landmark"></i>
                </div>
                <h2>GOVERNMENT OF INDIA</h2>
                <h3>Department of Panchayat Raj</h3>
            </div>

            <hr class="silver-divider">

            <div class="cert-title">Death Certificate</div>
            <div class="cert-title-sub">Certified Copy of Death Registration</div>

            <hr class="thin-divider">

            <!-- Body -->
            <div class="cert-body">

                <div class="intro-text">
                    This is to certify that the following information has been taken from the original
                    record of death which is the register for Gram Panchayat, in accordance with the
                    Registration of Births and Deaths Act.
                </div>

                <p style="font-size:15px;color:#777;font-family:Arial,sans-serif;">Name of Deceased</p>
                <div style="margin: 6px 0 18px;">
                    <span class="name-highlight"><%= dName %></span>
                </div>

            </div>

            <!-- Relation row -->
            <div class="relation-row">
                <span>Son / Wife / Daughter of:</span>
                <strong><i class="fas fa-user me-1" style="color:#aaa;font-size:12px;"></i><%= relationName %></strong>
                <span>&nbsp;|&nbsp; Age:</span>
                <strong><%= age %> Years</strong>
            </div>

            <!-- Details Grid -->
            <div class="details-grid">
                <div class="detail-cell">
                    <span class="label"><i class="fas fa-calendar-day me-1"></i>Date of Death</span>
                    <span class="value"><%= mDate %></span>
                </div>
                <div class="detail-cell">
                    <span class="label"><i class="fas fa-clock me-1"></i>Time of Death</span>
                    <span class="value"><%= mTime %></span>
                </div>
                <div class="detail-cell">
                    <span class="label"><i class="fas fa-map-marker-alt me-1"></i>Place of Death</span>
                    <span class="value"><%= mPlace %></span>
                </div>
            </div>

            <!-- Legal Note -->
            <div class="legal-note">
                <i class="fas fa-balance-scale me-2" style="color:#aaa;"></i>
                Issued under the authority of the Registration of Births and Deaths Act.
                This is a valid legal document issued by the Gram Panchayat.
            </div>

            <!-- Meta Info -->
            <div class="meta-info">
                <span><strong>Application No:</strong> <%= appId %></span>
                <span><strong>Date of Issue:</strong> <%= issueDate %></span>
            </div>

            <!-- Signatures -->
            <div class="footer-signatures">
                <div class="sign-block">
                    <div class="sign-line">Local Authority</div>
                </div>

                <div class="official-seal">
                    OFFICIAL<br>SEAL<br>
                    <span style="font-size:9px;">GRAM PANCHAYAT</span>
                </div>

                <div class="sign-block">
                    <div class="sign-line">Signature of Registrar</div>
                </div>
            </div>

            <!-- Registration Strip -->
            <div class="reg-strip">
                <span>Application No: <strong><%= appId %></strong></span>
                <span><i class="fas fa-shield-alt me-1"></i> Issued by Government of India</span>
                <span>Date of Issue: <strong><%= issueDate %></strong></span>
            </div>

        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
