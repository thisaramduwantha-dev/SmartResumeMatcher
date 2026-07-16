package controller;

import dao.JobDAO;
import dao.InterviewScheduleDAO;
import dao.ResumeDAO;
import model.JobDescription;
import model.InterviewSchedule;
import model.Resume;
import model.CandidateMatch;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/CompanyDashboardServlet")
public class CompanyDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("hr-login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"hr".equals(role) && !"admin".equals(role)) {
            response.sendRedirect("DashboardServlet");
            return;
        }

        // Load DAOs
        JobDAO jobDAO = new JobDAO();
        InterviewScheduleDAO interviewDAO = new InterviewScheduleDAO();
        ResumeDAO resumeDAO = new ResumeDAO();

        // 1. Fetch All Posted Jobs
        List<JobDescription> postedJobs = jobDAO.getAllJobs();
        request.setAttribute("postedJobs", postedJobs);

        // 2. Fetch All Scheduled Interviews
        List<InterviewSchedule> scheduledInterviews = interviewDAO.getAllInterviews();
        request.setAttribute("scheduledInterviews", scheduledInterviews);

        // 3. Fetch All Resumes
        List<Resume> allResumes = resumeDAO.getAllResumes();
        request.setAttribute("allResumes", allResumes);

        // 4. Fetch Ranked Applicants for the selected job (defaults to first job if not specified)
        int selectedJobId = -1;
        String jobParam = request.getParameter("jobId");
        if (jobParam != null) {
            try {
                selectedJobId = Integer.parseInt(jobParam);
            } catch (NumberFormatException e) {}
        } else if (!postedJobs.isEmpty()) {
            selectedJobId = postedJobs.get(0).getJobId();
        }
        
        request.setAttribute("selectedJobId", selectedJobId);

        if (selectedJobId != -1) {
            List<CandidateMatch> rankedCandidates = jobDAO.getRankedCandidatesForJob(selectedJobId);
            request.setAttribute("rankedCandidates", rankedCandidates);
            
            // Fetch selected job details
            JobDescription selectedJob = jobDAO.getJobById(selectedJobId);
            request.setAttribute("selectedJob", selectedJob);
        }

        request.getRequestDispatcher("admin/adminPanel.jsp").forward(request, response);
    }
}
