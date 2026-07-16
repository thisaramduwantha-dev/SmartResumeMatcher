package controller;

import dao.UserDAO;
import model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AuthenticationServlet")
public class AuthenticationServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String loginType = request.getParameter("loginType"); // "candidate" or "hr"
        UserDAO userDAO = new UserDAO();
        
        if ("login".equals(action)) {
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            
            User user = userDAO.validateUser(email, password);
            
            if (user != null) {
                HttpSession session = request.getSession();
                session.setAttribute("user", user.getFirstName() + " " + user.getLastName());
                session.setAttribute("userEmail", user.getEmail());
                session.setAttribute("userId", user.getUserId());
                session.setAttribute("role", user.getRole().toLowerCase());
                
                if ("hr".equals(user.getRole().toLowerCase()) || "admin".equals(user.getRole().toLowerCase())) {
                    response.sendRedirect("CompanyDashboardServlet");
                } else {
                    response.sendRedirect("DashboardServlet");
                }
            } else {
                if ("hr".equals(loginType)) {
                    response.sendRedirect("hr-login.jsp?error=Invalid Credentials");
                } else {
                    response.sendRedirect("login.jsp?error=Invalid Credentials");
                }
            }
        } else if ("register".equals(action)) {
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            String firstName = request.getParameter("firstName");
            String lastName = request.getParameter("lastName");
            String role = request.getParameter("role"); // "candidate" or "hr"
            
            if (role == null || role.isEmpty()) {
                role = "hr".equals(loginType) ? "hr" : "candidate";
            }
            
            User u = new User();
            u.setEmail(email);
            u.setPassword(password);
            u.setFirstName(firstName);
            u.setLastName(lastName);
            u.setRole(role.toLowerCase());
            
            boolean registered = userDAO.registerUser(u);
            if (registered) {
                if ("hr".equals(role.toLowerCase())) {
                    response.sendRedirect("hr-login.jsp?success=Account created successfully! Please log in.");
                } else {
                    response.sendRedirect("login.jsp?success=Account created successfully! Please log in.");
                }
            } else {
                if ("hr".equals(role.toLowerCase())) {
                    response.sendRedirect("hr-login.jsp?error=Registration failed. Email might already exist.");
                } else {
                    response.sendRedirect("login.jsp?error=Registration failed. Email might already exist.");
                }
            }
        } else if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            String role = null;
            if (session != null) {
                role = (String) session.getAttribute("role");
                session.invalidate();
            }
            if ("hr".equals(role) || "admin".equals(role)) {
                response.sendRedirect("hr-login.jsp?success=Logged out successfully");
            } else {
                response.sendRedirect("login.jsp?success=Logged out successfully");
            }
        }
    }
}