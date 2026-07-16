package dao;

import model.Application;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ApplicationDAO extends BaseDAO {

    public boolean applyForJob(Application app) {
        String query = "INSERT INTO applications (user_id, job_id, ats_score, status) VALUES (?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, app.getUserId());
            pstmt.setInt(2, app.getJobId());
            pstmt.setInt(3, app.getAtsScore());
            pstmt.setString(4, app.getStatus() != null ? app.getStatus() : "Applied");
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public List<Application> getApplicationsByUserId(int userId) {
        List<Application> apps = new ArrayList<>();
        String query = "SELECT a.*, jd.title, c.company_name " +
                       "FROM applications a " +
                       "JOIN job_descriptions jd ON a.job_id = jd.job_id " +
                       "JOIN companies c ON jd.company_id = c.company_id " +
                       "WHERE a.user_id = ? ORDER BY a.applied_at DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Application app = new Application();
                app.setApplicationId(rs.getInt("application_id"));
                app.setUserId(rs.getInt("user_id"));
                app.setJobId(rs.getInt("job_id"));
                app.setAtsScore(rs.getInt("ats_score"));
                app.setStatus(rs.getString("status"));
                app.setAppliedAt(rs.getTimestamp("applied_at"));
                app.setJobTitle(rs.getString("title"));
                app.setCompanyName(rs.getString("company_name"));
                apps.add(app);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return apps;
    }

    public List<Application> getApplicationsByJobId(int jobId) {
        List<Application> apps = new ArrayList<>();
        String query = "SELECT a.*, u.first_name, u.last_name " +
                       "FROM applications a " +
                       "JOIN users u ON a.user_id = u.user_id " +
                       "WHERE a.job_id = ? ORDER BY a.ats_score DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, jobId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Application app = new Application();
                app.setApplicationId(rs.getInt("application_id"));
                app.setUserId(rs.getInt("user_id"));
                app.setJobId(rs.getInt("job_id"));
                app.setAtsScore(rs.getInt("ats_score"));
                app.setStatus(rs.getString("status"));
                app.setAppliedAt(rs.getTimestamp("applied_at"));
                app.setCandidateName(rs.getString("first_name") + " " + rs.getString("last_name"));
                apps.add(app);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return apps;
    }

    public boolean updateApplicationStatus(int applicationId, String status) {
        String query = "UPDATE applications SET status = ? WHERE application_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, status);
            pstmt.setInt(2, applicationId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }
    
    public Application getApplicationById(int applicationId) {
        String query = "SELECT a.*, u.first_name, u.last_name, jd.title, c.company_name " +
                       "FROM applications a " +
                       "JOIN users u ON a.user_id = u.user_id " +
                       "JOIN job_descriptions jd ON a.job_id = jd.job_id " +
                       "JOIN companies c ON jd.company_id = c.company_id " +
                       "WHERE a.application_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, applicationId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                Application app = new Application();
                app.setApplicationId(rs.getInt("application_id"));
                app.setUserId(rs.getInt("user_id"));
                app.setJobId(rs.getInt("job_id"));
                app.setAtsScore(rs.getInt("ats_score"));
                app.setStatus(rs.getString("status"));
                app.setAppliedAt(rs.getTimestamp("applied_at"));
                app.setCandidateName(rs.getString("first_name") + " " + rs.getString("last_name"));
                app.setJobTitle(rs.getString("title"));
                app.setCompanyName(rs.getString("company_name"));
                return app;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return null;
    }
}
