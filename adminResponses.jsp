<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%
    // Check if user is logged in
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("userLogin.jsp");
        return;
    }

    // Get the complaint ID passed from the previous page
    String complaintId = request.getParameter("complaintId");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Response - Complaint #<%= complaintId %></title>
    
    <!-- Google Fonts & FontAwesome -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">

    <style>
        :root {
            --primary: #2563eb;
            --primary-dark: #1e40af;
            --bg-light: #f8fafc;
            --text-dark: #1e293b;
            --text-muted: #64748b;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #f0f9ff 0%, #e0f2fe 100%);
            color: var(--text-dark);
            min-height: 100vh;
            padding: 2rem 1rem;
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
        }

        /* Header Styling */
        .header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 2rem;
            background: white;
            padding: 1.5rem 2rem;
            border-radius: 16px;
            box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
        }

        .header h2 {
            font-size: 1.5rem;
            color: var(--primary);
            font-weight: 700;
        }

        .back-btn {
            text-decoration: none;
            color: var(--text-muted);
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 8px;
            transition: color 0.2s;
        }

        .back-btn:hover {
            color: var(--primary);
        }

        /* Update Timeline/Cards */
        .update-card {
            background: white;
            border-radius: 16px;
            padding: 2rem;
            margin-bottom: 1.5rem;
            box-shadow: 0 10px 15px -3px rgb(0 0 0 / 0.1);
            border-left: 6px solid var(--primary);
            position: relative;
            animation: slideUp 0.4s ease-out;
        }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .update-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }

        .admin-badge {
            background: #dbeafe;
            color: var(--primary);
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
        }

        .timestamp {
            font-size: 0.85rem;
            color: var(--text-muted);
        }

        .message-content {
            font-size: 1.05rem;
            line-height: 1.6;
            margin-bottom: 1.5rem;
            color: #334155;
        }

        .admin-attachment {
            width: 100%;
            max-height: 400px;
            object-fit: cover;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.05);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            background: white;
            border-radius: 20px;
            box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
        }

        .empty-state i {
            font-size: 4rem;
            color: #cbd5e1;
            margin-bottom: 1rem;
        }

        .error-box {
            background: #fee2e2;
            color: #991b1b;
            padding: 1rem;
            border-radius: 8px;
            border: 1px solid #f87171;
        }
    </style>
</head>
<body>

<div class="container">
    
    <div class="header">
        <a href="javascript:history.back()" class="back-btn">
            <i class="fas fa-arrow-left"></i> Back to My Complaints
        </a>
        <h2>Complaint Update</h2>
        <span class="admin-badge">ID: #<%= complaintId %></span>
    </div>

    <%
        if (complaintId == null || complaintId.isEmpty()) {
            out.println("<div class='empty-state'><i class='fas fa-exclamation-triangle'></i><p>No complaint selected.</p></div>");
        } else {
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");

            try {
                Class.forName("com.mysql.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone?useSSL=false", "root", "");

                // Query to get all responses for this specific complaint
                String sql = "SELECT * FROM admin_updates WHERE complaint_id = ? ORDER BY updated_at DESC";
                ps = conn.prepareStatement(sql);
                ps.setString(1, complaintId);
                rs = ps.executeQuery();

                boolean hasUpdates = false;

                while (rs.next()) {
                    hasUpdates = true;
                    String message = rs.getString("admin_message");
                    String image = rs.getString("admin_image");
                    Timestamp date = rs.getTimestamp("updated_at");
    %>
                <div class="update-card">
                    <div class="update-header">
                        <span class="admin-badge"><i class="fas fa-user-shield"></i> Official Response</span>
                        <span class="timestamp"><i class="far fa-clock"></i> <%= sdf.format(date) %></span>
                    </div>
                    
                    <div class="message-content">
                        <%= message != null ? message.replace("\n", "<br>") : "The admin has processed your request." %>
                    </div>

                    <% if (image != null && !image.trim().isEmpty()) { %>
                        <img src="adminImages/<%= image %>" class="admin-attachment" alt="Admin Attachment" 
                             onerror="this.style.display='none';">
                    <% } %>
                </div>
    <%
                }

                if (!hasUpdates) {
    %>
                <div class="empty-state">
                    <i class="fas fa-comment-slash"></i>
                    <h3>No responses yet</h3>
                    <p style="color:var(--text-muted)">The admin is reviewing your complaint. Please check back later.</p>
                </div>
    <%
                }
            } catch (Exception e) {
    %>
                <div class="error-box">
                    <strong>Error:</strong> <%= e.getMessage() %>
                </div>
    <%
            } finally {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            }
        }
    %>

</div>

</body>
</html>