<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background:#f3f5f4; font-family:poppins; }
        .box {
            max-width:430px; margin:50px auto; background:white;
            padding:30px; border-radius:12px; box-shadow:0 4px 12px rgba(0,0,0,0.1);
        }
        .submit-btn {
            background:#007b3a; color:white; padding:10px; border:none;
            border-radius:8px; width:100%; font-weight:bold; transition:0.3s;
        }
        .submit-btn:hover { background:#005e2c; }

        .login-btn {
            background:#333; color:white; padding:10px; border:none;
            border-radius:8px; width:100%; font-weight:bold; margin-top:10px;
            transition:0.3s;
        }
        .login-btn:hover { background:#000; }
    </style>
</head>
<body>

<div class="box">
    <h3 class="text-center fw-bold mb-3">User Registration</h3>

    <form action="RegisterServlet" method="post">
        <div class="mb-3">
            <label class="form-label">Full Name</label>
            <input type="text" name="name" required class="form-control" placeholder="Enter your name">
        </div>

        <div class="mb-3">
            <label class="form-label">Mobile Number</label>
            <input type="text" name="mobile" required class="form-control" maxlength="10" placeholder="Enter mobile number">
        </div>

        <div class="mb-3">
            <label class="form-label">Password</label>
            <input type="password" name="password" required class="form-control" placeholder="Create password">
        </div>

        <button class="submit-btn" type="submit">Register</button>
    </form>

    <!-- Added login redirect button -->
    <a href="login.jsp">
        <button class="login-btn">Already Registered? Login</button>
    </a>
</div>

</body>
</html>
