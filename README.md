NAME :- H.M.T.M.CHANDARSEKARA
INDEX :-BAD-IT-2324-F-020
🚀 SmartResume.AI — Premium AI-Powered Recruitment & ATS Matching Platform

[![Java Version](https://img.shields.io/badge/Java-17%2B-orange.svg?style=for-the-badge&logo=openjdk&logoColor=white)](https://www.oracle.com/java/)
[![Server](https://img.shields.io/badge/Tomcat-9.0-blue.svg?style=for-the-badge&logo=apache-tomcat&logoColor=white)](https://tomcat.apache.org/)
[![Database](https://img.shields.io/badge/MySQL-8.0-blueviolet.svg?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![Build Tool](https://img.shields.io/badge/Maven-3.8%2B-red.svg?style=for-the-badge&logo=apache-maven&logoColor=white)](https://maven.apache.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

SmartResume.AI is a modern, enterprise-grade Java web application designed to bridge the gap between candidates and recruiters. By leveraging high-performance NLP matching algorithms, dynamic candidate analytics, and real-time dashboard notifications, the platform automates resume screening and optimizes the hiring lifecycle.

---

🌟 Key Features

🏢 Recruiter & HR Dashboard
- Job Creation & Posting**: Publish detailed job roles specifying minimum experience, target degree, and required skill sets.
- Ranked Applicant Pipeline**: Automatically lists candidates sorted by their calculated ATS compatibility scores.
- Interactive Interview Scheduler**: Set up interviews, record grades, and leave detailed technical/behavioral feedback.

 🎓 Candidate Dashboard
- Dynamic Resume Upload & Parsing**: Submit resumes in raw text format for instant parsing and keyword tokenization.
- Multi-Algorithm ATS Scoring**: Get a detailed breakdown of your compatibility with job openings using Jaccard Similarity, Levenshtein Distance, and Cosine Similarity (TF-IDF Vector Space Model).
- Interactive Practice Interviews**: Complete self-assessment mock interviews evaluated in real-time against ideal technical responses.
- Customized Learning Roadmaps**: Receive personalized course suggestions (e.g., Udemy, Coursera) and target projects based on missing skills.



🏗️ System Architecture

The project follows a decoupled **MVC (Model-View-Controller)** pattern built on standard Java Servlets, JSP, JDBC, and a MySQL relational backend.

mermaid
graph TD
    %% Client Tier
    subgraph Client Tier [Front-End Interface]
        C[Browser JSP Pages / CSS / JS / Bootstrap 5]
    end

    %% Web Tier
    subgraph Web Tier [Apache Tomcat Web Server]
        S[Java Servlets / Controller Layer]
        A[AIEngine & SimilarityEngine]
    end

    %% Data Access Tier
    subgraph Data Access Tier [Data Layer]
        D[DAO Layer / BaseDAO / JDBC]
    end

    %% Database Tier
    subgraph Database Tier [Storage Layer]
        DB[(MySQL Database / smart_resume_db)]
    end

    %% Flow Connections
    C <-->|HTTP Request / Response| S
    S <-->|Mathematical & Keyword Evaluation| A
    S <-->|Data Transfer Objects| D
    D <-->|SQL Queries / Connection Pool| DB
```

---

## 🔬 Mathematical Similarity Engines

The core engine uses three metrics to compare candidates' resumes against job requirements:

1. **Cosine Similarity (TF-IDF)**
   Calculates the cosine angle between two frequency vectors constructed from the resume text and the job description.
   $$\text{Similarity}(A, B) = \frac{A \cdot B}{\|A\| \|B\|} = \frac{\sum_{i=1}^{n} A_i B_i}{\sqrt{\sum_{i=1}^{n} A_i^2} \sqrt{\sum_{i=1}^{n} B_i^2}}$$

2. **Jaccard Similarity**
   Measures the size of the intersection of tokenized skills divided by the size of the union of the sets.
   $$J(A, B) = \frac{|A \cap B|}{|A \cup B|}$$

3. **Levenshtein Distance**
   Measures the edit distance between strings to handle spelling mistakes, variations in naming conventions, or typos.

---

## 🗄️ Database Setup

Create a MySQL database named `smart_resume_db` and execute the following DDL script to create the required tables:

### 1. Database Schema (`schema.sql`)

```sql
CREATE DATABASE IF NOT EXISTS smart_resume_db;
USE smart_resume_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) DEFAULT 'candidate',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Companies Table
CREATE TABLE IF NOT EXISTS companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    location VARCHAR(255)
);

-- 3. Job Descriptions Table
CREATE TABLE IF NOT EXISTS job_descriptions (
    job_id INT AUTO_INCREMENT PRIMARY KEY,
    company_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    req_skills TEXT,
    min_years_exp DECIMAL(5,2) DEFAULT 0.00,
    target_degree VARCHAR(255),
    salary_range VARCHAR(100),
    location VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (company_id) REFERENCES companies(company_id) ON DELETE CASCADE
);

-- 4. Resumes Table
CREATE TABLE IF NOT EXISTS resumes (
    resume_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    candidate_name VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(50),
    resume_text LONGTEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 5. Skills Table (For parsed resume skills metadata)
CREATE TABLE IF NOT EXISTS skills (
    skill_id INT AUTO_INCREMENT PRIMARY KEY,
    resume_id INT NOT NULL,
    skill_name VARCHAR(100) NOT NULL,
    FOREIGN KEY (resume_id) REFERENCES resumes(resume_id) ON DELETE CASCADE
);

-- 6. Experience Table (For candidate employment timeline)
CREATE TABLE IF NOT EXISTS experience (
    experience_id INT AUTO_INCREMENT PRIMARY KEY,
    resume_id INT NOT NULL,
    company_name VARCHAR(255),
    role VARCHAR(255),
    years_experience DECIMAL(5,2),
    FOREIGN KEY (resume_id) REFERENCES resumes(resume_id) ON DELETE CASCADE
);

-- 7. Interview Questions Table
CREATE TABLE IF NOT EXISTS interview_questions (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(100),
    question_type VARCHAR(50),
    question_text TEXT NOT NULL,
    ideal_response TEXT NOT NULL
);

-- 8. Applications Table
CREATE TABLE IF NOT EXISTS applications (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    job_id INT NOT NULL,
    ats_score INT DEFAULT 0,
    status VARCHAR(50) DEFAULT 'Applied',
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES job_descriptions(job_id) ON DELETE CASCADE
);

-- 9. Saved Jobs Table
CREATE TABLE IF NOT EXISTS saved_jobs (
    user_id INT NOT NULL,
    job_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, job_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES job_descriptions(job_id) ON DELETE CASCADE
);

-- 10. Interview Schedules Table
CREATE TABLE IF NOT EXISTS interview_schedules (
    interview_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    job_id INT NOT NULL,
    scheduled_at TIMESTAMP NOT NULL,
    status VARCHAR(50) DEFAULT 'Scheduled',
    notes TEXT,
    score INT NULL,
    feedback TEXT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (job_id) REFERENCES job_descriptions(job_id) ON DELETE CASCADE
);

-- 11. Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
```

### 2. Seeding Sample Data

Populate the newly created database tables by running the provided [seed.sql](file:///c:/Program%20Files/Apache%20Software%20Foundation/Tomcat%209.0/SmartResumeMatcher/seed.sql) script:

```bash
mysql -u root -p smart_resume_db < seed.sql
```

---

## 🛠️ Installation & Setup

### Prerequisites
- **JDK 17** or higher
- **Maven 3.8+**
- **Apache Tomcat 9.0**
- **MySQL 8.0+**

### 1. Database Connection Properties
Open [DBConnection.java](file:///c:/Program%20Files/Apache%20Software%20Foundation/Tomcat%209.0/SmartResumeMatcher/src/java/config/DBConnection.java) and verify your connection parameters (database host, username, and password):

```java
private static final String URL = "jdbc:mysql://localhost:3306/smart_resume_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
private static final String USER = "root";
private static final String PASSWORD = "yourpassword"; // Update this with your MySQL password
```

### 2. Build the Application using Maven
Clean and package the project into a Deployable Web Application Archive (`.war`) file using the Maven wrapper or command line:

```bash
mvn clean package
```

This compiles all Java source files and generates `target/SmartResumeMatcher.war`.

### 3. Deploy to Apache Tomcat 9.0
- Copy the built `SmartResumeMatcher.war` file from the `target/` directory.
- Paste the `.war` file into your Tomcat installation directory's `webapps/` folder:
  ```bash
  # Example target destination on Windows
  C:\Program Files\Apache Software Foundation\Tomcat 9.0\webapps\
  ```
- Start the Tomcat server. The server will extract the WAR archive and host the web application.

### 4. Running the Web Application
Access the platform in your browser at:
```http
http://localhost:8080/SmartResumeMatcher/
```

---

## 👥 Default Login Credentials

Use the default users seeded from `seed.sql` to test the system's role-based behavior:

| Role | Username / Email | Password |
| :--- | :--- | :--- |
| **System Administrator / HR** | `admin@smartresume.com` | `admin123` |
| **Job Candidate** | `candidate@smartresume.com` | `user123` |

---

## 📄 License
This project is licensed under the [MIT License](LICENSE). Feel free to modify and share!
