<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // If admin already logged in → go to dashboard button
    String adminName = (String) session.getAttribute("adminName");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Sign In</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background:#f5f5f5;
            font-family: 'Poppins', sans-serif;
        }
        .login-box {
            width: 380px;
            margin:80px auto;
            background:white;
            padding:25px;
            border-radius:12px;
            box-shadow:0 4px 12px rgba(0,0,0,0.1);
        }
        .btn-login {
            background:#008140;
            color:white;
            font-weight:600;
        }
        .btn-login:hover {
            background:#006d34;
        }
        .btn-other {
            background:#0d6efd;
            color:white;
            font-weight:600;
        }
        .btn-other:hover {
            background:#084dbf;
        }
    </style>
</head>
<body>

<div class="login-box">
    <h3 class="text-center mb-3">Admin Sign In</h3>

    <% if (adminName != null) { %>

        <div class="alert alert-success text-center">
            You are already logged in as <b><%= adminName %></b>
        </div>
        <a href="adminDashboard.jsp" class="btn btn-primary w-100 mt-3">Go to Dashboard</a>
        <a href="AdminLogoutServlet" class="btn btn-danger w-100 mt-3">Logout</a>

    <% } else { %>

        <form action="AdminSigninServlet" method="post">

            <label class="mt-2">Village Name</label>
            <input type="text" name="village" class="form-control" placeholder="Enter Village Name" required>

            <label class="mt-3">Password</label>
            <input type="password" name="password" class="form-control" placeholder="Enter Password" required>

            <button class="btn btn-login w-100 mt-4">Sign In</button>

        </form>

        <!-- ⭐ NEW LOGIN PAGE BUTTON ⭐ -->
        <a href="adminlogin.jsp" class="btn btn-other w-100 mt-3">Go to Login Page</a>

        <% if (request.getParameter("error") != null) { %>
            <div class="alert alert-danger mt-3 text-center">
                Invalid login details!
            </div>
        <% } %>

    <% } %>

</div>

</body>
</html>
