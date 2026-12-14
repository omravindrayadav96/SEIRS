<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Track Death Certificate - Gram Panchayat</title>

    <!-- Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;600;700&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">

    <!-- Bootstrap & Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

    <style>
        :root {
            --ink:          #0f0f12;
            --ink-mid:      #1e1e26;
            --ink-soft:     #2e2e3a;
            --silver:       #8a8fa8;
            --silver-light: #c4c8d8;
            --parchment:    #f5f3ef;
            --parchment-2:  #eeeae2;
            --gold:         #b59a5e;
            --gold-light:   #d4b97a;
            --blue-accent:  #3b5bdb;
            --green-ok:     #2f9e6a;
            --amber-pend:   #c07a1a;
            --red-err:      #b83232;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            background-color: var(--ink);
            background-image:
                radial-gradient(ellipse 80% 60% at 20% 10%, rgba(59,91,219,0.07) 0%, transparent 60%),
                radial-gradient(ellipse 60% 50% at 80% 90%, rgba(181,154,94,0.06) 0%, transparent 55%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 2.5rem 1rem;
            font-family: 'DM Sans', sans-serif;
        }

        /* ── Back link ── */
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: var(--silver);
            text-decoration: none;
            font-size: 13px;
            font-weight: 500;
            letter-spacing: .4px;
            margin-bottom: 1.6rem;
            transition: color .2s;
            align-self: flex-start;
        }
        .back-link:hover { color: var(--parchment); }
        .back-link i { font-size: 11px; }

        /* ── Wrapper ── */
        .tracking-wrapper {
            width: 100%;
            max-width: 520px;
            display: flex;
            flex-direction: column;
        }

        /* ── Card ── */
        .tracking-card {
            background: var(--parchment);
            border-radius: 20px;
            overflow: hidden;
            box-shadow:
                0 0 0 1px rgba(181,154,94,0.18),
                0 24px 60px rgba(0,0,0,0.55),
                0 4px 12px rgba(0,0,0,0.3);
            animation: riseIn .45s cubic-bezier(.22,.88,.3,1) both;
        }
        @keyframes riseIn {
            from { opacity: 0; transform: translateY(24px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* ── Card top banner ── */
        .card-banner {
            background: var(--ink-mid);
            padding: 28px 36px 24px;
            text-align: center;
            border-bottom: 1px solid rgba(181,154,94,0.2);
            position: relative;
            overflow: hidden;
        }
        .card-banner::before {
            content: "";
            position: absolute;
            inset: 0;
            background: radial-gradient(ellipse 80% 100% at 50% 120%, rgba(181,154,94,0.1) 0%, transparent 70%);
            pointer-events: none;
        }
        .emblem-ring {
            width: 68px;
            height: 68px;
            border: 2px solid rgba(181,154,94,0.5);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 14px;
            background: rgba(181,154,94,0.08);
            box-shadow: 0 0 0 6px rgba(181,154,94,0.07);
        }
        .emblem-ring i { font-size: 26px; color: var(--gold-light); }
        .card-banner h3 {
            font-family: 'Cormorant Garamond', serif;
            font-size: 24px;
            font-weight: 700;
            color: var(--parchment);
            letter-spacing: .5px;
            margin-bottom: 6px;
        }
        .card-banner .subtitle {
            font-size: 13px;
            color: var(--silver);
            letter-spacing: .3px;
        }

        /* Gold divider line */
        .gold-line {
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--gold) 30%, var(--gold) 70%, transparent);
            margin: 0;
            opacity: .5;
        }

        /* ── Card body ── */
        .card-body-custom {
            padding: 28px 32px 32px;
            background: var(--parchment);
        }

        /* ── Form label ── */
        .field-label {
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 1.2px;
            color: var(--ink-soft);
            text-transform: uppercase;
            margin-bottom: 8px;
            display: block;
        }

        /* ── Input ── */
        .input-wrap {
            position: relative;
            margin-bottom: 16px;
        }
        .input-wrap .input-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--silver);
            font-size: 14px;
            pointer-events: none;
            z-index: 2;
        }
        .form-control {
            width: 100%;
            padding: 13px 14px 13px 40px;
            border: 1.5px solid var(--parchment-2);
            border-radius: 10px;
            font-size: 14px;
            font-weight: 500;
            font-family: 'DM Sans', sans-serif;
            color: var(--ink);
            background: #fff;
            transition: border-color .2s, box-shadow .2s;
            outline: none;
        }
        .form-control::placeholder { color: #b0b4c0; }
        .form-control:focus {
            border-color: var(--gold);
            box-shadow: 0 0 0 4px rgba(181,154,94,0.15);
            background: #fff;
        }

        /* ── Search button ── */
        .btn-search {
            width: 100%;
            padding: 13px;
            background: var(--ink-mid);
            color: var(--parchment);
            border: 1.5px solid rgba(181,154,94,0.25);
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            font-family: 'DM Sans', sans-serif;
            letter-spacing: .4px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: background .2s, transform .15s, box-shadow .2s;
        }
        .btn-search:hover {
            background: var(--ink-soft);
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(0,0,0,0.2);
        }
        .btn-search:active { transform: translateY(0); }

        /* ── Result box ── */
        .result-box {
            margin-top: 20px;
            padding: 18px 20px;
            border-radius: 12px;
            border: 1.5px solid var(--parchment-2);
            background: #fff;
            text-align: center;
            animation: riseIn .3s ease-out both;
        }
        .result-box.error {
            background: #fff5f5;
            border-color: #f5c2c2;
        }
        .result-id {
            font-size: 12px;
            color: var(--silver);
            margin-bottom: 10px;
            letter-spacing: .3px;
        }
        .result-id strong { color: var(--ink-soft); }

        /* ── Status badges ── */
        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 7px 18px;
            border-radius: 50px;
            font-size: 13px;
            font-weight: 600;
            font-family: 'DM Sans', sans-serif;
            letter-spacing: .3px;
        }
        .status-badge.approved {
            background: #d1fae5;
            color: var(--green-ok);
            border: 1px solid #a7f3d0;
        }
        .status-badge.pending {
            background: #fef3c7;
            color: var(--amber-pend);
            border: 1px solid #fde68a;
        }

        /* ── Download button ── */
        .btn-download {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            width: 100%;
            margin-top: 14px;
            padding: 13px;
            background: var(--green-ok);
            color: #fff;
            border: none;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            font-family: 'DM Sans', sans-serif;
            letter-spacing: .3px;
            text-decoration: none;
            cursor: pointer;
            transition: background .2s, transform .15s, box-shadow .2s;
        }
        .btn-download:hover {
            background: #238b5e;
            color: #fff;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(47,158,106,0.3);
        }
        .btn-download:active { transform: translateY(0); }

        /* ── Error state ── */
        .error-icon { font-size: 28px; color: var(--red-err); margin-bottom: 8px; }
        .error-title { font-size: 15px; font-weight: 700; color: var(--red-err); margin-bottom: 4px; }
        .error-msg { font-size: 12px; color: var(--silver); }

        /* ── Footer note ── */
        .card-footer-note {
            text-align: center;
            margin-top: 20px;
            font-size: 12px;
            color: rgba(100,104,120,0.7);
            letter-spacing: .2px;
        }
        .card-footer-note i { margin-right: 5px; color: var(--gold); }

        /* ── Responsive ── */
        @media (max-width: 540px) {
            .card-banner { padding: 22px 22px 20px; }
            .card-body-custom { padding: 22px 20px 26px; }
        }
    </style>
