<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<fmt:setLocale value="${param.lang != null ? param.lang : 'mr'}" />
<fmt:setBundle basename="lang" />

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><fmt:message key="title"/></title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">

    <style>
    
        body { font-family: 'Poppins', sans-serif; background:#f4f7f6; }

        .signin-btn {
            background:#ff9800;
            color:white !important;
            padding:8px 16px;
            border-radius:8px;
            font-weight:600;
            transition:0.3s;
        }
        .signin-btn:hover { background:#e68600; }

        .dept-card, .card-box {
            background:#fff;
            border-radius:12px;
            padding:20px;
            text-align:center;
            box-shadow:0 4px 10px rgba(0,0,0,0.12);
            transition:0.3s;
        }
        .dept-card:hover, .card-box:hover { transform:translateY(-6px); }

        .dept-card i, .card-box i {
            font-size:45px;
            color:#007b3a;
            margin-bottom:10px;
        }

        footer {
            background:#004d25;
            color:white;
            padding:15px 0;
            margin-top:40px;
        }

        #sidebar {
            position: fixed;
            top: 0;
            right: -300px;
            width: 300px;
            height: 100%;
            background:#fff;
            box-shadow:-4px 0 10px rgba(0,0,0,0.2);
            transition:0.4s;
            padding:20px;
            z-index:1000;
        }
    </style>
</head>

<body>

<!-- NAVBAR -->
<nav class="navbar navbar-expand-lg navbar-dark" style="background:#004d25;">
    <div class="container">
        <a class="navbar-brand fw-bold" href="#">🌿 <fmt:message key="title"/> </a>
        <button class="navbar-toggler" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navMenu">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item px-2"><a class="nav-link active" href="#">Home</a></li>
                <li class="nav-item px-2"><a class="nav-link" href="services.jsp">Services</a></li>
                <li class="nav-item px-2"><a class="nav-link" href="map.jsp">Live Map</a></li>
                <li class="nav-item px-2"><a class="nav-link" href="about.jsp">About</a></li>
                <li class="nav-item px-2"><a class="nav-link" href="contact.jsp">Contact</a></li>

                <!-- Languages Dropdown -->
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" data-bs-toggle="dropdown">🌐 Language</a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="?lang=en">English</a></li>
                        <li><a class="dropdown-item" href="?lang=mr">मराठी</a></li>
                        <li><a class="dropdown-item" href="?lang=hi">हिन्दी</a></li>
                    </ul>
                </li>
            </ul>

            <!-- 🔐 User Sign in / User Panel -->
            <div class="d-flex ms-3">
                <%
                    String userName = (String) session.getAttribute("username");
                    if (userName != null) {
                %>
                    <button class="signin-btn" onclick="toggleSidebar()">👤 <%= userName %></button>
                <%
                    } else {
                %>
                    <a href="signin.jsp" class="signin-btn">Sign In</a>
                <%
                    }
                %>
            </div>

            <!-- 🔐 Admin Sign in / Admin Panel (NEW BUTTON) -->
            <div class="d-flex ms-3">
                <%
                    String adminName = (String) session.getAttribute("adminName");
                    if (adminName != null) {
                %>
                    <a href="adminDashboard.jsp" class="signin-btn">🛠 Admin Panel</a>
                <%
                    } else {
                %>
                    <a href="adminsignin.jsp" class="signin-btn">Admin Sign In</a>
                <%
                    }
                %>
            </div>

        </div>
    </div>
</nav>

<!-- HERO -->
<div id="heroSlider" class="carousel slide" data-bs-ride="carousel">
    <div class="carousel-inner">
        <div class="carousel-item active">
            <img src="image/village1.jpg" class="d-block w-100" style="height:350px;object-fit:cover;">
        </div>
        <div class="carousel-item">
            <img src="image/village2.avif" class="d-block w-100" style="height:350px;object-fit:cover;">
        </div>
    </div>
</div>

<!-- NOTICE BOARD -->
<div class="container mt-4">
    <h3 class="fw-bold">📢 Notice Board</h3>
    <div class="notice-board p-3 bg-white border-left">
        🔹 स्वच्छता मोहीम 12 जानेवारी पासून सुरु  
        <br>🔹 पाणी पुरवठा वेळ 7AM - 11AM व 5PM - 9PM
    </div>
</div>

<!-- DEPARTMENTS -->
<div class="container mt-5">
    <h3 class="fw-bold mb-3">🏛 Departments</h3>
    <div class="row g-3">
        <div class="col-md-3"><div class="dept-card"><i class="fa-solid fa-building"></i> Building Department</div></div>
        <div class="col-md-3"><div class="dept-card"><i class="fa-solid fa-heart-pulse"></i> Health</div></div>
        <div class="col-md-3"><div class="dept-card"><i class="fa-solid fa-droplet"></i> Water Supply</div></div>
        <div class="col-md-3"><div class="dept-card"><i class="fa-solid fa-bolt"></i> Electricity</div></div>
    </div>
</div>

<!-- CERTIFICATES -->
<div class="container mt-5">
    <h3 class="fw-bold">📄 Government Certificates</h3>
    <div class="row g-3 mt-2">
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-id-card"></i>Birth Certificate</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-skull-crossbones"></i>Death Certificate</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-users"></i>Caste Certificate</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-file-signature"></i>Income Certificate</div></div>
    </div>
</div>

<!-- COMPLAINT -->
<div class="container mt-5">
    <h3 class="fw-bold">🛠 Complaint Categories</h3>
    <div class="row g-3 mt-2">
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-droplet"></i>Water Issue</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-bolt"></i>Electricity</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-road"></i>Road Damage</div></div>
        <div class="col-md-3"><div class="card-box"><i class="fa-solid fa-trash"></i>Garbage</div></div>
    </div>

    <div class="row g-3 mt-4">
        <div class="col-md-6"><a href="registerComplaint.jsp" class="btn btn-success w-100">Register Complaint</a></div>
        <div class="col-md-6"><a href="viewComplaints.jsp" class="btn btn-primary w-100">View Complaints</a></div>
    </div>
</div>

<!-- FOOTER -->
<footer class="text-center mt-5">© 2025 Nagar Panchayat Digital Service | All Rights Reserved</footer>

<!-- USER SIDE PANEL -->
<div id="sidebar">
    <h4>👤 <%= session.getAttribute("username") %></h4>
    <hr>
    <a href="profile.jsp" class="d-block mb-3">My Profile</a>
    <a href="registerComplaint.jsp" class="d-block mb-3">Register Complaint</a>
    <a href="viewComplaints.jsp" class="d-block mb-3">Complaints History</a>
    <a href="index.jsp" class="btn btn-warning mt-3 w-100">⬅ Back to Home</a>
    <a href="LogoutServlet" class="btn btn-danger mt-3 w-100">Logout</a>
</div>

<script>
function toggleSidebar(){
    let sb = document.getElementById("sidebar");
    sb.style.right = (sb.style.right === "0px") ? "-300px" : "0px";
}
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
