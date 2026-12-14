<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userEmail == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }

    int currentTreeCount = 0;
    int maxTreeCap = 3;

    Connection con = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone", "root", "");

        PreparedStatement psCount = con.prepareStatement("SELECT COUNT(*) FROM user_trees WHERE user_email = ?");
        psCount.setString(1, userEmail);
        ResultSet rsCount = psCount.executeQuery();
        if (rsCount.next()) {
            currentTreeCount = rsCount.getInt(1);
        }

        con.close();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (con != null) con.close(); } catch(Exception ignored) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register New Plant - Gram Panchayat</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --primary-blue: #2563eb;
            --primary-dark: #1e3a8a;
            --success-green: #10b981;
            --border-color: #e5e7eb;
            --radius-lg: 20px;
        }
        body { background: #f3f4f6; font-family: 'Inter', sans-serif; color: #1f2937; }
        .topbar { background: var(--primary-dark); color: #fff; padding: 10px 0; font-size: 13px; }
        .main-header { background: #fff; border-bottom: 1px solid var(--border-color); position: sticky; top: 0; z-index: 999; }
        .card-custom { background: #fff; border-radius: var(--radius-lg); border: 1px solid var(--border-color); padding: 2rem; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
    </style>
</head>
<body>

    <!-- TOPBAR -->
    <div class="topbar">
        <div class="container d-flex justify-content-between align-items-center">
            <div><i class="fas fa-tree me-2"></i> Gram Panchayat | Green Stewardship Initiative</div>
            <div>Today: <strong><%= new SimpleDateFormat("dd MMM yyyy").format(new java.util.Date()) %></strong></div>
        </div>
    </div>

    <!-- MAIN HEADER -->
    <header class="main-header py-3">
        <div class="container d-flex justify-content-between align-items-center">
            <h5 class="mb-0 fw-bold text-primary"><i class="fas fa-seedling text-success me-2"></i>Plant Registration</h5>
            <div class="d-flex align-items-center gap-3">
                <span class="badge bg-primary px-3 py-2"><%= userName %></span>
                <a href="user_nurture_hub.jsp" class="btn btn-outline-primary btn-sm rounded-pill"><i class="fas fa-arrow-left me-1"></i> Back to Hub</a>
            </div>
        </div>
    </header>

    <div class="container my-5">
        <div class="row justify-content-center">
            <div class="col-lg-6">
                
                <div class="card-custom">
                    
                    <div class="text-center mb-4">
                        <div class="bg-success-subtle text-success p-3 rounded-circle d-inline-block mb-2">
                            <i class="fas fa-seedling fa-2x"></i>
                        </div>
                        <h4 class="fw-bold mb-1">Register New Plant</h4>
                        <p class="text-muted small">Tree Allowance: <strong><%= currentTreeCount %> / <%= maxTreeCap %> Registered</strong></p>
                    </div>

                    <!-- IF USER ALREADY HAS 3 TREES: BLOCK REGISTRATION -->
                    <% if (currentTreeCount >= maxTreeCap) { %>
                        <div class="alert alert-warning border-0 shadow-sm text-center py-4" role="alert">
                            <i class="fas fa-hand-holding-heart fa-3x text-warning mb-3"></i>
                            <h5 class="fw-bold">Maximum Limit Reached (3 Trees)</h5>
                            <p class="small text-muted mb-3">
                                To ensure high survival rates and genuine care, participants are strictly capped at 3 plants. Focus on watering and submitting weekly photos for your current plants!
                            </p>
                            <a href="user_nurture_hub.jsp" class="btn btn-primary btn-sm px-4 py-2">Return to My Trees</a>
                        </div>
                    <% } else { %>

                        <!-- REGISTRATION FORM -->
                        <form action="RegisterTreeServlet" method="post" enctype="multipart/form-data">
                            
                            <!-- Participant Info (Locked) -->
                            <div class="mb-3">
                                <label class="form-label small fw-semibold text-muted">Steward Name</label>
                                <input type="text" value="<%= userName %> (<%= userEmail %>)" readonly class="form-control bg-light text-muted small">
                            </div>

                            <!-- Species Selection -->
                            <div class="mb-3">
                                <label class="form-label small fw-bold">Select Tree / Plant Species *</label>
                                <select name="species" class="form-select" required>
                                    <option value="" disabled selected>-- Choose native species --</option>
                                    <option value="Neem Tree (कडुलिंब)">Neem Tree (कडुलिंब) - High Oxygen & Medicinal</option>
                                    <option value="Peepal Tree (पिंपळ)">Peepal Tree (पिंपळ) - 24hr Oxygen Provider</option>
                                    <option value="Banyan Tree (वड)">Banyan Tree (वड) - Heavy Canopy & Long Life</option>
                                    <option value="Mango Sapling (आंबा)">Mango Sapling (आंबा) - Fruit & Shade</option>
                                    <option value="Gulmohar (गुलमोहर)">Gulmohar (गुलमोहर) - Native Flower Tree</option>
                                    <option value="Jamun Tree (जांभूळ)">Jamun Tree (जांभूळ) - Bird Habitat & Fruit</option>
                                </select>
                            </div>

                            <!-- Planting Location -->
                            <div class="mb-3">
                                <label class="form-label small fw-bold">Planting Location *</label>
                                <input type="text" name="location" class="form-control" required placeholder="e.g., Home Garden / Ward No. 4 Roadside / Farm Border">
                            </div>

                            <!-- Initial Height -->
                            <div class="row g-2 mb-3">
                                <div class="col-6">
                                    <label class="form-label small fw-bold">Initial Height (cm) *</label>
                                    <input type="number" step="0.5" name="initialHeight" class="form-control" required placeholder="e.g., 25.0" value="25.0">
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-bold">Planting Date</label>
                                    <input type="text" value="<%= new SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>" readonly class="form-control bg-light">
                                </div>
                            </div>

                            <!-- Day 1 Baseline Photo Upload -->
                            <div class="mb-4">
                                <label class="form-label small fw-bold">Upload Day-1 Sapling Photo (Live Proof) *</label>
                                <input type="file" name="plantPhoto" accept="image/*" class="form-control" required onchange="previewSapling(event)">
                                <small class="text-muted" style="font-size: 11px;">Clear photo of the newly planted sapling with soil visible.</small>
                                <img id="previewImg" class="img-fluid rounded mt-2 d-none" style="max-height: 180px; width: 100%; object-fit: cover;">
                            </div>

                            <button type="submit" class="btn btn-success w-100 py-2 fw-semibold shadow-sm">
                                <i class="fas fa-check-circle me-1"></i> Confirm & Register Plant (<%= currentTreeCount + 1 %>/3)
                            </button>
                        </form>
                    <% } %>

                </div>

            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function previewSapling(event) {
            var reader = new FileReader();
            reader.onload = function() {
                var output = document.getElementById('previewImg');
                output.src = reader.result;
                output.classList.remove('d-none');
            };
            if(event.target.files[0]) {
                reader.readAsDataURL(event.target.files[0]);
            }
        }
    </script>
</body>
</html>