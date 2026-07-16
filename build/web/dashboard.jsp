<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page import="model.Resume" %>
<%@ page import="model.Application" %>
<%@ page import="model.SavedJob" %>
<%@ page import="model.InterviewSchedule" %>
<%@ page import="model.Notification" %>
<%@ page import="controller.DashboardServlet.JobRecommendation" %>
<%@ page import="utility.AIEngine.ResumeAdvice" %>
<%@ page import="utility.AIEngine.RoadmapStep" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Candidate Dashboard - SmartResume.AI</title>
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- CDNs -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link rel="stylesheet" type="text/css" href="assets/css/dashboard.css?v=1.0.2">
    
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background-color: #0b111e !important;
            color: #f8fafc;
            min-height: 100vh;
        }
        .sidebar-notif {
            position: fixed;
            top: 0;
            right: -380px;
            width: 360px;
            height: 100vh;
            background: rgba(15, 23, 42, 0.95);
            backdrop-filter: blur(20px);
            border-left: 1px solid rgba(255,255,255,0.08);
            z-index: 1050;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            padding: 30px;
            overflow-y: auto;
            box-shadow: -10px 0 30px rgba(0,0,0,0.5);
        }
        .sidebar-notif.active {
            right: 0;
        }
        .notif-card {
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 15px;
            margin-bottom: 12px;
            transition: all 0.2s ease;
        }
        .notif-card.unread {
            border-color: rgba(99, 102, 241, 0.3);
            background: rgba(99, 102, 241, 0.05);
        }
        .dashboard-tab {
            border: none;
            background: rgba(15, 23, 42, 0.5);
            border-radius: 14px;
            padding: 6px;
            display: inline-flex;
            gap: 5px;
            margin-bottom: 30px;
        }
        .dashboard-tab .nav-link {
            border: none;
            color: #94a3b8;
            font-weight: 600;
            padding: 12px 24px;
            border-radius: 10px;
            background: transparent;
            transition: all 0.2s ease;
        }
        .dashboard-tab .nav-link.active {
            background: var(--primary-grad);
            color: white;
        }
        .progress-circle {
            position: relative;
            width: 80px;
            height: 80px;
        }
        .timer-badge {
            background: rgba(244, 63, 94, 0.15);
            border: 1px solid rgba(244, 63, 94, 0.3);
            color: #fb7185;
            padding: 8px 16px;
            border-radius: 30px;
            font-family: monospace;
            font-size: 16px;
            font-weight: bold;
        }
    </style>
