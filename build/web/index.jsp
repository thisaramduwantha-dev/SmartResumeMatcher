<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="AI-Powered Recruitment, Resume Matching, and Smart Interview Preparation.">
    <title>SmartResume.AI - Premium Recruitment Platform</title>
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- CDNs -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/aos@2.3.4/dist/aos.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">
    <link rel="stylesheet" type="text/css" href="assets/css/dashboard.css">
    
    <style>
        /* Modern aesthetic overrides and enhancements */
        body {
            font-family: 'Outfit', sans-serif;
            background-color: #0b111e !important;
            color: #f8fafc;
            overflow-x: hidden;
        }
        .hero-section {
            padding: 120px 0 80px 0;
            position: relative;
        }
        .glow-circle {
            position: absolute;
            border-radius: 50%;
            filter: blur(120px);
            z-index: -1;
            opacity: 0.5;
        }
        .glow-1 {
            width: 300px;
            height: 300px;
            background: rgba(99, 102, 241, 0.35);
            top: 10%;
            left: 5%;
        }
        .glow-2 {
            width: 400px;
            height: 400px;
            background: rgba(168, 85, 247, 0.25);
            bottom: 10%;
            right: 5%;
        }
        .navbar-brand-custom {
            font-size: 26px;
            font-weight: 800;
            background: var(--primary-grad);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            letter-spacing: -0.5px;
        }
        .glass-nav {
            background: rgba(11, 17, 30, 0.75);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            transition: all 0.3s ease;
        }
        .premium-card {
            background: rgba(30, 41, 59, 0.45);
            border: 1px solid rgba(255, 255, 255, 0.06);
            border-radius: 20px;
            padding: 30px;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            backdrop-filter: blur(12px);
        }
        .premium-card:hover {
            transform: translateY(-8px);
            border-color: rgba(99, 102, 241, 0.3);
            box-shadow: 0 20px 40px rgba(99, 102, 241, 0.1);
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
        .icon-box {
            width: 60px;
            height: 60px;
            border-radius: 16px;
            background: rgba(99, 102, 241, 0.1);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            color: #6366f1;
            margin-bottom: 20px;
            border: 1px solid rgba(99, 102, 241, 0.2);
        }
    </style>
</head>
<body>

    <!-- Glow Backdrops -->
    <div class="glow-circle glow-1"></div>
    <div class="glow-circle glow-2"></div>

    <!-- Navigation Header -->
    <nav class="navbar navbar-expand-lg fixed-top glass-nav py-3">
        <div class="container">
            <a class="navbar-brand navbar-brand-custom d-flex align-items-center" href="index.jsp">
                <i class="fa-solid fa-brain me-2 text-gradient-primary"></i> SmartResume.AI
            </a>
            <button class="navbar-toggler border-0 text-white" type="button" data-bs-toggle="collapse" data-bs-target="#navbarContent">
                <i class="fa-solid fa-bars fs-3"></i>
            </button>
            <div class="collapse navbar-collapse" id="navbarContent">
                <ul class="navbar-nav ms-auto mb-2 mb-lg-0 align-items-center gap-3">
                    <li class="nav-item">
                        <a class="nav-link text-white-50 hover-text-white" href="#features">Platform Features</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link text-white-50 hover-text-white" href="#about">About System</a>
                    </li>
                    <li class="nav-item ms-lg-2">
                        <a href="login.jsp" class="btn btn-outline-light px-4 py-2" id="navLoginBtn">Candidate Login</a>
                    </li>
                    <li class="nav-item">
                        <a href="hr-login.jsp" class="btn px-4 py-2" style="background: var(--primary-grad); border:none;" id="navGetStartedBtn">Recruiter Portal</a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <header class="hero-section d-flex align-items-center min-vh-100">
        <div class="container">
            <div class="row align-items-center py-5">
                <div class="col-lg-6 text-center text-lg-start" data-aos="fade-right" data-aos-duration="1000">
                    <span class="badge bg-secondary text-uppercase py-2 px-3 mb-3 border border-secondary border-opacity-50 animate__animated animate__fadeInDown">
                        🚀 Next-Gen NLP Evaluation Engine
                    </span>
                    <h1 class="display-3 fw-extrabold mb-4 text-white leading-sm animate__animated animate__fadeInUp">
                        Match Resumes to Jobs with <span class="text-gradient-primary">AI Precision</span>
                    </h1>
                    <p class="fs-5 text-white-50 mb-5 animate__animated animate__fadeInUp" style="animation-delay: 0.2s">
                        A state-of-the-art SaaS recruitment platform. Automatically scan profiles, calculate compatibility, design skill roadmap paths, and prepare for interviews with mock evaluations.
                    </p>
                    <div class="d-flex flex-column flex-sm-row justify-content-center justify-content-lg-start gap-3 animate__animated animate__fadeInUp" style="animation-delay: 0.4s">
                        <a href="login.jsp" class="btn btn-lg px-4 py-3" style="background: var(--primary-grad); border:none; box-shadow: 0 4px 20px rgba(99, 102, 241, 0.4);">
                            <i class="fa-solid fa-cloud-arrow-up me-2"></i> Scan Your Resume
                        </a>
                        <a href="hr-login.jsp" class="btn btn-lg btn-secondary px-4 py-3">
                            <i class="fa-solid fa-briefcase me-2"></i> Post a Job (Recruiters)
                        </a>
                    </div>
                </div>
                <div class="col-lg-6 mt-5 mt-lg-0 text-center" data-aos="zoom-in-up" data-aos-duration="1200">
                    <!-- Glassmorphism interactive mock representation -->
                    <div class="premium-card mx-auto" style="max-width: 500px; border-radius: 24px; padding: 40px; box-shadow: 0 30px 60px rgba(0,0,0,0.4);">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <div class="text-start">
                                <h5 class="mb-1 text-white">ATS Scanning Simulator</h5>
                                <span class="text-white-50 small">Term Matrix Integration</span>
                            </div>
                            <span class="badge py-2 px-3" style="background: rgba(16, 185, 129, 0.15); color: #10b981; border: 1px solid rgba(16, 185, 129, 0.25);">Active System</span>
                        </div>
                        
                        <!-- Mini Circular Progress Demo -->
                        <div class="position-relative d-inline-block mb-4" style="width: 130px; height: 130px;">
                            <svg width="130" height="130" style="transform: rotate(-90deg);">
                                <circle cx="65" cy="65" r="56" stroke="rgba(255,255,255,0.05)" stroke-width="8" fill="transparent" />
                                <circle cx="65" cy="65" r="56" stroke="#00f2fe" stroke-width="8" fill="transparent" stroke-dasharray="351" stroke-dashoffset="52" stroke-linecap="round" />
                            </svg>
                            <div class="position-absolute top-50 start-50 translate-middle text-white text-center">
                                <span class="h3 fw-bold mb-0">85%</span><br>
                                <span class="small text-white-50" style="font-size: 10px;">MATCH</span>
                            </div>
                        </div>

                        <!-- Progress demo items -->
                        <div class="text-start gap-2 d-flex flex-column mt-2">
                            <div class="d-flex justify-content-between small">
                                <span class="text-white-50">Java Core Developer Target</span>
                                <span class="text-success"><i class="fa-solid fa-circle-check"></i> Matched</span>
                            </div>
                            <div class="progress bg-dark bg-opacity-50" style="height: 6px;">
                                <div class="progress-bar bg-gradient" style="width: 85%; background: var(--accent-grad);"></div>
                            </div>
                            <div class="d-flex justify-content-between small mt-2">
                                <span class="text-white-50">Missing Skill Gap Identified</span>
                                <span class="text-danger"><i class="fa-solid fa-triangle-exclamation"></i> Spring Boot</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <!-- Features Section -->
    <section id="features" class="py-5" style="background: rgba(15, 23, 42, 0.4); border-top: 1px solid rgba(255,255,255,0.02); border-bottom: 1px solid rgba(255,255,255,0.02);">
        <div class="container py-5">
            <div class="text-center mb-5" data-aos="fade-up">
                <span class="text-primary text-uppercase fw-bold small tracking-wider">Features Overview</span>
                <h2 class="display-5 fw-bold text-white mt-2">AI-Driven Capabilities</h2>
                <p class="text-white-50 mx-auto" style="max-width: 600px;">
                    Experience recruitment tooling modernized with natural language term indexing and responsive dashboard layouts.
                </p>
            </div>
            
            <div class="row g-4 mt-2">
                <!-- Card 1 -->
                <div class="col-md-4" data-aos="fade-up" data-aos-delay="100">
                    <div class="premium-card h-100">
                        <div class="icon-box"><i class="fa-solid fa-magnifying-glass-chart"></i></div>
                        <h4 class="text-white fw-bold mb-3">ATS Compatibility Index</h4>
                        <p class="text-white-50 small leading-md">
                            Evaluate resumes instantly against target jobs using vector space token mapping (Cosine Similarity) and Jaccard overlaps.
                        </p>
                    </div>
                </div>
                <!-- Card 2 -->
                <div class="col-md-4" data-aos="fade-up" data-aos-delay="200">
                    <div class="premium-card h-100">
                        <div class="icon-box" style="color: #00f2fe; background: rgba(0, 242, 254, 0.1); border-color: rgba(0, 242, 254, 0.2);"><i class="fa-solid fa-route"></i></div>
                        <h4 class="text-white fw-bold mb-3">Roadmap Path Generator</h4>
                        <p class="text-white-50 small leading-md">
                            Receive a customized roadmap detailing recommended tutorials and projects to acquire missing technologies and increase your ATS score.
                        </p>
                    </div>
                </div>
                <!-- Card 3 -->
                <div class="col-md-4" data-aos="fade-up" data-aos-delay="300">
                    <div class="premium-card h-100">
                        <div class="icon-box" style="color: #a855f7; background: rgba(168, 85, 247, 0.1); border-color: rgba(168, 85, 247, 0.2);"><i class="fa-solid fa-circle-question"></i></div>
                        <h4 class="text-white fw-bold mb-3">Interview Simulator</h4>
                        <p class="text-white-50 small leading-md">
                            Practice with domain-specific behavioral or technical interview questions, timed simulations, and keyword-based evaluation scorecards.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Recruiter and Candidate Double View Section -->
    <section id="about" class="py-5">
        <div class="container py-5">
            <div class="row align-items-center g-5">
                <div class="col-lg-6" data-aos="fade-right">
                    <span class="text-primary text-uppercase fw-bold small">For Job Seekers & Recruiters</span>
                    <h2 class="display-5 fw-bold text-white mt-2 mb-4">A Double-Sided Gateway</h2>
                    <p class="text-white-50 mb-4 leading-md">
                        SmartResume.AI unites recruitment agents and candidates in a unified ecosystem, providing distinct workflows and analytical tools for each user path.
                    </p>
                    
                    <div class="d-flex align-items-start gap-3 mb-4">
                        <div class="fs-4 text-gradient-primary mt-1"><i class="fa-solid fa-user-tie"></i></div>
                        <div>
                            <h5 class="text-white fw-bold">Candidate Command Board</h5>
                            <p class="text-white-50 small">Track submitted applications, save job listings, view profile completeness gauges, and get keyword improvement advice.</p>
                        </div>
                    </div>
                    
                    <div class="d-flex align-items-start gap-3">
                        <div class="fs-4 text-gradient-accent mt-1"><i class="fa-solid fa-building-user"></i></div>
                        <div>
                            <h5 class="text-white fw-bold">Recruiter Admin Matrix</h5>
                            <p class="text-white-50 small">Post jobs, review auto-ranked candidate lists, download raw resume profiles, and schedule interviews with automatic candidate notifications.</p>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-6" data-aos="fade-left">
                    <div class="position-relative">
                        <div class="position-absolute top-50 start-50 translate-middle w-75 h-75 bg-primary bg-opacity-10 rounded-full filter blur-xl z-0"></div>
                        <img src="https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80" alt="Recruitment Platform Mockup" class="img-fluid rounded-4 shadow-2xl border border-secondary border-opacity-20 position-relative z-10" style="object-fit: cover; max-height: 400px; width: 100%;">
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="py-5 border-top border-secondary border-opacity-10 bg-dark bg-opacity-20 text-center">
        <div class="container">
            <h5 class="text-white fw-bold mb-3"><i class="fa-solid fa-brain text-gradient-primary me-1"></i> SmartResume.AI</h5>
            <p class="text-white-50 small mb-4">University Final Year Project - Redesigned SaaS Edition.</p>
            <div class="d-flex justify-content-center gap-3 mb-4 text-white-50">
                <a href="#" class="hover-text-white text-decoration-none"><i class="fa-brands fa-github fs-5"></i></a>
                <a href="#" class="hover-text-white text-decoration-none"><i class="fa-brands fa-linkedin fs-5"></i></a>
                <a href="#" class="hover-text-white text-decoration-none"><i class="fa-brands fa-twitter fs-5"></i></a>
            </div>
            <p class="text-white-50" style="font-size: 12px; margin: 0;">&copy; 2026 SmartResume.AI. All architectural rights reserved.</p>
        </div>
    </footer>

    <!-- Scripts -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/aos@2.3.4/dist/aos.js"></script>
    <script>
        AOS.init({
            once: true,
            duration: 800
        });
    </script>
</body>
</html>