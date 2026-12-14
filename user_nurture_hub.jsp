<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userEmail == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }

    String successParam = request.getParameter("success");
    String errorParam = request.getParameter("error");
%>
<%!
    public static class TreeItem {
        public int id;
        public String species;
        public double height;
        public int logs;
        public String img;
        public Timestamp lastLogTime;
        public long daysRemaining;
        public boolean canUpload;
        public String nextUnlockDate;

        public TreeItem(int id, String species, double height, int logs, String img, Timestamp lastLogTime) {
            this.id = id;
            this.species = species;
            this.height = height;
            this.logs = logs;
            this.img = img;
            this.lastLogTime = lastLogTime;

            // ==============================================================
            // 7-DAY (1 WEEK) LOCKOUT CALCULATION LOGIC
            // ==============================================================
            if (lastLogTime != null) {
                long currentTime = System.currentTimeMillis();
                long logTime = lastLogTime.getTime();
                long diffInMillis = currentTime - logTime;
                long diffInDays = diffInMillis / (1000L * 60L * 60L * 24L);

                if (diffInDays >= 7) {
                    this.canUpload = true;
                    this.daysRemaining = 0;
                } else {
                    this.canUpload = false;
                    this.daysRemaining = 7 - diffInDays;
                }

                // Calculate exact calendar unlock date (+7 days)
                Calendar cal = Calendar.getInstance();
                cal.setTime(lastLogTime);
                cal.add(Calendar.DAY_OF_YEAR, 7);
                this.nextUnlockDate = new SimpleDateFormat("dd MMM yyyy").format(cal.getTime());
            } else {
                this.canUpload = true;
                this.daysRemaining = 0;
                this.nextUnlockDate = "Now";
            }
        }
    }
