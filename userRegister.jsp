<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Citizen Account - Gram Panchayat Portal</title>
    
    <!-- Modern Typography -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+Devanagari:wght@400;500;600;700&family=Outfit:wght@500;600;700;800&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <!-- FontAwesome 6 -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    
    <style>
        :root {
            --primary: #059669;
            --primary-dark: #022c22;
            --primary-light: #10b981;
            --cyan-glow: #06b6d4;
            --text-dark: #0f172a;
            --text-muted: #64748b;
            --border-color: #e2e8f0;
            --card-glass: rgba(255, 255, 255, 0.92);
            --radius-xl: 24px;
            --radius-md: 12px;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Plus Jakarta Sans', 'Noto Sans Devanagari', sans-serif;
        }

        h1, h2, h3, .font-heading {
            font-family: 'Outfit', 'Noto Sans Devanagari', sans-serif;
        }

        body {
            background-color: #f8fafc;
            background-image: 
                radial-gradient(at 0% 0%, rgba(16, 185, 129, 0.15) 0px, transparent 50%),
                radial-gradient(at 100% 0%, rgba(6, 182, 212, 0.12) 0px, transparent 50%),
                radial-gradient(at 50% 100%, rgba(139, 92, 246, 0.08) 0px, transparent 50%),
                radial-gradient(#cbd5e1 0.75px, transparent 0.75px);
            background-size: 100% 100%, 100% 100%, 100% 100%, 24px 24px;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2.5rem 1rem;
            position: relative;
        }

        /* Top Bar with Language Toggle & Back Button */
        .top-nav-bar {
            position: absolute;
            top: 20px;
            left: 0;
            right: 0;
            max-width: 520px;
            margin: 0 auto;
            padding: 0 1rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            z-index: 10;
        }

        .back-home {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            color: #334155;
            text-decoration: none;
            font-size: 0.9rem;
            font-weight: 700;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(8px);
            padding: 8px 16px;
            border-radius: 30px;
            border: 1px solid var(--border-color);
            transition: all 0.25s ease;
            box-shadow: 0 4px 12px rgba(0,0,0,0.03);
        }

        .back-home:hover {
            color: var(--primary);
            border-color: var(--primary-light);
            transform: translateX(-3px);
            box-shadow: 0 6px 16px rgba(5, 150, 105, 0.15);
        }

        /* Language Toggle Pill */
        .lang-switch-box {
            display: inline-flex;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(8px);
            padding: 3px;
            border-radius: 30px;
            border: 1px solid var(--border-color);
            box-shadow: 0 4px 12px rgba(0,0,0,0.03);
        }

        .lang-btn {
            border: 0;
            background: transparent;
            color: #64748b;
            font-size: 12px;
            font-weight: 700;
            padding: 4px 14px;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.25s ease;
        }

        .lang-btn.active {
            background: var(--primary);
            color: #ffffff;
            box-shadow: 0 2px 8px rgba(5, 150, 105, 0.35);
        }

        /* Register Card */
        .register-wrapper {
            width: 100%;
            max-width: 500px;
            margin-top: 2rem;
            position: relative;
            z-index: 5;
        }

        .register-card {
            background: var(--card-glass);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            padding: 3rem 2.5rem;
            border-radius: var(--radius-xl);
            box-shadow: 0 25px 50px -12px rgba(6, 78, 59, 0.12), 0 0 0 1px rgba(255, 255, 255, 0.9);
            border: 1.5px solid rgba(226, 232, 240, 0.8);
            position: relative;
            overflow: hidden;
        }

        /* Glowing Top Line */
        .register-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #059669, #0d9488, #3b82f6);
        }

        .card-header {
            text-align: center;
            margin-bottom: 2rem;
        }

        .badge-pill-gov {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 12px;
            border-radius: 30px;
            background: #ecfdf5;
            color: #047857;
            border: 1px solid #a7f3d0;
            font-size: 0.75rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            margin-bottom: 1rem;
        }

        .icon-circle-badge {
            width: 64px;
            height: 64px;
            background: linear-gradient(135deg, #ecfdf5, #d1fae5);
            color: var(--primary);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.7rem;
            margin: 0 auto 1rem;
            border: 1.5px solid #a7f3d0;
            box-shadow: 0 10px 20px -5px rgba(5, 150, 105, 0.2);
        }

        .card-header h2 {
            color: var(--text-dark);
            font-size: 1.75rem;
            font-weight: 800;
            letter-spacing: -0.6px;
            margin-bottom: 0.4rem;
        }

        .card-header p {
            color: var(--text-muted);
            font-size: 0.95rem;
            line-height: 1.4;
        }

        /* Error Alert */
        .error-alert {
            background: #fff1f2;
            border: 1.5px solid #fecdd3;
            color: #e11d48;
            padding: 0.85rem 1.1rem;
            border-radius: var(--radius-md);
            font-size: 0.92rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            margin-bottom: 1.5rem;
            font-weight: 600;
            box-shadow: 0 4px 12px rgba(225, 29, 72, 0.08);
            animation: shake 0.3s ease-in-out;
        }

        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-4px); }
            75% { transform: translateX(4px); }
        }

        /* Form Inputs */
        .input-group-custom {
            margin-bottom: 1.25rem;
            position: relative;
        }

        .input-icon-box {
            position: absolute;
            left: 1.1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            font-size: 1.05rem;
            transition: color 0.25s ease;
            pointer-events: none;
            z-index: 2;
        }

        .input-field {
            width: 100%;
            padding: 0.95rem 1rem 0.95rem 3rem;
            border: 1.5px solid var(--border-color);
            border-radius: var(--radius-md);
            font-size: 0.95rem;
            color: var(--text-dark);
            background-color: #ffffff;
            transition: all 0.25s cubic-bezier(0.4, 0, 0.2, 1);
            outline: none;
            font-weight: 500;
        }

        .input-field::placeholder {
            color: #94a3b8;
            font-weight: 400;
        }

        .input-field:focus {
            border-color: var(--primary);
            background: #ffffff;
            box-shadow: 0 0 0 4px rgba(5, 150, 105, 0.15);
        }

        .input-field:focus ~ .input-icon-box {
            color: var(--primary);
        }

        /* Password Eye Toggle */
        .toggle-password {
            position: absolute;
            right: 1.1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #94a3b8;
            cursor: pointer;
            padding: 4px;
            font-size: 0.95rem;
            transition: color 0.2s;
        }
        .toggle-password:hover {
            color: var(--text-dark);
        }

        /* Submit Button */
        .submit-btn {
            width: 100%;
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: white;
            border: none;
            padding: 1rem;
            border-radius: var(--radius-md);
            font-size: 1.05rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 0.6rem;
            margin-top: 1rem;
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

        .submit-btn i {
            transition: transform 0.25s ease;
        }

        .submit-btn:hover i {
            transform: translateX(4px);
        }

        /* Footer Text */
        .footer-text {
            text-align: center;
            margin-top: 1.8rem;
            font-size: 0.95rem;
            color: var(--text-muted);
            font-weight: 500;
        }

        .footer-text a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 700;
            margin-left: 4px;
            transition: color 0.2s;
        }

        .footer-text a:hover {
            color: #047857;
            text-decoration: underline;
        }

        @media (max-width: 480px) {
            .register-card {
                padding: 2.2rem 1.4rem;
            }
            .card-header h2 {
                font-size: 1.5rem;
            }
        }
    </style>
