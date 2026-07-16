package controller;

import dao.JobDAO;
import dao.ResumeDAO;
import dao.NotificationDAO;
import model.JobDescription;
import model.Resume;
import model.Notification;
import utility.EmailService;
import utility.SimilarityEngine;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.*;

@WebServlet("/JobPostServlet")
public class JobPostServlet extends HttpServlet {

    private final JobDAO jobDAO = new JobDAO();
    private final ResumeDAO resumeDAO = new ResumeDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        if (action == null) {
            action = "post";
        }

        // Handle Delete Job Action
        if ("delete".equals(action)) {
            String jobIdStr = request.getParameter("jobId");
            int jobId = 0;
            try {
                if (jobIdStr != null) jobId = Integer.parseInt(jobIdStr);
            } catch (NumberFormatException e) {}

            boolean success = jobDAO.deleteJob(jobId);
            if (success) {
                response.sendRedirect("CompanyDashboardServlet?success=Job and all associated candidate matches deleted successfully.");
            } else {
                response.sendRedirect("CompanyDashboardServlet?error=Failed to delete job description.");
            }
            return;
        }

        // Parse standard form parameters for Post/Edit
        String title = request.getParameter("title");
        String reqSkills = request.getParameter("reqSkills");
        String minYearsExpStr = request.getParameter("minYearsExp");
        String targetDegree = request.getParameter("targetDegree"); // academic degree
        String salaryRange = request.getParameter("salaryRange");   // salary range
        String location = request.getParameter("location");

        double minYearsExp = 0.0;
        try {
            if (minYearsExpStr != null) {
                minYearsExp = Double.parseDouble(minYearsExpStr);
            }
        } catch (NumberFormatException e) {}

        JobDescription jd = new JobDescription();
        jd.setTitle(title);
        jd.setRequiredSkills(reqSkills);
        jd.setMinYearsExperience(minYearsExp);
        jd.setTargetDegree(targetDegree != null ? targetDegree : "B.S. Computer Science");
        jd.setSalaryRange(salaryRange != null ? salaryRange : "LKR 150,000 - 250,000");
        jd.setLocation(location);

        if ("edit".equals(action)) {
            String jobIdStr = request.getParameter("jobId");
            int jobId = 0;
            try {
                if (jobIdStr != null) jobId = Integer.parseInt(jobIdStr);
            } catch (NumberFormatException e) {}
            jd.setJobId(jobId);

            boolean success = jobDAO.updateJob(jd);
            if (success) {
                // Recalculate candidate matching vectors
                recalculateMatches(jd);
                response.sendRedirect("CompanyDashboardServlet?success=Job description updated and ATS compatibility scores recalculated.");
            } else {
                response.sendRedirect("CompanyDashboardServlet?error=Failed to update job description.");
            }
        } else {
            // Post New Job Action
            boolean success = jobDAO.postJob(jd);
            if (success) {
                // Find the newly posted job's ID (the highest ID)
                List<JobDescription> jobs = jobDAO.getAllJobs();
                if (!jobs.isEmpty()) {
                    JobDescription newJob = jobs.get(0);
                    recalculateMatches(newJob);
                }
                response.sendRedirect("CompanyDashboardServlet?success=Job posted successfully. ATS compatibility scores calculated for all candidates.");
            } else {
                response.sendRedirect("CompanyDashboardServlet?error=Failed to post job. Database insertion error.");
            }
        }
    }

    private void recalculateMatches(JobDescription job) {
        List<Resume> resumes = resumeDAO.getAllResumes();
        Set<String> targetJobSkills = extractTokenizedTerms(job.getRequiredSkills());

        for (Resume r : resumes) {
            Set<String> resumeSkills = extractTokenizedTerms(r.getRawText());
            
            // Intersect
            Set<String> matched = new HashSet<>(resumeSkills);
            matched.retainAll(targetJobSkills);

            Set<String> missing = new HashSet<>(targetJobSkills);
            missing.removeAll(resumeSkills);

            // Score calculation
            double skillScoreComponent = targetJobSkills.isEmpty() ? 100.0 : ((double) matched.size() / targetJobSkills.size()) * 50.0;
            double cosine = SimilarityEngine.calculateCosineSimilarity(r.getRawText(), job.getRequiredSkills());
            double textSimilarityWeight = cosine * 20.0;

            // Base experience and education points
            double overallAtsScore = skillScoreComponent + textSimilarityWeight + 20.0 + 10.0;
            if (overallAtsScore > 100.0) overallAtsScore = 100.0;
            int finalScore = (int) Math.round(overallAtsScore);

            // Save the match record
            String matchedStr = String.join(", ", matched);
            String missingStr = String.join(", ", missing);
            jobDAO.saveJobCandidateMatch(job.getJobId(), r.getId(), finalScore, matchedStr, missingStr);

            // If match exceeds threshold (e.g. 80%), dispatch notifications & emails
            if (finalScore >= 80) {
                // Create Dashboard Notification
                Notification notif = new Notification();
                notif.setUserId(r.getUserId());
                notif.setTitle("High Job Match Alert: " + job.getTitle());
                notif.setMessage("The role '" + job.getTitle() + "' at Google matches your skills at " + finalScore + "%. Apply now!");
                notif.setType("JOB_MATCH");
                notif.setRead(false);
                notificationDAO.createNotification(notif);

                // Dispatch JavaMail Email
                String emailSubject = "SmartResume AI Matcher: High Match Position Alert!";
                String emailBody = "Hi " + r.getCandidateName() + ",\n\n" +
                                   "We have processed the updated job description against your resume and found an exceptional match!\n\n" +
                                   "Role: " + job.getTitle() + "\n" +
                                   "Location: " + job.getLocation() + "\n" +
                                   "ATS Compatibility Score: " + finalScore + "%\n\n" +
                                   "Log in to your SmartResume dashboard to review details, explore the skill roadmap, and apply instantly.\n\n" +
                                   "Best regards,\n" +
                                   "SmartResume Recruitment Automation Team";

                EmailService.sendEmailAsync(r.getEmail(), emailSubject, emailBody);
            }
        }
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
}
