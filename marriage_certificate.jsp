<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String appId = request.getParameter("appId");
    if(appId == null) { response.sendRedirect("user_view_marriage_certificate.jsp"); return; }
    
    String gName="", bName="", mDate="", mTime="", mPlace="", issueDate="";
    
    try {
        Class.forName("com.mysql.jdbc.Driver");
        Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
        PreparedStatement ps = con.prepareStatement("SELECT * FROM marriage_applications WHERE application_number=? AND status='Approved'");
        ps.setString(1, appId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()) {
            gName = rs.getString("groom_name");
            bName = rs.getString("bride_name");
            mDate = rs.getString("marriage_date");
            mTime = rs.getString("time_of_marriage");
            mPlace = rs.getString("marriage_place");
            issueDate = rs.getDate("application_date").toString();
        } else {
            out.println("<h3 style='text-align:center; color:red; margin-top:50px;'>Certificate not found or not approved yet!</h3>");
            return;
        }
    } catch(Exception e) {}
%>
<!DOCTYPE html>
<html>
<head>
    <title>Marriage Certificate - <%= appId %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@400;600;700&family=IM+Fell+English:ital@0;1&display=swap" rel="stylesheet">
    <style>
        /* ── Page Background ── */
        body {
            background: #3a3d40;
            background-image:
                radial-gradient(ellipse at top left, #4a2040 0%, transparent 50%),
                radial-gradient(ellipse at bottom right, #1a2a4a 0%, transparent 50%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: 30px 20px 60px;
            font-family: 'Times New Roman', serif;
        }

        /* ── Action Bar ── */
        .action-bar {
            width: 820px;
            max-width: 100%;
            margin-bottom: 20px;
        }

        /* Dashboard Button Style */
        .btn-dashboard {
            background: linear-gradient(135deg, #455a64, #607d8b);
            border: none;
            color: #fff;
            padding: 10px 28px;
            font-size: 15px;
            font-weight: 600;
            border-radius: 8px;
            box-shadow: 0 4px 14px rgba(69,90,100,0.4);
            transition: all 0.2s ease;
            letter-spacing: 0.4px;
            text-decoration: none;
            display: inline-block;
        }
        .btn-dashboard:hover {
            background: linear-gradient(135deg, #263238, #455a64);
            box-shadow: 0 6px 18px rgba(69,90,100,0.55);
            transform: translateY(-1px);
            color: #fff;
        }

        .btn-print {
            background: linear-gradient(135deg, #1565c0, #1976d2);
            border: none;
            color: #fff;
            padding: 10px 28px;
            font-size: 15px;
            font-weight: 600;
            border-radius: 8px;
            box-shadow: 0 4px 14px rgba(21,101,192,0.4);
            transition: all 0.2s ease;
            letter-spacing: 0.4px;
        }
        .btn-print:hover {
            background: linear-gradient(135deg, #0d47a1, #1565c0);
            box-shadow: 0 6px 18px rgba(21,101,192,0.55);
            transform: translateY(-1px);
            color: #fff;
        }

        .btn-save {
            background: linear-gradient(135deg, #2e7d32, #388e3c);
            border: none;
            color: #fff;
            padding: 10px 28px;
            font-size: 15px;
            font-weight: 600;
            border-radius: 8px;
            box-shadow: 0 4px 14px rgba(46,125,50,0.4);
            transition: all 0.2s ease;
            letter-spacing: 0.4px;
        }
        .btn-save:hover {
            background: linear-gradient(135deg, #1b5e20, #2e7d32);
            box-shadow: 0 6px 18px rgba(46,125,50,0.55);
            transform: translateY(-1px);
            color: #fff;
        }

        /* ── Alert Overrides ── */
        .alert {
            border-radius: 10px;
            font-size: 14.5px;
            border: none;
            padding: 12px 18px;
        }
        .alert-success { background: #e8f5e9; color: #2e7d32; border-left: 4px solid #2e7d32; }
        .alert-warning { background: #fff8e1; color: #b45309; border-left: 4px solid #f59e0b; }
        .alert-danger  { background: #ffebee; color: #b71c1c; border-left: 4px solid #c62828; }

        /* ── Certificate Container ── */
        .certificate-container {
            background: #fffdf5;
            width: 820px;
            max-width: 100%;
            min-height: 1080px;
            padding: 50px 60px;
            position: relative;
            box-shadow: 0 20px 60px rgba(0,0,0,0.5), 0 4px 12px rgba(0,0,0,0.3);
            border: 14px solid #b8860b;
            outline: 3px solid #d4af37;
            outline-offset: -24px;
        }

        .certificate-container::before,
        .certificate-container::after {
            content: '✦';
            position: absolute;
            font-size: 28px;
            color: #b8860b;
            opacity: 0.55;
        }
        .certificate-container::before { top: 14px; left: 18px; }
        .certificate-container::after  { bottom: 14px; right: 18px; }

        .certificate-container .watermark {
            position: absolute;
            inset: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            pointer-events: none;
            opacity: 0.04;
            font-size: 100px;
            font-weight: 900;
            color: #d81b60;
            letter-spacing: 4px;
            text-transform: uppercase;
            transform: rotate(-30deg);
            user-select: none;
        }

        .cert-emblem {
            width: 72px;
            height: 72px;
            border-radius: 50%;
            border: 3px solid #b8860b;
            background: #fff8e1;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 12px;
            font-size: 32px;
            box-shadow: 0 2px 10px rgba(184,134,11,0.25);
        }

        .cert-gov {
            font-family: 'Cinzel', serif;
            font-size: 14px;
            font-weight: 600;
            letter-spacing: 3px;
            color: #5d4037;
            text-transform: uppercase;
            margin-bottom: 2px;
        }

        .cert-dept {
            font-family: 'Cinzel', serif;
            font-size: 12px;
            letter-spacing: 2px;
            color: #795548;
            margin-bottom: 10px;
        }

        .cert-divider {
            width: 70%;
            margin: 10px auto;
            border: none;
            border-top: 1.5px solid #d4af37;
            position: relative;
        }
        .cert-divider::before {
            content: '◆';
            position: absolute;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            background: #fffdf5;
            padding: 0 8px;
            color: #b8860b;
            font-size: 12px;
        }

        .cert-title {
            font-family: 'Cinzel', serif;
            font-size: 42px;
            font-weight: 700;
            color: #b71c1c;
            text-transform: uppercase;
            letter-spacing: 4px;
            text-shadow: 1px 1px 0 rgba(183,28,28,0.18);
            margin: 16px 0 4px;
        }

        .cert-subtitle-line {
            width: 50%;
            margin: 6px auto 0;
            border: none;
            border-top: 1px solid #e57373;
            opacity: 0.5;
        }

        .cert-body {
            font-family: 'IM Fell English', 'Times New Roman', serif;
            font-size: 19px;
            text-align: center;
            line-height: 2.1;
            color: #2c1810;
            margin-top: 36px;
        }

        .cert-intro { font-style: italic; color: #5d4037; font-size: 17px; }

        .name-highlight {
            font-family: 'Cinzel', serif;
            font-size: 26px;
            font-weight: 700;
            color: #880e4f;
            display: block;
            margin: 2px 0;
            letter-spacing: 1px;
        }

        .cert-connector { font-size: 13px; letter-spacing: 4px; color: #b8860b; font-style: normal; display: block; }

        .cert-detail strong { color: #b71c1c; }

        .cert-authority { font-size: 14px; font-style: italic; color: #795548; margin-top: 10px; }

        .cert-meta {
            background: rgba(184,134,11,0.06);
            border: 1px solid rgba(184,134,11,0.25);
            border-radius: 6px;
            padding: 14px 22px;
            margin-top: 36px;
            font-size: 14.5px;
            color: #3e2723;
        }
        .cert-meta table { width: 100%; }
        .cert-meta td { padding: 3px 0; }
        .cert-meta td:first-child { font-weight: 600; color: #5d4037; width: 160px; }

        .seal-circle {
            width: 80px;
            height: 80px;
            border-radius: 50%;
            border: 3px double #b8860b;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            font-size: 10px;
            font-weight: 700;
            color: #b8860b;
            letter-spacing: 1px;
            text-transform: uppercase;
            margin: 0 auto;
            background: rgba(212,175,55,0.08);
        }
        .seal-circle .seal-star { font-size: 22px; line-height: 1; margin-bottom: 2px; }

        .footer-signatures { display: flex; justify-content: space-between; align-items: flex-end; margin-top: 60px; padding-top: 10px; }

        .sign-block { text-align: center; width: 190px; }

        .sign-line {
            border-top: 1.5px solid #5d4037;
            padding-top: 7px;
            font-size: 12.5px;
            font-weight: 700;
            color: #4e342e;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }

        .sign-placeholder { height: 38px; display: flex; align-items: center; justify-content: center; color: #bdbdbd; font-style: italic; font-size: 13px; }

        .cert-bottom-ornament { text-align: center; color: #b8860b; font-size: 18px; letter-spacing: 8px; margin-top: 30px; opacity: 0.5; }

        @media print {
            body { background: white !important; padding: 0 !important; background-image: none !important; }
            .no-print { display: none !important; }
            .certificate-container { box-shadow: none !important; width: 100% !important; border: 14px solid #b8860b !important; }
        }
    </style>
</head>
<body>

<div class="d-flex flex-column align-items-center w-100">

    <!-- ── Action Bar (hidden on print) ── -->
    <div class="action-bar no-print">

        <!-- Status Alerts -->
        <% String savedStatus = request.getParameter("saved");
           if("true".equals(savedStatus)) { %>
            <div class="alert alert-success fw-bold mb-3">✅ Certificate successfully saved to the Issued Database!</div>
        <% } else if ("exists".equals(savedStatus)) { %>
            <div class="alert alert-warning fw-bold mb-3">⚠️ This certificate is already saved in the database.</div>
        <% } else if ("error".equals(savedStatus)) { %>
            <div class="alert alert-danger fw-bold mb-3">❌ Error saving certificate. Please try again.</div>
        <% } %>

        <div class="d-flex justify-content-center gap-3">
            <!-- Go to Dashboard Button -->
            <a href="index1.jsp" class="btn-dashboard">🏠 &nbsp;Go to Dashboard</a>
            
            <!-- Print Button -->
            <button onclick="window.print()" class="btn-print">🖨️ &nbsp;Print Certificate</button>

            <!-- Save to Database Form -->
            <form action="SaveMarriageCertificateServlet" method="POST" class="m-0">
                <input type="hidden" name="appId" value="<%= appId %>">
                <button type="submit" class="btn-save">💾 &nbsp;Save to Database</button>
            </form>
        </div>
    </div>

    <!-- ── Certificate Document ── -->
    <div class="certificate-container">
        <div class="watermark">Marriage</div>
        <div class="text-center">
            <div class="cert-emblem">🇮🇳</div>
            <div class="cert-gov">Government of India</div>
            <div class="cert-dept">Department of Panchayat Raj</div>
            <hr class="cert-divider">
            <h1 class="cert-title">Marriage Certificate</h1>
            <hr class="cert-subtitle-line">
        </div>

        <div class="cert-body">
            <p class="cert-intro">This is to certify that the marriage between</p>
            <span class="name-highlight"><%= gName %></span>
            <span class="cert-connector">— and —</span>
            <span class="name-highlight"><%= bName %></span>
            <p class="cert-detail mt-4">
                was solemnly solemnized on <strong><%= mDate %></strong> at <strong><%= mTime %></strong>
            </p>
            <p class="cert-detail">at <strong><%= mPlace %></strong>.</p>
            <p class="cert-authority">This certificate is issued under the authority of the Gram Panchayat.</p>
        </div>

        <div class="cert-meta">
            <table>
                <tr><td>Application No :</td><td><%= appId %></td></tr>
                <tr><td>Date of Issue :</td><td><%= issueDate %></td></tr>
            </table>
        </div>

        <div class="footer-signatures">
            <div class="sign-block">
                <div class="sign-placeholder">( signature )</div>
                <div class="sign-line">Signature of Groom</div>
            </div>
            <div class="sign-block">
                <div class="seal-circle">
                    <div class="seal-star">✦</div>
                    <div>Official</div>
                    <div>Seal</div>
                </div>
            </div>
            <div class="sign-block">
                <div class="sign-placeholder">( signature )</div>
                <div class="sign-line">Signature of Registrar</div>
            </div>
        </div>
        <div class="cert-bottom-ornament">✦ &nbsp; ✦ &nbsp; ✦</div>
    </div>
</div>

</body>
</html>