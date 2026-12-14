<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login</title>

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

        .back-btn {
            background:#333; color:white; padding:10px; border:none;
            border-radius:8px; width:100%; font-weight:bold; margin-top:10px;
        }
    </style>
</head>
<body>

<div class="box">
    <h3 class="text-center fw-bold mb-3">Login</h3>

    <form action="LoginServlet" method="post">
        <div class="mb-3">
            <label class="form-label">Mobile Number</label>
            <input type="text" name="mobile" required class="form-control" maxlength="10" placeholder="Enter mobile number">
        </div>

        <div class="mb-3">
            <label class="form-label">Password</label>
            <input type="password" name="password" required class="form-control" placeholder="Enter password">
        </div>

        <button class="submit-btn" type="submit">Login</button>
    </form>

    <a href="register.jsp">
        <button class="back-btn">Create New Account</button>
    </a>
</div>

</body>
</html>