%>
<%
    boolean isProfileDone = false;
    List<TreeItem> trees = new ArrayList<TreeItem>();

    Connection con = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone?useUnicode=true&characterEncoding=UTF-8", "root", "");

        Statement st = con.createStatement();

        // 1. Ensure tables and user_email columns exist
        try { st.executeUpdate("ALTER TABLE steward_profiles ADD COLUMN user_email VARCHAR(100) AFTER user_id"); } catch (Exception ignored) {}
        try { st.executeUpdate("ALTER TABLE user_trees ADD COLUMN user_email VARCHAR(100) AFTER tree_id"); } catch (Exception ignored) {}
        try { st.executeUpdate("ALTER TABLE tree_weekly_logs ADD COLUMN user_email VARCHAR(100) AFTER tree_id"); } catch (Exception ignored) {}

        // Check if profile exists
        PreparedStatement psProfile = con.prepareStatement("SELECT * FROM steward_profiles WHERE user_email = ?");
        psProfile.setString(1, userEmail);
        ResultSet rsP = psProfile.executeQuery();
        if (rsP.next()) {
            isProfileDone = true;
        }

        // 2. Fetch citizen's trees along with the timestamp of the last weekly photo
        String treeSql = "SELECT t.tree_id, t.species, t.planted_date, " +
                         "COALESCE((SELECT height_cm FROM tree_weekly_logs WHERE tree_id = t.tree_id ORDER BY log_id DESC LIMIT 1), 25.0) AS height, " +
                         "(SELECT COUNT(*) FROM tree_weekly_logs WHERE tree_id = t.tree_id) AS total_logs, " +
                         "COALESCE((SELECT photo_path FROM tree_weekly_logs WHERE tree_id = t.tree_id ORDER BY log_id DESC LIMIT 1), 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?w=600') AS photo, " +
                         "COALESCE((SELECT MAX(logged_at) FROM tree_weekly_logs WHERE tree_id = t.tree_id), t.planted_date) AS last_log_time " +
                         "FROM user_trees t WHERE t.user_email = ?";
        PreparedStatement psT = con.prepareStatement(treeSql);
        psT.setString(1, userEmail);
        ResultSet rsT = psT.executeQuery();

        while (rsT.next()) {
            int tId = rsT.getInt("tree_id");
            String tSpecies = rsT.getString("species");
            double tHeight = rsT.getDouble("height");
            int tLogs = rsT.getInt("total_logs");
            String tPhoto = rsT.getString("photo");
            Timestamp lastTime = rsT.getTimestamp("last_log_time");

            trees.add(new TreeItem(tId, tSpecies, tHeight, tLogs, tPhoto, lastTime));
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
    <title>My Trees - Gram Panchayat</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background: #f3f4f6; font-family: sans-serif; }
        .card-custom { background: #fff; border-radius: 16px; padding: 1.8rem; border: 1px solid #e5e7eb; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        .tree-img { width: 100%; height: 210px; object-fit: cover; border-top-left-radius: 16px; border-top-right-radius: 16px; }
        .empty-trees-box { background: #fff; border-radius: 16px; border: 2px dashed #d1d5db; padding: 4rem 2rem; text-align: center; }
        .cursor-not-allowed { cursor: not-allowed !important; }
    </style>
</head>
<body>
    <nav class="navbar bg-white border-bottom px-4 py-3">
        <span class="navbar-brand fw-bold text-primary"><i class="fas fa-tree text-success me-2"></i>My Stewardship Hub</span>
        <div class="d-flex align-items-center gap-3">
            <span class="fw-semibold small"><%= userName %></span>
            <a href="all_competitions.jsp" class="btn btn-outline-primary btn-sm rounded-pill"><i class="fas fa-trophy me-1"></i> View Initiatives</a>
            <a href="logout.jsp" class="btn btn-outline-danger btn-sm rounded-pill">Logout</a>
        </div>
    </nav>

    <div class="container my-5">
    
    	<a href="all_competitions.jsp" class="back-link">
        <i class="fas fa-arrow-left"></i> Back to All competations 
    </a>

        <!-- Alerts -->
        <% if ("tree_added".equals(successParam)) { %>
            <div class="alert alert-success alert-dismissible fade show mb-4 shadow-sm" role="alert">
                <i class="fas fa-check-circle me-2"></i> <strong>Plant Registered!</strong> Your Day-1 baseline photo and initial height were saved into MySQL. Next check-in unlocks in 7 days!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } else if ("log_uploaded".equals(successParam)) { %>
            <div class="alert alert-success alert-dismissible fade show mb-4 shadow-sm" role="alert">
                <i class="fas fa-check-circle me-2"></i> <strong>Weekly Check-in Recorded!</strong> Your stewardship score has been updated. The next check-in will unlock after 7 days.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <% if ("limit_reached".equals(errorParam)) { %>
            <div class="alert alert-warning alert-dismissible fade show mb-4 shadow-sm" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i> <strong>Limit Reached:</strong> You have reached the maximum allowed limit of 3 trees. Focus on nurturing them!
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <!-- DASHBOARD HEADER -->
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h4 class="fw-bold mb-0">My Plants (<%= trees.size() %> / 3 Allowed)</h4>
                <small class="text-muted">Strict limit of 2-3 trees for maximum care and survival.</small>
            </div>
            
            <a href="register_plant.jsp" class="btn btn-success btn-sm fw-semibold shadow-sm <%= (trees.size() >= 3) ? "disabled" : "" %>">
                <i class="fas fa-plus me-1"></i> Register Plant
            </a>
        </div>

        <% if (trees.isEmpty()) { %>
            <!-- Empty State when 0 trees registered -->
            <div class="empty-trees-box shadow-sm">
                <i class="fas fa-seedling text-success fa-4x opacity-50 mb-3"></i>
                <h5 class="fw-bold text-dark">No Plants Registered Yet</h5>
                <p class="text-muted small mx-auto mb-3" style="max-width: 450px;">
                    You have not registered any trees yet. Click the button below to register your first sapling (Max 3 allowed).
                </p>
                <a href="register_plant.jsp" class="btn btn-success px-4 py-2 fw-semibold shadow-sm">
                    <i class="fas fa-plus me-1"></i> Register Your First Plant Now
                </a>
            </div>
        <% } else { %>
            <!-- Tree Cards Grid -->
            <div class="row g-4">
                <% for (TreeItem t : trees) { %>
                    <div class="col-md-6 col-lg-4">
                        <div class="card-custom p-0 overflow-hidden h-100 d-flex flex-column justify-content-between">
                            <div>
                                <img src="<%= t.img %>" class="tree-img" alt="Tree">
                                <div class="p-4">
                                    <h5 class="fw-bold mb-2">Tree #<%= t.id %> • <%= t.species %></h5>
                                    
                                    <div class="row text-center border-top border-bottom py-2 my-3 small">
                                        <div class="col-6 border-end">Height: <strong class="text-dark"><%= t.height %> cm</strong></div>
                                        <div class="col-6">Weekly Logs: <strong class="text-success"><%= t.logs %> Done</strong></div>
                                    </div>

                                    <!-- 7-DAY STATUS INDICATOR -->
                                    <% if (!t.canUpload) { %>
                                        <div class="p-2 bg-light rounded text-muted small border mb-2 text-center" style="font-size: 11px;">
                                            <i class="fas fa-lock text-secondary me-1"></i>
                                            Weekly log locked. Unlocks on <strong><%= t.nextUnlockDate %></strong> (<%= t.daysRemaining %> day(s) left)
                                        </div>
                                    <% } else { %>
                                        <div class="p-2 bg-warning-subtle text-warning-emphasis rounded small border border-warning mb-2 text-center" style="font-size: 11px;">
                                            <i class="fas fa-bell me-1"></i>
                                            <strong>Check-in Due!</strong> 7 days passed. Upload this week's photo to preserve streak.
                                        </div>
                                    <% } %>
                                </div>
                            </div>

                            <!-- BUTTON: ENABLED OR DISABLED BASED ON 7-DAY RULE -->
                            <div class="px-4 pb-4">
                                <% if (t.canUpload) { %>
                                    <button class="btn btn-primary btn-sm w-100 fw-semibold shadow-sm" data-bs-toggle="modal" data-bs-target="#uploadModal" onclick="document.getElementById('modalTreeId').value = <%= t.id %>;">
                                        <i class="fas fa-camera me-1"></i> Submit Weekly Photo (Due Now)
                                    </button>
                                <% } else { %>
                                    <button disabled class="btn btn-secondary btn-sm w-100 fw-semibold opacity-75 cursor-not-allowed">
                                        <i class="fas fa-lock me-1"></i> Check-in Available in <%= t.daysRemaining %> Days
                                    </button>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>

    </div>

    <!-- Upload Progress Modal (Only opens when 7 days have passed) -->
    <div class="modal fade" id="uploadModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold"><i class="fas fa-camera text-primary me-2"></i>Weekly Photo Check-in</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="UploadWeeklyLogServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="treeId" id="modalTreeId" value="1">
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Take/Upload Weekly Photo *</label>
                            <input type="file" name="treePhoto" accept="image/*" required class="form-control">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Current Height (cm) *</label>
                            <input type="number" step="0.5" name="treeHeight" required class="form-control" placeholder="e.g. 28.5">
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Soil Moisture Condition</label>
                            <select name="soilStatus" class="form-select">
                                <option value="Moist (Good)">Moist (Good)</option>
                                <option value="Dry (Needs Water)">Dry (Needs Water)</option>
                                <option value="Fertilized / Compost Added">Fertilized / Compost Added</option>
                            </select>
                        </div>
                        <div class="mb-2">
                            <label class="form-label small fw-semibold">Observations</label>
                            <textarea name="observations" rows="2" class="form-control" placeholder="New green leaves sprouted, trimmed side branches..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="submit" class="btn btn-success w-100 fw-semibold"><i class="fas fa-cloud-upload-alt me-1"></i> Save Weekly Check-in</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>