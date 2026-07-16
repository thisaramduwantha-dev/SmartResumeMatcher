package controller;

import dao.ApplicationDAO;
import dao.SavedJobDAO;
import dao.InterviewScheduleDAO;
import dao.NotificationDAO;
import dao.JobDAO;
import model.Application;
import model.InterviewSchedule;
import model.Notification;
import model.JobDescription;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Timestamp;

@WebServlet("/ApplyJobServlet")
public class ApplyJobServlet extends HttpServlet {

    private final ApplicationDAO applicationDAO = new ApplicationDAO();
    private final SavedJobDAO savedJobDAO = new SavedJobDAO();
    private final InterviewScheduleDAO interviewDAO = new InterviewScheduleDAO();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final JobDAO jobDAO = new JobDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int sessionUserId = (Integer) session.getAttribute("userId");
        String action = request.getParameter("action");

        if ("apply".equals(action)) {
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            int atsScore = Integer.parseInt(request.getParameter("atsScore"));
            
            Application app = new Application();
            app.setUserId(sessionUserId);
            app.setJobId(jobId);
            app.setAtsScore(atsScore);
            app.setStatus("Applied");

            boolean success = applicationDAO.applyForJob(app);
            if (success) {
                // Get job details to build notification
                JobDescription jd = jobDAO.getJobById(jobId);
                String jobTitle = jd != null ? jd.getTitle() : "Role";
                String companyName = jd != null ? jd.getCompanyName() : "Company";

                // Create alert
                Notification notif = new Notification();
                notif.setUserId(sessionUserId);
                notif.setTitle("Application Submitted: " + jobTitle);
                notif.setMessage("You have successfully applied for the " + jobTitle + " position at " + companyName + ".");
                notif.setType("STATUS_UPDATE");
                notif.setRead(false);
                notificationDAO.createNotification(notif);

                response.sendRedirect("DashboardServlet?success=Your application for " + jobTitle + " was submitted successfully!");
            } else {
                response.sendRedirect("DashboardServlet?error=You have already applied or there was a system error.");
            }

        } else if ("save".equals(action)) {
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            savedJobDAO.saveJob(sessionUserId, jobId);
            response.sendRedirect("DashboardServlet?success=Job bookmarked successfully.");

        } else if ("unsave".equals(action)) {
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            savedJobDAO.unsaveJob(sessionUserId, jobId);
            response.sendRedirect("DashboardServlet?success=Job removed from bookmarks.");

        } else if ("updateStatus".equals(action)) {
            // HRRecruiter updating candidate application status
            int applicationId = Integer.parseInt(request.getParameter("applicationId"));
            String status = request.getParameter("status"); // 'Shortlisted', 'Rejected', etc.

            boolean success = applicationDAO.updateApplicationStatus(applicationId, status);
            if (success) {
                Application app = applicationDAO.getApplicationById(applicationId);
                if (app != null) {
                    Notification notif = new Notification();
                    notif.setUserId(app.getUserId());
                    notif.setTitle("Application Status Update");
                    notif.setMessage("Your application for the " + app.getJobTitle() + " role has been marked as: " + status + ".");
                    notif.setType("STATUS_UPDATE");
                    notif.setRead(false);
                    notificationDAO.createNotification(notif);
                }
                response.sendRedirect("CompanyDashboardServlet?success=Candidate status updated to " + status + ".");
            } else {
                response.sendRedirect("CompanyDashboardServlet?error=Failed to update candidate status.");
            }

        } else if ("scheduleInterview".equals(action)) {
            // HR Recruiter scheduling interview
            int candidateUserId = Integer.parseInt(request.getParameter("candidateUserId"));
            int jobId = Integer.parseInt(request.getParameter("jobId"));
            String datetimeStr = request.getParameter("scheduledAt"); // yyyy-MM-ddThh:mm
            String notes = request.getParameter("notes");

            // Format datetimeStr: 2026-06-27T20:30 -> Timestamp
            Timestamp ts = null;
            try {
                if (datetimeStr != null && !datetimeStr.isEmpty()) {
                    datetimeStr = datetimeStr.replace("T", " ") + ":00";
                    ts = Timestamp.valueOf(datetimeStr);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            if (ts == null) {
                response.sendRedirect("CompanyDashboardServlet?error=Invalid date or time format selected.");
                return;
            }

            InterviewSchedule is = new InterviewSchedule();
            is.setUserId(candidateUserId);
            is.setJobId(jobId);
            is.setScheduledAt(ts);
            is.setStatus("Scheduled");
            is.setNotes(notes);

            boolean success = interviewDAO.scheduleInterview(is);
            if (success) {
                JobDescription jd = jobDAO.getJobById(jobId);
                String jobTitle = jd != null ? jd.getTitle() : "Role";
                String companyName = jd != null ? jd.getCompanyName() : "Company";

                // Create alert for Candidate
                Notification notif = new Notification();
                notif.setUserId(candidateUserId);
                notif.setTitle("Interview Scheduled: " + jobTitle);
                notif.setMessage("You have been invited for an interview by " + companyName + " on " + datetimeStr + ". Notes: " + notes);
                notif.setType("INTERVIEW_INVITE");
                notif.setRead(false);
                notificationDAO.createNotification(notif);

                response.sendRedirect("CompanyDashboardServlet?success=Interview successfully scheduled. Candidate notified.");
            } else {
                response.sendRedirect("CompanyDashboardServlet?error=Database failure scheduling interview.");
            }
        }
    }
}
