<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
    <title>Upload Resume - SmartResume.AI</title>
    <!-- Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- CDNs -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/animate.css/4.1.1/animate.min.css">
    <!-- PDF.js CDN -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/2.16.105/pdf.min.js"></script>
    <link rel="stylesheet" type="text/css" href="assets/css/dashboard.css?v=1.0.2">
    
    <style>
        body {
            font-family: 'Outfit', sans-serif;
            background-color: #0b111e !important;
            color: #f8fafc;
            min-height: 100vh;
        }
        .upload-container {
            max-width: 800px;
            margin: 80px auto;
        }
        .drop-zone {
            border: 2px dashed rgba(99, 102, 241, 0.4);
            border-radius: 20px;
            background: rgba(30, 41, 59, 0.3);
            padding: 50px 30px;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
        }
        .drop-zone:hover, .drop-zone.dragover {
            border-color: #00f2fe;
            background: rgba(30, 41, 59, 0.5);
            box-shadow: 0 0 20px rgba(0, 242, 254, 0.1);
        }
        .drop-zone i {
            font-size: 50px;
            background: var(--primary-grad);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 20px;
        }
        .textarea-custom {
            background: rgba(15, 23, 42, 0.6);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 12px;
            color: #f8fafc;
            resize: vertical;
        }
        .textarea-custom:focus {
            background: rgba(15, 23, 42, 0.8);
            border-color: #6366f1;
            box-shadow: 0 0 0 4px rgba(99, 102, 241, 0.15);
            color: #f8fafc;
        }
        /* AI Processing Screen Overlay */
        #ai-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(11, 17, 30, 0.95);
            z-index: 9999;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-direction: column;
            backdrop-filter: blur(15px);
        }
        .step-item {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 20px;
            font-size: 18px;
            font-weight: 500;
            color: #94a3b8;
            opacity: 0.3;
            transition: all 0.3s ease;
            width: 320px;
        }
        .step-item.active {
            opacity: 1;
            color: #f8fafc;
            transform: scale(1.03);
        }
        .step-item.completed {
            opacity: 0.8;
            color: #10b981;
        }
        .step-icon {
            width: 30px;
            height: 30px;
            border-radius: 50%;
            border: 2px solid #94a3b8;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
        }
        .step-item.active .step-icon {
            border-color: #6366f1;
            background: rgba(99, 102, 241, 0.1);
            color: #6366f1;
        }
        .step-item.completed .step-icon {
            border-color: #10b981;
            background: rgba(16, 185, 129, 0.1);
            color: #10b981;
        }
        .radar-box {
            position: relative;
            width: 100px;
            height: 100px;
            margin-bottom: 40px;
        }
        .radar-circle {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 80px;
            height: 80px;
            border-radius: 50%;
            border: 2px solid #6366f1;
            animation: radarPulse 1.5s infinite ease-out;
            opacity: 0;
        }
        .radar-circle:nth-child(2) {
            animation-delay: 0.5s;
        }
        .radar-circle:nth-child(3) {
            animation-delay: 1s;
        }
        @keyframes radarPulse {
            0% { width: 40px; height: 40px; opacity: 0.8; }
            100% { width: 120px; height: 120px; opacity: 0; }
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
                <a href="DashboardServlet" class="btn btn-secondary px-3 py-2"><i class="fa-solid fa-arrow-left me-1"></i> Dashboard</a>
            </div>
        </div>
    </nav>

    <!-- Upload Body -->
    <div class="container">
        <div class="upload-container">
            <div class="glass-panel" style="padding: 40px 35px;">
                <h2 class="fw-bold mb-2 text-white">AI Profile Processing Portal</h2>
                <p class="text-white-50 mb-4">
                    Drop your resume document (.pdf or .txt) below to automatically extract matching skills, calculate ATS metrics, and discover job recommendations.
                </p>

                <!-- Drag & Drop Zone -->
                <div class="drop-zone mb-4" id="dropZone" onclick="document.getElementById('fileInput').click()">
                    <i class="fa-solid fa-cloud-arrow-up"></i>
                    <h5 class="text-white mb-2">Drag & Drop Resume File Here</h5>
                    <p class="text-white-50 small mb-3">Supports PDF and TXT documents up to 5MB</p>
                    <div class="btn btn-sm btn-secondary">Choose File</div>
                    <input type="file" id="fileInput" accept=".pdf,.txt" class="d-none">

                    <!-- Progress Loader inside drop zone -->
                    <div class="position-absolute top-0 start-0 w-100 h-100 bg-dark bg-opacity-95 rounded-4 d-none flex-column align-items-center justify-content-center" id="uploadProgressContainer">
                        <div class="spinner-border text-info mb-3" role="status"></div>
                        <h6 class="text-white mb-1" id="progressStatus">Uploading file...</h6>
                        <div class="progress w-50" style="height: 6px;">
                            <div class="progress-bar bg-info" id="progressBar" style="width: 0%"></div>
                        </div>
                    </div>
                </div>

                <!-- Manual Paste Area -->
                <form action="ResumeUploadServlet" method="POST" id="resumeForm">
                    <div class="mb-4">
                        <label class="form-label text-white-50 small text-uppercase tracking-wider fw-bold">Parsed / Manually Pasted Resume Text</label>
                        <textarea name="resumeText" id="resumeText" class="form-control textarea-custom" rows="10" placeholder="Paste resume details or let the drag & drop area extract it..." required></textarea>
                    </div>

                    <div class="d-flex justify-content-end gap-3">
                        <a href="DashboardServlet" class="btn btn-secondary px-4 py-2.5">Cancel</a>
                        <button type="submit" class="btn px-4 py-2.5" style="background: var(--primary-grad); border:none;" id="submitBtn">
                            Analyze & Find Best Match <i class="fa-solid fa-bolt ms-1 text-warning"></i>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- AI Processing Overlay (Initially Hidden) -->
    <div id="ai-overlay" class="d-none">
        <div class="radar-box">
            <div class="radar-circle"></div>
            <div class="radar-circle"></div>
            <div class="radar-circle"></div>
            <div class="position-absolute top-50 start-50 translate-middle text-primary fs-3">
                <i class="fa-solid fa-microchip animate__animated animate__pulse animate__infinite"></i>
            </div>
        </div>

        <h4 class="text-white fw-bold mb-2">SmartResume AI Pipeline Active</h4>
        <p class="text-white-50 small mb-5">Parsing tokens and running cosine calculations...</p>

        <!-- Steps list -->
        <div class="d-flex flex-column align-items-center">
            <div class="step-item" id="step1">
                <div class="step-icon" id="icon1"><i class="fa-solid fa-spinner fa-spin d-none"></i>1</div>
                <span>Resume Parsing</span>
            </div>
            <div class="step-item" id="step2">
                <div class="step-icon" id="icon2"><i class="fa-solid fa-spinner fa-spin d-none"></i>2</div>
                <span>Skill Extraction</span>
            </div>
            <div class="step-item" id="step3">
                <div class="step-icon" id="icon3"><i class="fa-solid fa-spinner fa-spin d-none"></i>3</div>
                <span>ATS Calculation</span>
            </div>
            <div class="step-item" id="step4">
                <div class="step-icon" id="icon4"><i class="fa-solid fa-spinner fa-spin d-none"></i>4</div>
                <span>Job Matching</span>
            </div>
            <div class="step-item" id="step5">
                <div class="step-icon" id="icon5"><i class="fa-solid fa-spinner fa-spin d-none"></i>5</div>
                <span>Recommendation Generation</span>
            </div>
        </div>
    </div>

    <!-- Scripting for client-side parsing & animations -->
    <script>
        // PDF.js worker setup
        pdfjsLib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/2.16.105/pdf.worker.min.js';

        const dropZone = document.getElementById('dropZone');
        const fileInput = document.getElementById('fileInput');
        const resumeText = document.getElementById('resumeText');
        const progressContainer = document.getElementById('uploadProgressContainer');
        const progressBar = document.getElementById('progressBar');
        const progressStatus = document.getElementById('progressStatus');
        const resumeForm = document.getElementById('resumeForm');
        const aiOverlay = document.getElementById('ai-overlay');

        // Drag events
        ['dragenter', 'dragover'].forEach(eventName => {
            dropZone.addEventListener(eventName, e => {
                e.preventDefault();
                dropZone.classList.add('dragover');
            }, false);
        });

        ['dragleave', 'drop'].forEach(eventName => {
            dropZone.addEventListener(eventName, e => {
                e.preventDefault();
                dropZone.classList.remove('dragover');
            }, false);
        });

        // Drop file
        dropZone.addEventListener('drop', e => {
            const dt = e.dataTransfer;
            const files = dt.files;
            if (files.length > 0) {
                handleFile(files[0]);
            }
        });

        // Select file
        fileInput.addEventListener('change', e => {
            if (fileInput.files.length > 0) {
                handleFile(fileInput.files[0]);
            }
        });

        // Handle File Extraction
        function handleFile(file) {
            progressContainer.classList.remove('d-none');
            progressContainer.classList.add('d-flex');
            progressStatus.innerText = "Reading file: " + file.name;
            progressBar.style.width = "20%";

            setTimeout(() => {
                const reader = new FileReader();

                if (file.type === "text/plain" || file.name.endsWith(".txt")) {
                    reader.onload = function(e) {
                        progressBar.style.width = "100%";
                        setTimeout(() => {
                            resumeText.value = e.target.result;
                            progressContainer.classList.remove('d-flex');
                            progressContainer.classList.add('d-none');
                            alert("Success: Text successfully extracted from text document!");
                        }, 500);
                    };
                    reader.readAsText(file);
                } else if (file.type === "application/pdf" || file.name.endsWith(".pdf")) {
                    reader.onload = function(e) {
                        const typedarray = new Uint8Array(e.target.result);
                        pdfjsLib.getDocument(typedarray).promise.then(pdf => {
                            let maxPages = pdf.numPages;
                            let countPromises = [];
                            progressBar.style.width = "40%";

                            for (let j = 1; j <= maxPages; j++) {
                                let pagePromise = pdf.getPage(j).then(page => {
                                    return page.getTextContent().then(textContent => {
                                        return textContent.items.map(item => item.str).join(' ');
                                    });
                                });
                                countPromises.push(pagePromise);
                            }

                            Promise.all(countPromises).then(pageTexts => {
                                progressBar.style.width = "100%";
                                setTimeout(() => {
                                    resumeText.value = pageTexts.join('\n');
                                    progressContainer.classList.remove('d-flex');
                                    progressContainer.classList.add('d-none');
                                    alert("Success: Text successfully extracted from PDF!");
                                }, 500);
                            });
                        }).catch(err => {
                            console.error(err);
                            progressContainer.classList.remove('d-flex');
                            progressContainer.classList.add('d-none');
                            alert("Failed to parse PDF file. Please paste the text manually.");
                        });
                    };
                    reader.readAsArrayBuffer(file);
                } else {
                    progressContainer.classList.remove('d-flex');
                    progressContainer.classList.add('d-none');
                    alert("Unsupported file format. Please drop a PDF or TXT file.");
                }
            }, 800);
        }

        // Sequential AI overlay animation on submit
        resumeForm.addEventListener('submit', function(e) {
            e.preventDefault(); // stop submit to show animations
            
            if (resumeText.value.trim().isEmpty) return;

            // Show full screen overlay
            aiOverlay.classList.remove('d-none');

            // Sequentially trigger steps
            const steps = [
                { id: 'step1', icon: 'icon1' },
                { id: 'step2', icon: 'icon2' },
                { id: 'step3', icon: 'icon3' },
                { id: 'step4', icon: 'icon4' },
                { id: 'step5', icon: 'icon5' }
            ];

            let index = 0;
            function runStep() {
                if (index > 0) {
                    // Mark previous completed
                    const prevStep = document.getElementById(steps[index-1].id);
                    prevStep.classList.remove('active');
                    prevStep.classList.add('completed');
                    document.getElementById(steps[index-1].icon).innerHTML = '<i class="fa-solid fa-check"></i>';
                }

                if (index < steps.length) {
                    // Mark current active
                    const currStep = document.getElementById(steps[index].id);
                    currStep.classList.add('active');
                    const iconEl = document.getElementById(steps[index].icon);
                    iconEl.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i>';

                    index++;
                    setTimeout(runStep, 1000); // 1 sec per step
                } else {
                    // All completed, submit form
                    setTimeout(() => {
                        resumeForm.submit();
                    }, 400);
                }
            }

            runStep();
        });
    </script>
</body>
</html>
