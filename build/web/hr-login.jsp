<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employer Command Portal - SmartResume.AI</title>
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
            background-color: #060b13 !important;
            color: #f8fafc;
            min-height: 100vh;
            overflow-x: hidden;
        }
        .split-layout {
            min-height: 100vh;
        }
        .left-panel {
            background: linear-gradient(135deg, rgba(6, 11, 19, 0.96) 0%, rgba(15, 23, 42, 0.8) 100%), 
                        url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=1200&q=80');
            background-size: cover;
            background-position: center;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 60px;
            border-right: 1px solid rgba(255,255,255,0.05);
        }
        .right-panel {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px;
            position: relative;
        }
        .form-card {
            background: rgba(15, 23, 42, 0.6);
            border: 1px solid rgba(0, 242, 254, 0.15);
            border-radius: 24px;
            padding: 40px;
            width: 100%;
            max-width: 480px;
            backdrop-filter: blur(20px);
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.5);
        }
        .nav-tabs-custom {
            border: none;
            background: rgba(9, 13, 22, 0.6);
            border-radius: 12px;
            padding: 4px;
            margin-bottom: 30px;
        }
        .nav-tabs-custom .nav-link {
            border: none;
            color: #94a3b8;
            font-weight: 600;
            padding: 10px 20px;
            border-radius: 8px;
            background: transparent;
            transition: all 0.2s ease;
            width: 50%;
            text-align: center;
        }
        .nav-tabs-custom .nav-link.active {
            background: var(--accent-grad);
            color: #0f172a;
            box-shadow: 0 4px 15px rgba(0, 242, 254, 0.3);
        }
        .glow-bg {
            position: absolute;
            width: 400px;
            height: 400px;
            border-radius: 50%;
            background: rgba(0, 242, 254, 0.12);
            filter: blur(100px);
            top: 20%;
            right: 10%;
            z-index: -1;
        }
        .btn-recruiter {
            background: var(--accent-grad);
            border: none;
            color: #0f172a !important;
            font-weight: 600;
            box-shadow: 0 4px 15px rgba(0, 242, 254, 0.3);
        }
        .btn-recruiter:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(0, 242, 254, 0.4);
        }
    </style>
