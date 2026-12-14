<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String adminName = (String) session.getAttribute("adminName");

    // If admin not logged in → redirect to login
    if (adminName == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <style>
        body {
            font-family: 'Poppins', sans-serif;
            background: #f4f4f4;
        }
        .sidebar {
            width: 230px;
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            background: #008140;
            color: white;
            padding-top: 20px;
            box-shadow: 2px 0 6px rgba(0,0,0,0.1);
        }
        .sidebar h4 {
            text-align: center;
            font-weight: bold;
            margin-bottom: 30px;
        }
        .sidebar a {
            color: white;
            padding: 12px 20px;
            display: block;
            text-decoration: none;
            margin-bottom: 8px;
            border-radius: 5px;
        }
        .sidebar a:hover {
            background: rgba(255,255,255,0.2);
        }
        .content {
            margin-left: 240px;
            padding: 25px;
        }
        .card-box {
            padding: 20px;
            border-radius: 12px;
            background: white;
            box-shadow: 0 3px 6px rgba(0,0,0,0.1);
        }
        .logout-btn {
            background:#d9534f;
            color:white;
            margin-top: 20px;
        }
        .logout-btn:hover {
            background:#b52b27;
        }
    </style>
</head>

<body>

<!-- SIDEBAR -->
<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp">🏠 Dashboard</a>
    <a href="#">📌 Manage Users</a>
    <a href="#">🗂 Add Village Data</a>
    <a href="#">📊 Reports</a>
    <a href="#">⚙ Settings</a>
    <a href="AdminLogoutServlet" class="logout-btn btn w-75 mx-auto">Logout</a>
</div>

<!-- MAIN CONTENT -->
<div class="content">

    <h2>Welcome, <%= adminName %> 👋</h2>
    <p class="text-muted">Here is your dashboard overview.</p>

    <div class="row mt-4">

        <div class="col-md-4">
            <div class="card-box">
                <h5>Total Users</h5>
                <h3>128</h3>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card-box">
                <h5>Village Reports</h5>
                <h3>42</h3>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card-box">
                <h5>Pending Requests</h5>
                <h3>7</h3>
            </div>
        </div>

    </div>

</div>

</body>
</html>
