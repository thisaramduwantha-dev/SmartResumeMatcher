package dao;

import config.DBConnection;
import model.Resume;
import model.User;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ResumeDAO {
    
    public boolean saveResume(Resume resume) {
        if (resume.getCandidateName() == null || resume.getCandidateName().isEmpty()) {
            User u = new UserDAO().getUserById(resume.getUserId());
            if (u != null) {
                resume.setCandidateName(u.getFirstName() + " " + u.getLastName());
                resume.setEmail(u.getEmail());
            } else {
                resume.setCandidateName("Anonymous Candidate");
                resume.setEmail("candidate@smartresume.com");
            }
        }

        String query = "INSERT INTO resumes (user_id, candidate_name, email, phone, resume_text) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setInt(1, resume.getUserId());
            ps.setString(2, resume.getCandidateName());
            ps.setString(3, resume.getEmail());
            ps.setString(4, resume.getPhone() != null ? resume.getPhone() : "");
            ps.setString(5, resume.getRawText());
            int affectedRows = ps.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        resume.setId(generatedKeys.getInt(1));
                        return true;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Resume getResumeByUserId(int userId) {
        String query = "SELECT * FROM resumes WHERE user_id = ? ORDER BY created_at DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Resume resume = new Resume();
                    resume.setId(rs.getInt("resume_id"));
                    resume.setUserId(rs.getInt("user_id"));
                    resume.setCandidateName(rs.getString("candidate_name"));
                    resume.setEmail(rs.getString("email"));
                    resume.setPhone(rs.getString("phone"));
                    resume.setRawText(rs.getString("resume_text"));
                    return resume;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Resume> getAllResumes() {
        List<Resume> list = new ArrayList<>();
        String query = "SELECT * FROM resumes ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Resume r = new Resume();
                r.setId(rs.getInt("resume_id"));
                r.setUserId(rs.getInt("user_id"));
                r.setCandidateName(rs.getString("candidate_name"));
                r.setEmail(rs.getString("email"));
                r.setPhone(rs.getString("phone"));
                r.setRawText(rs.getString("resume_text"));
                list.add(r);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}