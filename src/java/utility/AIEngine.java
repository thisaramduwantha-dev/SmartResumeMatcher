package utility;

import java.util.*;

public class AIEngine {

    public static class RoadmapStep {
        private String skillName;
        private int atsIncrease;
        private String action;
        private String difficulty;
        private String resource;

        public RoadmapStep(String skillName, int atsIncrease, String action, String difficulty, String resource) {
            this.skillName = skillName;
            this.atsIncrease = atsIncrease;
            this.action = action;
            this.difficulty = difficulty;
            this.resource = resource;
        }

        public String getSkillName() { return skillName; }
        public int getAtsIncrease() { return atsIncrease; }
        public String getAction() { return action; }
        public String getDifficulty() { return difficulty; }
        public String getResource() { return resource; }
    }

    public static class ResumeAdvice {
        private List<String> missingKeywords;
        private List<String> recommendedProjects;
        private List<String> recommendedCertifications;
        private List<String> formattingTips;

        public ResumeAdvice() {
            this.missingKeywords = new ArrayList<>();
            this.recommendedProjects = new ArrayList<>();
            this.recommendedCertifications = new ArrayList<>();
            this.formattingTips = new ArrayList<>();
        }

        public List<String> getMissingKeywords() { return missingKeywords; }
        public List<String> getRecommendedProjects() { return recommendedProjects; }
        public List<String> getRecommendedCertifications() { return recommendedCertifications; }
        public List<String> getFormattingTips() { return formattingTips; }
    }

    public static class InterviewScore {
        private int score;
        private String feedback;

        public InterviewScore(int score, String feedback) {
            this.score = score;
            this.feedback = feedback;
        }

        public int getScore() { return score; }
        public String getFeedback() { return feedback; }
    }

    /**
     * Generates a skill roadmap from missing skills.
     */
    public static List<RoadmapStep> generateRoadmap(Set<String> missingSkills) {
        List<RoadmapStep> roadmap = new ArrayList<>();
        if (missingSkills == null || missingSkills.isEmpty()) {
            return roadmap;
        }

        int scoreDelta = 40 / Math.max(1, missingSkills.size()); // Max 40 points total increase
        for (String skill : missingSkills) {
            String skillClean = skill.trim().toLowerCase();
            String action = "";
            String difficulty = "Intermediate";
            String resource = "";

            if (skillClean.contains("spring boot") || skillClean.contains("hibernate") || skillClean.contains("java")) {
                action = "Build a multi-tier REST API with Spring Boot, Hibernate, and MySQL. Secure it using Spring Security JWT.";
                difficulty = "Intermediate";
                resource = "Udemy: Spring Boot 3 & Spring Framework 6 by John Thompson";
            } else if (skillClean.contains("docker") || skillClean.contains("kubernetes") || skillClean.contains("aws")) {
                action = "Deploy a containerized microservice web app on AWS ECS using a custom Dockerfile and GitHub Actions CI/CD.";
                difficulty = "Advanced";
                resource = "Coursera: AWS Cloud Technical Essentials / Docker Mastery by James Lee";
            } else if (skillClean.contains("react") || skillClean.contains("javascript") || skillClean.contains("node.js")) {
                action = "Create a responsive single-page application using React hooks, routing, and centralized state management.";
                difficulty = "Intermediate";
                resource = "Scrimba: Learn React for Free / frontendmasters.com";
            } else if (skillClean.contains("mysql") || skillClean.contains("sql") || skillClean.contains("database")) {
                action = "Write relational schema migrations, write stored procedures, and optimize indexing for slow queries.";
                difficulty = "Beginner";
                resource = "Khan Academy: Intro to SQL / LeetCode SQL Practice Problems";
            } else {
                action = "Build a sandbox project demonstrating core usage, dependencies, and deployment of " + skill + ".";
                difficulty = "Beginner";
                resource = "Official Documentation: Get Started Tutorial for " + skill;
            }

            roadmap.add(new RoadmapStep(skill, Math.max(5, scoreDelta), action, difficulty, resource));
        }

        return roadmap;
    }

