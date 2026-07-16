<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page import="model.JobDescription" %>
<%@ page import="controller.MatchingEngineServlet.JobMatchResult" %>
<%@ page import="utility.AIEngine" %>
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
    <title>Evaluation Match Report - SmartResume.AI</title>
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- CDNs -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">
    <link rel="stylesheet" type="text/css" href="assets/css/dashboard.css?v=1.0.2">
    
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background-color: #0b111e !important;
            color: #f8fafc;
            min-height: 100vh;
        }
        .text-gradient-primary {
            background: var(--primary-grad);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .text-gradient-success {
            background: var(--success-grad);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .roadmap-timeline {
            position: relative;
            padding-left: 30px;
            border-left: 2px dashed rgba(255, 255, 255, 0.1);
        }
        .roadmap-item {
            position: relative;
            margin-bottom: 25px;
        }
        .roadmap-dot {
            position: absolute;
            left: -41px;
            top: 4px;
            width: 20px;
            height: 20px;
            border-radius: 50%;
            background: #6366f1;
            border: 4px solid #0b111e;
            box-shadow: 0 0 10px rgba(99, 102, 241, 0.5);
        }
        .roadmap-item:nth-child(even) .roadmap-dot {
            background: #00f2fe;
            box-shadow: 0 0 10px rgba(0, 242, 254, 0.5);
        }
    </style>
</head>
<body>

    <!-- Header Navigation -->
    <nav class="navbar navbar-expand-lg glass-nav py-3">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center" href="index.jsp" style="font-size:24px; font-weight:800; background: var(--primary-grad); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                <i class="fa-solid fa-brain me-2"></i> SmartResume.AI
            </a>
            <div class="ms-auto d-flex align-items-center gap-3">
                <a href="upload.jsp" class="btn btn-secondary px-3 py-2"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Scan Another</a>
                <a href="DashboardServlet" class="btn px-3 py-2" style="background: var(--primary-grad); border:none;"><i class="fa-solid fa-chart-line me-1"></i> Dashboard</a>
            </div>
        </div>
    </nav>

    <!-- Report Body -->
    <div class="container py-5 animate__animated animate__fadeIn">
        <div class="mb-4">
            <span class="text-primary text-uppercase fw-bold small">Vector Match Summary</span>
            <h1 class="fw-extrabold text-white mt-1">Algorithmic ATS Overlap Report</h1>
            <p class="text-white-50">Calculated via natural language parsing and term frequency similarity matrices against our active database roles.</p>
        </div>

        <!-- JavaMail Simulator Alert Banner -->
        <% if (request.getAttribute("emailSent") != null && (Boolean) request.getAttribute("emailSent")) { %>
            <div class="email-banner p-4 mb-5 border border-success border-opacity-30 rounded-4" style="background: rgba(16, 185, 129, 0.1);">
                <div class="d-flex align-items-start gap-3">
                    <span class="fs-2 text-success" id="planeIcon"><i class="fa-regular fa-paper-plane animate__animated animate__bounce animate__infinite" style="animation-duration: 2s;"></i></span>
                    <div class="w-100">
                        <h5 class="text-white fw-bold mb-1">Email Recommendation Transmitted Successfully</h5>
                        <p class="text-white-50 small mb-2">
                            An automated matching report alert was dispatched to <strong class="text-white"><%= request.getAttribute("emailRecipient") %></strong> via JavaMail SMTP API.
                        </p>
                        <!-- Log Toggle -->
                        <div class="collapse" id="emailPayloadCollapse">
                            <div class="bg-black bg-opacity-40 p-3 rounded-3 border border-secondary border-opacity-20 font-monospace small text-white-50 mt-3" style="line-height: 1.6;">
                                <%= request.getAttribute("emailBody") %>
                            </div>
                        </div>
                        <button class="btn btn-sm btn-secondary mt-2 px-3" data-bs-toggle="collapse" data-bs-target="#emailPayloadCollapse">
                            <i class="fa-solid fa-code me-1"></i> Toggle Logged Email Payload
                        </button>
                    </div>
                </div>
            </div>
        <% } %>

        <div class="row g-4">
            <!-- Left Panel: Score Gauge -->
            <% 
                int score = (Integer) request.getAttribute("atsScore");
                String scoreColor = "#f43f5e"; // low
                String scoreClass = "text-danger";
                String matchLabel = "SKILL GAP DETECTED";
                if (score >= 80) {
                    scoreColor = "#10b981"; // high
                    scoreClass = "text-success";
                    matchLabel = "EXCELLENT MATCH";
                } else if (score >= 50) {
                    scoreColor = "#6366f1"; // medium
                    scoreClass = "text-primary";
                    matchLabel = "COMPATIBLE PROFILE";
                }
            %>
            <div class="col-lg-4">
                <div class="glass-panel text-center h-100 d-flex flex-column justify-content-center align-items-center py-5">
                    <h5 class="text-white-50 small text-uppercase tracking-wider fw-bold mb-4">Core ATS Compatibility</h5>
                    
                    <div class="position-relative mb-4" style="width: 160px; height: 160px;">
                        <svg width="160" height="160" style="transform: rotate(-90deg);">
                            <circle cx="80" cy="80" r="70" stroke="rgba(255,255,255,0.05)" stroke-width="10" fill="transparent" />
                            <circle cx="80" cy="80" r="70" stroke="<%= scoreColor %>" stroke-width="10" fill="transparent" 
                                    stroke-dasharray="440" stroke-dashoffset="<%= 440 - (440 * score / 100) %>" 
                                    stroke-linecap="round" style="transition: stroke-dashoffset 1s ease;" />
                        </svg>
                        <div class="position-absolute top-50 start-50 translate-middle text-white text-center">
                            <h2 class="fw-bold mb-0" style="font-size: 38px;"><%= score %>%</h2>
                        </div>
                    </div>

                    <span class="badge py-2 px-3 rounded-pill text-uppercase mb-4 fw-bold" style="background: <%= scoreColor %>; color:white; font-size:12px; letter-spacing:0.5px;">
                        <%= matchLabel %>
                    </span>

                    <div class="w-100 border-top border-secondary border-opacity-20 pt-4 text-start">
                        <div class="d-flex justify-content-between mb-3 small">
                            <span class="text-white-50">TF-IDF Vector Weight:</span>
                            <strong class="text-white"><%= request.getAttribute("cosineMetric") %>%</strong>
                        </div>
                        <div class="d-flex justify-content-between mb-3 small">
                            <span class="text-white-50">Experience Alignment:</span>
                            <strong class="text-white">20.0 pts (Auto)</strong>
                        </div>
                        <div class="d-flex justify-content-between small">
                            <span class="text-white-50">Education Requirements:</span>
                            <strong class="text-white">10.0 pts (Auto)</strong>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right Panel: Best Matching Job Description -->
            <% JobDescription bestJob = (JobDescription) request.getAttribute("bestJob"); %>
            <div class="col-lg-8">
                <div class="glass-panel h-100 d-flex flex-column justify-content-between">
                    <div>
                        <div class="d-flex flex-column flex-sm-row justify-content-between align-items-start gap-3 mb-4">
                            <div>
                                <span class="text-success small fw-bold text-uppercase"><i class="fa-solid fa-star text-warning me-1"></i> Best Match Recommendation</span>
                                <h2 class="text-white fw-bold mt-1"><%= bestJob.getTitle() %></h2>
                                <p class="text-white-50 mb-0">
                                    🏢 <%= bestJob.getCompanyName() %> &nbsp;|&nbsp; 📍 <%= bestJob.getLocation() %>
                                </p>
                            </div>
                            <span class="badge bg-secondary border border-secondary border-opacity-30 p-2.5 rounded-3 fs-6">
                                <i class="fa-solid fa-coins text-warning me-1"></i> <%= bestJob.getTargetDegree() %>
                            </span>
                        </div>

                        <!-- Skill Overlaps -->
                        <div class="border-top border-secondary border-opacity-20 pt-4 mb-2">
                            <h6 class="text-success small fw-bold text-uppercase mb-3"><i class="fa-solid fa-circle-check me-1"></i> Verified Matched Skills</h6>
                            <div class="d-flex flex-wrap gap-2 mb-4">
                                <% 
                                    Set<String> matched = (Set<String>) request.getAttribute("matchedSkills");
                                    if (matched != null && !matched.isEmpty()) {
                                        for (String skill : matched) {
                                %>
                                    <span class="badge bg-success bg-opacity-15 text-success border border-success border-opacity-25 py-2 px-3"><%= skill %></span>
                                <% 
                                        }
                                    } else {
                                %>
                                    <span class="text-white-50 small italic">No matching skills identified in document parser.</span>
                                <% } %>
                            </div>

                            <h6 class="text-danger small fw-bold text-uppercase mb-3"><i class="fa-solid fa-triangle-exclamation me-1"></i> Missing Skill Gaps</h6>
                            <div class="d-flex flex-wrap gap-2">
                                <% 
                                    Set<String> missing = (Set<String>) request.getAttribute("missingSkills");
                                    if (missing != null && !missing.isEmpty()) {
                                        for (String skill : missing) {
                                %>
                                    <span class="badge bg-danger bg-opacity-15 text-danger border border-danger border-opacity-25 py-2 px-3"><%= skill %></span>
                                <% 
                                        }
                                    } else {
                                %>
                                    <span class="badge bg-success bg-opacity-15 text-success border border-success border-opacity-25 py-2 px-3">No gaps! Perfect compatibility.</span>
                                <% } %>
                            </div>
                        </div>
                    </div>

                    <!-- Direct Application Form -->
                    <div class="border-top border-secondary border-opacity-20 pt-4 text-end">
                        <form action="ApplyJobServlet" method="POST">
                            <input type="hidden" name="action" value="apply">
                            <input type="hidden" name="jobId" value="<%= bestJob.getJobId() %>">
                            <input type="hidden" name="atsScore" value="<%= score %>">
                            <button type="submit" class="btn px-5 py-3" style="background: var(--primary-grad); border:none;">
                                Apply Instantly for Role <i class="fa-solid fa-paper-plane ms-1"></i>
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <!-- AI Improvement Roadmap Section -->
        <% 
            List<RoadmapStep> roadmap = AIEngine.generateRoadmap((Set<String>) request.getAttribute("missingSkills"));
            if (roadmap != null && !roadmap.isEmpty()) {
        %>
            <div class="glass-panel mt-5 py-5 px-4 animate__animated animate__fadeInUp" style="animation-delay: 0.2s">
                <div class="mb-4">
                    <span class="text-info text-uppercase fw-bold small"><i class="fa-solid fa-route me-1"></i> AI Skill Roadmap</span>
                    <h3 class="text-white fw-bold mt-1">Roadmap to Boost Your Match Score</h3>
                    <p class="text-white-50">Acquiring these missing skills increases your keyword mapping overlaps dynamically, pushing your ATS score upwards.</p>
                </div>

                <div class="roadmap-timeline mt-4">
                    <% for (RoadmapStep step : roadmap) { %>
                        <div class="roadmap-item">
                            <div class="roadmap-dot"></div>
                            <div class="p-4 rounded-4 bg-dark bg-opacity-35 border border-secondary border-opacity-15">
                                <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-3">
                                    <div>
                                        <h5 class="text-white fw-bold mb-1"><%= step.getSkillName() %></h5>
                                        <span class="badge bg-secondary border border-secondary border-opacity-30"><%= step.getDifficulty() %> Level</span>
                                    </div>
                                    <span class="badge bg-success bg-opacity-20 text-success border border-success border-opacity-35 p-2 font-monospace">
                                        <i class="fa-solid fa-caret-up"></i> +<%= step.getAtsIncrease() %>% ATS Score
                                    </span>
                                </div>
                                <p class="text-white-50 small mb-3"><%= step.getAction() %></p>
                                <div class="bg-black bg-opacity-25 p-2 rounded-3 border border-secondary border-opacity-10 d-inline-block small text-white-50">
                                    📚 <strong class="text-white">Recommended:</strong> <%= step.getResource() %>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } %>

        <!-- Alternative Matches Grid Section -->
        <% 
            List<JobMatchResult> rankedMatches = (List<JobMatchResult>) request.getAttribute("rankedMatches");
            if (rankedMatches != null && rankedMatches.size() > 1) {
        %>
            <div class="mt-5 animate__animated animate__fadeInUp" style="animation-delay: 0.3s">
                <div class="mb-4">
                    <span class="text-primary text-uppercase fw-bold small"><i class="fa-solid fa-briefcase me-1"></i> Alternative Positions</span>
                    <h3 class="text-white fw-bold mt-1">Ranked Alternative Matches</h3>
                    <p class="text-white-50 font-sans">Other available listings in our recruitment database evaluated against your profile.</p>
                </div>

                <div class="row g-4">
                    <% 
                        for (int i = 1; i < rankedMatches.size(); i++) {
                            JobMatchResult alternative = rankedMatches.get(i);
                            int altScore = alternative.atsScore;
                            String altColor = "#f43f5e";
                            if (altScore >= 80) altColor = "#10b981";
                            else if (altScore >= 50) altColor = "#6366f1";
                    %>
                        <div class="col-md-6 col-lg-4">
                            <div class="premium-card h-100 d-flex flex-direction-column justify-content-between p-4">
                                <div>
                                    <div class="d-flex justify-content-between align-items-center mb-3">
                                        <span class="badge text-white py-1.5 px-3 rounded-pill fw-bold small" style="background: <%= altColor %>;">
                                            <%= altScore %>% Match
                                        </span>
                                        <span class="text-white-50 small" style="font-size:11px;">
                                            Cosine: <%= alternative.getCosineMetricFormatted() %>%
                                        </span>
                                    </div>
                                    <h5 class="text-white fw-bold mb-1"><%= alternative.job.getTitle() %></h5>
                                    <p class="text-white-50 small mb-3">
                                        🏢 <%= alternative.job.getCompanyName() %> &nbsp;|&nbsp; 📍 <%= alternative.job.getLocation() %>
                                    </p>
                                </div>

                                <div class="border-top border-secondary border-opacity-10 pt-3 mt-3 d-flex align-items-center justify-content-between">
                                    <span class="small text-white-50">Min Exp: <strong class="text-white"><%= alternative.job.getMinYearsExperience() %> yrs</strong></span>
                                    <form action="ApplyJobServlet" method="POST" style="margin: 0;">
                                        <input type="hidden" name="action" value="apply">
                                        <input type="hidden" name="jobId" value="<%= alternative.job.getJobId() %>">
                                        <input type="hidden" name="atsScore" value="<%= altScore %>">
                                        <button type="submit" class="btn btn-sm px-3 py-2" style="background: var(--accent-grad); border:none; color:#0b111e; font-weight:700;">
                                            Apply
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } %>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
