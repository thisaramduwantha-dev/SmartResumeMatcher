package dao;

import model.JobDescription;
import model.CandidateMatch;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class JobDAO extends BaseDAO {

    public List<JobDescription> getAllJobs() {
        List<JobDescription> jobsList = new ArrayList<>();
        String query = "SELECT jd.*, c.company_name FROM job_descriptions jd JOIN companies c ON jd.company_id = c.company_id ORDER BY jd.job_id DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                JobDescription jd = new JobDescription();
                jd.setJobId(rs.getInt("job_id"));
                jd.setTitle(rs.getString("title"));
                jd.setRequiredSkills(rs.getString("req_skills"));
                jd.setMinYearsExperience(rs.getBigDecimal("min_years_exp").doubleValue());
                jd.setTargetDegree(rs.getString("target_degree"));
                jd.setLocation(rs.getString("location"));
                jd.setCompanyName(rs.getString("company_name"));
                jd.setSalaryRange(rs.getString("salary_range"));
                jobsList.add(jd);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return jobsList;
    }

    public JobDescription getJobById(int jobId) {
        String query = "SELECT jd.*, c.company_name FROM job_descriptions jd JOIN companies c ON jd.company_id = c.company_id WHERE jd.job_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, jobId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                JobDescription jd = new JobDescription();
                jd.setJobId(rs.getInt("job_id"));
                jd.setTitle(rs.getString("title"));
                jd.setRequiredSkills(rs.getString("req_skills"));
                jd.setMinYearsExperience(rs.getBigDecimal("min_years_exp").doubleValue());
                jd.setTargetDegree(rs.getString("target_degree"));
                jd.setLocation(rs.getString("location"));
                jd.setCompanyName(rs.getString("company_name"));
                jd.setSalaryRange(rs.getString("salary_range"));
                return jd;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return null;
    }

    public boolean postJob(JobDescription job) {
        String query = "INSERT INTO job_descriptions (company_id, title, req_skills, min_years_exp, target_degree, salary_range, location) VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, 1); // For demonstration, default to company_id = 1 (Google LLC)
            pstmt.setString(2, job.getTitle());
            pstmt.setString(3, job.getRequiredSkills());
            pstmt.setDouble(4, job.getMinYearsExperience());
            pstmt.setString(5, job.getTargetDegree()); // acts as education req (e.g. B.S. CS)
            pstmt.setString(6, job.getSalaryRange()); // salary range (e.g. LKR 150,000 - 300,000)
            pstmt.setString(7, job.getLocation());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public boolean updateJob(JobDescription job) {
        String query = "UPDATE job_descriptions SET title = ?, req_skills = ?, min_years_exp = ?, target_degree = ?, salary_range = ?, location = ? WHERE job_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, job.getTitle());
            pstmt.setString(2, job.getRequiredSkills());
            pstmt.setDouble(3, job.getMinYearsExperience());
            pstmt.setString(4, job.getTargetDegree());
            pstmt.setString(5, job.getSalaryRange());
            pstmt.setString(6, job.getLocation());
            pstmt.setInt(7, job.getJobId());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public boolean deleteJob(int jobId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            // Disable autocommit to run delete queries as a transaction
            conn.setAutoCommit(false);

            // 1. Delete associated candidate matches
            pstmt = conn.prepareStatement("DELETE FROM job_candidate_matches WHERE job_id = ?");
            pstmt.setInt(1, jobId);
            pstmt.executeUpdate();
            pstmt.close();

            // 2. Delete associated applications
            pstmt = conn.prepareStatement("DELETE FROM applications WHERE job_id = ?");
            pstmt.setInt(1, jobId);
            pstmt.executeUpdate();
            pstmt.close();

            // 3. Delete associated saved jobs / bookmarks
            pstmt = conn.prepareStatement("DELETE FROM saved_jobs WHERE job_id = ?");
            pstmt.setInt(1, jobId);
            pstmt.executeUpdate();
            pstmt.close();

            // 4. Delete the job description
            pstmt = conn.prepareStatement("DELETE FROM job_descriptions WHERE job_id = ?");
            pstmt.setInt(1, jobId);
            int rowsDeleted = pstmt.executeUpdate();

            conn.commit();
            return rowsDeleted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) {}
            }
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public boolean saveJobCandidateMatch(int jobId, int resumeId, int atsScore, String matched, String missing) {
        String query = "INSERT INTO job_candidate_matches (job_id, resume_id, ats_score, matched_skills, missing_skills) " +
                       "VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE ats_score = ?, matched_skills = ?, missing_skills = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, jobId);
            pstmt.setInt(2, resumeId);
            pstmt.setInt(3, atsScore);
            pstmt.setString(4, matched);
            pstmt.setString(5, missing);
            pstmt.setInt(6, atsScore);
            pstmt.setString(7, matched);
            pstmt.setString(8, missing);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(conn, pstmt, null);
        }
    }

    public List<CandidateMatch> getRankedCandidatesForJob(int jobId) {
        List<CandidateMatch> matches = new ArrayList<>();
        String query = "SELECT m.*, r.user_id, r.candidate_name, r.email, r.phone " +
                       "FROM job_candidate_matches m " +
                       "JOIN resumes r ON m.resume_id = r.resume_id " +
                       "WHERE m.job_id = ? ORDER BY m.ats_score DESC";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(query);
            pstmt.setInt(1, jobId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                CandidateMatch cm = new CandidateMatch();
                cm.setResumeId(rs.getInt("resume_id"));
                cm.setUserId(rs.getInt("user_id"));
                cm.setCandidateName(rs.getString("candidate_name"));
                cm.setEmail(rs.getString("email"));
                cm.setPhone(rs.getString("phone"));
                cm.setAtsScore(rs.getInt("ats_score"));
                cm.setMatchedSkills(rs.getString("matched_skills"));
                cm.setMissingSkills(rs.getString("missing_skills"));
                matches.add(cm);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, pstmt, rs);
        }
        return matches;
    }
}
