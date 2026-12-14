<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Official Birth Certificate</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --navy:       #002147;
            --navy-mid:   #003366;
            --gold:       #B8860B;
            --gold-light: #F5E6C8;
            --red-dark:   #8B0000;
            --cert-bg:    #FDFAF5;
        }

        body {
            background: linear-gradient(135deg, #1a2535 0%, #0d1520 50%, #1a2535 100%);
            min-height: 100vh;
            font-family: 'Times New Roman', Times, serif;
            padding: 0 0 50px;
        }

        /* ── Top nav ── */
        .top-nav {
            background: rgba(0,10,25,0.82);
            backdrop-filter: blur(6px);
            padding: 13px 0;
            border-bottom: 1px solid rgba(0,51,102,0.5);
            margin-bottom: 24px;
        }
        .top-nav .portal-label {
            color: #a8c4e0;
            font-family: Arial, sans-serif;
            font-size: 15px;
            letter-spacing: 1.5px;
        }

        /* ── Action toolbar ── */
        .action-toolbar {
            max-width: 880px;
            margin: 0 auto 20px;
            padding: 0 15px;
        }
        .toolbar-card {
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 10px;
            padding: 16px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 12px;
        }
        .toolbar-card .toolbar-title {
            color: #dce8f5;
            font-family: Arial, sans-serif;
            font-size: 14px;
            letter-spacing: .5px;
        }
        .toolbar-card .toolbar-title i { color: var(--gold); margin-right: 8px; }
        .toolbar-card .btn-toolbar-action {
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
        }
        .btn-print-cert  { background: var(--navy-mid); color: #fff; border: 1px solid #2a5298; }
        .btn-print-cert:hover  { background: #004080; color: #fff; }
        .btn-save-cert   { background: #145a32; color: #fff; border: 1px solid #1e8449; }
        .btn-save-cert:hover   { background: #1e8449; color: #fff; }
        .btn-back-dash   { background: rgba(255,255,255,0.08); color: #ccc; border: 1px solid rgba(255,255,255,0.2); }
        .btn-back-dash:hover   { background: rgba(255,255,255,0.15); color: #fff; }

        /* ── A4 paper ── */
        .a4-wrapper {
            max-width: 880px;
            margin: 0 auto;
            padding: 0 15px;
        }
        .a4-container {
            background: var(--cert-bg);
            box-shadow:
                0 0 0 10px var(--navy-mid),
                0 0 0 16px var(--gold),
                0 0 0 22px var(--navy-mid),
                0 20px 70px rgba(0,0,0,0.6);
            border-radius: 2px;
            padding: 46px 54px;
            position: relative;
            overflow: hidden;
        }

        /* Watermark */
        .a4-container::before {
            content: "GOVERNMENT OF INDIA";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-35deg);
            font-size: 52px;
            font-weight: 900;
            color: rgba(0,33,71,0.04);
            white-space: nowrap;
            pointer-events: none;
            letter-spacing: 6px;
        }

        /* ── Outer border ── */
        .cert-border {
            border: 4px double var(--navy-mid);
            padding: 28px 34px;
            position: relative;
        }
        .cert-border::before,
        .cert-border::after {
            content: "✦";
            position: absolute;
            font-size: 18px;
            color: var(--gold);
            line-height: 1;
        }
        .cert-border::before { top: 8px;  left: 10px; }
        .cert-border::after  { top: 8px;  right: 10px; }
        .corner-bl, .corner-br {
            position: absolute;
            font-size: 18px;
            color: var(--gold);
            line-height: 1;
        }
        .corner-bl { bottom: 8px; left: 10px; }
        .corner-br { bottom: 8px; right: 10px; }

        /* ── Header ── */
        .govt-header { text-align: center; color: var(--navy); margin-bottom: 18px; }
        .emblem-ring {
            width: 76px;
            height: 76px;
            border: 2.5px solid var(--gold);
            border-radius: 50%;
            margin: 0 auto 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #fff;
            box-shadow: 0 0 0 5px var(--gold-light);
        }
        .emblem-ring i { font-size: 28px; color: var(--navy); }
        .govt-header h2 { font-size: 17px; font-weight: 900; letter-spacing: 2px; margin: 4px 0; }
        .govt-header h3 { font-size: 13px; font-weight: 700; letter-spacing: 1px; margin: 2px 0; }
        .govt-header h4 { font-size: 12px; font-weight: 600; margin: 2px 0; color: var(--navy-mid); }

        /* Dividers */
        .gold-divider {
            border: none;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--gold) 20%, var(--gold) 80%, transparent);
            margin: 14px 0;
        }
        .thin-divider {
            border: none;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--navy-mid) 20%, var(--navy-mid) 80%, transparent);
            margin: 8px 0 14px;
            opacity: .3;
        }

        /* ── Title ── */
        .cert-title {
            text-align: center;
            font-size: 26px;
            font-weight: 900;
            letter-spacing: 3px;
            color: var(--red-dark);
            text-transform: uppercase;
            margin: 6px 0 2px;
            text-shadow: 1px 1px 0 rgba(139,0,0,.15);
        }
        .cert-title-sub {
            text-align: center;
            font-size: 11px;
            font-family: Arial, sans-serif;
            color: var(--navy-mid);
            letter-spacing: 1px;
            margin-bottom: 16px;
        }

        /* ── Cert text ── */
        .cert-text {
            font-size: 14px;
            line-height: 1.75;
            text-align: justify;
            color: #333;
            margin-bottom: 18px;
            padding: 12px 16px;
            background: rgba(0,33,71,.03);
            border-left: 4px solid var(--gold);
            border-radius: 0 4px 4px 0;
        }

        /* ── Info table ── */
        .info-table {
            width: 100%;
            font-size: 14px;
            border-collapse: separate;
            border-spacing: 0;
            margin-bottom: 24px;
        }
        .info-table tr:hover td { background: rgba(0,33,71,.04); }
        .info-table td {
            padding: 9px 12px;
            vertical-align: middle;
            border-bottom: 1px solid rgba(0,33,71,.09);
        }
        .info-table td:nth-child(odd) {
            font-weight: 700;
            color: var(--navy-mid);
            width: 30%;
            font-size: 12px;
            letter-spacing: .3px;
        }
        /* Child name row highlight */
        .info-table tr:first-child td { background: rgba(0,33,71,.06); }
        .info-table tr:first-child td:last-child {
            font-size: 18px;
            font-weight: 900;
            color: var(--navy);
            letter-spacing: 1px;
        }
        .info-table small { color: #777; font-size: 11px; }

        /* Badges */
        .cert-badge {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-family: Arial, sans-serif;
            font-weight: 600;
        }
        .badge-blue  { background: #e8f0fb; color: #1a3d7c; border: 1px solid #b5c9ef; }
        .badge-green { background: #e6f4ea; color: #1e6b37; border: 1px solid #a8d5b5; }

        /* ── Footer ── */
        .footer-section {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-top: 36px;
            padding-top: 20px;
            border-top: 1px dashed rgba(0,33,71,.25);
        }
        .official-seal {
            width: 112px;
            height: 112px;
            border: 3px dashed var(--navy-mid);
            border-radius: 50%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            text-align: center;
            font-size: 10px;
            font-family: Arial, sans-serif;
            color: var(--navy-mid);
            font-weight: 700;
            opacity: .65;
            transform: rotate(-12deg);
            line-height: 1.4;
            padding: 8px;
        }
        .signature-block { text-align: center; }
        .signature-line {
            display: block;
            width: 220px;
            border-bottom: 1.5px solid #333;
            margin: 44px auto 6px;
        }
        .signature-block p { margin: 2px 0; font-size: 14px; font-weight: 700; color: var(--navy); }
        .signature-block small { font-size: 12px; color: #555; font-family: Arial, sans-serif; }

        /* ── Registration strip ── */
        .reg-strip {
            margin-top: 26px;
            padding: 10px 16px;
            background: var(--navy);
            color: #fff;
            border-radius: 4px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-family: Arial, sans-serif;
            font-size: 12px;
        }
        .reg-strip span { opacity: .75; }
        .reg-strip strong { opacity: 1; color: #fff; letter-spacing: .4px; }

        /* ── Admin badge ── */
        .admin-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: rgba(255,165,0,0.15);
            border: 1px solid rgba(255,165,0,0.4);
            color: #ffd700;
            border-radius: 20px;
            padding: 3px 12px;
            font-size: 11px;
            font-family: Arial, sans-serif;
            letter-spacing: .5px;
        }

        /* ── Print ── */
        @media print {
            .top-nav, .action-toolbar { display: none !important; }
            body { background: #fff; padding: 0; }
            .a4-wrapper { max-width: 100%; padding: 0; }
            .a4-container { box-shadow: none; padding: 28px 36px; }
        }
    </style>
</head>
<body>

<%
    String appIdParam = request.getParameter("id");
    if(appIdParam == null || appIdParam.trim().isEmpty()) {
        out.println("<h3 class='text-center text-white mt-5'>Invalid Application ID.</h3>");
        return;
    }

    // Capture success/error flags from the Servlet
    String savedStatus = request.getParameter("saved");
    String errorStatus = request.getParameter("error");

    String DB_URL = "jdbc:mysql://localhost:3306/capstone";
    String DB_USER = "root";
    String DB_PASS = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // Updates the status to 'Approved' when this page is accessed
        String updateSql = "UPDATE birth_applications SET status = 'Approved' WHERE application_id = ?";
        PreparedStatement updateStmt = conn.prepareStatement(updateSql);
        updateStmt.setInt(1, Integer.parseInt(appIdParam));
        updateStmt.executeUpdate();
        updateStmt.close();

        // Fetch application details
        String sql = "SELECT * FROM birth_applications WHERE application_id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(appIdParam));
        rs = pstmt.executeQuery();

        if(rs.next()) {
            String appNo         = rs.getString("application_number");
            String appliedOn     = rs.getString("applied_on");
            String childName     = rs.getString("child_name");
            if(childName == null || childName.trim().isEmpty()) childName = "<i>(Not Named)</i>";

            String dob           = rs.getString("dob");
            String time          = rs.getString("time_of_birth");
            String gender        = rs.getString("gender");
            String birthPlace    = rs.getString("birth_place");
            String fatherName    = rs.getString("father_name");
            String fatherAadhaar = rs.getString("father_aadhaar");
            String motherName    = rs.getString("mother_name");
            String motherAadhaar = rs.getString("mother_aadhaar");
            String address       = rs.getString("address");
            String village       = rs.getString("gram_panchayat");
            String district      = rs.getString("district");
            String pincode       = rs.getString("pincode");
%>

<!-- Top Navigation -->
<div class="top-nav no-print">
    <div class="container d-flex justify-content-between align-items-center">
        <span class="portal-label">
            <i class="fas fa-certificate me-2" style="color:#B8860B;"></i>Birth Certificate — Admin Panel
        </span>
        <span class="admin-badge">
            <i class="fas fa-user-shield"></i> ADMIN VIEW
        </span>
    </div>
</div>

<!-- Notification Messages -->
<% if ("true".equals(savedStatus)) { %>
    <div class="alert alert-success text-center no-print mx-auto mb-3" style="max-width:880px;">
        <i class="fas fa-check-circle me-2"></i>Certificate successfully saved to the database!
    </div>
<% } else if ("true".equals(errorStatus)) { %>
    <div class="alert alert-danger text-center no-print mx-auto mb-3" style="max-width:880px;">
        <i class="fas fa-exclamation-triangle me-2"></i>Error saving certificate. It might already be saved in the database.
    </div>
<% } %>

<!-- Action Toolbar -->
<div class="action-toolbar no-print">
    <div class="toolbar-card">
        <span class="toolbar-title">
            <i class="fas fa-file-alt"></i>
            Application ID: <strong style="color:#fff;">&nbsp;<%= appIdParam %></strong>
            &nbsp;&nbsp;
            <span style="background:rgba(30,200,80,.15);color:#5ef08a;border:1px solid rgba(30,200,80,.3);border-radius:20px;padding:2px 12px;font-size:11px;font-family:Arial,sans-serif;">
                <i class="fas fa-check me-1"></i>APPROVED
            </span>
        </span>
        <div class="d-flex gap-2 flex-wrap">
            <button class="btn-toolbar-action btn-print-cert" onclick="window.print()">
                <i class="fas fa-print"></i> Print Certificate
            </button>
            <form action="SaveCertificateServlet" method="POST" class="d-inline m-0 p-0">
                <input type="hidden" name="application_id" value="<%= appIdParam %>">
                <button type="submit" class="btn-toolbar-action btn-save-cert">
                    <i class="fas fa-database"></i> Save to Database
                </button>
            </form>
            <a href="index1.jsp" class="btn-toolbar-action btn-back-dash">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
    </div>
</div>

<!-- Certificate -->
<div class="a4-wrapper">
    <div class="a4-container">
        <div class="cert-border">

            <!-- Corner ornaments -->
            <span class="corner-bl">✦</span>
            <span class="corner-br">✦</span>

            <!-- Header -->
            <div class="govt-header">
                <div class="emblem-ring">
                    <i class="fas fa-landmark"></i>
                </div>
                <h2>GOVERNMENT OF INDIA</h2>
                <h3>DEPARTMENT OF HEALTH &amp; FAMILY WELFARE</h3>
                <h4>GRAM PANCHAYAT / NAGAR PARISHAD: <%= village.toUpperCase() %></h4>
            </div>

            <hr class="gold-divider">

            <div class="cert-title">Birth Certificate (Form - 5)</div>
            <div class="cert-title-sub">CERTIFIED COPY OF BIRTH REGISTRATION</div>

            <hr class="thin-divider">

            <!-- Legal Text -->
            <p class="cert-text">
                (Issued under Section 12/17 of the Registration of Births and Deaths Act, 1969 and Rule 8/13 of the
                State Registration of Births and Deaths Rules 1999)<br><br>
                This is to certify that the following information has been taken from the original record of birth which
                is the register for Gram Panchayat/Nagar Parishad <strong><%= village %></strong> of Tahsil/Block
                <strong><%= village %></strong> of District <strong><%= district %></strong> of State/Union Territory
                <strong>India</strong>.
            </p>

            <!-- Info Table -->
            <table class="info-table">
                <tr>
                    <td><i class="fas fa-user me-1" style="color:#B8860B;font-size:11px;"></i> Name of Child</td>
                    <td colspan="3">
                        <span style="font-size:19px;font-weight:900;color:#002147;letter-spacing:1px;">
                            <%= childName.toUpperCase() %>
                        </span>
                    </td>
                </tr>
                <tr>
                    <td><i class="fas fa-venus-mars me-1" style="color:#B8860B;font-size:11px;"></i> Sex / Gender</td>
                    <td><span class="cert-badge badge-blue"><%= gender %></span></td>
                    <td><i class="fas fa-calendar me-1" style="color:#B8860B;font-size:11px;"></i> Date of Birth</td>
                    <td><strong><%= dob %></strong></td>
                </tr>
                <tr>
                    <td><i class="fas fa-clock me-1" style="color:#B8860B;font-size:11px;"></i> Time of Birth</td>
                    <td><%= time %></td>
                    <td><i class="fas fa-hospital me-1" style="color:#B8860B;font-size:11px;"></i> Place of Birth</td>
                    <td><%= birthPlace %></td>
                </tr>
                <tr>
                    <td><i class="fas fa-female me-1" style="color:#B8860B;font-size:11px;"></i> Name of Mother</td>
                    <td>
                        <%= motherName %>
                        <br><small><i class="fas fa-id-card me-1"></i>UID: <%= motherAadhaar %></small>
                    </td>
                    <td><i class="fas fa-male me-1" style="color:#B8860B;font-size:11px;"></i> Name of Father</td>
                    <td>
                        <%= fatherName %>
                        <br><small><i class="fas fa-id-card me-1"></i>UID: <%= fatherAadhaar %></small>
                    </td>
                </tr>
                <tr>
                    <td><i class="fas fa-map-marker-alt me-1" style="color:#B8860B;font-size:11px;"></i> Address at Birth</td>
                    <td colspan="3"><%= address %>, <%= village %>, <%= district %> - <%= pincode %></td>
                </tr>
                <tr>
                    <td><i class="fas fa-hashtag me-1" style="color:#B8860B;font-size:11px;"></i> Registration / App No.</td>
                    <td><span class="cert-badge badge-green"><%= appNo %></span></td>
                    <td><i class="fas fa-calendar-check me-1" style="color:#B8860B;font-size:11px;"></i> Date of Registration</td>
                    <td><%= appliedOn.substring(0, 10) %></td>
                </tr>
            </table>

            <!-- Footer -->
            <div class="footer-section">
                <div class="official-seal">
                    SEAL OF<br>GRAM PANCHAYAT<br>
                    <span style="font-size:9px;"><%= village.toUpperCase() %></span>
                </div>

                <div class="signature-block">
                    <!-- If you have a real signature image in your images folder, uncomment the line below -->
                    <!-- <img src="images/admin_signature.png" alt="Signature" style="width:150px;height:auto;margin-bottom:10px;"> -->
                    <span class="signature-line"></span>
                    <p>Signature of Issuing Authority</p>
                    <p><strong>Registrar (Birth &amp; Death)</strong></p>
                    <small>Gram Panchayat, <%= village %></small>
                </div>
            </div>

            <!-- Registration Strip -->
            <div class="reg-strip">
                <span>Registration No: <strong><%= appNo %></strong></span>
                <span><i class="fas fa-shield-alt me-1"></i> Government of India — Maharashtra</span>
                <span>Date: <strong><%= appliedOn.substring(0, 10) %></strong></span>
            </div>

        </div>
    </div>
</div>

<%
        } else {
            out.println("<h3 class='text-center text-white mt-5'>Application not found!</h3>");
        }
    } catch(Exception e) {
        out.println("<div class='alert alert-danger container mt-4'>Error: " + e.getMessage() + "</div>");
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
