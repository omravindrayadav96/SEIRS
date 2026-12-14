<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%
    request.setCharacterEncoding("UTF-8");
    response.setCharacterEncoding("UTF-8");

    String userName = (String) session.getAttribute("userName");
    if (userName == null) userName = (String) session.getAttribute("adminName");
    if (userName == null) userName = "User";

    String currentRole = (session.getAttribute("adminId") != null) ? "ADMIN" : 
                         (session.getAttribute("userId") != null) ? "USER" : null;

    if (currentRole == null) {
        response.sendRedirect("roleSelection.jsp");
        return;
    }

    // Read comp_id if present
    String compIdParam = request.getParameter("comp_id");
    int compId = 0;
    if (compIdParam != null && !compIdParam.trim().isEmpty()) {
        try {
            compId = Integer.parseInt(compIdParam.trim());
        } catch (Exception ex) {
            compId = 0;
        }
    }

    // Competition Info from DB
    String compTitle = "";
    String compCategory = "";
    String compLevel = "";
    String awardTitle = "";
    String frequency = "";
    int durationMonths = 1;
%>
<%!
    // Competition Dropdown Item
    public static class CompOption {
        public int id;
        public String title;
        public CompOption(int id, String title) {
            this.id = id;
            this.title = title;
        }
    }

    // Participant Score Class
    public static class ParticipantScore {
        public String name;
        public String email;
        public int totalLogs;
        public int score;
        public String enrolledDate;
        public String status;

        public ParticipantScore(String name, String email, int totalLogs, int score, String enrolledDate, String status) {
            this.name = name;
            this.email = email;
            this.totalLogs = totalLogs;
            this.score = score;
            this.enrolledDate = enrolledDate;
            this.status = status;
        }
    }
