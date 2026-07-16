package controller;

import dao.*;
import model.*;
import utility.AIEngine;
import utility.AIEngine.ResumeAdvice;
import utility.SimilarityEngine;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.*;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Load DAOs
        ResumeDAO resumeDAO = new ResumeDAO();
        ApplicationDAO appDAO = new ApplicationDAO();
        SavedJobDAO savedJobDAO = new SavedJobDAO();
        InterviewScheduleDAO interviewDAO = new InterviewScheduleDAO();
        NotificationDAO notificationDAO = new NotificationDAO();
        JobDAO jobDAO = new JobDAO();

        // 1. Fetch Resume
        Resume resume = resumeDAO.getResumeByUserId(userId);
        request.setAttribute("resume", resume);

        // 2. Fetch Applications
        List<Application> apps = appDAO.getApplicationsByUserId(userId);
        request.setAttribute("applications", apps);

        // 3. Fetch Saved Jobs
        List<SavedJob> savedJobs = savedJobDAO.getSavedJobsByUserId(userId);
        request.setAttribute("savedJobs", savedJobs);

        // 4. Fetch Interviews
        List<InterviewSchedule> interviews = interviewDAO.getInterviewsByUserId(userId);
        request.setAttribute("interviews", interviews);

        // 5. Fetch Notifications
        List<Notification> notifications = notificationDAO.getNotificationsByUserId(userId);
        request.setAttribute("notifications", notifications);

        // 6. Calculate Profile Completion
        int profileCompletion = 15; // default base (registered)
        if (resume != null) {
            profileCompletion += 45; // has resume
            String txt = resume.getRawText().toLowerCase();
            if (txt.contains("experience") || txt.contains("worked")) {
                profileCompletion += 20;
            }
            if (txt.contains("education") || txt.contains("degree") || txt.contains("university")) {
                profileCompletion += 20;
            }
        }
        request.setAttribute("profileCompletion", profileCompletion);

        // 7. Calculate ATS score metric (from best match or average applications)
        int latestAtsScore = 0;
        Set<String> missingSkills = new HashSet<>();
        String resumeText = "";
        
        if (resume != null) {
            resumeText = resume.getRawText();
            List<JobDescription> allJobs = jobDAO.getAllJobs();
            if (!allJobs.isEmpty()) {
                // Find best match score
                int bestScore = 0;
                Set<String> bestMissing = new HashSet<>();
                Set<String> resumeSkills = extractTokenizedTerms(resumeText);
                
                for (JobDescription jd : allJobs) {
                    Set<String> jobSkills = extractTokenizedTerms(jd.getRequiredSkills());
                    Set<String> matched = new HashSet<>(resumeSkills);
                    matched.retainAll(jobSkills);
                    
                    double skillScoreComponent = jobSkills.isEmpty() ? 100.0 : ((double) matched.size() / jobSkills.size()) * 50.0;
                    double cosine = SimilarityEngine.calculateCosineSimilarity(resumeText, jd.getRequiredSkills());
                    int overall = (int) Math.round(skillScoreComponent + (cosine * 20.0) + 20.0 + 10.0);
                    if (overall > 100) overall = 100;
                    
                    if (overall > bestScore) {
                        bestScore = overall;
                        bestMissing = new HashSet<>(jobSkills);
                        bestMissing.removeAll(resumeSkills);
                    }
                }
                latestAtsScore = bestScore;
                missingSkills = bestMissing;
            }
        }
        request.setAttribute("latestAtsScore", latestAtsScore);
        
        // 8. Generate AI Suggestions and Roadmap
        ResumeAdvice advice = AIEngine.generateResumeAdvice(resumeText, missingSkills);
        request.setAttribute("aiAdvice", advice);
        request.setAttribute("aiRoadmap", AIEngine.generateRoadmap(missingSkills));

        // 9. Fetch Recommended Jobs (Top 3)
        List<JobDescription> allJobs = jobDAO.getAllJobs();
        List<JobRecommendation> recommendations = new ArrayList<>();
        if (resume != null) {
            Set<String> resumeSkills = extractTokenizedTerms(resume.getRawText());
            for (JobDescription jd : allJobs) {
                Set<String> jobSkills = extractTokenizedTerms(jd.getRequiredSkills());
                Set<String> matched = new HashSet<>(resumeSkills);
                matched.retainAll(jobSkills);
                
                double skillScoreComponent = jobSkills.isEmpty() ? 100.0 : ((double) matched.size() / jobSkills.size()) * 50.0;
                double cosine = SimilarityEngine.calculateCosineSimilarity(resume.getRawText(), jd.getRequiredSkills());
                int score = (int) Math.round(skillScoreComponent + (cosine * 20.0) + 20.0 + 10.0);
                if (score > 100) score = 100;

                recommendations.add(new JobRecommendation(jd, score));
            }
            recommendations.sort((a, b) -> Integer.compare(b.score, a.score));
        } else {
            for (JobDescription jd : allJobs) {
                recommendations.add(new JobRecommendation(jd, 0));
            }
        }
        
        // Take top 3 recommendations
        List<JobRecommendation> topRecommendations = recommendations.subList(0, Math.min(3, recommendations.size()));
        request.setAttribute("recommendations", topRecommendations);

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }

    private Set<String> extractTokenizedTerms(String blockText) {
        if (blockText == null) return Collections.emptySet();
        Set<String> tokenSet = new HashSet<>();
        String[] parts = blockText.split("[,\\s\\n]+");
        for (String p : parts) {
            String clean = p.replaceAll("[^a-zA-Z0-9#+]", "").trim().toLowerCase();
            if (clean.length() > 1) {
                tokenSet.add(clean);
            }
        }
        return tokenSet;
    }

    public static class JobRecommendation {
        private JobDescription job;
        private int score;

        public JobRecommendation(JobDescription job, int score) {
            this.job = job;
            this.score = score;
        }

        public JobDescription getJob() { return job; }
        public int getScore() { return score; }
    }
}
