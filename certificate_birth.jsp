<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Security Check: Ensure user is logged in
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
    <title>My Birth Certificate</title>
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
            background: linear-gradient(135deg, #e8edf2 0%, #d6dfe8 100%);
            min-height: 100vh;
            font-family: 'Times New Roman', Times, serif;
        }

        /* ── Top nav bar ── */
        .top-nav {
            background: var(--navy);
            padding: 12px 0;
            box-shadow: 0 2px 8px rgba(0,0,0,0.35);
        }
        .top-nav .btn-back {
            color: #fff;
            border: 1.5px solid rgba(255,255,255,0.45);
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            transition: background .2s, border-color .2s;
            text-decoration: none;
        }
        .top-nav .btn-back:hover {
            background: rgba(255,255,255,0.15);
            border-color: #fff;
        }
        .top-nav .btn-print {
            background: var(--gold);
            color: #fff;
            border: none;
            border-radius: 6px;
            padding: 6px 18px;
            font-size: 14px;
            font-family: Arial, sans-serif;
            cursor: pointer;
            transition: background .2s;
        }
        .top-nav .btn-print:hover { background: #9a6f0a; }

        /* ── A4 paper ── */
        .a4-wrapper {
            max-width: 860px;
            margin: 30px auto 40px;
            padding: 0 15px;
        }
        .a4-container {
            background: var(--cert-bg);
            box-shadow: 0 8px 40px rgba(0,0,0,0.22), 0 2px 8px rgba(0,0,0,0.12);
            border-radius: 4px;
            padding: 44px 50px;
            position: relative;
            overflow: hidden;
        }

        /* subtle watermark */
        .a4-container::before {
            content: "GOVERNMENT OF INDIA";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-35deg);
            font-size: 56px;
            font-weight: 900;
            color: rgba(0,33,71,0.045);
            white-space: nowrap;
            pointer-events: none;
            letter-spacing: 6px;
        }

        /* ── Outer decorative border ── */
        .cert-border {
            border: 4px double var(--navy-mid);
            padding: 28px 32px;
            position: relative;
        }
        /* corner ornaments */
        .cert-border::before,
        .cert-border::after {
            content: "✦";
            position: absolute;
            font-size: 20px;
            color: var(--gold);
            line-height: 1;
        }
        .cert-border::before { top: 8px;  left: 10px; }
        .cert-border::after  { top: 8px;  right: 10px; }
        .corner-bl, .corner-br {
            position: absolute;
            font-size: 20px;
            color: var(--gold);
            line-height: 1;
        }
        .corner-bl { bottom: 8px; left: 10px; }
        .corner-br { bottom: 8px; right: 10px; }

        /* ── Header ── */
        .govt-header { text-align: center; color: var(--navy); margin-bottom: 22px; }
        .emblem-circle {
            width: 72px;
            height: 72px;
            border: 2.5px solid var(--navy-mid);
            border-radius: 50%;
            margin: 0 auto 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #fff;
            box-shadow: 0 0 0 4px var(--gold-light);
        }
        .emblem-circle i { font-size: 30px; color: var(--navy); }
        .govt-header h3 { font-size: 17px; font-weight: 900; letter-spacing: 2px; margin: 4px 0; }
        .govt-header h4 { font-size: 13px; font-weight: 700; letter-spacing: 1px; margin: 2px 0; }
        .govt-header h5 { font-size: 12px; font-weight: 600; margin: 2px 0; color: var(--navy-mid); }

        /* gold divider */
        .gold-divider {
            border: none;
            height: 2px;
            background: linear-gradient(90deg, transparent, var(--gold) 20%, var(--gold) 80%, transparent);
            margin: 16px 0;
        }
        .thin-divider {
            border: none;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--navy-mid) 20%, var(--navy-mid) 80%, transparent);
            margin: 10px 0 16px;
            opacity: .35;
        }

        /* ── Certificate title ── */
        .cert-title {
            text-align: center;
            font-size: 26px;
            font-weight: 900;
            letter-spacing: 4px;
            color: var(--red-dark);
            text-transform: uppercase;
            margin: 6px 0 4px;
            text-shadow: 1px 1px 0 rgba(139,0,0,.15);
        }
        .cert-subtitle {
            text-align: center;
            font-size: 12px;
            font-family: Arial, sans-serif;
            color: var(--navy-mid);
            letter-spacing: 1.5px;
            margin-bottom: 18px;
        }

        /* ── Introductory paragraph ── */
        .cert-text {
            font-size: 15px;
            line-height: 1.75;
            text-align: justify;
            color: #222;
            margin-bottom: 20px;
            padding: 12px 16px;
            background: rgba(0,33,71,.035);
            border-left: 4px solid var(--gold);
            border-radius: 0 4px 4px 0;
        }

        /* ── Info table ── */
        .info-table {
            width: 100%;
            font-size: 15px;
            border-collapse: separate;
            border-spacing: 0;
            margin-bottom: 28px;
        }
        .info-table tr { transition: background .15s; }
        .info-table tr:hover td { background: rgba(0,33,71,.04); }
        .info-table td {
            padding: 10px 12px;
            vertical-align: middle;
            border-bottom: 1px solid rgba(0,33,71,.1);
        }
        .info-table td:nth-child(odd) {
            font-weight: 700;
            color: var(--navy-mid);
            width: 30%;
            font-size: 13px;
            letter-spacing: .3px;
        }
        .info-table td:nth-child(even) { color: #111; }
        .info-table tr:first-child td { background: rgba(0,33,71,.06); }
        .info-table tr:first-child td:last-child {
            font-size: 18px;
            font-weight: 900;
            color: var(--navy);
            letter-spacing: 1px;
        }

        /* ── Badges ── */
        .cert-badge {
            display: inline-block;
            padding: 2px 10px;
            border-radius: 20px;
            font-size: 12px;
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
            padding-top: 24px;
            border-top: 1px dashed rgba(0,33,71,.25);
        }
        .official-seal {
            width: 110px;
            height: 110px;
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
            margin: 38px auto 6px;
        }
        .signature-block p {
            margin: 2px 0;
            font-size: 14px;
            font-weight: 700;
            color: var(--navy);
        }
        .signature-block small {
            font-size: 12px;
            color: #555;
            font-family: Arial, sans-serif;
        }

        /* ── Registration strip ── */
        .reg-strip {
            margin-top: 28px;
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
        .reg-strip strong { opacity: 1; letter-spacing: .5px; }

        /* ── Print ── */
        @media print {
            .top-nav { display: none !important; }
            body { background: #fff; }
            .a4-wrapper { margin: 0; padding: 0; }
            .a4-container { box-shadow: none; padding: 28px 36px; }
        }
    </style>
</head>
<body>

<!-- Top Navigation Bar -->
<div class="top-nav">
    <div class="container d-flex justify-content-between align-items-center">
        <a href="index.jsp" class="btn-back">
            <i class="fas fa-arrow-left me-2"></i>Back to Dashboard
        </a>
        <span class="text-white fw-bold" style="font-family:Arial,sans-serif;font-size:15px;letter-spacing:1px;">
            <i class="fas fa-certificate me-2" style="color:#B8860B;"></i>Birth Certificate Portal
        </span>
        <button class="btn-print" onclick="window.print()">
            <i class="fas fa-print me-2"></i>Print / Save PDF
        </button>
    </div>
</div>

<%
    String appIdParam = request.getParameter("id");
    if(appIdParam == null || appIdParam.trim().isEmpty()) {
        out.println("<div class='container mt-5 text-center'><h3>Invalid Certificate ID.</h3></div>");
        return;
    }

    String DB_URL = "jdbc:mysql://localhost:3306/capstone";
    String DB_USER = "root";
    String DB_PASS = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // ONLY FETCH - No Update logic here for user safety
        String sql = "SELECT * FROM birth_applications WHERE application_id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(appIdParam));
        rs = pstmt.executeQuery();

        if(rs.next()) {
            String appNo       = rs.getString("application_number");
            String appliedOn   = rs.getString("applied_on");
            String childName   = rs.getString("child_name");
            if(childName == null || childName.trim().isEmpty()) childName = "NOT NAMED";

            String dob         = rs.getString("dob");
            String time        = rs.getString("time_of_birth");
            String gender      = rs.getString("gender");
            String birthPlace  = rs.getString("birth_place");
            String fatherName  = rs.getString("father_name");
            String motherName  = rs.getString("mother_name");
            String address     = rs.getString("address");
            String village     = rs.getString("gram_panchayat");
            String district    = rs.getString("district");
            String pincode     = rs.getString("pincode");
%>

<div class="a4-wrapper">
    <div class="a4-container">
        <div class="cert-border">

            <!-- Corner ornaments -->
            <span class="corner-bl">✦</span>
            <span class="corner-br">✦</span>

            <!-- Government Header -->
            <div class="govt-header">
                <div class="emblem-circle">
                    <i class="fas fa-landmark"></i>
                </div>
                <h3>GOVERNMENT OF INDIA</h3>
                <h4>DEPARTMENT OF HEALTH &amp; FAMILY WELFARE</h4>
                <h5>GRAM PANCHAYAT: <%= village.toUpperCase() %></h5>
            </div>

            <hr class="gold-divider">

            <!-- Certificate Title -->
            <div class="cert-title">Birth Certificate</div>
            <div class="cert-subtitle">CERTIFIED COPY OF BIRTH REGISTRATION</div>

            <hr class="thin-divider">

            <!-- Introductory Text -->
            <p class="cert-text">
                This is to certify that the following information has been taken from the original record of birth
                registered at <strong>Gram Panchayat <%= village %></strong>,
                District <strong><%= district %></strong>, State <strong>Maharashtra</strong>,
                and is in accordance with the provisions of the Registration of Births and Deaths Act, 1969.
            </p>

            <!-- Info Table -->
            <table class="info-table">
                <tr>
                    <td><i class="fas fa-user me-1" style="color:#B8860B;font-size:12px;"></i> Name of Child</td>
                    <td colspan="3">
                        <span style="font-size:20px;font-weight:900;color:#002147;letter-spacing:1px;">
                            <%= childName.toUpperCase() %>
                        </span>
                    </td>
                </tr>
                <tr>
                    <td><i class="fas fa-venus-mars me-1" style="color:#B8860B;font-size:12px;"></i> Sex / Gender</td>
                    <td><span class="cert-badge badge-blue"><%= gender %></span></td>
                    <td><i class="fas fa-calendar me-1" style="color:#B8860B;font-size:12px;"></i> Date of Birth</td>
                    <td><strong><%= dob %></strong></td>
                </tr>
                <tr>
                    <td><i class="fas fa-clock me-1" style="color:#B8860B;font-size:12px;"></i> Time of Birth</td>
                    <td><%= time %></td>
                    <td><i class="fas fa-hospital me-1" style="color:#B8860B;font-size:12px;"></i> Place of Birth</td>
                    <td><%= birthPlace %></td>
                </tr>
                <tr>
                    <td><i class="fas fa-female me-1" style="color:#B8860B;font-size:12px;"></i> Name of Mother</td>
                    <td><%= motherName %></td>
                    <td><i class="fas fa-male me-1" style="color:#B8860B;font-size:12px;"></i> Name of Father</td>
                    <td><%= fatherName %></td>
                </tr>
                <tr>
                    <td><i class="fas fa-map-marker-alt me-1" style="color:#B8860B;font-size:12px;"></i> Permanent Address</td>
                    <td colspan="3"><%= address %>, <%= village %>, <%= district %> - <%= pincode %></td>
                </tr>
                <tr>
                    <td><i class="fas fa-hashtag me-1" style="color:#B8860B;font-size:12px;"></i> Registration No.</td>
                    <td><span class="cert-badge badge-green"><%= appNo %></span></td>
                    <td><i class="fas fa-calendar-check me-1" style="color:#B8860B;font-size:12px;"></i> Date of Issue</td>
                    <td><%= appliedOn.substring(0, 10) %></td>
                </tr>
            </table>

            <!-- Footer -->
            <div class="footer-section">
                <div class="official-seal">
                    OFFICIAL<br>SEAL<br>
                    <span style="font-size:9px;">GRAM PANCHAYAT</span><br>
                    <%= village.toUpperCase() %>
                </div>

                <div class="signature-block">
                    <small class="text-muted" style="font-size:11px;">Digitally Verified &amp; Authenticated</small>
                    <span class="signature-line"></span>
                    <p>Registrar (Birth &amp; Death)</p>
                    <small>Gram Panchayat, <%= village %></small>
                </div>
            </div>

            <!-- Registration Strip -->
            <div class="reg-strip">
                <span>Registration No: <strong><%= appNo %></strong></span>
                <span><i class="fas fa-shield-alt me-1"></i> Issued by Government of India — Maharashtra</span>
                <span>Date: <strong><%= appliedOn.substring(0, 10) %></strong></span>
            </div>

        </div>
    </div>
</div>

<%
        } else {
            out.println("<div class='container mt-5 text-center'><h3>Certificate not found or not yet approved.</h3></div>");
        }
    } catch(Exception e) {
        out.println("<div class='alert alert-danger container mt-4'>Error: " + e.getMessage() + "</div>");
    } finally {
        if(rs != null) rs.close();
        if(pstmt != null) pstmt.close();
        if(conn != null) conn.close();
    }
%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