%>
<%
    List<CompOption> allCompOptions = new ArrayList<CompOption>();
    List<ParticipantScore> leaderboard = new ArrayList<ParticipantScore>();
    String dbError = null;

    Connection con = null;
    try {
        Class.forName("com.mysql.jdbc.Driver");
        con = DriverManager.getConnection("jdbc:mysql://localhost:3306/capstone?useUnicode=true&characterEncoding=UTF-8", "root", "");

        // 1. Fetch all competitions for dropdown
        Statement stList = con.createStatement();
        ResultSet rsList = stList.executeQuery("SELECT comp_id, title FROM smart_competitions ORDER BY comp_id DESC");
        while (rsList.next()) {
            allCompOptions.add(new CompOption(rsList.getInt("comp_id"), rsList.getString("title")));
        }

        // 2. If no comp_id was passed, automatically pick the latest competition from DB
        if (compId <= 0 && !allCompOptions.isEmpty()) {
            compId = allCompOptions.get(0).id;
        }

        // 3. Fetch details for the selected competition
        if (compId > 0) {
            PreparedStatement psComp = con.prepareStatement("SELECT * FROM smart_competitions WHERE comp_id = ?");
            psComp.setInt(1, compId);
            ResultSet rsComp = psComp.executeQuery();
            if (rsComp.next()) {
                compTitle = rsComp.getString("title");
                compCategory = rsComp.getString("category");
                compLevel = rsComp.getString("comp_level");
                awardTitle = rsComp.getString("award_title");
                frequency = rsComp.getString("submission_frequency");
                durationMonths = rsComp.getInt("duration_months");
            }

            // 4. Fetch Enrolled Citizens and calculate REAL logs from Database
            String query = "SELECT e.user_email, " +
                           "COALESCE((SELECT name FROM users WHERE email = e.user_email), e.user_email) AS citizen_name, " +
                           "e.enrolled_at, " +
                           "((SELECT COUNT(*) FROM citizen_activity_logs WHERE comp_id = e.comp_id AND user_email = e.user_email) + " +
                           " (SELECT COUNT(*) FROM tree_weekly_logs WHERE user_email = e.user_email)) AS total_logs " +
                           "FROM competition_enrollments e " +
                           "WHERE e.comp_id = ? " +
                           "GROUP BY e.user_email, e.enrolled_at";

            PreparedStatement psRanks = con.prepareStatement(query);
            psRanks.setInt(1, compId);
            ResultSet rsRanks = psRanks.executeQuery();

            SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");

            while (rsRanks.next()) {
                String cName = rsRanks.getString("citizen_name");
                String cEmail = rsRanks.getString("user_email");
                int logs = rsRanks.getInt("total_logs");
                String enrollDate = sdf.format(rsRanks.getTimestamp("enrolled_at"));

                // Score = (Logs * 25) + (Streak Bonus) - (Missed Penalty)
                int basePoints = logs * 25;
                int streakBonus = (logs >= 4) ? 30 : 0;
                int missedPenalty = (logs == 0) ? 20 : 0;
                int finalScore = Math.max(0, basePoints + streakBonus - missedPenalty);

                String status = (logs >= 3) ? "Active & Consistent" : (logs > 0) ? "In Progress" : "Pending Check-in";

                leaderboard.add(new ParticipantScore(cName, cEmail, logs, finalScore, enrollDate, status));
            }

            // Sort descending by calculated score (Java 7 compatible)
            Collections.sort(leaderboard, new Comparator<ParticipantScore>() {
                @Override
                public int compare(ParticipantScore p1, ParticipantScore p2) {
                    if (p2.score > p1.score) return 1;
                    if (p2.score < p1.score) return -1;
                    return 0;
                }
            });
        }

        con.close();

    } catch (Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    } finally {
        try { if (con != null) con.close(); } catch(Exception ignored) {}
    }

    ParticipantScore currentWinner = (!leaderboard.isEmpty() && leaderboard.get(0).score > 0) ? leaderboard.get(0) : null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Competition Leaderboard - Gram Panchayat</title>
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
        .card-custom { background: #fff; border-radius: var(--radius-lg); border: 1px solid var(--border-color); padding: 1.8rem; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05); }
        .winner-banner { background: linear-gradient(135deg, #059669 0%, #10b981 100%); color: white; border-radius: var(--radius-lg); padding: 2rem; }
    </style>
</head>
<body>

    <!-- TOPBAR -->
    <div class="topbar">
        <div class="container d-flex justify-content-between align-items-center">
            <div><i class="fas fa-landmark me-2"></i> Gram Panchayat | Competition Leaderboard & Score Engine</div>
            <div>Today: <strong><%= new SimpleDateFormat("dd MMM yyyy").format(new java.util.Date()) %></strong></div>
        </div>
    </div>

    <!-- MAIN HEADER -->
    <header class="main-header py-3">
        <div class="container d-flex justify-content-between align-items-center">
            <div class="d-flex align-items-center gap-2">
                <i class="fas fa-trophy text-warning fs-3"></i>
                <div>
                    <h5 class="mb-0 fw-bold text-primary">Live Competition Leaderboard</h5>
                    <small class="text-muted text-uppercase" style="font-size: 11px;">Algorithm Evaluated Scores</small>
                </div>
            </div>
            <div class="d-flex align-items-center gap-3">
                <span class="badge bg-primary px-3 py-2"><%= userName %> (<%= currentRole %>)</span>
                <a href="all_competitions.jsp" class="btn btn-outline-primary btn-sm rounded-pill"><i class="fas fa-arrow-left me-1"></i> All Initiatives</a>
                <a href="logout.jsp" class="btn btn-outline-danger btn-sm rounded-pill">Logout</a>
            </div>
        </div>
    </header>

    <div class="container my-5">

        <% if (allCompOptions.isEmpty()) { %>
            <!-- Case when database has no competitions at all -->
            <div class="card-custom text-center py-5">
                <i class="fas fa-folder-open text-muted fa-4x opacity-50 mb-3"></i>
                <h4 class="fw-bold">No Competitions Found in Database</h4>
                <p class="text-muted small">Please create a competition first to view its leaderboard.</p>
                <a href="admin_competition.jsp" class="btn btn-primary btn-sm px-4 py-2 mt-2">Create Competition</a>
            </div>
        <% } else { %>

            <!-- COMPETITION SELECTOR & HEADER INFO -->
            <div class="card-custom mb-4">
                <div class="d-flex flex-wrap justify-content-between align-items-center mb-3 pb-3 border-bottom">
                    <div>
                        <label class="form-label small fw-bold text-muted text-uppercase mb-1">Select Competition to View Leaderboard:</label>
                        <select class="form-select bg-light fw-bold text-primary" onchange="location.href='competition_leaderboard.jsp?comp_id=' + this.value">
                            <% for (CompOption opt : allCompOptions) { %>
                                <option value="<%= opt.id %>" <%= (opt.id == compId) ? "selected" : "" %>>
                                    <%= opt.title %>
                                </option>
                            <% } %>
                        </select>
                    </div>
                    <div class="text-end mt-2 mt-md-0">
                        <span class="text-muted small d-block">Submission Requirement</span>
                        <strong class="text-success"><i class="fas fa-calendar-check me-1"></i> <%= frequency %></strong>
                    </div>
                </div>

                <div class="d-flex flex-wrap justify-content-between align-items-center">
                    <div>
                        <div class="d-flex align-items-center gap-2 mb-2">
                            <span class="badge bg-success px-2 py-1"><%= compCategory.replace("_", " ") %></span>
                            <span class="badge bg-light text-dark border"><%= compLevel %></span>
                            <span class="badge bg-info-subtle text-info border"><%= durationMonths %> Month(s) Challenge</span>
                        </div>
                        <h3 class="fw-bold mb-1"><%= compTitle %></h3>
                        <p class="text-primary fw-semibold mb-0">
                            <i class="fas fa-award text-warning me-1"></i> Targeted Award: <strong><%= awardTitle %></strong>
                        </p>
                    </div>
                </div>
            </div>

            <% if (dbError != null) { %>
                <div class="alert alert-danger" role="alert">
                    <i class="fas fa-triangle-exclamation me-2"></i> Database Error: <%= dbError %>
                </div>
            <% } %>

            <!-- WINNER SPOTLIGHT BANNER -->
            <% if (currentWinner != null) { %>
                <div class="winner-banner shadow-md mb-4">
                    <div class="row align-items-center">
                        <div class="col-lg-8">
                            <span class="badge bg-warning text-dark text-uppercase px-3 py-1 mb-2 fw-bold" style="font-size: 11px;">
                                <i class="fas fa-crown me-1"></i> Current Leader & Nominee
                            </span>
                            <h2 class="fw-bold mb-1"><%= currentWinner.name %></h2>
                            <h5 class="text-warning mb-2"><%= awardTitle %></h5>
                            <p class="mb-0 text-white-50 small">
                                Achieved <strong><%= currentWinner.score %> Points</strong> with <strong><%= currentWinner.totalLogs %> Verified Upload Logs</strong>.
                            </p>
                        </div>
                        <div class="col-lg-4 text-center d-none d-lg-block">
                            <i class="fas fa-trophy fa-6x text-warning opacity-75"></i>
                        </div>
                    </div>
                </div>
            <% } %>

            <!-- LEADERBOARD TABLE -->
            <div class="card-custom">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div>
                        <h4 class="fw-bold mb-0">Participant Rankings</h4>
                        <small class="text-muted">Calculated in real-time from check-in logs stored in MySQL.</small>
                    </div>
                    <span class="badge bg-primary px-3 py-2">Total Enrolled: <%= leaderboard.size() %></span>
                </div>

                <!-- Empty State -->
                <% if (leaderboard.isEmpty()) { %>
                    <div class="text-center py-5">
                        <i class="fas fa-users-slash text-muted fa-4x opacity-50 mb-3"></i>
                        <h5 class="fw-bold text-dark">No Citizens Enrolled Yet</h5>
                        <p class="text-muted small mx-auto" style="max-width: 450px;">
                            Currently, zero citizens have enrolled in this competition. When citizens log in and click <strong>"Participate Now"</strong>, their live scores and rank will automatically appear here.
                        </p>
                        <a href="all_competitions.jsp" class="btn btn-primary btn-sm px-4 py-2 mt-2">Go Back to Initiatives</a>
                    </div>
                <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light small text-uppercase">
                                <tr>
                                    <th style="width: 80px;">Rank</th>
                                    <th>Participant Name</th>
                                    <th>Email</th>
                                    <th>Enrolled Date</th>
                                    <th>Verified Logs</th>
                                    <th>Stewardship Score</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% 
                                    int rank = 1;
                                    for (ParticipantScore p : leaderboard) { 
                                %>
                                    <tr>
                                        <td class="fw-bold">
                                            <% if (rank == 1 && p.score > 0) { %>
                                                <span class="fs-5">🥇 1</span>
                                            <% } else if (rank == 2 && p.score > 0) { %>
                                                <span class="fs-5">🥈 2</span>
                                            <% } else if (rank == 3 && p.score > 0) { %>
                                                <span class="fs-5">🥉 3</span>
                                            <% } else { %>
                                                <%= rank %>
                                            <% } %>
                                        </td>
                                        <td class="fw-bold text-dark"><%= p.name %></td>
                                        <td class="text-muted small"><%= p.email %></td>
                                        <td class="small"><%= p.enrolledDate %></td>
                                        <td>
                                            <span class="badge bg-light text-dark border">
                                                <i class="fas fa-camera text-primary me-1"></i> <%= p.totalLogs %> Check-ins
                                            </span>
                                        </td>
                                        <td class="fw-bold text-success fs-6"><%= p.score %> pts</td>
                                        <td>
                                            <span class="badge <%= p.totalLogs >= 3 ? "bg-success" : p.totalLogs > 0 ? "bg-warning text-dark" : "bg-secondary" %>">
                                                <%= p.status %>
                                            </span>
                                        </td>
                                    </tr>
                                <% 
                                        rank++;
                                    } 
                                %>
                            </tbody>
                        </table>
                    </div>
                <% } %>
            </div>

        <% } %>

    </div>

    <!-- Bootstrap 5 JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>