package dao;

import config.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InterviewQuestionDAO extends BaseDAO {

    public List<String> getQuestionsByCategory(String category) {
        List<String> questions = new ArrayList<>();
        String query = "SELECT question_text FROM interview_questions WHERE category = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, category);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                questions.add(rs.getString("question_text"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }

        // Fallback if no questions are found in the database
        if (questions.isEmpty()) {
            if ("java".equalsIgnoreCase(category)) {
                questions.add("What is the difference between HashMap and ConcurrentHashMap?");
                questions.add("Explain the Java Garbage Collection lifecycle system execution mechanism.");
            } else {
                questions.add("Tell me about a time you handled a difficult challenge under tight project deadlines.");
                questions.add("What are your primary technical strengths?");
            }
        }
        return questions;
    }

    public String getIdealResponse(String questionText) {
        String query = "SELECT ideal_response FROM interview_questions WHERE question_text = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, questionText);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getString("ideal_response");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        
        // Fallback ideal responses
        if (questionText.contains("HashMap")) {
            return "HashMap is not thread-safe. ConcurrentHashMap is thread-safe and achieves high concurrency by segmenting or locking buckets individually.";
        } else if (questionText.contains("Garbage Collection")) {
            return "Java GC manages heap memory. It tracks active objects and reclaims memory from unreachable ones, splitting heap into Young and Old generations.";
        } else if (questionText.contains("Spring Boot Starters")) {
            return "Spring Boot Starters are dependency descriptors that aggregate common dependencies to simplify build configuration and ensure compatible versions.";
        } else if (questionText.contains("deadline")) {
            return "I prioritized core requirements, communicated constraints to stakeholders, implemented a simple modular architecture, wrote unit tests, and shipped the MVP on time.";
        } else {
            return "My strengths include system architecture and clean coding. I keep updated by reading technical blogs, contributing to open source, and building side projects.";
        }
    }
}
