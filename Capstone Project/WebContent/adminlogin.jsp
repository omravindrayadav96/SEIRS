<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Login</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <style>
        body {
            background: #f5f5f5;
            font-family: 'Poppins', sans-serif;
        }
        .login-box {
            width: 380px;
            margin: 80px auto;
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        .btn-login {
            background:#008140;
            color:white;
            font-weight:600;
        }
        .btn-login:hover {
            background:#006d34;
        }
    </style>
</head>

<body>

<div class="login-box">
    <h3 class="text-center mb-3">Admin Login</h3>

    <!-- IMPORTANT: servlet correct action -->
    <form action="AdminLoginServlet" method="post">

        <label class="mt-2">Village Name</label>
        <input type="text" name="village" class="form-control" placeholder="Enter Village Name" required>

        <label class="mt-3">Password</label>
        <input type="password" name="password" class="form-control" placeholder="Enter Password" required>

        <button class="btn btn-login w-100 mt-4">Login</button>
    </form>

    <% if(request.getParameter("error") != null) { %>
        <div class="alert alert-danger text-center mt-3">
            Invalid Login Details!
        </div>
    <% } %>

</div>

</body>
</html>
