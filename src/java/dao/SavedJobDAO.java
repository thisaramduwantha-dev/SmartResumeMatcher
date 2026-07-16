package dao;

import model.SavedJob;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SavedJobDAO extends BaseDAO {

    public boolean saveJob(int userId, int jobId) {
        String query = "INSERT IGNORE INTO saved_jobs (user_id, job_id) VALUES (?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, jobId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public boolean unsaveJob(int userId, int jobId) {
        String query = "DELETE FROM saved_jobs WHERE user_id = ? AND job_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, jobId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public List<SavedJob> getSavedJobsByUserId(int userId) {
        List<SavedJob> savedJobs = new ArrayList<>();
        String query = "SELECT sj.*, jd.title, c.company_name, jd.location, jd.salary_range " +
                       "FROM saved_jobs sj " +
                       "JOIN job_descriptions jd ON sj.job_id = jd.job_id " +
                       "JOIN companies c ON jd.company_id = c.company_id " +
                       "WHERE sj.user_id = ? ORDER BY sj.saved_at DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                SavedJob sj = new SavedJob();
                sj.setUserId(rs.getInt("user_id"));
                sj.setJobId(rs.getInt("job_id"));
                sj.setSavedAt(rs.getTimestamp("saved_at"));
                sj.setJobTitle(rs.getString("title"));
                sj.setCompanyName(rs.getString("company_name"));
                sj.setLocation(rs.getString("location"));
                sj.setSalaryRange(rs.getString("salary_range"));
                savedJobs.add(sj);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return savedJobs;
    }

    public boolean isJobSaved(int userId, int jobId) {
        String query = "SELECT 1 FROM saved_jobs WHERE user_id = ? AND job_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, jobId);
            rs = pstmt.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, rs);
        }
    }
}
