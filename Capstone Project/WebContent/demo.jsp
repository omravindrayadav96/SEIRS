<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garbage Truck Live Tracker</title>

    <style>
        body { font-family: Arial, sans-serif; margin: 0; background:#f4f4f4; text-align:center; }
        header { background:#2e7d32; padding:15px; color:white; font-size:24px; }
        #map { width:100%; height:80vh; display:none; }
        #loginMessage {
            margin-top:20px; font-size:20px; font-weight:bold;
            color:#d32f2f; background:white; padding:15px; width:90%; max-width:500px;
            margin-left:auto; margin-right:auto; border-radius:10px; box-shadow:0 0 6px rgba(0,0,0,0.2);
        }
        .btn {
            background:#2e7d32; color:white; padding:12px 20px; font-size:17px;
            border:none; border-radius:8px; cursor:pointer; margin-top:10px;
        }
    </style>
</head>

<body>

<header>🚛 Garbage Truck Live Tracker</header>

<!-- Simulated login check -->
<script>
    // change this variable to false = not logged in
    var isLoggedIn = false;
</script>

<div id="loginMessage">
    ⚠ Please login to track the garbage truck<br><br>
    <button class="btn" onclick="fakeLogin()">Login Now</button>
</div>

<div id="map"></div>
<p id="status"></p>

<script>
function fakeLogin() {
    isLoggedIn = true;
    document.getElementById("loginMessage").style.display = "none";
    document.getElementById("map").style.display = "block";
    initTracking();
}

function initTracking() {
    if (!isLoggedIn) return;

    if (navigator.geolocation) {
        navigator.geolocation.watchPosition(showPosition, showError);
    } else {
        document.getElementById("status").innerText = "Your device does not support GPS.";
    }
}

function showPosition(position) {
    var lat = position.coords.latitude;
    var lon = position.coords.longitude;

    document.getElementById("status").innerText = "Live GPS Updated ✔";

    document.getElementById("map").innerHTML =
    `<iframe width="100%" height="100%"
        src="https://maps.google.com/maps?q=${lat},${lon}&z=15&output=embed">
    </iframe>`;
}

function showError(error) {
    document.getElementById("status").innerText = "GPS Denied ❌ Please enable Location.";
}
</script>

</body>
</html>
