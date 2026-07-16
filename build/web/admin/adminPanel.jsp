<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.JobDescription" %>
<%@ page import="model.InterviewSchedule" %>
<%@ page import="model.Resume" %>
<%@ page import="model.CandidateMatch" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/hr-login.jsp");
        return;
    }
    String role = (String) session.getAttribute("role");
    if (!"hr".equals(role) && !"admin".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/DashboardServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HR Recruiter Dashboard - SmartResume.AI</title>
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- CDNs -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/assets/css/dashboard.css?v=1.0.2">
    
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
        .text-gradient-accent {
            background: var(--accent-grad);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
        .modal-content-custom {
            background: #0f172a;
            border: 1px solid rgba(255,255,255,0.08);
            color: #f8fafc;
            border-radius: 20px;
        }
    </style>
</head>
<body>

    <!-- Header Navigation -->
    <nav class="navbar navbar-expand-lg glass-nav py-3">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center" href="${pageContext.request.contextPath}/index.jsp" style="font-size:24px; font-weight:800; background: var(--primary-grad); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                <i class="fa-solid fa-brain me-2"></i> SmartResume.AI
            </a>
            <div class="ms-auto d-flex align-items-center gap-3">
                <span class="text-white-50 d-none d-md-inline">Logged in as Recruiter: <strong class="text-white"><%= session.getAttribute("user") %></strong></span>
                <button class="btn btn-secondary px-3 py-2" data-bs-toggle="modal" data-bs-target="#postJobModal">
                    <i class="fa-solid fa-circle-plus me-1"></i> Post New Job
                </button>
                <form action="${pageContext.request.contextPath}/AuthenticationServlet" method="POST" style="margin: 0;">
                    <input type="hidden" name="action" value="logout">
                    <button type="submit" class="btn px-3 py-2" style="background: var(--danger-grad); border:none; color: white !important;"><i class="fa-solid fa-power-off me-1"></i> Exit</button>
                </form>
            </div>
        </div>
    </nav>

    <!-- Dashboard Container -->
    <div class="container py-5 animate__animated animate__fadeIn">
        
        <!-- Welcome Recruiters Header -->
        <div class="glass-panel p-5 mb-5 position-relative overflow-hidden">
            <div class="position-absolute top-50 end-0 translate-middle-y w-25 h-100 bg-primary bg-opacity-10 rounded-full filter blur-xl z-0"></div>
            <div class="position-relative z-1">
                <span class="badge py-2 px-3 mb-3 text-uppercase" style="background: rgba(99, 102, 241, 0.15); color: #818cf8; border: 1px solid rgba(99, 102, 241, 0.25);">Recruiter command matrix</span>
                <h1 class="display-5 fw-extrabold text-white">Smart Recruitment Console</h1>
                <p class="text-white-50 mb-0">Publish target job roles, calculate candidate ATS matrix listings automatically, examine resumes, and schedule candidate interview tracks.</p>
            </div>
        </div>

        <% 
            List<JobDescription> postedJobs = (List<JobDescription>) request.getAttribute("postedJobs");
            List<InterviewSchedule> scheduledInterviews = (List<InterviewSchedule>) request.getAttribute("scheduledInterviews");
            List<Resume> allResumes = (List<Resume>) request.getAttribute("allResumes");
            List<CandidateMatch> rankedCandidates = (List<CandidateMatch>) request.getAttribute("rankedCandidates");
            Integer selectedJobId = (Integer) request.getAttribute("selectedJobId");
            JobDescription selectedJob = (JobDescription) request.getAttribute("selectedJob");
        %>

        <!-- KPI Metrics Grid -->
        <div class="row g-4 mb-5">
            <div class="col-md-4">
                <div class="glass-panel text-center p-4">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2 d-block">Active Job Positions</span>
                    <h2 class="display-4 fw-extrabold text-gradient-primary mb-0"><%= postedJobs != null ? postedJobs.size() : 0 %></h2>
                </div>
            </div>
            <div class="col-md-4">
                <div class="glass-panel text-center p-4">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2 d-block">Evaluated Candidate Resumes</span>
                    <h2 class="display-4 fw-extrabold text-gradient-accent mb-0"><%= allResumes != null ? allResumes.size() : 0 %></h2>
                </div>
            </div>
            <div class="col-md-4">
                <div class="glass-panel text-center p-4">
                    <span class="text-white-50 small fw-bold text-uppercase mb-2 d-block">Scheduled Interview Tracks</span>
                    <h2 class="display-4 fw-extrabold text-white mb-0"><%= scheduledInterviews != null ? scheduledInterviews.size() : 0 %></h2>
                </div>
            </div>
        </div>

        <!-- Session Message alerts -->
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

        <div class="row g-4">
            <!-- Job Select Dropdown -->
            <div class="col-12">
                <div class="glass-panel p-4">
                    <h5 class="text-white fw-bold mb-3"><i class="fa-solid fa-sliders text-primary me-1"></i> Selection Parameter: Job Rank Matrix</h5>
                    <div class="d-flex flex-column flex-md-row gap-3 align-items-center">
                        <form action="CompanyDashboardServlet" method="GET" class="d-flex flex-grow-1 w-100" style="margin:0;">
                            <select name="jobId" class="form-select bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2.5 px-3" onchange="this.form.submit()">
                                <% if (postedJobs != null) {
                                    for (JobDescription jd : postedJobs) {
                                %>
                                    <option value="<%= jd.getJobId() %>" <%= selectedJobId != null && selectedJobId == jd.getJobId() ? "selected" : "" %>>
                                        <%= jd.getTitle() %> (at <%= jd.getCompanyName() %>)
                                    </option>
                                <% } } %>
                            </select>
                            <noscript><button type="submit" class="btn btn-secondary ms-2">Select</button></noscript>
                        </form>
                        
                        <% if (selectedJob != null) { %>
                            <div class="d-flex gap-2 w-100 w-md-auto justify-content-end">
                                <button class="btn px-4 py-2.5 btn-secondary" data-bs-toggle="modal" data-bs-target="#editJobModal">
                                    <i class="fa-solid fa-pen-to-square"></i> Edit
                                </button>
                                <form action="${pageContext.request.contextPath}/JobPostServlet" method="POST" onsubmit="return confirm('Are you sure you want to delete this job description and all candidate compatibility matches?');" style="margin:0;">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="jobId" value="<%= selectedJob.getJobId() %>">
                                    <button type="submit" class="btn px-4 py-2.5" style="background: var(--danger-grad); border:none; color: white !important;">
                                        <i class="fa-solid fa-trash"></i> Delete
                                    </button>
                                </form>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Job Ranked Applicant Table -->
            <% if (selectedJob != null) { %>
                <div class="col-12">
                    <div class="glass-panel p-4">
                        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
                            <div>
                                <span class="text-white-50 small">Active Selection Overview:</span>
                                <h4 class="text-white fw-bold m-0 mt-1"><%= selectedJob.getTitle() %></h4>
                            </div>
                            <div class="d-flex flex-wrap gap-2">
                                <span class="badge bg-secondary border border-secondary border-opacity-35 p-2 rounded-3 small">
                                    Required: <%= selectedJob.getRequiredSkills() %>
                                </span>
                                <span class="badge p-2 rounded-3 small" style="background: rgba(16, 185, 129, 0.15); color: #10b981; border: 1px solid rgba(16, 185, 129, 0.25);">
                                    Budget: <%= selectedJob.getSalaryRange() != null ? selectedJob.getSalaryRange() : "N/A" %>
                                </span>
                                <span class="badge p-2 rounded-3 small" style="background: rgba(0, 242, 254, 0.15); color: #00f2fe; border: 1px solid rgba(0, 242, 254, 0.25);">
                                    Location: <%= selectedJob.getLocation() != null ? selectedJob.getLocation() : "N/A" %>
                                </span>
                            </div>
                        </div>

                        <div class="table-responsive">
                            <table class="table table-dark table-hover border-secondary border-opacity-15 align-middle">
                                <thead>
                                    <tr class="text-white-50 small">
                                        <th>Candidate Profile Name</th>
                                        <th>Email Address</th>
                                        <th>Phone Contact</th>
                                        <th>ATS Match Compatibility</th>
                                        <th class="text-end">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% 
                                        if (rankedCandidates != null && !rankedCandidates.isEmpty()) {
                                            for (CandidateMatch cm : rankedCandidates) {
                                                String color = "bg-danger bg-opacity-20 text-danger border-danger border-opacity-35";
                                                if (cm.getAtsScore() >= 80) color = "bg-success bg-opacity-20 text-success border-success border-opacity-35";
                                                else if (cm.getAtsScore() >= 50) color = "bg-primary bg-opacity-20 text-primary border-primary border-opacity-35";
                                    %>
                                        <tr>
                                            <td class="text-white fw-bold"><%= cm.getCandidateName() %></td>
                                            <td class="text-white-50 small"><%= cm.getEmail() %></td>
                                            <td class="text-white-50 small"><%= cm.getPhone() %></td>
                                            <td>
                                                <span class="badge border py-1.5 px-3 rounded-pill fw-bold" class="<%= color %>" style="background: rgba(255,255,255,0.03); color: <%= cm.getAtsScore() >= 80 ? "#10b981" : (cm.getAtsScore() >= 50 ? "#6366f1" : "#f43f5e") %>; border-color: <%= cm.getAtsScore() >= 80 ? "#10b981" : (cm.getAtsScore() >= 50 ? "#6366f1" : "#f43f5e") %> !important;">
                                                    <%= cm.getAtsScore() %>% Compatibility
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <div class="d-inline-flex gap-2">
                                                    <!-- View Resume Button -->
                                                    <button class="btn btn-sm btn-secondary" onclick="viewCandidateResume(<%= cm.getResumeId() %>, '<%= cm.getCandidateName() %>')">
                                                        <i class="fa-solid fa-file-invoice"></i> View Resume
                                                    </button>
                                                    
                                                    <!-- Schedule Interview Button -->
                                                    <button class="btn btn-sm btn-primary" onclick="openScheduleModal(<%= cm.getUserId() %>, <%= selectedJobId %>, '<%= cm.getCandidateName() %>', '<%= selectedJob.getTitle() %>')">
                                                        <i class="fa-solid fa-calendar-plus"></i> Schedule
                                                    </button>
                                                </div>
                                            </td>
                                        </tr>
                                    <% } } else { %>
                                        <tr>
                                            <td colspan="5" class="text-center text-white-50 small py-4">No candidates matched. Ensure resumes are uploaded in database pool.</td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            <% } %>

            <!-- Scheduled Interviews Track Table -->
            <div class="col-12 mt-4">
                <div class="glass-panel p-4">
                    <h5 class="text-white fw-bold mb-4"><i class="fa-solid fa-calendar-check text-warning me-1"></i> Active Recruiter Interview Schedules</h5>
                    <div class="table-responsive">
                        <table class="table table-dark table-hover border-secondary border-opacity-15 align-middle">
                            <thead>
                                <tr class="text-white-50 small">
                                    <th>Candidate Name</th>
                                    <th>Job Role</th>
                                    <th>Scheduled Date/Time</th>
                                    <th>Recruitment Status</th>
                                    <th>Interview Feedback</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (scheduledInterviews != null && !scheduledInterviews.isEmpty()) {
                                    for (InterviewSchedule is : scheduledInterviews) {
                                        String badge = "bg-warning";
                                        if ("Completed".equals(is.getStatus())) badge = "bg-success";
                                        else if ("Cancelled".equals(is.getStatus())) badge = "bg-danger";
                                %>
                                    <tr>
                                        <td class="text-white fw-bold"><%= is.getCandidateName() %></td>
                                        <td class="text-white-50"><%= is.getJobTitle() %></td>
                                        <td class="text-white-50 small"><%= is.getScheduledAt() %></td>
                                        <td><span class="badge <%= badge %> p-2"><%= is.getStatus() %></span></td>
                                        <td class="text-white-50 small text-truncate" style="max-width: 250px;"><%= is.getFeedback() != null ? is.getFeedback() : "Awaiting Evaluation..." %></td>
                                    </tr>
                                <% } } else { %>
                                    <tr>
                                        <td colspan="5" class="text-center text-white-50 small py-4">No interviews scheduled.</td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </div>
    </div>

    <!-- Modal 1: Post New Job -->
    <div class="modal fade" id="postJobModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content modal-content-custom">
                <div class="modal-header border-secondary border-opacity-15 p-4">
                    <h5 class="modal-title text-white fw-bold"><i class="fa-solid fa-briefcase text-gradient-primary me-1"></i> Post New Job Description</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/JobPostServlet" method="POST">
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Job Position Title</label>
                            <input type="text" name="title" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="e.g. Senior Backend Java Architect" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Required Core Skills (comma separated)</label>
                            <textarea name="reqSkills" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" rows="3" placeholder="e.g. java, spring boot, hibernate, mysql, docker" required></textarea>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Min Experience (Yrs)</label>
                                <input type="number" name="minYearsExp" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="e.g. 5.0" step="0.5" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Target Degree / Education</label>
                                <input type="text" name="targetDegree" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="e.g. B.Sc. in CS" required>
                            </div>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Salary Range / Budget</label>
                                <input type="text" name="salaryRange" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="e.g. LKR 150,000 - 300,000" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Location</label>
                                <input type="text" name="location" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="e.g. Colombo, LK / Remote" required>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer border-secondary border-opacity-15 p-4 d-flex justify-content-end gap-2">
                        <button type="button" class="btn btn-secondary py-2" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn py-2 px-4" style="background: var(--primary-grad); border:none; color: white !important;">Publish & Calculate Matrix</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal 1.5: Edit Job -->
    <% if (selectedJob != null) { %>
    <div class="modal fade" id="editJobModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content modal-content-custom">
                <div class="modal-header border-secondary border-opacity-15 p-4">
                    <h5 class="modal-title text-white fw-bold"><i class="fa-solid fa-pen-to-square text-gradient-primary me-1"></i> Edit Job Description</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/JobPostServlet" method="POST">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" name="jobId" value="<%= selectedJob.getJobId() %>">
                    
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Job Position Title</label>
                            <input type="text" name="title" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" value="<%= selectedJob.getTitle() %>" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Required Core Skills (comma separated)</label>
                            <textarea name="reqSkills" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" rows="3" required><%= selectedJob.getRequiredSkills() %></textarea>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Min Experience (Yrs)</label>
                                <input type="number" name="minYearsExp" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" value="<%= selectedJob.getMinYearsExperience() %>" step="0.5" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Target Degree / Education</label>
                                <input type="text" name="targetDegree" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" value="<%= selectedJob.getTargetDegree() %>" required>
                            </div>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Salary Range / Budget</label>
                                <input type="text" name="salaryRange" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" value="<%= selectedJob.getSalaryRange() != null ? selectedJob.getSalaryRange() : "" %>" required>
                            </div>
                            <div class="col-6">
                                <label class="form-label text-white-50 small fw-bold text-uppercase">Location</label>
                                <input type="text" name="location" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" value="<%= selectedJob.getLocation() != null ? selectedJob.getLocation() : "" %>" required>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer border-secondary border-opacity-15 p-4 d-flex justify-content-end gap-2">
                        <button type="button" class="btn btn-secondary py-2" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn py-2 px-4" style="background: var(--primary-grad); border:none; color: white !important;">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <% } %>

    <!-- Modal 2: Schedule Interview -->
    <div class="modal fade" id="scheduleModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content modal-content-custom">
                <div class="modal-header border-secondary border-opacity-15 p-4">
                    <h5 class="modal-title text-white fw-bold"><i class="fa-solid fa-calendar-plus text-gradient-accent me-1"></i> Invite Candidate to Interview</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/ApplyJobServlet" method="POST">
                    <input type="hidden" name="action" value="scheduleInterview">
                    <input type="hidden" name="candidateUserId" id="modalCandidateUserId">
                    <input type="hidden" name="jobId" id="modalJobId">
                    
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Candidate Name</label>
                            <input type="text" id="modalCandidateName" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" readonly style="opacity:0.7;">
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Target Position</label>
                            <input type="text" id="modalJobTitle" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" readonly style="opacity:0.7;">
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Scheduled Date & Time</label>
                            <input type="datetime-local" name="scheduledAt" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" required style="outline:none; box-shadow:none;">
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-white-50 small fw-bold text-uppercase">Recruiter Notes / Instructions</label>
                            <textarea name="notes" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" rows="3" placeholder="Provide meeting links or interview instructions..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer border-secondary border-opacity-15 p-4 d-flex justify-content-end gap-2">
                        <button type="button" class="btn btn-secondary py-2" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn py-2 px-4" style="background: var(--primary-grad); border:none; color: white !important;">Send Invitation</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal 3: View Resume Raw Text -->
    <div class="modal fade" id="resumeModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content modal-content-custom">
                <div class="modal-header border-secondary border-opacity-15 p-4">
                    <h5 class="modal-title text-white fw-bold"><i class="fa-solid fa-file-invoice text-gradient-primary me-1"></i> Candidate Resume Viewer</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-2">
                        <span class="text-white-50 small">Candidate:</span>
                        <strong class="text-white" id="resumeViewerName">Jane Doe</strong>
                    </div>
                    <hr class="border-secondary border-opacity-20">
                    <pre class="bg-black bg-opacity-40 p-4 rounded-4 border border-secondary border-opacity-15 text-white-50 font-monospace small" id="resumeViewerText" style="white-space: pre-wrap; word-wrap: break-word; max-height: 450px; overflow-y:auto; line-height: 1.6;"></pre>
                </div>
                <div class="modal-footer border-secondary border-opacity-15 p-4">
                    <button type="button" class="btn btn-secondary py-2" data-bs-dismiss="modal">Close Viewer</button>
                </div>
            </div>
        </div>
    </div>

    <!-- Javascripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Opening Interview schedule modal
        function openScheduleModal(userId, jobId, candidateName, jobTitle) {
            document.getElementById('modalCandidateUserId').value = userId;
            document.getElementById('modalJobId').value = jobId;
            document.getElementById('modalCandidateName').value = candidateName;
            document.getElementById('modalJobTitle').value = jobTitle;
            
            const modal = new bootstrap.Modal(document.getElementById('scheduleModal'));
            modal.show();
        }

        // View Resume details
        const resumeTextPool = {};
        <% if (allResumes != null) {
            for (Resume r : allResumes) {
                // escape quotes and backslashes for JS safety
                String escapedText = r.getRawText()
                                      .replace("\\", "\\\\")
                                      .replace("\"", "\\\"")
                                      .replace("\n", "\\n")
                                      .replace("\r", "");
        %>
            resumeTextPool[<%= r.getId() %>] = "<%= escapedText %>";
        <% } } %>

        function viewCandidateResume(resumeId, candidateName) {
            const rawText = resumeTextPool[resumeId] || "Error: Candidate resume text not available.";
            document.getElementById('resumeViewerName').innerText = candidateName;
            document.getElementById('resumeViewerText').innerText = rawText;
            
            const modal = new bootstrap.Modal(document.getElementById('resumeModal'));
            modal.show();
        }
    </script>
</body>
</html>