</head>
<body>

<div class="tracking-wrapper">

    <!-- Back Link -->
    <a href="index.jsp" class="back-link">
        <i class="fas fa-arrow-left"></i> Back to Dashboard
    </a>

    <div class="tracking-card">

        <!-- Banner -->
        <div class="card-banner">
            <div class="emblem-ring">
                <i class="fas fa-scroll"></i>
            </div>
            <h3>Track Death Certificate</h3>
            <p class="subtitle">Enter your Application ID to check status or download</p>
        </div>

        <div class="gold-line"></div>

        <!-- Body -->
        <div class="card-body-custom">

            <form method="GET">
                <label class="field-label">Application ID</label>
                <div class="input-wrap">
                    <i class="fas fa-file-invoice input-icon"></i>
                    <input
                        type="text"
                        name="searchId"
                        class="form-control"
                        placeholder="e.g. GP-DTH-2024-001"
                        value="<%= request.getParameter("searchId") != null ? request.getParameter("searchId") : "" %>"
                        required
                    >
                </div>
                <button type="submit" class="btn-search">
                    <i class="fas fa-search"></i> Search Application
                </button>
            </form>

            <%
               // --- BACKEND LOGIC REMAINS EXACTLY THE SAME ---
               String searchId = request.getParameter("searchId");
               if(searchId != null && !searchId.trim().isEmpty()) {
                   try {
                       Class.forName("com.mysql.jdbc.Driver"); 
                       Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");
                       PreparedStatement ps = con.prepareStatement("SELECT status FROM death_applications WHERE application_number=?");
                       ps.setString(1, searchId); 
                       ResultSet rs = ps.executeQuery();
                       
                       if(rs.next()) {
                           String status = rs.getString("status");
                           boolean isApproved = status.equalsIgnoreCase("Approved");
                           
                           // UI Output logic enhanced with modern classes
                           out.println("<div class='result-box'>");
                           out.println("<p class='result-id'>Status for <strong>" + searchId + "</strong></p>");
                           
                           if(isApproved) {
                               out.println("<div class='status-badge approved'><i class='fas fa-check-circle'></i> " + status + "</div>");
                           } else {
                               out.println("<div class='status-badge pending'><i class='fas fa-clock'></i> " + status + "</div>");
                           }
                           out.println("</div>");

                           if(isApproved) {
                               out.println("<a href='certificate_death.jsp?appId="+searchId+"' target='_blank' class='btn-download'>");
                               out.println("<i class='fas fa-download'></i> View / Download Certificate</a>");
                           }
                       } else { 
                           // Error Output
                           out.println("<div class='result-box error'>");
                           out.println("<div class='error-icon'><i class='fas fa-exclamation-circle'></i></div>");
                           out.println("<div class='error-title'>Application Not Found</div>");
                           out.println("<div class='error-msg'>Please verify your Application ID and try again.</div>");
                           out.println("</div>");
                       }
                       con.close();
                   } catch(Exception e) {
                       // Optional: Print error details if needed
                       // out.println("<div class='alert alert-danger mt-3'>" + e.getMessage() + "</div>");
                   }
               }
            %>

        </div>
    </div>

    <!-- Footer note -->
    <p class="card-footer-note">
        <i class="fas fa-lock"></i> Your data is fetched securely from Gram Panchayat records
    </p>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
