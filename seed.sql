-- Smart Resume Matcher Database Seed Script
USE smart_resume_db;

-- Clear existing data
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE users;
TRUNCATE TABLE companies;
TRUNCATE TABLE job_descriptions;
TRUNCATE TABLE resumes;
TRUNCATE TABLE skills;
TRUNCATE TABLE experience;
TRUNCATE TABLE interview_questions;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Insert Default Users (Password is verified in AuthenticationServlet)
-- User 1: Administrator
INSERT INTO users (user_id, email, password, first_name, last_name, role) 
VALUES (1, 'admin@smartresume.com', 'admin123', 'System', 'Admin', 'admin');

-- User 2: Standard Candidate
INSERT INTO users (user_id, email, password, first_name, last_name, role) 
VALUES (101, 'candidate@smartresume.com', 'user123', 'John', 'Doe', 'candidate');

-- 2. Insert Sample Companies
INSERT INTO companies (company_id, company_name, location) VALUES
(1, 'Google LLC', 'Mountain View, CA'),
(2, 'Microsoft Corp', 'Redmond, WA'),
(3, 'Amazon Web Services', 'Seattle, WA'),
(4, 'Netflix Inc', 'Los Gatos, CA');

-- 3. Insert Sample Job Descriptions
INSERT INTO job_descriptions (job_id, company_id, title, req_skills, min_years_exp, target_degree, salary_range, location) VALUES
(1, 1, 'Java Backend Software Architect', 'java, spring boot, hibernate, mysql, rest apis, git, docker, maven', 5.00, 'Bachelor of Science in Computer Science', '$140,000 - $180,000', 'Remote'),
(2, 2, 'Full Stack Web Infrastructure Engineer', 'javascript, react, node.js, aws, css, html, git, bootstrap', 3.00, 'Bachelor of Science in Computer Science', '$110,000 - $145,000', 'Redmond, WA'),
(3, 3, 'Python Cloud & DevOps Specialist', 'python, django, aws, docker, kubernetes, linux, git, bash', 4.00, 'Bachelor of Science in Computer Science', '$125,000 - $160,000', 'Remote'),
(4, 4, 'Senior Database Administrator & Architect', 'mysql, postgresql, oracle, sql, database tuning, data pipeline, backup', 6.00, 'Bachelor of Science in Computer Science', '$135,000 - $175,000', 'Los Gatos, CA');

-- 5. Insert Dynamic Interview Questions
INSERT INTO interview_questions (question_id, category, question_type, question_text, ideal_response) VALUES
(1, 'java', 'TECHNICAL', 'What is the difference between HashMap and ConcurrentHashMap in Java?', 'HashMap is not synchronized and is not thread-safe. ConcurrentHashMap is thread-safe and achieves high concurrency by segmenting or locking buckets individually rather than locking the entire map.'),
(2, 'java', 'TECHNICAL', 'Explain the Java Garbage Collection execution mechanism and its lifecycles.', 'Java GC manages heap memory allocation. It tracks active objects and reclaims memory from unreachable ones. Key spaces include the Young Generation (Eden, survivor spaces) and Old Generation, using algorithms like G1 or ZGC.'),
(3, 'java', 'TECHNICAL', 'What are Spring Boot Starters and what problem do they solve?', 'Spring Boot Starters are dependency descriptors that aggregate common dependencies (e.g., spring-boot-starter-web) to simplify build configuration and ensure compatible dependency versions.'),
(4, 'generic', 'BEHAVIORAL', 'Describe a time when you handled a difficult technical challenge under a tight deadline.', 'I prioritized core requirements, communicated constraints to stakeholders, implemented a simple modular architecture, wrote unit tests, and successfully shipped the MVP on time.'),
(5, 'generic', 'BEHAVIORAL', 'What are your primary technical strengths, and how do you keep your skills updated?', 'My strengths include system architecture and clean coding. I keep updated by reading technical blogs, contributing to open source, and building side projects with new frameworks.');