    /**
     * Generates resume suggestions based on skills mismatch.
     */
    public static ResumeAdvice generateResumeAdvice(String resumeText, Set<String> missingSkills) {
        ResumeAdvice advice = new ResumeAdvice();
        String resumeLower = resumeText != null ? resumeText.toLowerCase() : "";

        // Identify missing keywords
        if (missingSkills != null) {
            for (String skill : missingSkills) {
                advice.getMissingKeywords().add(skill);
            }
        }

        // Project recommendations
        if (advice.getMissingKeywords().contains("spring boot") || advice.getMissingKeywords().contains("java")) {
            advice.getRecommendedProjects().add("Enterprise E-Commerce API: Build an enterprise-grade backend with Spring Boot, MySQL, and Docker.");
        }
        if (advice.getMissingKeywords().contains("aws") || advice.getMissingKeywords().contains("docker")) {
            advice.getRecommendedProjects().add("Cloud-Native Deployment pipeline: Automate multi-container deployments on AWS ECS using Terraform.");
        }
        if (advice.getMissingKeywords().contains("react") || advice.getMissingKeywords().contains("javascript")) {
            advice.getRecommendedProjects().add("SaaS Collaboration Portal: Build a real-time collaborative workspace using React and WebSockets.");
        }
        if (advice.getRecommendedProjects().isEmpty()) {
            advice.getRecommendedProjects().add("Personal Portfolio Dashboard: Design a web portal exhibiting dynamic project metrics and system configurations.");
        }

        // Certification recommendations
        if (resumeLower.contains("aws") || advice.getMissingKeywords().contains("aws")) {
            advice.getRecommendedCertifications().add("AWS Certified Developer - Associate");
        }
        if (resumeLower.contains("java") || advice.getMissingKeywords().contains("java")) {
            advice.getRecommendedCertifications().add("Oracle Certified Professional: Java SE Developer");
        }
        advice.getRecommendedCertifications().add("CompTIA Project+ or Certified ScrumMaster (CSM) for general technical agile integration.");

        // Formatting suggestions
        if (resumeText == null || resumeText.length() < 300) {
            advice.getFormattingTips().add("Resume length is extremely short. Expand experience sections with detailed project descriptions and quantifiable metrics.");
        }
        if (!resumeLower.contains("objective") && !resumeLower.contains("summary")) {
            advice.getFormattingTips().add("Add a professional Summary/Objective section at the top of your resume highlighting core architectural expertise.");
        }
        if (resumeText != null && (resumeText.contains("http") || resumeText.contains("github.com"))) {
            // has portfolio link
        } else {
            advice.getFormattingTips().add("Add clickable links to your professional profiles like LinkedIn and GitHub in the header block.");
        }
        advice.getFormattingTips().add("Ensure all project descriptions utilize the STAR method (Situation, Task, Action, Result) with active verbs.");

        return advice;
    }

    /**
     * Grades an interview answer.
     */
    public static InterviewScore evaluateInterviewAnswer(String question, String answer, String idealResponse) {
        if (answer == null || answer.trim().isEmpty()) {
            return new InterviewScore(0, "Please provide a valid answer to receive evaluation scores.");
        }

        // Tokenize and clean text
        Set<String> answerTokens = tokenizeText(answer);
        Set<String> idealTokens = tokenizeText(idealResponse);

        int totalIdealCount = idealTokens.size();
        if (totalIdealCount == 0) {
            return new InterviewScore(70, "Your response was logged. Good communication style.");
        }

        // Intersect
        Set<String> matched = new HashSet<>(idealTokens);
        matched.retainAll(answerTokens);

        double keywordRatio = (double) matched.size() / totalIdealCount;
        int score = (int) Math.round(keywordRatio * 70.0) + 30; // base score 30 for writing an answer
        if (score > 100) score = 100;

        StringBuilder feedback = new StringBuilder();
        feedback.append("You achieved a practice score of ").append(score).append("%.\n\n");
        
        if (score >= 80) {
            feedback.append("Excellent answer! You hit key technical concepts such as: ")
                    .append(String.join(", ", matched))
                    .append(". Your explanation shows depth and covers ideal requirements.");
        } else if (score >= 50) {
            feedback.append("Good response, but could be structurally enhanced. You mentioned some key terms: ")
                    .append(String.join(", ", matched))
                    .append(". Consider elaborating more on the core implementation details: \"")
                    .append(idealResponse)
                    .append("\".");
        } else {
            feedback.append("Your response lacks detail or is off-topic. You missed key technical concepts. Try to cover: \"")
                    .append(idealResponse)
                    .append("\". Focus on explaining architectural decisions and specific mechanisms.");
        }

        return new InterviewScore(score, feedback.toString());
    }

    private static Set<String> tokenizeText(String text) {
        Set<String> tokens = new HashSet<>();
        if (text == null) return tokens;
        String[] parts = text.toLowerCase().split("[\\W_\\s]+");
        for (String p : parts) {
            if (p.trim().length() > 2) {
                tokens.add(p.trim());
            }
        }
        return tokens;
    }
}