</head>
<body>

    <!-- TOP NAV (Back Button & Language Switcher) -->
    <div class="top-nav-bar">
        <a href="index.jsp" class="back-home">
            <i class="fas fa-arrow-left"></i> 
            <span data-i18n="back_home">Back to Home</span>
        </a>

        <div class="lang-switch-box">
            <button type="button" class="lang-btn" data-lang="en" onclick="setLanguage('en')">EN</button>
            <button type="button" class="lang-btn" data-lang="mr" onclick="setLanguage('mr')">मराठी</button>
        </div>
    </div>

    <!-- MAIN FORM WRAPPER -->
    <div class="register-wrapper">
        <div class="register-card">
            
            <div class="card-header">
                <span class="badge-pill-gov">
                    <i class="fas fa-landmark"></i>
                    <span data-i18n="badge_gov">Citizen Portal</span>
                </span>
                
                <div class="icon-circle-badge">
                    <i class="fas fa-user-plus"></i>
                </div>
                
                <h2 data-i18n="title">Create an Account</h2>
                <p data-i18n="subtitle">Join the Gram Panchayat digital portal today</p>
            </div>
            
            <!-- Error Handling Logic (Untouched) -->
            <% if(request.getAttribute("error") != null) { %>
                <div class="error-alert">
                    <i class="fas fa-exclamation-circle"></i>
                    <span><%= request.getAttribute("error") %></span>
                </div>
            <% } %>
            
            <!-- Registration Form (Action & Input names untouched) -->
            <form action="UserRegisterServlet" method="post" id="registerForm">
                
                <!-- Full Name -->
                <div class="input-group-custom">
                    <input type="text" name="name" id="nameInput" class="input-field" placeholder="Full Name" required autocomplete="name">
                    <i class="fas fa-user input-icon-box"></i>
                </div>
                
                <!-- Email Address -->
                <div class="input-group-custom">
                    <input type="email" name="email" id="emailInput" class="input-field" placeholder="Email Address" required autocomplete="email">
                    <i class="fas fa-envelope input-icon-box"></i>
                </div>
                
                <!-- Mobile Number -->
                <div class="input-group-custom">
                    <input type="tel" name="mobile" id="mobileInput" class="input-field" placeholder="Mobile Number" pattern="[0-9]{10}" title="Please enter a valid 10-digit mobile number" required autocomplete="tel">
                    <i class="fas fa-phone input-icon-box"></i>
                </div>
                
                <!-- Password -->
                <div class="input-group-custom">
                    <input type="password" name="password" id="passwordInput" class="input-field" placeholder="Password" required>
                    <i class="fas fa-lock input-icon-box"></i>
                    <i class="far fa-eye toggle-password" onclick="togglePass('passwordInput', this)"></i>
                </div>
                
                <!-- Confirm Password -->
                <div class="input-group-custom">
                    <input type="password" name="confirmPassword" id="confirmPasswordInput" class="input-field" placeholder="Confirm Password" required>
                    <i class="fas fa-check-double input-icon-box"></i>
                    <i class="far fa-eye toggle-password" onclick="togglePass('confirmPasswordInput', this)"></i>
                </div>
                
                <!-- Submit Button -->
                <button type="submit" class="submit-btn" id="submitBtn">
                    <span data-i18n="btn_submit">Create Account</span>
                    <i class="fas fa-arrow-right"></i>
                </button>
            </form>
            
            <p class="footer-text">
                <span data-i18n="footer_prompt">Already have an account?</span> 
                <a href="userSignin.jsp" data-i18n="footer_link">Sign In</a>
            </p>
        </div>
    </div>

    <!-- ================= EMBEDDED JAVASCRIPT & MULTILINGUAL SYSTEM ================= -->
    <script>
        // --- 1. BILINGUAL DICTIONARY ---
        const i18n = {
            en: {
                back_home: "Back to Home",
                badge_gov: "Citizen Portal",
                title: "Create an Account",
                subtitle: "Join the Gram Panchayat digital portal today",
                name_ph: "Full Name",
                email_ph: "Email Address",
                mobile_ph: "10-digit Mobile Number",
                pass_ph: "Create Password",
                cpass_ph: "Confirm Password",
                btn_submit: "Create Account",
                footer_prompt: "Already have an account?",
                footer_link: "Sign In"
            },
            mr: {
                back_home: "मुख्यपृष्ठावर जा",
                badge_gov: "नागरिक पोर्टल",
                title: "नवीन खाते तयार करा",
                subtitle: "आजच ग्रामपंचायत डिजिटल पोर्टलशी जोडा",
                name_ph: "पूर्ण नाव",
                email_ph: "ईमेल पत्ता",
                mobile_ph: "१० अंकी मोबाईल नंबर",
                pass_ph: "पासवर्ड तयार करा",
                cpass_ph: "पासवर्डची पुष्टी करा",
                btn_submit: "खाते तयार करा",
                footer_prompt: "आधीच खाते आहे का?",
                footer_link: "लॉगिन करा"
            }
        };

        // --- 2. LANGUAGE ENGINE ---
        function setLanguage(lang) {
            localStorage.setItem('portal_lang', lang);

            // Update text elements
            document.querySelectorAll('[data-i18n]').forEach(el => {
                const key = el.getAttribute('data-i18n');
                if (i18n[lang] && i18n[lang][key]) {
                    el.textContent = i18n[lang][key];
                }
            });

            // Update input placeholders
            document.getElementById('nameInput').placeholder = i18n[lang].name_ph;
            document.getElementById('emailInput').placeholder = i18n[lang].email_ph;
            document.getElementById('mobileInput').placeholder = i18n[lang].mobile_ph;
            document.getElementById('passwordInput').placeholder = i18n[lang].pass_ph;
            document.getElementById('confirmPasswordInput').placeholder = i18n[lang].cpass_ph;

            // Toggle active button style
            document.querySelectorAll('.lang-btn').forEach(btn => {
                btn.classList.toggle('active', btn.getAttribute('data-lang') === lang);
            });
        }

        // --- 3. PASSWORD VISIBILITY TOGGLE ---
        function togglePass(inputId, icon) {
            const input = document.getElementById(inputId);
            if (input.type === 'password') {
                input.type = 'text';
                icon.classList.remove('fa-eye');
                icon.classList.add('fa-eye-slash');
            } else {
                input.type = 'password';
                icon.classList.remove('fa-eye-slash');
                icon.classList.add('fa-eye');
            }
        }

        // Initialize saved language
        document.addEventListener('DOMContentLoaded', () => {
            const savedLang = localStorage.getItem('portal_lang') || 'en';
            setLanguage(savedLang);
        });
    </script>
</body>
</html>