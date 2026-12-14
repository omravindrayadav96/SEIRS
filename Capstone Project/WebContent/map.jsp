<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Redirect if user not logged in
    String user = (String) session.getAttribute("username");
    if (user == null) {
        response.sendRedirect("signin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>User Live Location</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        body { margin:0; padding:0; font-family:'Poppins', sans-serif; background:#f3f3f3; }
        #map { height:90vh; width:100%; border-radius:12px; }
        .warning {
            padding:12px; text-align:center; color:white; background:red; font-weight:600; display:none;
        }
    </style>
</head>
<body>

<div id="warning" class="warning">⚠️ Location access denied! Please enable GPS and refresh.</div>

<h2 style="text-align:center; padding:15px;">🌍 Live Location Mapping</h2>

<div id="map"></div>

<script>
let map, marker;

// Initialize Google Map centered at default location
function initMap(lat=19.0760, lng=72.8777) { // Default Mumbai coords
    const userLocation = { lat: lat, lng: lng };
    map = new google.maps.Map(document.getElementById("map"), {
        zoom: 15,
        center: userLocation
    });

    marker = new google.maps.Marker({
        position: userLocation,
        map: map,
        title: "Your Current Location"
    });
}

// Request user's current position
function getLocation() {
    if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
            function(position) {
                const lat = position.coords.latitude;
                const lng = position.coords.longitude;
                initMap(lat, lng);
            },
            function(error) {
                console.log("Error getting location:", error);
                document.getElementById("warning").style.display = "block";
                initMap(); // Show default map
            },
            { enableHighAccuracy: true, timeout: 10000, maximumAge: 0 }
        );
    } else {
        alert("Geolocation is not supported by your browser.");
        initMap(); // Show default map
    }
}

getLocation();
</script>

<!-- Load Google Maps JS correctly -->
<script async defer
    src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY&callback=initMap">
</script>

</body>
</html>
