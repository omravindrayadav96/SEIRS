<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Get Application ID from request
    String appId = request.getParameter("appId");
    if(appId == null) { 
        response.sendRedirect("user_view_marriage_certificate.jsp"); 
        return; 
    }
    
    String gName="", bName="", mDate="", mTime="", mPlace="", issueDate="";
    
    try {
        // Database Connection
        Class.forName("com.mysql.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
        
        // Only fetch if status is Approved
        PreparedStatement ps = con.prepareStatement("SELECT * FROM marriage_applications WHERE application_number=? AND status='Approved'");
        ps.setString(1, appId);
        ResultSet rs = ps.executeQuery();
        
        if(rs.next()) {
            gName     = rs.getString("groom_name");
            bName     = rs.getString("bride_name");
            mDate     = rs.getString("marriage_date");
            mTime     = rs.getString("time_of_marriage");
            mPlace    = rs.getString("marriage_place");
            issueDate = rs.getDate("application_date").toString();
        } else {
            // If not found or not approved, show message
            out.println("<div style='text-align:center; margin-top:50px; font-family: Arial;'>");
            out.println("<h3 style='color:red;'>Certificate not found or not approved yet!</h3>");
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
    <title>Marriage Certificate - <%= appId %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --rose:        #c2185b;
            --rose-dark:   #880e4f;
            --rose-light:  #fce4ec;
            --gold:        #B8860B;
            --gold-light:  #fff8e1;
            --navy:        #1a1a2e;
        }

        body {
            background: linear-gradient(135deg, #3a0a1e 0%, #1a0a0e 50%, #3a0a1e 100%);
            min-height: 100vh;
            font-family: 'Times New Roman', Times, serif;
            padding: 0 0 50px;
        }

        /* ── Top nav ── */
        .top-nav {
            background: rgba(0,0,0,0.55);
            backdrop-filter: blur(6px);
            padding: 13px 0;
            border-bottom: 1px solid rgba(194,24,91,0.4);
            margin-bottom: 32px;
        }
        .top-nav .btn-back {
            color: #fff;
            border: 1.5px solid rgba(255,255,255,0.35);
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            text-decoration: none;
            transition: background .2s, border-color .2s;
        }
        .top-nav .btn-back:hover {
            background: rgba(255,255,255,0.12);
            border-color: #fff;
        }
        .top-nav .btn-print {
            background: var(--rose);
            color: #fff;
            border: none;
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            cursor: pointer;
            transition: background .2s;
        }
        .top-nav .btn-print:hover { background: var(--rose-dark); }
        .top-nav .portal-label {
            color: #f8bbd0;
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
            background: #fffdf8;
            position: relative;
            padding: 50px 56px;
            box-shadow:
                0 0 0 12px var(--rose),
                0 0 0 18px var(--gold),
                0 0 0 24px var(--rose),
                0 16px 60px rgba(0,0,0,0.55);
            border-radius: 2px;
            overflow: hidden;
        }

        /* Decorative floral watermark */
        .certificate-container::before {
            content: "❧";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            font-size: 380px;
            color: rgba(194,24,91,0.04);
            pointer-events: none;
            line-height: 1;
        }

        /* ── Inner gold border ── */
        .cert-inner {
            border: 2px solid var(--gold);
            padding: 36px 40px;
            position: relative;
        }

        /* Corner roses */
        .cert-inner::before,
        .cert-inner::after {
            content: "❧";
            position: absolute;
            font-size: 22px;
            color: var(--gold);
            line-height: 1;
        }
        .cert-inner::before { top: 8px;  left: 10px; }
        .cert-inner::after  { top: 8px;  right: 10px; transform: scaleX(-1); }
        .corner-bl, .corner-br {
            position: absolute;
            font-size: 22px;
            color: var(--gold);
            line-height: 1;
        }
        .corner-bl { bottom: 8px; left: 10px; transform: scaleY(-1); }
        .corner-br { bottom: 8px; right: 10px; transform: scale(-1,-1); }

        /* ── Header ── */
        .cert-header {
            text-align: center;
            color: var(--rose-dark);
            margin-bottom: 10px;
        }
        .emblem-ring {
            width: 80px;
            height: 80px;
            border: 2.5px solid var(--gold);
            border-radius: 50%;
            margin: 0 auto 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--gold-light);
            box-shadow: 0 0 0 5px var(--rose-light);
        }
        .emblem-ring i { font-size: 32px; color: var(--rose-dark); }
        .cert-header h2 {
            font-size: 16px;
            font-weight: 900;
            letter-spacing: 3px;
            margin: 4px 0;
            color: var(--navy);
        }
        .cert-header h3 {
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 1.5px;
            margin: 2px 0;
            color: #555;
            font-family: Arial, sans-serif;
        }

        /* Gold dividers */
        .gold-divider {
            border: none;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--gold) 20%, var(--gold) 80%, transparent);
            margin: 16px 0;
        }
        .rose-divider {
            border: none;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--rose) 30%, var(--rose) 70%, transparent);
            margin: 10px 0 18px;
            opacity: .4;
        }

        /* ── Certificate Title ── */
        .cert-title {
            font-size: 44px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 4px;
            color: var(--rose-dark);
            text-align: center;
            margin: 8px 0 2px;
            text-shadow: 1px 2px 0 rgba(136,14,79,.18);
        }
        .cert-title-sub {
            text-align: center;
            font-size: 12px;
            font-family: Arial, sans-serif;
            letter-spacing: 2.5px;
            color: var(--gold);
            margin-bottom: 20px;
        }

        /* ── Certificate body ── */
        .cert-body {
            font-size: 20px;
            text-align: center;
            line-height: 2.0;
            color: #1a1a1a;
            margin-top: 30px;
        }
        .cert-body p { margin: 0; }

        /* Name highlight */
        .name-highlight {
            font-size: 30px;
            font-weight: 900;
            color: var(--rose-dark);
            font-style: italic;
            letter-spacing: .5px;
            display: inline-block;
            padding: 0 8px;
            border-bottom: 2px dotted var(--gold);
        }

        .connector-word {
            font-size: 16px;
            font-family: Arial, sans-serif;
            color: #888;
            letter-spacing: 3px;
            text-transform: uppercase;
            display: block;
            margin: 6px 0;
        }

        /* Rings icon between names */
        .rings-icon {
            display: block;
            margin: 10px auto;
            font-size: 28px;
            color: var(--gold);
        }

        /* ── Details strip ── */
        .details-strip {
            display: flex;
            justify-content: center;
            gap: 40px;
            flex-wrap: wrap;
            margin-top: 28px;
            padding: 18px 20px;
            background: var(--rose-light);
            border: 1px solid rgba(194,24,91,.2);
            border-radius: 4px;
        }
        .detail-item { text-align: center; }
        .detail-item .label {
            font-size: 11px;
            font-family: Arial, sans-serif;
            letter-spacing: 1.5px;
            color: var(--rose);
            text-transform: uppercase;
            display: block;
            margin-bottom: 3px;
        }
        .detail-item .value {
            font-size: 16px;
            font-weight: 700;
            color: var(--rose-dark);
        }

        /* ── Legal note ── */
        .legal-note {
            margin-top: 22px;
            padding: 12px 18px;
            font-size: 13px;
            font-family: Arial, sans-serif;
            text-align: center;
            color: #555;
            border-left: 4px solid var(--gold);
            border-right: 4px solid var(--gold);
            background: var(--gold-light);
            border-radius: 2px;
            line-height: 1.65;
        }

        /* ── Meta info ── */
        .meta-info {
            display: flex;
            justify-content: space-between;
            margin-top: 22px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            color: #444;
        }
        .meta-info span strong { color: var(--rose-dark); }

        /* ── Signatures ── */
        .footer-signatures {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-top: 44px;
            padding-top: 20px;
            border-top: 1px dashed rgba(194,24,91,.3);
        }
        .sign-block { text-align: center; }
        .sign-line {
            border-top: 2px solid #222;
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
            border: 3px dashed var(--rose);
            border-radius: 50%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            font-size: 10px;
            font-family: Arial, sans-serif;
            font-weight: 700;
            color: var(--rose-dark);
            opacity: .7;
            transform: rotate(-10deg);
            padding: 8px;
            line-height: 1.5;
        }

        /* ── Bottom registration strip ── */
        .reg-strip {
            margin-top: 26px;
            padding: 10px 18px;
            background: var(--rose-dark);
            color: #fff;
            border-radius: 3px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-family: Arial, sans-serif;
            font-size: 12px;
        }
        .reg-strip span { opacity: .8; }
        .reg-strip strong { opacity: 1; }

        /* ── Print ── */
        @media print {
            .top-nav { display: none !important; }
            body { background: #fff; padding: 0; }
            .cert-wrapper { max-width: 100%; padding: 0; }
            .certificate-container {
                box-shadow: none;
                padding: 36px 44px;
            }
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
            <i class="fas fa-ring me-2" style="color:#f48fb1;"></i>Marriage Certificate Portal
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
            <span class="corner-bl">❧</span>
            <span class="corner-br">❧</span>

            <!-- Header -->
            <div class="cert-header">
                <div class="emblem-ring">
                    <i class="fas fa-landmark"></i>
                </div>
                <h2>GOVERNMENT OF INDIA</h2>
                <h3>Department of Panchayat Raj</h3>
            </div>

            <hr class="gold-divider">

            <div class="cert-title">Marriage Certificate</div>
            <div class="cert-title-sub">CERTIFIED MARRIAGE REGISTRATION DOCUMENT</div>

            <hr class="rose-divider">

            <!-- Body -->
            <div class="cert-body">
                <p>This is to certify that the marriage between</p>

                <div style="margin: 18px 0 6px;">
                    <span class="name-highlight"><%= gName %></span>
                </div>

                <i class="fas fa-ring rings-icon"></i>

                <span class="connector-word">and</span>

                <div style="margin: 6px 0 18px;">
                    <span class="name-highlight"><%= bName %></span>
                </div>

                <p style="font-size:16px; color:#555; font-family:Arial,sans-serif;">was solemnly solemnized as recorded below</p>
            </div>

            <!-- Details Strip -->
            <div class="details-strip">
                <div class="detail-item">
                    <span class="label"><i class="fas fa-calendar-day me-1"></i>Date of Marriage</span>
                    <span class="value"><%= mDate %></span>
                </div>
                <div class="detail-item">
                    <span class="label"><i class="fas fa-clock me-1"></i>Time</span>
                    <span class="value"><%= mTime %></span>
                </div>
                <div class="detail-item">
                    <span class="label"><i class="fas fa-map-marker-alt me-1"></i>Place of Marriage</span>
                    <span class="value"><%= mPlace %></span>
                </div>
            </div>

            <!-- Legal Note -->
            <div class="legal-note">
                This certificate is issued under the authority of the Gram Panchayat and is a valid legal
                document of marriage registration, in accordance with the provisions of the applicable law.
            </div>

            <!-- Meta Info -->
            <div class="meta-info">
                <span><strong>Application No:</strong> <%= appId %></span>
                <span><strong>Date of Issue:</strong> <%= issueDate %></span>
            </div>

            <!-- Signatures -->
            <div class="footer-signatures">
                <div class="sign-block">
                    <div class="sign-line">Signature of Groom</div>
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
