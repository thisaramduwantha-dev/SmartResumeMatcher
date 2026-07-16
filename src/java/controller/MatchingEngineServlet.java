package controller;

import dao.JobDAO;
import model.JobDescription;
import utility.SimilarityEngine;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import java.io.IOException;
import java.util.*;

@WebServlet("/MatchEngine")
public class MatchingEngineServlet extends HttpServlet {
    
    private final JobDAO jobDAO = new JobDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String uploadedResumeText = request.getParameter("resumeText");
        
        if (uploadedResumeText == null || uploadedResumeText.trim().isEmpty()) {
            response.sendRedirect("upload.jsp?error=ResumeTextEmpty");
            return;
        }
        
        // Fetch all jobs
        List<JobDescription> allJobs = jobDAO.getAllJobs();
        if (allJobs.isEmpty()) {
            response.sendRedirect("dashboard.jsp?error=NoJobsAvailable");
            return;
        }

        // Define a local helper map to hold job match results
        List<JobMatchResult> matchResults = new ArrayList<>();
        Set<String> parsedResumeSkills = extractTokenizedTerms(uploadedResumeText);

        for (JobDescription jd : allJobs) {
            Set<String> targetJobSkills = extractTokenizedTerms(jd.getRequiredSkills());
            
            // Process Match Intersections
            Set<String> matchedSkills = new HashSet<>(parsedResumeSkills);
            matchedSkills.retainAll(targetJobSkills);

            Set<String> missingSkills = new HashSet<>(targetJobSkills);
            missingSkills.removeAll(parsedResumeSkills);

            // Calculate Sub-Scores
            double skillScoreComponent = targetJobSkills.isEmpty() ? 100.0 : ((double) matchedSkills.size() / targetJobSkills.size()) * 50.0;
            
            // Evaluate Text Similarity Vector via Cosine Similarity
            double calculatedCosineMetric = SimilarityEngine.calculateCosineSimilarity(uploadedResumeText, jd.getRequiredSkills());
            double textVerificationWeight = calculatedCosineMetric * 20.0;

            // Fallback Baseline Experience & Education Match (30 points total)
            double overallAtsScore = skillScoreComponent + textVerificationWeight + 20.0 + 10.0;
            if (overallAtsScore > 100.0) overallAtsScore = 100.0;

            JobMatchResult result = new JobMatchResult();
            result.job = jd;
            result.atsScore = (int) Math.round(overallAtsScore);
            result.cosineMetric = calculatedCosineMetric;
            result.matchedSkills = matchedSkills;
            result.missingSkills = missingSkills;
            matchResults.add(result);
        }

        // Sort match results in descending order by ATS Score
        matchResults.sort((a, b) -> Integer.compare(b.atsScore, a.atsScore));

        // Best Match is the first element
        JobMatchResult bestMatch = matchResults.get(0);

        // Simulate sending email notification
        HttpSession session = request.getSession(false);
        String candidateName = "Candidate";
        String candidateEmail = "candidate@smartresume.com";
        if (session != null) {
            if (session.getAttribute("user") != null) {
                candidateName = (String) session.getAttribute("user");
            }
            if (session.getAttribute("userEmail") != null) {
                candidateEmail = (String) session.getAttribute("userEmail");
            }
        }

        String emailSubject = "SmartResume AI Matcher: Best Position Recommendation!";
        StringBuilder emailBody = new StringBuilder();
        emailBody.append("Hi ").append(candidateName).append(",\n\n");
        emailBody.append("Great news! Our SmartResume AI Matching engine has analyzed your profile and identified your best job match:\n\n");
        emailBody.append("Recommended Role: ").append(bestMatch.job.getTitle()).append("\n");
        emailBody.append("Company: ").append(bestMatch.job.getCompanyName()).append("\n");
        emailBody.append("ATS Compatibility Score: ").append(bestMatch.atsScore).append("%\n");
        emailBody.append("Salary Range: ").append(bestMatch.job.getTargetDegree()).append(" / ").append(bestMatch.job.getLocation()).append("\n\n");
        emailBody.append("Identified Skill Gaps to work on: ").append(String.join(", ", bestMatch.missingSkills)).append("\n\n");
        emailBody.append("Keep learning and optimizing your profile!\n\n");
        emailBody.append("Best regards,\nSmartResume Architecture Support Team");

        // Console simulation log
        System.out.println("=======================================================================");
        System.out.println("[EMAIL SIMULATOR] Dispatching notification to: " + candidateEmail);
        System.out.println("[EMAIL SIMULATOR] Subject: " + emailSubject);
        System.out.println("[EMAIL SIMULATOR] Body:\n" + emailBody.toString());
        System.out.println("=======================================================================");

        // Forward matching data
        request.setAttribute("atsScore", bestMatch.atsScore);
        request.setAttribute("bestJob", bestMatch.job);
        request.setAttribute("matchedSkills", bestMatch.matchedSkills);
        request.setAttribute("missingSkills", bestMatch.missingSkills);
        request.setAttribute("cosineMetric", String.format(Locale.US, "%.2f", bestMatch.cosineMetric * 100));
        
        // Pass the entire ranked alternative jobs list
        request.setAttribute("rankedMatches", matchResults);

        // Pass email simulation info
        request.setAttribute("emailSent", true);
        request.setAttribute("emailRecipient", candidateEmail);
        request.setAttribute("emailBody", emailBody.toString().replace("\n", "<br>"));

        request.getRequestDispatcher("matchingReport.jsp").forward(request, response);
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

    // Nested class to store evaluation records cleanly
    public static class JobMatchResult {
        public JobDescription job;
        public int atsScore;
        public double cosineMetric;
        public Set<String> matchedSkills;
        public Set<String> missingSkills;

        public JobDescription getJob() { return job; }
        public int getAtsScore() { return atsScore; }
        public String getCosineMetricFormatted() { return String.format(Locale.US, "%.2f", cosineMetric * 100); }
        public Set<String> getMatchedSkills() { return matchedSkills; }
        public Set<String> getMissingSkills() { return missingSkills; }
    }
}