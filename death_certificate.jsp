<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String appId = request.getParameter("appId");
    if(appId == null) { response.sendRedirect("user_view_death_certificate.jsp"); return; }
    String dName="", mDate="", mTime="", mPlace="", issueDate="", age="", relationName="";

    try {
        Class.forName("com.mysql.jdbc.Driver"); Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
        PreparedStatement ps = con.prepareStatement("SELECT * FROM death_applications WHERE application_number=? AND status='Approved'");
        ps.setString(1, appId); ResultSet rs = ps.executeQuery();
        if(rs.next()) {
            dName = rs.getString("deceased_name"); age = rs.getString("age"); relationName = rs.getString("father_husband_name");
            mDate = rs.getString("death_date"); mTime = rs.getString("time_of_death"); mPlace = rs.getString("death_place");
            issueDate = rs.getDate("application_date").toString();
        } else { return; }
    } catch(Exception e) {}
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
            --gold:           #B8860B;
            --gold-light:     #f5e6c8;
        }

        body {
            background: linear-gradient(160deg, #111114 0%, #1e1e22 50%, #111114 100%);
            min-height: 100vh;
            font-family: 'Times New Roman', Times, serif;
            padding: 0 0 50px;
        }

        /* ── Top nav ── */
        .top-nav {
            background: rgba(10,10,12,0.82);
            backdrop-filter: blur(6px);
            padding: 13px 0;
            border-bottom: 1px solid rgba(100,100,110,0.35);
            margin-bottom: 24px;
        }
        .top-nav .portal-label {
            color: #bbb;
            font-family: Arial, sans-serif;
            font-size: 15px;
            letter-spacing: 1.5px;
        }
        .admin-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: rgba(255,165,0,0.12);
            border: 1px solid rgba(255,165,0,0.35);
            color: #ffd700;
            border-radius: 20px;
            padding: 3px 12px;
            font-size: 11px;
            font-family: Arial, sans-serif;
            letter-spacing: .5px;
        }

        /* ── Action toolbar ── */
        .action-toolbar {
            max-width: 880px;
            margin: 0 auto 20px;
            padding: 0 15px;
        }
        .toolbar-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 10px;
            padding: 16px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
        }
        .toolbar-title {
            color: #ccc;
            font-family: Arial, sans-serif;
            font-size: 14px;
        }
        .toolbar-title i { color: var(--gold); margin-right: 6px; }
        .btn-toolbar-action {
            font-family: Arial, sans-serif;
            font-size: 14px;
            border-radius: 6px;
            padding: 7px 18px;
            cursor: pointer;
            transition: all .2s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 7px;
            border: none;
        }
        .btn-print-cert  { background: var(--charcoal-mid); color: #ddd; border: 1px solid var(--silver); }
        .btn-print-cert:hover  { background: var(--charcoal-light); color: #fff; }
        .btn-save-cert   { background: #145a32; color: #fff; border: 1px solid #1e8449; }
        .btn-save-cert:hover   { background: #1e8449; color: #fff; }

        /* ── A4 paper ── */
        .a4-wrapper {
            max-width: 880px;
            margin: 0 auto;
            padding: 0 15px;
        }
        .certificate-container {
            background: var(--warm-white);
            position: relative;
            padding: 50px 56px;
            box-shadow:
                0 0 0 12px var(--charcoal),
                0 0 0 18px var(--silver-light),
                0 0 0 24px var(--charcoal),
                0 20px 70px rgba(0,0,0,0.7);
            border-radius: 2px;
            overflow: hidden;
        }

        /* Watermark */
        .certificate-container::before {
            content: "GOVERNMENT OF INDIA";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-35deg);
            font-size: 52px;
            font-weight: 900;
            color: rgba(20,20,20,0.04);
            white-space: nowrap;
            pointer-events: none;
            letter-spacing: 6px;
        }

        /* ── Inner silver border ── */
        .cert-inner {
            border: 2px solid var(--silver-light);
            padding: 32px 38px;
            position: relative;
        }
        .cert-inner::before, .cert-inner::after {
            content: "✦";
            position: absolute;
            font-size: 16px;
            color: var(--silver);
            line-height: 1;
        }
        .cert-inner::before { top: 8px; left: 10px; }
        .cert-inner::after  { top: 8px; right: 10px; }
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
            width: 78px;
            height: 78px;
            border: 2.5px solid var(--silver);
            border-radius: 50%;
            margin: 0 auto 14px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--silver-pale);
            box-shadow: 0 0 0 5px rgba(100,100,100,0.1);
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
            margin: 14px 0;
        }
        .thin-divider {
            border: none;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--charcoal-light) 30%, var(--charcoal-light) 70%, transparent);
            margin: 8px 0 14px;
            opacity: .25;
        }

        /* ── Title ── */
        .cert-title {
            font-size: 42px;
            font-weight: 900;
            text-transform: uppercase;
            letter-spacing: 5px;
            color: var(--charcoal);
            text-align: center;
            margin: 8px 0 2px;
            text-shadow: 1px 2px 0 rgba(0,0,0,0.1);
        }
        .cert-title-sub {
            text-align: center;
            font-size: 11px;
            font-family: Arial, sans-serif;
            letter-spacing: 3px;
            color: var(--silver);
            margin-bottom: 18px;
            text-transform: uppercase;
        }

        /* ── Intro text ── */
        .intro-text {
            font-size: 14px;
            font-family: Arial, sans-serif;
            color: #555;
            padding: 12px 18px;
            border-left: 4px solid var(--silver-light);
            border-right: 4px solid var(--silver-light);
            background: var(--silver-pale);
            border-radius: 2px;
            margin-bottom: 22px;
            text-align: center;
            line-height: 1.7;
        }

        /* ── Deceased name ── */
        .cert-body { text-align: center; }
        .name-highlight {
            font-size: 30px;
            font-weight: 900;
            color: var(--charcoal);
            display: inline-block;
            padding: 4px 12px;
            border-top: 2.5px solid var(--silver);
            border-bottom: 2.5px solid var(--silver);
            margin: 8px 0 18px;
            letter-spacing: .5px;
        }

        /* ── Relation row ── */
        .relation-row {
            background: var(--silver-pale);
            border: 1px solid var(--silver-light);
            border-radius: 4px;
            padding: 12px 20px;
            display: flex;
            justify-content: center;
            gap: 14px;
            font-size: 14px;
            margin-bottom: 18px;
            font-family: Arial, sans-serif;
            flex-wrap: wrap;
        }
        .relation-row span { color: var(--silver); font-size: 13px; }
        .relation-row strong { color: var(--charcoal); }

        /* ── Details grid ── */
        .details-grid {
            display: grid;
            grid-template-columns: 1fr 1fr 1fr;
            gap: 1px;
            background: var(--silver-light);
            border: 1px solid var(--silver-light);
            border-radius: 4px;
            overflow: hidden;
            margin: 0 0 18px;
        }
        .detail-cell {
            background: var(--warm-white);
            padding: 14px 12px;
            text-align: center;
        }
        .detail-cell .label {
            font-size: 10px;
            font-family: Arial, sans-serif;
            letter-spacing: 1.2px;
            color: var(--silver);
            text-transform: uppercase;
            display: block;
            margin-bottom: 5px;
        }
        .detail-cell .value {
            font-size: 14px;
            font-weight: 700;
            color: var(--charcoal);
        }

        /* ── Legal note ── */
        .legal-note {
            padding: 11px 18px;
            font-size: 13px;
            font-family: Arial, sans-serif;
            text-align: center;
            color: #555;
            border: 1px dashed var(--silver-light);
            border-radius: 3px;
            font-style: italic;
            line-height: 1.65;
            margin-bottom: 18px;
        }

        /* ── Meta info ── */
        .meta-info {
            display: flex;
            justify-content: space-between;
            font-size: 14px;
            font-family: Arial, sans-serif;
            color: #444;
            margin-bottom: 4px;
        }
        .meta-info span strong { color: var(--charcoal); }

        /* ── Footer signatures ── */
        .footer-signatures {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-top: 40px;
            padding-top: 18px;
            border-top: 1px dashed rgba(100,100,100,.3);
        }
        .sign-block { text-align: center; }
        .sign-line {
            border-top: 2px solid #333;
            width: 180px;
            padding-top: 6px;
            font-size: 13px;
            font-weight: 700;
            font-family: Arial, sans-serif;
            color: #222;
            margin-top: 40px;
        }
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

        /* ── Reg strip ── */
        .reg-strip {
            margin-top: 24px;
            padding: 10px 16px;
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
            .top-nav, .action-toolbar { display: none !important; }
            body { background: #fff; padding: 0; }
            .a4-wrapper { max-width: 100%; padding: 0; }
            .certificate-container { box-shadow: none; padding: 30px 40px; }
        }
    </style>
</head>
<body>

<!-- Top Navigation -->
<div class="top-nav no-print">
    <div class="container d-flex justify-content-between align-items-center">
        <span class="portal-label">
            <i class="fas fa-scroll me-2" style="color:#aaa;"></i>Death Certificate — Admin Panel
        </span>
        <span class="admin-badge">
            <i class="fas fa-user-shield"></i> ADMIN VIEW
        </span>
    </div>
</div>

<!-- Notification Messages -->
<% String savedStatus = request.getParameter("saved"); %>
<% if("true".equals(savedStatus)) { %>
    <div class="alert alert-success text-center no-print mx-auto mb-3 fw-bold" style="max-width:880px;">
        <i class="fas fa-check-circle me-2"></i>Certificate saved to Issued Database!
    </div>
<% } else if("exists".equals(savedStatus)) { %>
    <div class="alert alert-warning text-center no-print mx-auto mb-3 fw-bold" style="max-width:880px;">
        <i class="fas fa-exclamation-triangle me-2"></i>Certificate already exists in database.
    </div>
<% } %>

<!-- Action Toolbar -->
<div class="action-toolbar no-print">
    <div class="toolbar-card">
        <span class="toolbar-title">
            <i class="fas fa-file-alt"></i>
            Application ID: <strong style="color:#fff;">&nbsp;<%= appId %></strong>
            &nbsp;&nbsp;
            <span style="background:rgba(30,200,80,.15);color:#5ef08a;border:1px solid rgba(30,200,80,.3);border-radius:20px;padding:2px 12px;font-size:11px;font-family:Arial,sans-serif;">
                <i class="fas fa-check me-1"></i>APPROVED
            </span>
        </span>
        <div class="d-flex gap-2 flex-wrap">
            <button class="btn-toolbar-action btn-print-cert" onclick="window.print()">
                <i class="fas fa-print"></i> Print Certificate
            </button>
            <form action="SaveDeathCertificateServlet" method="POST" class="d-inline m-0 p-0">
                <input type="hidden" name="appId" value="<%= appId %>">
                <button type="submit" class="btn-toolbar-action btn-save-cert">
                    <i class="fas fa-database"></i> Save to Database
                </button>
            </form>
        </div>
    </div>
</div>

<!-- Certificate -->
<div class="a4-wrapper">
    <div class="certificate-container">
        <div class="cert-inner">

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

            <!-- Intro -->
            <div class="intro-text">
                This is to certify that the following information has been taken from the original record
                of death which is the register for Gram Panchayat, in accordance with the
                Registration of Births and Deaths Act.
            </div>

            <!-- Deceased Name -->
            <div class="cert-body">
                <p style="font-size:14px;color:#777;font-family:Arial,sans-serif;margin-bottom:4px;">Name of Deceased</p>
                <div class="name-highlight"><%= dName %></div>
            </div>

            <!-- Relation Row -->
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

            <!-- Reg Strip -->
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
