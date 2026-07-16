package controller;

import dao.InterviewQuestionDAO;
import dao.InterviewScheduleDAO;
import model.InterviewSchedule;
import utility.AIEngine;
import utility.AIEngine.InterviewScore;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/InterviewServlet")
public class InterviewServlet extends HttpServlet {

    private final InterviewQuestionDAO questionDAO = new InterviewQuestionDAO();
    private final InterviewScheduleDAO interviewDAO = new InterviewScheduleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String role = request.getParameter("role");
        if (role == null || role.isEmpty()) {
            role = "java";
        }
        
        List<String> questions = questionDAO.getQuestionsByCategory(role);
        
        request.setAttribute("questions", questions);
        request.setAttribute("selectedRole", role);
        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String questionText = request.getParameter("questionText");
        String answerText = request.getParameter("answerText");
        String role = request.getParameter("role");

        // 1. Get ideal response
        String ideal = questionDAO.getIdealResponse(questionText);

        // 2. Score via AI engine
        InterviewScore evaluation = AIEngine.evaluateInterviewAnswer(questionText, answerText, ideal);

        // 3. Persist practice record to database so average score is updated in candidate dashboard
        InterviewSchedule is = new InterviewSchedule();
        is.setUserId(userId);
        is.setJobId(1); // default practice job (Java Architect)
        is.setScheduledAt(new Timestamp(System.currentTimeMillis()));
        is.setStatus("Completed");
        is.setNotes("Practice Question: " + (questionText.length() > 60 ? questionText.substring(0, 57) + "..." : questionText));
        
        boolean saved = interviewDAO.scheduleInterview(is);
        if (saved) {
            // Find latest practice session scheduled by this user and update score
            List<InterviewSchedule> history = interviewDAO.getInterviewsByUserId(userId);
            if (!history.isEmpty()) {
                int practiceId = history.get(0).getInterviewId(); // newest is first
                interviewDAO.updateInterviewScore(practiceId, evaluation.getScore(), evaluation.getFeedback());
            }
        }

        // Store result in session so it survives redirect to DashboardServlet
        session.setAttribute("evalQuestion", questionText);
        session.setAttribute("evalAnswer", answerText);
        session.setAttribute("evalScore", evaluation.getScore());
        session.setAttribute("evalFeedback", evaluation.getFeedback());
        session.setAttribute("selectedRole", role);

        response.sendRedirect("DashboardServlet?success=Answer submitted and scored successfully!");
    }
}