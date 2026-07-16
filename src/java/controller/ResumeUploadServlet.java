package controller;

import dao.ResumeDAO;
import model.Resume;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/ResumeUploadServlet")
public class ResumeUploadServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp?error=SessionExpired");
            return;
        }

        String resumeText = request.getParameter("resumeText");
        if (resumeText == null || resumeText.trim().isEmpty()) {
            response.sendRedirect("upload.jsp?error=ResumeTextEmpty");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Save resume in the database
        Resume resume = new Resume();
        resume.setUserId(userId);
        resume.setRawText(resumeText);

        ResumeDAO resumeDAO = new ResumeDAO();
        boolean saved = resumeDAO.saveResume(resume);

        if (saved) {
            // Forward directly to the MatchEngine to evaluate and find the best match job
            request.getRequestDispatcher("/MatchEngine").forward(request, response);
        } else {
            response.sendRedirect("upload.jsp?error=DatabaseSaveError");
        }
    }
}