</head>
<body>

    <!-- Notification Sidebar -->
    <div class="sidebar-notif" id="notifSidebar">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h5 class="text-white fw-bold mb-0"><i class="fa-solid fa-bell text-warning me-1"></i> Live Notification Center</h5>
            <button class="btn btn-sm btn-secondary border-0 p-1" onclick="toggleSidebar()"><i class="fa-solid fa-xmark fs-5"></i></button>
        </div>
        
        <button class="btn btn-sm btn-secondary w-100 mb-4 py-2 small" onclick="markAllNotificationsRead()">
            <i class="fa-solid fa-circle-check me-1"></i> Mark All as Read
        </button>

        <div id="notif-list-container">
            <% 
                List<Notification> notifs = (List<Notification>) request.getAttribute("notifications");
                if (notifs != null && !notifs.isEmpty()) {
                    for (Notification n : notifs) {
            %>
                <div class="notif-card <%= n.isRead() ? "" : "unread" %>">
                    <div class="d-flex justify-content-between align-items-start mb-1">
                        <span class="fw-bold small text-white"><%= n.getTitle() %></span>
                        <% 
                            String typeIcon = "fa-briefcase text-info";
                            if (n.getType().contains("INTERVIEW")) typeIcon = "fa-calendar-check text-warning";
                            else if (n.getType().contains("STATUS")) typeIcon = "fa-pen-clip text-success";
                        %>
                        <span class="small"><i class="fa-solid <%= typeIcon %>"></i></span>
                    </div>
                    <p class="text-white-50 small mb-0" style="font-size: 12px; line-height:1.4;"><%= n.getMessage() %></p>
                    <div class="text-end" style="font-size: 9px; color:#94a3b8; margin-top:5px;"><%= n.getCreatedAt() %></div>
                </div>
            <% 
                    }
                } else { 
            %>
                <p class="text-white-50 small text-center mt-5">No notifications available.</p>
            <% } %>
        </div>
    </div>

    <!-- Main Navigation Header -->
    <nav class="navbar navbar-expand-lg glass-nav py-3">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center" href="index.jsp" style="font-size:24px; font-weight:800; background: var(--primary-grad); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                <i class="fa-solid fa-brain me-2"></i> SmartResume.AI
            </a>
            <div class="ms-auto d-flex align-items-center gap-3">
                <span class="text-white-50 d-none d-md-inline">Logged in as: <strong class="text-white"><%= session.getAttribute("user") %></strong></span>
                
                <!-- Notification Bell -->
                <% 
                    int unreadCount = 0;
                    if (notifs != null) {
                        for (Notification n : notifs) {
                            if (!n.isRead()) unreadCount++;
                        }
                    }
                %>
                <button class="btn btn-secondary border-0 p-2 position-relative" onclick="toggleSidebar()">
                    <i class="fa-solid fa-bell fs-5 text-warning"></i>
                    <% if (unreadCount > 0) { %>
                        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:10px;">
                            <%= unreadCount %>
                        </span>
                    <% } %>
                </button>

                <a href="upload.jsp" class="btn btn-secondary px-3 py-2"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Scan Resume</a>
                
                <form action="AuthenticationServlet" method="POST" style="margin: 0;">
                    <input type="hidden" name="action" value="logout">
                    <button type="submit" class="btn px-3 py-2" style="background: var(--danger-grad); border:none; color: white !important;"><i class="fa-solid fa-power-off me-1"></i> Exit</button>
                </form>
            </div>
        </div>
    </nav>

    <!-- Main Layout Container -->
    <div class="container py-5 animate__animated animate__fadeIn">
        
        <!-- Welcome banner -->
        <div class="glass-panel p-5 mb-5 position-relative overflow-hidden">
            <div class="position-absolute top-50 end-0 translate-middle-y w-25 h-100 bg-primary bg-opacity-10 rounded-full filter blur-xl z-0"></div>
            <div class="position-relative z-1">
                <span class="badge py-2 px-3 mb-3 text-uppercase" style="background: rgba(6, 182, 212, 0.15); color: #22d3ee; border: 1px solid rgba(6, 182, 212, 0.25);">Job Seeker Portal</span>
                <h1 class="display-5 fw-extrabold text-white">Smart Candidate Hub</h1>
                <p class="text-white-50 mb-0">Evaluate compatibility matching scores, view application statistics, review resume layout fixes, and complete timed mock practice questionnaires.</p>
            </div>
        </div>

        <!-- KPI Score Grid -->
        <div class="row g-4 mb-5">
            <!-- Latest ATS score Circular Gauge -->
            <% 
                int latestAts = (Integer) request.getAttribute("latestAtsScore");
                String colorAts = "#f43f5e";
                if (latestAts >= 80) colorAts = "#10b981";
                else if (latestAts >= 50) colorAts = "#6366f1";
            %>
            <div class="col-md-3">
                <div class="glass-panel text-center p-4 h-100 d-flex flex-column align-items-center justify-content-center">
                    <span class="text-white-50 small fw-bold text-uppercase mb-3">Best ATS Compatibility</span>
                    <div class="position-relative mb-2" style="width: 100px; height: 100px;">
                        <svg width="100" height="100" style="transform: rotate(-90deg);">
                            <circle cx="50" cy="50" r="42" stroke="rgba(255,255,255,0.05)" stroke-width="6" fill="transparent" />
                            <circle cx="50" cy="50" r="42" stroke="<%= colorAts %>" stroke-width="6" fill="transparent" 
                                    stroke-dasharray="264" stroke-dashoffset="<%= 264 - (264 * latestAts / 100) %>" 
                                    stroke-linecap="round" />
                        </svg>
                        <div class="position-absolute top-50 start-50 translate-middle text-white fw-bold h4 mb-0"><%= latestAts %>%</div>
                    </div>
                </div>
            </div>

            <!-- Profile Completion Circular Gauge -->
            <% 
                int completion = (Integer) request.getAttribute("profileCompletion");
                String colorComp = "#a855f7";
            %>
            <div class="col-md-3">
                <div class="glass-panel text-center p-4 h-100 d-flex flex-column align-items-center justify-content-center">
                    <span class="text-white-50 small fw-bold text-uppercase mb-3">Profile Completion</span>
                    <div class="position-relative mb-2" style="width: 100px; height: 100px;">
                        <svg width="100" height="100" style="transform: rotate(-90deg);">
                            <circle cx="50" cy="50" r="42" stroke="rgba(255,255,255,0.05)" stroke-width="6" fill="transparent" />
                            <circle cx="50" cy="50" r="42" stroke="<%= colorComp %>" stroke-width="6" fill="transparent" 
                                    stroke-dasharray="264" stroke-dashoffset="<%= 264 - (264 * completion / 100) %>" 
                                    stroke-linecap="round" />
                        </svg>
                        <div class="position-absolute top-50 start-50 translate-middle text-white fw-bold h4 mb-0"><%= completion %>%</div>
                    </div>
                </div>
            </div>

            <!-- Applications submitted -->
            <% List<Application> applications = (List<Application>) request.getAttribute("applications"); %>
            <div class="col-md-2">
                <div class="glass-panel text-center p-4 h-100 d-flex flex-column align-items-center justify-content-center">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2">Applications</span>
                    <h2 class="display-4 fw-extrabold text-white mb-0"><%= applications.size() %></h2>
                </div>
            </div>

            <!-- Saved jobs -->
            <% List<SavedJob> savedJobs = (List<SavedJob>) request.getAttribute("savedJobs"); %>
            <div class="col-md-2">
                <div class="glass-panel text-center p-4 h-100 d-flex flex-column align-items-center justify-content-center">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2">Bookmarked</span>
                    <h2 class="display-4 fw-extrabold text-white mb-0"><%= savedJobs.size() %></h2>
                </div>
            </div>

            <!-- Average Interview Score -->
            <% 
                List<InterviewSchedule> interviews = (List<InterviewSchedule>) request.getAttribute("interviews");
                int totalInterviews = 0;
                int sumScores = 0;
                for (InterviewSchedule is : interviews) {
                    if (is.getScore() != null) {
                        totalInterviews++;
                        sumScores += is.getScore();
                    }
                }
                int avgScore = totalInterviews > 0 ? (sumScores / totalInterviews) : 0;
            %>
            <div class="col-md-2">
                <div class="glass-panel text-center p-4 h-100 d-flex flex-column align-items-center justify-content-center">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2">Avg Practice</span>
                    <h2 class="display-4 fw-extrabold text-gradient-success mb-0"><%= avgScore %>%</h2>
                </div>
            </div>
        </div>

        <!-- Session Message Alerts -->
        <% if (request.getParameter("success") != null) { %>
            <div class="alert alert-success bg-success bg-opacity-10 text-success border border-success border-opacity-25 rounded-3 mb-4 p-3" role="alert">
                <i class="fa-solid fa-circle-check me-2"></i> <%= request.getParameter("success") %>
            </div>
        <% } %>
        <% if (request.getParameter("error") != null) { %>
            <div class="alert alert-danger bg-danger bg-opacity-10 text-danger border border-danger border-opacity-25 rounded-3 mb-4 p-3" role="alert">
                <i class="fa-solid fa-circle-exclamation me-2"></i> <%= request.getParameter("error") %>
            </div>
        <% } %>

        <!-- Tab Controls -->
        <nav class="nav nav-tabs dashboard-tab" role="tablist">
            <button class="nav-link active" id="stats-tab" data-bs-toggle="tab" data-bs-target="#stats-pane" type="button" role="tab" aria-controls="stats-pane" aria-selected="true"><i class="fa-solid fa-chart-pie me-1"></i> Analytics & Activity</button>
            <button class="nav-link" id="advice-tab" data-bs-toggle="tab" data-bs-target="#advice-pane" type="button" role="tab" aria-controls="advice-pane" aria-selected="false"><i class="fa-solid fa-wand-magic-sparkles me-1"></i> AI Suggestions & Roadmap</button>
            <button class="nav-link" id="prep-tab" data-bs-toggle="tab" data-bs-target="#prep-pane" type="button" role="tab" aria-controls="prep-pane" aria-selected="false"><i class="fa-solid fa-microphone me-1"></i> AI Interview Practice</button>
        </nav>

        <!-- Tab Panes -->
        <div class="tab-content">
            <!-- Pane 1: Stats & Tables -->
            <div class="tab-pane fade show active" id="stats-pane" role="tabpanel" aria-labelledby="stats-tab">
                <div class="row g-4">
                    <!-- Chart 1: Resume Score trends over time -->
                    <div class="col-lg-8">
                        <div class="glass-panel p-4 h-100">
                            <h5 class="text-white fw-bold mb-4">ATS Compatibility Metric Tracking</h5>
                            <div style="height: 280px; position: relative;">
                                <canvas id="scoreChart"></canvas>
                            </div>
                        </div>
                    </div>
                    <!-- Chart 2: Application statuses distributions -->
                    <div class="col-lg-4">
                        <div class="glass-panel p-4 h-100">
                            <h5 class="text-white fw-bold mb-4">Application Categories</h5>
                            <div style="height: 280px; position: relative; display: flex; align-items:center; justify-content:center;">
                                <canvas id="statusChart"></canvas>
                            </div>
                        </div>
                    </div>

                    <!-- Application Records Table -->
                    <div class="col-12 mt-4">
                        <div class="glass-panel p-4">
                            <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-list-check text-success me-1"></i> Submitted Job Applications</h5>
                            <div class="table-responsive">
                                <table class="table table-dark table-hover border-secondary border-opacity-15 align-middle">
                                    <thead>
                                        <tr class="text-white-50 small">
                                            <th>Role Position</th>
                                            <th>Company Name</th>
                                            <th>ATS Compatibility</th>
                                            <th>Recruitment Status</th>
                                            <th>Applied Date</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% if (!applications.isEmpty()) {
                                            for (Application app : applications) {
                                                String statusBadge = "bg-secondary";
                                                if (app.getStatus().contains("Shortlist") || app.getStatus().contains("Scheduled")) statusBadge = "bg-success";
                                                else if (app.getStatus().contains("Reject")) statusBadge = "bg-danger";
                                        %>
                                            <tr>
                                                <td class="text-white fw-bold"><%= app.getJobTitle() %></td>
                                                <td class="text-white-50"><%= app.getCompanyName() %></td>
                                                <td><span class="badge bg-secondary p-2"><%= app.getAtsScore() %>% Match</span></td>
                                                <td><span class="badge <%= statusBadge %> p-2"><%= app.getStatus() %></span></td>
                                                <td class="text-white-50 small"><%= app.getAppliedAt() %></td>
                                            </tr>
                                        <% } } else { %>
                                            <tr>
                                                <td colspan="5" class="text-center text-white-50 small py-4">No active applications submitted.</td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Bookmarked Jobs Table -->
                    <div class="col-12 mt-4">
                        <div class="glass-panel p-4">
                            <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-bookmark text-primary me-1"></i> Bookmarked Job Openings</h5>
                            <div class="table-responsive">
                                <table class="table table-dark table-hover border-secondary border-opacity-15 align-middle">
                                    <thead>
                                        <tr class="text-white-50 small">
                                            <th>Position</th>
                                            <th>Company</th>
                                            <th>Location</th>
                                            <th>Salary</th>
                                            <th class="text-end">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% if (!savedJobs.isEmpty()) {
                                            for (SavedJob sj : savedJobs) {
                                        %>
                                            <tr>
                                                <td class="text-white fw-bold"><%= sj.getJobTitle() %></td>
                                                <td class="text-white-50"><%= sj.getCompanyName() %></td>
                                                <td class="text-white-50"><%= sj.getLocation() %></td>
                                                <td class="text-white-50"><%= sj.getSalaryRange() %></td>
                                                <td class="text-end">
                                                    <div class="d-inline-flex gap-2">
                                                        <form action="ApplyJobServlet" method="POST" style="margin:0;">
                                                            <input type="hidden" name="action" value="apply">
                                                            <input type="hidden" name="jobId" value="<%= sj.getJobId() %>">
                                                            <input type="hidden" name="atsScore" value="<%= latestAts %>">
                                                            <button type="submit" class="btn btn-sm btn-primary">Apply Now</button>
                                                        </form>
                                                        <form action="ApplyJobServlet" method="POST" style="margin:0;">
                                                            <input type="hidden" name="action" value="unsave">
                                                            <input type="hidden" name="jobId" value="<%= sj.getJobId() %>">
                                                            <button type="submit" class="btn btn-sm btn-secondary"><i class="fa-solid fa-trash"></i></button>
                                                        </form>
                                                    </div>
                                                </td>
                                            </tr>
                                        <% } } else { %>
                                            <tr>
                                                <td colspan="5" class="text-center text-white-50 small py-4">No bookmarked job openings saved.</td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Pane 2: AI Suggestions & Roadmap -->
            <div class="tab-pane fade" id="advice-pane" role="tabpanel" aria-labelledby="advice-tab">
                <% 
                    ResumeAdvice advice = (ResumeAdvice) request.getAttribute("aiAdvice");
                    List<RoadmapStep> roadmap = (List<RoadmapStep>) request.getAttribute("aiRoadmap");
                    if (advice != null) {
                %>
                    <div class="row g-4">
                        <!-- Key advice accordions -->
                        <div class="col-lg-6">
                            <div class="glass-panel p-4 h-100">
                                <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-wand-magic-sparkles text-info me-1"></i> AI Resume Suggestions</h5>
                                
                                <div class="accordion accordion-flush" id="adviceAccordion">
                                    <div class="accordion-item bg-transparent border-secondary border-opacity-15">
                                        <h2 class="accordion-header">
                                            <button class="accordion-button bg-transparent text-white fw-bold px-0" type="button" data-bs-toggle="collapse" data-bs-target="#collapseKeywords">
                                                Identified Missing Keywords
                                            </button>
                                        </h2>
                                        <div id="collapseKeywords" class="accordion-collapse collapse show" data-bs-parent="#adviceAccordion">
                                            <div class="accordion-body px-0 text-white-50 small">
                                                <p>Incorporate these core missing technology terms in your resume objective or skills list to align with scanner indexes:</p>
                                                <div class="d-flex flex-wrap gap-2 mt-2">
                                                    <% for (String kw : advice.getMissingKeywords()) { %>
                                                        <span class="badge bg-danger bg-opacity-15 text-danger border border-danger border-opacity-25 py-2 px-3"><%= kw %></span>
                                                    <% } %>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="accordion-item bg-transparent border-secondary border-opacity-15">
                                        <h2 class="accordion-header">
                                            <button class="accordion-button collapsed bg-transparent text-white fw-bold px-0" type="button" data-bs-toggle="collapse" data-bs-target="#collapseProjects">
                                                Recommended Sandbox Projects
                                            </button>
                                        </h2>
                                        <div id="collapseProjects" class="accordion-collapse collapse" data-bs-parent="#adviceAccordion">
                                            <div class="accordion-body px-0 text-white-50 small">
                                                <ul class="d-flex flex-column gap-2 p-0" style="list-style:none;">
                                                    <% for (String proj : advice.getRecommendedProjects()) { %>
                                                         <li class="p-3 rounded-3" style="background: rgba(255, 255, 255, 0.03); color: #cbd5e1; border: 1px solid rgba(255, 255, 255, 0.05);"><i class="fa-solid fa-code text-primary me-2"></i><%= proj %></li>
                                                    <% } %>
                                                </ul>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="accordion-item bg-transparent border-secondary border-opacity-15">
                                        <h2 class="accordion-header">
                                            <button class="accordion-button collapsed bg-transparent text-white fw-bold px-0" type="button" data-bs-toggle="collapse" data-bs-target="#collapseCerts">
                                                Suggested Professional Certifications
                                            </button>
                                        </h2>
                                        <div id="collapseCerts" class="accordion-collapse collapse" data-bs-parent="#adviceAccordion">
                                            <div class="accordion-body px-0 text-white-50 small">
                                                <ul class="d-flex flex-column gap-2 p-0" style="list-style:none;">
                                                    <% for (String cert : advice.getRecommendedCertifications()) { %>
                                                         <li class="p-3 rounded-3" style="background: rgba(255, 255, 255, 0.03); color: #cbd5e1; border: 1px solid rgba(255, 255, 255, 0.05);"><i class="fa-solid fa-certificate text-warning me-2"></i><%= cert %></li>
                                                    <% } %>
                                                </ul>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="accordion-item bg-transparent border-secondary border-opacity-15">
                                        <h2 class="accordion-header">
                                            <button class="accordion-button collapsed bg-transparent text-white fw-bold px-0" type="button" data-bs-toggle="collapse" data-bs-target="#collapseFormat">
                                                Formatting and Layout Improvements
                                            </button>
                                        </h2>
                                        <div id="collapseFormat" class="accordion-collapse collapse" data-bs-parent="#adviceAccordion">
                                            <div class="accordion-body px-0 text-white-50 small">
                                                <ul class="d-flex flex-column gap-2 p-0" style="list-style:none;">
                                                    <% for (String tip : advice.getFormattingTips()) { %>
                                                         <li class="p-3 rounded-3" style="background: rgba(255, 255, 255, 0.03); color: #cbd5e1; border: 1px solid rgba(255, 255, 255, 0.05);"><i class="fa-solid fa-align-left text-info me-2"></i><%= tip %></li>
                                                    <% } %>
                                                </ul>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Roadmap display -->
                        <div class="col-lg-6">
                            <div class="glass-panel p-4 h-100">
                                <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-route text-info me-1"></i> AI Skill Acquisition Path</h5>
                                <div class="roadmap-timeline">
                                    <% 
                                        if (roadmap != null && !roadmap.isEmpty()) {
                                            for (RoadmapStep step : roadmap) {
                                    %>
                                        <div class="roadmap-item">
                                            <div class="roadmap-dot"></div>
                                             <div class="p-3 rounded-3" style="background: rgba(255, 255, 255, 0.03); color: #cbd5e1; border: 1px solid rgba(255, 255, 255, 0.05);">
                                                <div class="d-flex justify-content-between align-items-center mb-2">
                                                    <h6 class="text-white fw-bold mb-0"><%= step.getSkillName() %></h6>
                                                    <span class="badge bg-success bg-opacity-20 text-success border border-success border-opacity-35 small">+<%= step.getAtsIncrease() %>% ATS</span>
                                                </div>
                                                <p class="text-white-50 small mb-2" style="font-size:12px;"><%= step.getAction() %></p>
                                                <div class="small text-white-50" style="font-size: 11px;">📚 Recommended: <%= step.getResource() %></div>
                                            </div>
                                        </div>
                                    <% 
                                            }
                                        } else { 
                                    %>
                                        <p class="text-white-50 small text-center py-5">No missing skills detected! Upload a resume or select options to evaluate.</p>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>
                <% } else { %>
                    <div class="glass-panel p-5 text-center">
                        <i class="fa-solid fa-file-invoice fs-1 text-white-50 mb-3"></i>
                        <h4 class="text-white fw-bold">No Resume Uploaded Yet</h4>
                        <p class="text-white-50">Upload your resume profile to activate NLP matrix scans and roadmap suggestions.</p>
                        <a href="upload.jsp" class="btn px-4 py-2.5 mt-2" style="background: var(--primary-grad); border:none;">Upload Now</a>
                    </div>
                <% } %>
            </div>

            <!-- Pane 3: Interview prep simulator -->
            <div class="tab-pane fade" id="prep-pane" role="tabpanel" aria-labelledby="prep-tab">
                <div class="row g-4">
                    <!-- Practice simulator panel -->
                    <div class="col-lg-7">
                        <div class="glass-panel p-4">
                            <h5 class="text-white fw-bold mb-2"><i class="fa-solid fa-microphone text-warning me-1"></i> Interactive Practice Simulator</h5>
                            <p class="text-white-50 small mb-4">Pick a target category to retrieve practice questions, start a timer, and submit your answers to the scoring engine.</p>
                            
                            <!-- Category Select -->
                            <div class="d-flex gap-2 mb-4">
                                <select id="practiceRole" class="form-select bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2.5 px-3">
                                    <option value="java" <%= "java".equals(session.getAttribute("selectedRole")) ? "selected" : "" %>>Java Backend Architect</option>
                                    <option value="generic" <%= "generic".equals(session.getAttribute("selectedRole")) ? "selected" : "" %>>Behavioral Evaluation Bank</option>
                                </select>
                                <button class="btn px-3" style="background: var(--primary-grad); border:none;" onclick="loadQuestionsByCategory()">Retrieve Question</button>
                            </div>

                            <!-- Simulator Box -->
                            <div class="p-4 rounded-4 bg-dark bg-opacity-35 border border-secondary border-opacity-15 d-none" id="simulatorBox">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <span class="badge bg-secondary border border-secondary border-opacity-30">Active Question</span>
                                    <!-- Running Timer -->
                                    <div class="timer-badge d-flex align-items-center gap-1">
                                        <i class="fa-solid fa-stopwatch animate__animated animate__pulse animate__infinite"></i> <span id="timerText">00:00</span>
                                    </div>
                                </div>
                                
                                <h5 class="text-white fw-bold mb-4" id="practiceQuestionText">Loading Question...</h5>
                                
                                <form action="InterviewServlet" method="POST" onsubmit="submitInterviewAnswer()">
                                    <input type="hidden" name="questionText" id="formQuestionText">
                                    <input type="hidden" name="role" id="formRole">
                                    
                                    <div class="mb-4">
                                        <label class="form-label text-white-50 small fw-bold text-uppercase">Your Answer Response</label>
                                        <textarea name="answerText" class="form-control textarea-custom" rows="6" placeholder="Explain your answer clearly and technically using industry-standard terminology..." required></textarea>
                                    </div>

                                    <div class="d-flex justify-content-between align-items-center">
                                        <button type="button" class="btn btn-secondary py-2" onclick="nextPracticeQuestion()">Skip Question</button>
                                        <button type="submit" class="btn py-2 px-4" style="background: var(--primary-grad); border:none;">Submit to Scoring Engine</button>
                                    </div>
                                </form>
                            </div>
                            
                            <div class="p-5 text-center rounded-4 border border-dashed border-secondary border-opacity-20" id="simulatorPlaceholder">
                                <i class="fa-solid fa-microphone-slash fs-1 text-white-50 mb-3"></i>
                                <h6 class="text-white fw-bold">Simulator Inactive</h6>
                                <p class="text-white-50 small">Retrieve a question bank from above to activate the simulation and start the timer.</p>
                            </div>
                        </div>
                    </div>

                    <!-- Evaluation result & History logs -->
                    <div class="col-lg-5">
                        <div class="glass-panel p-4 h-100 d-flex flex-column justify-content-between">
                            <div>
                                <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-award text-success me-1"></i> AI Evaluation Output</h5>
                                
                                <!-- Active Session Result -->
                                <% if (session.getAttribute("evalScore") != null) { %>
                                    <div class="p-4 rounded-4 border border-success border-opacity-35 bg-success bg-opacity-5 animate__animated animate__fadeIn">
                                        <div class="d-flex justify-content-between align-items-center mb-3">
                                            <span class="small fw-bold text-success text-uppercase">Scored Response</span>
                                            <span class="badge bg-success py-1.5 px-3 rounded-pill fw-extrabold" style="font-size:13px;"><%= session.getAttribute("evalScore") %>%</span>
                                        </div>
                                        <h6 class="text-white fw-bold mb-2" style="font-size: 14px;"><%= session.getAttribute("evalQuestion") %></h6>
                                        <p class="text-white-50 small mb-0" style="line-height: 1.6;"><%= ((String)session.getAttribute("evalFeedback")).replace("\n", "<br>") %></p>
                                    </div>
                                    <% 
                                        // clear session attributes so it doesn't persist forever
                                        session.removeAttribute("evalQuestion");
                                        session.removeAttribute("evalAnswer");
                                        session.removeAttribute("evalScore");
                                        session.removeAttribute("evalFeedback");
                                    %>
                                <% } else { %>
                                    <div class="p-4 text-center rounded-4 bg-white bg-opacity-3 border border-secondary border-opacity-10 py-5">
                                        <i class="fa-solid fa-square-poll-vertical fs-2 text-white-50 mb-2"></i>
                                        <p class="text-white-50 small mb-0">No active response graded in this session. Start practice and submit to review results.</p>
                                    </div>
                                <% } %>
                            </div>

                            <!-- History logs -->
                            <div class="border-top border-secondary border-opacity-10 pt-4 mt-4">
                                <h6 class="text-white fw-bold mb-3">Past Session Logs</h6>
                                <div class="d-flex flex-column gap-2" style="max-height: 200px; overflow-y:auto;">
                                    <% 
                                        if (!interviews.isEmpty()) {
                                            for (InterviewSchedule is : interviews) {
                                                if (is.getScore() != null) {
                                    %>
                                        <div class="d-flex justify-content-between align-items-center p-2.5 rounded-3 bg-dark bg-opacity-30 border border-secondary border-opacity-10">
                                            <div class="text-truncate me-2">
                                                <span class="small text-white fw-bold text-truncate d-block" style="font-size:12px;"><%= is.getNotes() %></span>
                                                <span class="text-white-50" style="font-size:9px;"><%= is.getScheduledAt() %></span>
                                            </div>
                                            <span class="badge bg-secondary font-monospace"><%= is.getScore() %>%</span>
                                        </div>
                                    <% } } } else { %>
                                        <span class="text-white-50 small">No practice sessions logged.</span>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Chart implementation script -->
    <script>
        // Data from server side
        const appCounts = {
            applied: 0,
            shortlisted: 0,
            rejected: 0,
            interviewing: 0
        };

        <% for (Application a : applications) { 
            String status = a.getStatus().toLowerCase();
            if (status.contains("shortlist")) { %> appCounts.shortlisted++; <% }
            else if (status.contains("reject")) { %> appCounts.rejected++; <% }
            else if (status.contains("interview") || status.contains("schedule")) { %> appCounts.interviewing++; <% }
            else { %> appCounts.applied++; <% }
        } %>

        // 1. Chart 1: Applications Status Doughnut
        const ctxStatus = document.getElementById('statusChart').getContext('2d');
        const statusChart = new Chart(ctxStatus, {
            type: 'doughnut',
            data: {
                labels: ['Applied', 'Shortlisted', 'Interviewing', 'Rejected'],
                datasets: [{
                    data: [appCounts.applied, appCounts.shortlisted, appCounts.interviewing, appCounts.rejected],
                    backgroundColor: [
                        'rgba(99, 102, 241, 0.7)',
                        'rgba(16, 185, 129, 0.7)',
                        'rgba(245, 158, 11, 0.7)',
                        'rgba(244, 63, 94, 0.7)'
                    ],
                    borderColor: 'rgba(11, 17, 30, 1)',
                    borderWidth: 2
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: { color: '#94a3b8', font: { family: 'Outfit' } }
                    }
                }
            }
        });

        // 2. Chart 2: Score Trend Line
        const scoreHistory = [];
        const scoreLabels = [];
        <% 
            int cnt = 1;
            // Get all applications or interview scores for trends
            for (int i = applications.size() - 1; i >= 0; i--) {
                Application a = applications.get(i);
        %>
            scoreHistory.push(<%= a.getAtsScore() %>);
            scoreLabels.push("Scan <%= cnt++ %>");
        <% } %>

        // Fallback demo trend data if no apps
        if (scoreHistory.length === 0) {
            scoreHistory.push(50, 62, 70, latestAts || 80);
            scoreLabels.push("Scan 1", "Scan 2", "Scan 3", "Scan 4");
        }

        const ctxScore = document.getElementById('scoreChart').getContext('2d');
        const scoreChart = new Chart(ctxScore, {
            type: 'line',
            data: {
                labels: scoreLabels,
                datasets: [{
                    label: 'ATS Profile Score Trend',
                    data: scoreHistory,
                    borderColor: '#00f2fe',
                    backgroundColor: 'rgba(0, 242, 254, 0.1)',
                    borderWidth: 3,
                    fill: true,
                    tension: 0.3
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        min: 0,
                        max: 100,
                        grid: { color: 'rgba(255, 255, 255, 0.05)' },
                        ticks: { color: '#94a3b8' }
                    },
                    x: {
                        grid: { color: 'rgba(255, 255, 255, 0.05)' },
                        ticks: { color: '#94a3b8' }
                    }
                },
                plugins: {
                    legend: {
                        labels: { color: '#94a3b8' }
                    }
                }
            }
        });

        // Sidebar Notification Toggles
        function toggleSidebar() {
            document.getElementById('notifSidebar').classList.toggle('active');
        }

        function markAllNotificationsRead() {
            // Send AJAX post
            const xhr = new XMLHttpRequest();
            xhr.open("POST", "NotificationServlet", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200 && xhr.responseText === "success") {
                    // Update UI: remove unread border/bg
                    const cards = document.querySelectorAll('.notif-card');
                    cards.forEach(c => c.classList.remove('unread'));
                    // Hide top notification counts badge
                    const badge = document.querySelector('.navbar .badge');
                    if (badge) badge.remove();
                }
            };
            xhr.send("action=readAll");
        }

        // Interview Simulator Logic
        let timerInterval = null;
        let timerSeconds = 0;
        let currentQuestionsList = [];
        let currentQuestionIdx = 0;

        function loadQuestionsByCategory() {
            const role = document.getElementById('practiceRole').value;
            
            // Simulating category loads on client side for zero page refresh
            if (role === "java") {
                currentQuestionsList = [
                    "What is the difference between HashMap and ConcurrentHashMap?",
                    "Explain the Java Garbage Collection execution mechanism and its lifecycles.",
                    "What are Spring Boot Starters and what problem do they solve?"
                ];
            } else {
                currentQuestionsList = [
                    "Describe a time when you handled a difficult technical challenge under a tight deadline.",
                    "What are your primary technical strengths, and how do you keep your skills updated?"
                ];
            }

            currentQuestionIdx = 0;
            
            // Show Simulator
            document.getElementById('simulatorPlaceholder').classList.add('d-none');
            document.getElementById('simulatorBox').classList.remove('d-none');
            
            startQuestionSession();
        }

        function startQuestionSession() {
            if (currentQuestionsList.length === 0) return;
            
            const text = currentQuestionsList[currentQuestionIdx];
            document.getElementById('practiceQuestionText').innerText = text;
            document.getElementById('formQuestionText').value = text;
            document.getElementById('formRole').value = document.getElementById('practiceRole').value;

            // Reset timer
            clearInterval(timerInterval);
            timerSeconds = 0;
            document.getElementById('timerText').innerText = "00:00";
            
            // Start timer
            timerInterval = setInterval(() => {
                timerSeconds++;
                let min = Math.floor(timerSeconds / 60).toString().padStart(2, '0');
                let sec = (timerSeconds % 60).toString().padStart(2, '0');
                document.getElementById('timerText').innerText = min + ":" + sec;
            }, 1000);
        }

        function nextPracticeQuestion() {
            currentQuestionIdx++;
            if (currentQuestionIdx >= currentQuestionsList.length) {
                currentQuestionIdx = 0; // wrap around
            }
            startQuestionSession();
        }

        function submitInterviewAnswer() {
            clearInterval(timerInterval);
        }

        // Auto trigger simulator category load on page refresh if selected in session
        window.addEventListener("load", function() {
            <% if (session.getAttribute("selectedRole") != null) { %>
                loadQuestionsByCategory();
            <% } %>
        });
    </script>
</body>
</html>