</head>
<body>

    <div class="glow-bg"></div>

    <div class="container-fluid p-0">
        <div class="row g-0 split-layout">
            <!-- Left Panel (Info & Branding) -->
            <div class="col-lg-6 d-none d-lg-flex left-panel position-relative">
                <div class="mb-5 animate__animated animate__fadeIn">
                    <a href="index.jsp" class="text-decoration-none d-flex align-items-center" style="font-size: 28px; font-weight:800; background: var(--accent-grad); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                        <i class="fa-solid fa-brain me-2"></i> SmartResume.AI
                    </a>
                </div>
                <div class="my-auto animate__animated animate__fadeInUp" style="animation-delay: 0.2s;">
                    <h1 class="display-4 fw-extrabold text-white mb-4 leading-sm">
                        Talent Acquisition Control Desk
                    </h1>
                    <p class="fs-5 text-white-50 mb-5 leading-md" style="max-width: 500px;">
                        Access real-time applicant indexing metrics, publish target job profiles, inspect auto-matched ranking lists, and manage virtual interview sessions.
                    </p>
                    
                    <div class="d-flex flex-column gap-3">
                        <div class="d-flex align-items-center gap-3">
                            <span class="fs-4 text-info"><i class="fa-solid fa-shield-halved"></i></span>
                            <span class="text-white-50">Enterprise Recruiter Authorization</span>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="fs-4 text-info"><i class="fa-solid fa-list-check"></i></span>
                            <span class="text-white-50">Automated Applicant Scoring Matrix</span>
                        </div>
                        <div class="d-flex align-items-center gap-3">
                            <span class="fs-4 text-info"><i class="fa-solid fa-calendar-check"></i></span>
                            <span class="text-white-50">Interactive Scheduling & Notifications</span>
                        </div>
                    </div>
                </div>
                <div class="mt-auto text-white-50 small animate__animated animate__fadeIn" style="animation-delay: 0.4s;">
                    &copy; 2026 SmartResume.AI. All rights reserved.
                </div>
            </div>

            <!-- Right Panel (Forms) -->
            <div class="col-lg-6 right-panel">
                <div class="form-card animate__animated animate__fadeIn" style="animation-delay: 0.1s;">
                    <!-- Portal Indicator & Redirect Link -->
                    <div class="text-center mb-4">
                        <span class="badge py-2 px-3 mb-2" style="background: rgba(0, 242, 254, 0.15); color: #00f2fe; border: 1px solid rgba(0, 242, 254, 0.3); border-radius: 12px; font-weight: 600; font-size: 0.85rem;">
                            <i class="fa-solid fa-building-user me-1"></i> Recruiter Portal
                        </span>
                        <div class="small text-white-50 mt-1">
                            Are you a job seeker? <a href="login.jsp" class="text-info text-decoration-none fw-bold hover-underline" style="color: #a855f7 !important;">Access Candidate Portal <i class="fa-solid fa-arrow-right-to-bracket ms-1 small"></i></a>
                        </div>
                    </div>

                    <!-- Message Banners -->
                    <% if (request.getParameter("error") != null) { %>
                        <div class="alert alert-danger bg-danger bg-opacity-15 text-danger border-danger border-opacity-20 rounded-3 mb-4 text-center py-2 px-3 small" role="alert">
                            <i class="fa-solid fa-circle-exclamation me-1"></i> <%= request.getParameter("error") %>
                        </div>
                    <% } %>
                    <% if (request.getParameter("success") != null) { %>
                        <div class="alert alert-success bg-success bg-opacity-15 text-success border-success border-opacity-20 rounded-3 mb-4 text-center py-2 px-3 small" role="alert">
                            <i class="fa-solid fa-circle-check me-1"></i> <%= request.getParameter("success") %>
                        </div>
                    <% } %>

                    <!-- Tab headers for slide toggle -->
                    <nav class="nav nav-tabs nav-tabs-custom" id="formTabs" role="tablist">
                        <button class="nav-link active" id="login-tab" data-bs-toggle="tab" data-bs-target="#login-pane" type="button" role="tab" aria-controls="login-pane" aria-selected="true">Sign In</button>
                        <button class="nav-link" id="register-tab" data-bs-toggle="tab" data-bs-target="#register-pane" type="button" role="tab" aria-controls="register-pane" aria-selected="false">Create Account</button>
                    </nav>

                    <!-- Tab Contents -->
                    <div class="tab-content" id="formTabContent">
                        <!-- Sign In Pane -->
                        <div class="tab-pane fade show active" id="login-pane" role="tabpanel" aria-labelledby="login-tab">
                            <form action="AuthenticationServlet" method="POST">
                                <input type="hidden" name="action" value="login">
                                <input type="hidden" name="loginType" value="hr">
                                
                                <div class="mb-4">
                                    <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Employer Email</label>
                                    <input type="email" name="email" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-3 px-4" placeholder="recruiter@company.com" required autocomplete="username">
                                </div>
                                
                                <div class="mb-4">
                                    <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Security Password</label>
                                    <div class="position-relative">
                                        <input type="password" id="login-password" name="password" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-3 px-4 pe-5" placeholder="••••••••" required autocomplete="current-password">
                                        <button type="button" class="btn position-absolute end-0 top-50 translate-middle-y text-white-50 border-0 bg-transparent pe-3" onclick="togglePasswordVisibility('login-password', this)" style="box-shadow: none; outline: none; z-index: 10;">
                                            <i class="fa-solid fa-eye"></i>
                                        </button>
                                    </div>
                                </div>

                                <button type="submit" class="btn btn-recruiter btn-lg w-100 py-3 mt-2">
                                    Authorize Access <i class="fa-solid fa-arrow-right-to-bracket ms-1"></i>
                                </button>
                            </form>
                            
                            <!-- Interactive Quick Fill Card -->
                            <div class="text-center mt-4 p-3 rounded-4" style="background: rgba(255, 255, 255, 0.03); border: 1px solid rgba(255, 255, 255, 0.06); backdrop-filter: blur(4px);">
                                <span class="text-white-50 small d-block mb-2"><i class="fa-solid fa-wand-magic-sparkles me-1 text-info"></i> Quick Evaluation Login:</span>
                                <button type="button" class="btn btn-sm btn-outline-info w-100 py-2 border-info border-opacity-20 hover-bg-info hover-text-dark" onclick="quickFillRecruiter()" style="border-radius: 8px; transition: all 0.2s ease;">
                                    <i class="fa-solid fa-user-check me-1"></i> Use Recruiter Account
                                </button>
                            </div>
                        </div>

                        <!-- Sign Up Pane -->
                        <div class="tab-pane fade" id="register-pane" role="tabpanel" aria-labelledby="register-tab">
                            <form action="AuthenticationServlet" method="POST">
                                <input type="hidden" name="action" value="register">
                                <input type="hidden" name="loginType" value="hr">
                                <input type="hidden" name="role" value="hr">
                                
                                <div class="row g-2 mb-3">
                                    <div class="col-6">
                                        <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">First Name</label>
                                        <input type="text" name="firstName" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="Jane" required>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Last Name</label>
                                        <input type="text" name="lastName" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="Smith" required>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Corporate Email</label>
                                    <input type="email" name="email" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3" placeholder="recruiter@company.com" required autocomplete="username">
                                </div>
                                
                                <div class="mb-4">
                                    <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Security Password</label>
                                    <div class="position-relative">
                                        <input type="password" id="register-password" name="password" class="form-control bg-dark bg-opacity-50 border-secondary border-opacity-20 text-white rounded-3 py-2 px-3 pe-5" placeholder="••••••••" required autocomplete="new-password">
                                        <button type="button" class="btn position-absolute end-0 top-50 translate-middle-y text-white-50 border-0 bg-transparent pe-3" onclick="togglePasswordVisibility('register-password', this)" style="box-shadow: none; outline: none; z-index: 10;">
                                            <i class="fa-solid fa-eye"></i>
                                        </button>
                                    </div>
                                </div>

                                <button type="submit" class="btn btn-recruiter btn-lg w-100 py-3">
                                    Create Account <i class="fa-solid fa-user-plus ms-1"></i>
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function togglePasswordVisibility(fieldId, btnEl) {
            const field = document.getElementById(fieldId);
            const icon = btnEl.querySelector('i');
            if (field.type === 'password') {
                field.type = 'text';
                icon.classList.remove('fa-eye');
                icon.classList.add('fa-eye-slash');
            } else {
                field.type = 'password';
                icon.classList.remove('fa-eye-slash');
                icon.classList.add('fa-eye');
            }
        }

        function quickFillRecruiter() {
            document.querySelector('#login-pane input[name="email"]').value = 'hr@smartresume.com';
            document.querySelector('#login-pane input[name="password"]').value = 'hr123';
        }
    </script>
</body>
</html>
