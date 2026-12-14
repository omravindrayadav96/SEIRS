<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // --- AUTHENTICATION LOGIC (UNCHANGED) ---
    if (session.getAttribute("userEmail") == null) {
        response.sendRedirect("userLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Report Village Issue - Gram Panchayat Portal</title>

    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800;900&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
    <!-- Leaflet CSS & JS (UNCHANGED) -->
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

    <style>
        :root {
            --primary: #059669;
            --primary-dark: #022c22;
            --primary-light: #10b981;
            --cyan-glow: #06b6d4;
            --blue-accent: #2563eb;
            --amber-accent: #f59e0b;
            --rose-accent: #e11d48;
            
            --bg-base: #f8fafc;
            --card-glass: rgba(255, 255, 255, 0.92);
            --border-color: #e2e8f0;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            
            --radius-xl: 24px;
            --radius-lg: 18px;
            --radius-md: 12px;
            --shadow-float: 0 20px 40px -15px rgba(6, 78, 59, 0.12);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Plus Jakarta Sans', 'Noto Sans Devanagari', sans-serif;
        }

        h1, h2, h3, h4, .font-heading {
            font-family: 'Outfit', 'Noto Sans Devanagari', sans-serif;
        }

        body {
            background-color: var(--bg-base);
            background-image: 
                radial-gradient(at 0% 0%, rgba(16, 185, 129, 0.12) 0px, transparent 50%),
                radial-gradient(at 100% 0%, rgba(6, 182, 212, 0.12) 0px, transparent 50%),
                radial-gradient(at 50% 100%, rgba(139, 92, 246, 0.08) 0px, transparent 50%),
                radial-gradient(#cbd5e1 0.75px, transparent 0.75px);
            background-size: 100% 100%, 100% 100%, 100% 100%, 24px 24px;
            color: var(--text-dark);
            min-height: 100vh;
            padding-top: 50px;
            display: flex;
            justify-content: center;
        }

        /* --- GLOWING TOP STATUS BAR --- */
        .topbar {
            background: linear-gradient(90deg, #022c22 0%, #064e3b 40%, #0f766e 70%, #1e1b4b 100%);
            color: #d1fae5;
            padding: 8px 0;
            font-size: 13px;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            z-index: 1002;
            border-bottom: 1px solid rgba(255, 255, 255, 0.12);
        }
        .topbar-container {
            max-width: 1440px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .status-pulse {
            width: 8px;
            height: 8px;
            background: #34d399;
            border-radius: 50%;
            display: inline-block;
            margin-right: 8px;
            box-shadow: 0 0 10px #34d399;
            animation: pulseGlow 2s infinite;
        }
        @keyframes pulseGlow {
            0%, 100% { transform: scale(1); opacity: 1; }
            50% { transform: scale(1.4); opacity: 0.6; }
        }

        /* Language Toggle */
        .lang-switch-box {
            display: inline-flex;
            background: rgba(255, 255, 255, 0.12);
            padding: 3px;
            border-radius: 30px;
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .lang-btn {
            border: 0;
            background: transparent;
            color: #ecfdf5;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 12px;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.25s ease;
        }
        .lang-btn.active {
            background: #ffffff;
            color: var(--primary-dark);
            box-shadow: 0 2px 6px rgba(0,0,0,0.2);
        }

        /* Main Container */
        .main-container {
            max-width: 920px;
            width: 100%;
            margin: 2.2rem auto 4rem;
            padding: 0 1.5rem;
        }

        /* Back Navigation */
        .back-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 18px;
            background: #ffffff;
            color: var(--text-dark);
            text-decoration: none;
            border-radius: 50px;
            font-weight: 700;
            font-size: 0.88rem;
            border: 1.5px solid var(--border-color);
            box-shadow: 0 4px 12px rgba(0,0,0,0.02);
            transition: all 0.25s ease;
            margin-bottom: 1.5rem;
        }
        .back-link:hover {
            background: #ecfdf5;
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateX(-3px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.15);
        }

        /* Glassmorphic Report Card */
        .report-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            border-radius: var(--radius-xl);
            box-shadow: var(--shadow-float);
            padding: 3rem 2.8rem;
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            position: relative;
            overflow: hidden;
        }
        .report-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #059669, #0d9488, #3b82f6);
        }

        /* Header Section */
        .header-section {
            display: flex;
            align-items: center;
            gap: 1.2rem;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 1.5px dashed var(--border-color);
        }
        .header-icon {
            width: 58px;
            height: 58px;
            background: linear-gradient(135deg, #ecfdf5, #d1fae5);
            color: var(--primary);
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.6rem;
            border: 1.5px solid #a7f3d0;
            box-shadow: 0 8px 18px -4px rgba(5, 150, 105, 0.25);
        }
        .header-text h2 {
            font-size: 1.8rem;
            font-weight: 800;
            color: var(--text-dark);
            margin: 0 0 4px;
            letter-spacing: -0.5px;
        }
        .user-info {
            font-size: 0.88rem;
            color: var(--text-muted);
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .user-email-chip {
            background: #eff6ff;
            color: var(--blue-accent);
            padding: 2px 10px;
            border-radius: 20px;
            font-weight: 700;
            font-size: 0.82rem;
            border: 1px solid #bfdbfe;
        }

        /* Location Detect Button */
        .detect-btn {
            background: linear-gradient(135deg, #ecfdf5 0%, #d1fae5 100%);
            color: #047857;
            border: 1.5px solid #a7f3d0;
            padding: 12px 22px;
            border-radius: 50px;
            font-size: 0.92rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.25s ease;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 1.5rem;
            box-shadow: 0 4px 12px rgba(5, 150, 105, 0.1);
        }
        .detect-btn:hover {
            background: var(--primary);
            color: #ffffff;
            border-color: var(--primary);
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(5, 150, 105, 0.3);
        }

        /* Leaflet Map */
        #map {
            height: 380px;
            border-radius: var(--radius-lg);
            margin-bottom: 2rem;
            border: 1.5px solid var(--border-color);
            box-shadow: 0 6px 16px rgba(0,0,0,0.03);
            z-index: 1;
        }

        /* Form Controls */
        .form-group {
            margin-bottom: 1.8rem;
        }
        .form-label-custom {
            display: flex;
            align-items: center;
            gap: 6px;
            font-weight: 800;
            font-size: 0.85rem;
            color: var(--text-dark);
            text-transform: uppercase;
            letter-spacing: 0.6px;
            margin-bottom: 8px;
        }
        .form-label-custom i {
            color: var(--primary);
        }

        .textarea-custom {
            width: 100%;
            padding: 14px 18px;
            border: 1.5px solid var(--border-color);
            border-radius: var(--radius-md);
            font-size: 0.95rem;
            color: var(--text-dark);
            background: #ffffff;
            transition: all 0.25s ease;
            outline: none;
            font-weight: 500;
            line-height: 1.5;
        }
        .textarea-custom:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 4px rgba(5, 150, 105, 0.15);
        }
        .textarea-custom#address {
            background: #f8fafc;
            color: #475569;
            cursor: not-allowed;
            resize: none;
            font-weight: 600;
        }

        /* File Upload */
        .file-upload-box {
            position: relative;
            background: #ffffff;
            border: 2px dashed #cbd5e1;
            border-radius: var(--radius-md);
            padding: 1.8rem 1.2rem;
            text-align: center;
            cursor: pointer;
            transition: all 0.25s ease;
        }
        .file-upload-box:hover {
            border-color: var(--primary);
            background: #f0fdf4;
        }
        .file-upload-box input[type="file"] {
            position: absolute;
            inset: 0;
            opacity: 0;
            cursor: pointer;
            width: 100%;
            height: 100%;
        }
        .upload-icon {
            font-size: 2rem;
            color: var(--primary);
            margin-bottom: 6px;
        }

        .small-hint {
            font-size: 0.78rem;
            color: var(--text-muted);
            margin-top: 6px;
            display: flex;
            align-items: center;
            gap: 6px;
            font-weight: 500;
        }

        #previewImg {
            max-width: 260px;
            width: 100%;
            margin-top: 1.2rem;
            border-radius: var(--radius-md);
            display: none;
            box-shadow: 0 6px 18px rgba(0,0,0,0.08);
            border: 2px solid var(--border-color);
        }

        /* Submit Button */
        .submit-btn {
            width: 100%;
            padding: 1.1rem;
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: white;
            border: none;
            border-radius: 50px;
            font-size: 1.05rem;
            font-weight: 800;
            cursor: pointer;
            margin-top: 1rem;
            transition: all 0.25s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            box-shadow: 0 8px 20px rgba(5, 150, 105, 0.3);
        }
        .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 25px rgba(5, 150, 105, 0.4);
            background: linear-gradient(135deg, #047857 0%, #0f766e 100%);
        }
        .submit-btn:active {
            transform: translateY(0);
        }

        @media (max-width: 768px) {
            .report-card { padding: 2rem 1.4rem; }
            #map { height: 300px; }
            .header-section { flex-direction: column; align-items: flex-start; }
        }
    </style>
</head>
<body>

    <!-- GLOWING TOPBAR -->
    <div class="topbar">
        <div class="topbar-container">
            <div class="d-flex align-items-center">
                <span class="status-pulse"></span>
                <i class="fas fa-bullhorn me-2 text-warning"></i>
                <span data-i18n="top_motto">Department of Village Sanitation & Greenery - Civic Grievance Redressal</span>
            </div>
            
            <div class="d-flex align-items-center gap-3">
                <div class="d-none d-sm-flex align-items-center gap-2 small text-light">
                    <i class="far fa-clock" style="color: #34d399;"></i>
                    <span id="liveClock">--:--:--</span>
                </div>

                <div class="lang-switch-box" role="group">
                    <button type="button" class="lang-btn" data-lang="en" onclick="setLanguage('en')">EN</button>
                    <button type="button" class="lang-btn" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
                </div>
            </div>
        </div>
    </div>

    <div class="main-container">
        
        <!-- Back Navigation -->
        <a href="index.jsp" class="back-link">
            <i class="fas fa-arrow-left"></i> <span data-i18n="back_dashboard">Back to Dashboard</span>
        </a>

        <div class="report-card">
            
            <!-- Header Section -->
            <div class="header-section">
                <div class="header-icon">
                    <i class="fas fa-bullhorn"></i>
                </div>
                <div class="header-text">
                    <h2 data-i18n="page_title">Report Civic Issue</h2>
                    <div class="user-info">
                        <span data-i18n="reporting_as">Reporting as:</span> 
                        <span class="user-email-chip"><%= session.getAttribute("userEmail") %></span>
                    </div>
                </div>
            </div>

            <!-- UNCHANGED LOCATION TRIGGER BUTTON -->
            <button type="button" class="detect-btn" onclick="getLocation()">
                <i class="fas fa-map-marker-alt"></i> <span data-i18n="btn_detect">Detect My Current Location</span>
            </button>

            <!-- Map Container (UNCHANGED ID) -->
            <div id="map"></div>

            <!-- UNCHANGED FORM ACTION & HIDDEN INPUTS -->
            <form action="<%= request.getContextPath() %>/ComplaintServlet" method="post" enctype="multipart/form-data">

                <!-- Hidden Location Coordinates Data (UNCHANGED) -->
                <input type="hidden" id="lat" name="latitude">
                <input type="hidden" id="lng" name="longitude">
                <input type="hidden" name="userEmail" value="<%= session.getAttribute("userEmail") %>">

                <div class="form-group">
                    <label for="address" class="form-label-custom">
                        <i class="fas fa-location-dot"></i> <span data-i18n="lbl_address">Detected Address Details</span>
                    </label>
                    <textarea id="address" name="address" rows="2" class="textarea-custom" readonly required placeholder="Click 'Detect My Current Location' to fetch address..."></textarea>
                    <div class="small-hint">
                        <i class="fas fa-info-circle text-primary"></i> <span data-i18n="hint_address">This address is automatically generated based on map coordinates.</span>
                    </div>
                </div>

                <div class="form-group">
                    <label for="description" class="form-label-custom">
                        <i class="fas fa-align-left"></i> <span data-i18n="lbl_description">Detailed Description of the Issue</span>
                    </label>
                    <textarea id="descriptionInput" name="description" rows="5" class="textarea-custom" required placeholder="E.g., Broken street light, overflowing garbage bin, damaged road, drainage blockage..."></textarea>
                </div>

                <div class="form-group">
                    <label class="form-label-custom">
                        <i class="fas fa-camera"></i> <span data-i18n="lbl_photo">Upload Supporting Photo</span> <span style="color: #ef4444;">*</span>
                    </label>
                    
                    <div class="file-upload-box">
                        <div class="upload-icon"><i class="fas fa-cloud-arrow-up"></i></div>
                        <div class="fw-bold small text-dark" data-i18n="upload_prompt">Click or drag image to attach evidence</div>
                        <div class="small-hint justify-content-center" data-i18n="upload_formats">PNG, JPG, or JPEG format supported</div>
                        <!-- UNCHANGED FILE INPUT -->
                        <input type="file" name="photo" accept="image/*" required onchange="previewImage(event)">
                    </div>

                    <img id="previewImg" alt="Selected issue preview">
                </div>

                <!-- UNCHANGED SUBMIT BUTTON -->
                <button type="submit" class="submit-btn">
                    <i class="fas fa-paper-plane"></i> <span data-i18n="btn_submit">Submit Official Complaint</span>
                </button>
            </form>
        </div>
    </div>

    <!-- ================= 100% UNTOUCHED JAVASCRIPT & LEAFLET LOGIC ================= -->
    <script>
    let map, marker;

    function initMap() {
        map = L.map('map').setView([18.59, 73.82], 12);
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            maxZoom: 19,
            attribution: '© OpenStreetMap'
        }).addTo(map);
    }

    function getLocation() {
        if (!navigator.geolocation) {
            alert("Geolocation not supported.");
            return;
        }

        navigator.geolocation.getCurrentPosition(showPosition, showError);
    }

    function showPosition(position) {
        const lat = position.coords.latitude.toFixed(6);
        const lng = position.coords.longitude.toFixed(6);

        document.getElementById("lat").value = lat;
        document.getElementById("lng").value = lng;

        map.setView([lat, lng], 16);

        if (marker) map.removeLayer(marker);
        marker = L.marker([lat, lng]).addTo(map)
            .bindPopup("Current location").openPopup();

        fetch(`https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${lat}&longitude=${lng}&localityLanguage=en`)
            .then(r => r.json())
            .then(data => {
                let parts = [];
                if (data.locality) parts.push(data.locality);
                if (data.city) parts.push(data.city);
                if (data.principalSubdivision) parts.push(data.principalSubdivision);
                if (data.countryName) parts.push(data.countryName);

                document.getElementById("address").value =
                    parts.length ? parts.join(", ") : `Lat: ${lat}, Lng: ${lng}`;
            });
    }

    function showError(error) {
        alert("Unable to get location.");
    }

    function previewImage(e) {
        const preview = document.getElementById("previewImg");
        const file = e.target.files[0];
        preview.style.display = file ? "block" : "none";
        if (file) preview.src = URL.createObjectURL(file);
    }

    window.addEventListener('load', initMap);

    // --- REAL-TIME LIVE CLOCK ---
    function updateClock() {
        const now = new Date();
        const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
        const clockEl = document.getElementById('liveClock');
        if (clockEl) clockEl.textContent = timeStr;
    }
    setInterval(updateClock, 1000);
    updateClock();

    // --- BILINGUAL DICTIONARY (ENGLISH & MARATHI) ---
    const i18n = {
        en: {
            top_motto: "Department of Village Sanitation & Greenery - Civic Grievance Redressal",
            page_title: "Report Civic Issue",
            reporting_as: "Reporting as:",
            back_dashboard: "Back to Dashboard",
            btn_detect: "Detect My Current Location",
            lbl_address: "Detected Address Details",
            ph_address: "Click 'Detect My Current Location' to fetch address...",
            hint_address: "This address is automatically generated based on map coordinates.",
            lbl_description: "Detailed Description of the Issue",
            ph_description: "E.g., Broken street light, overflowing garbage bin, damaged road, drainage blockage...",
            lbl_photo: "Upload Supporting Photo",
            upload_prompt: "Click or drag image to attach evidence",
            upload_formats: "PNG, JPG, or JPEG format supported",
            btn_submit: "Submit Official Complaint"
        },
        mr: {
            top_motto: "ग्राम स्वच्छता व हरित अभियान - नागरी तक्रार निवारण कक्ष",
            page_title: "नागरी समस्या नोंदवा",
            reporting_as: "नोंदणीकर्ता:",
            back_dashboard: "डॅशबोर्डवर परत जा",
            btn_detect: "माझे सध्याचे ठिकाण शोधा",
            lbl_address: "शोधलेला पत्ता",
            ph_address: "पत्ता मिळवण्यासाठी 'माझे सध्याचे ठिकाण शोधा' वर क्लिक करा...",
            hint_address: "हा पत्ता नकाशावरील निर्देशांकांवरून स्वयंचलितपणे तयार केला जातो.",
            lbl_description: "समस्येचे सविस्तर वर्णन",
            ph_description: "उदा. बंद पथदिवे, कचऱ्याची कुंडी भरून वाहणे, रस्त्याची दुर्दशा, गटार तुंबणे...",
            lbl_photo: "समस्येचा फोटो अपलोड करा",
            upload_prompt: "फोटो जोडण्यासाठी येथे क्लिक करा किंवा ड्रॅग करा",
            upload_formats: "PNG, JPG किंवा JPEG फॉरमॅट समर्थित",
            btn_submit: "तक्रार दाखल करा"
        }
    };

    function setLanguage(lang) {
        localStorage.setItem('portal_lang', lang);

        document.querySelectorAll('[data-i18n]').forEach(el => {
            const key = el.getAttribute('data-i18n');
            if (i18n[lang] && i18n[lang][key]) {
                el.textContent = i18n[lang][key];
            }
        });

        const addr = document.getElementById('address');
        if (addr && (!addr.value || addr.value.startsWith("Click") || addr.value.startsWith("पत्ता मिळवण्यासाठी"))) {
            addr.placeholder = i18n[lang].ph_address;
        }

        const desc = document.getElementById('descriptionInput');
        if (desc) desc.placeholder = i18n[lang].ph_description;

        document.querySelectorAll('.lang-btn').forEach(btn => {
            btn.classList.toggle('active', btn.getAttribute('data-lang') === lang);
        });
    }

    document.addEventListener('DOMContentLoaded', () => {
        const savedLang = localStorage.getItem('portal_lang') || 'en';
        setLanguage(savedLang);
    });
    </script>
</body>
</html>