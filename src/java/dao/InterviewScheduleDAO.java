package dao;

import model.InterviewSchedule;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class InterviewScheduleDAO extends BaseDAO {

    public boolean scheduleInterview(InterviewSchedule is) {
        String query = "INSERT INTO interview_schedules (user_id, job_id, scheduled_at, status, notes) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, is.getUserId());
            pstmt.setInt(2, is.getJobId());
            pstmt.setTimestamp(3, is.getScheduledAt());
            pstmt.setString(4, is.getStatus() != null ? is.getStatus() : "Scheduled");
            pstmt.setString(5, is.getNotes());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public List<InterviewSchedule> getInterviewsByUserId(int userId) {
        List<InterviewSchedule> list = new ArrayList<>();
        String query = "SELECT i.*, jd.title, c.company_name " +
                       "FROM interview_schedules i " +
                       "JOIN job_descriptions jd ON i.job_id = jd.job_id " +
                       "JOIN companies c ON jd.company_id = c.company_id " +
                       "WHERE i.user_id = ? ORDER BY i.scheduled_at DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                InterviewSchedule is = new InterviewSchedule();
                is.setInterviewId(rs.getInt("interview_id"));
                is.setUserId(rs.getInt("user_id"));
                is.setJobId(rs.getInt("job_id"));
                is.setScheduledAt(rs.getTimestamp("scheduled_at"));
                is.setStatus(rs.getString("status"));
                is.setNotes(rs.getString("notes"));
                int scoreVal = rs.getInt("score");
                is.setScore(rs.wasNull() ? null : scoreVal);
                is.setFeedback(rs.getString("feedback"));
                is.setJobTitle(rs.getString("title"));
                is.setCompanyName(rs.getString("company_name"));
                list.add(is);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return list;
    }

    public List<InterviewSchedule> getAllInterviews() {
        List<InterviewSchedule> list = new ArrayList<>();
        String query = "SELECT i.*, jd.title, c.company_name, u.first_name, u.last_name " +
                       "FROM interview_schedules i " +
                       "JOIN job_descriptions jd ON i.job_id = jd.job_id " +
                       "JOIN companies c ON jd.company_id = c.company_id " +
                       "JOIN users u ON i.user_id = u.user_id " +
                       "ORDER BY i.scheduled_at DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                InterviewSchedule is = new InterviewSchedule();
                is.setInterviewId(rs.getInt("interview_id"));
                is.setUserId(rs.getInt("user_id"));
                is.setJobId(rs.getInt("job_id"));
                is.setScheduledAt(rs.getTimestamp("scheduled_at"));
                is.setStatus(rs.getString("status"));
                is.setNotes(rs.getString("notes"));
                int scoreVal = rs.getInt("score");
                is.setScore(rs.wasNull() ? null : scoreVal);
                is.setFeedback(rs.getString("feedback"));
                is.setJobTitle(rs.getString("title"));
                is.setCompanyName(rs.getString("company_name"));
                is.setCandidateName(rs.getString("first_name") + " " + rs.getString("last_name"));
                list.add(is);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return list;
    }

    public boolean updateInterviewScore(int interviewId, int score, String feedback) {
        String query = "UPDATE interview_schedules SET score = ?, feedback = ?, status = 'Completed' WHERE interview_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, score);
            pstmt.setString(2, feedback);
            pstmt.setInt(3, interviewId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }
}
