package utility;

import config.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.Random;

public class DatasetGenerator {

    private static final String[] FIRST_NAMES = {"James", "John", "Robert", "Michael", "William", "David", "Mary", "Patricia", "Jennifer", "Linda"};
    private static final String[] LAST_NAMES = {"Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Martinez"};
    private static final String[] DOMAINS = {"Enterprise Core Developer", "Full Stack Infrastructure Architect", "Database Administrator", "Web Engineer"};
    
    private static final String[] SKILL_POOL = {
        "Java", "Spring Boot", "Hibernate", "REST APIs", "MySQL", "JavaScript", 
        "Bootstrap 5", "HTML5", "CSS3", "Git", "Maven", "Docker", "AWS", "Python", "Django"
    };

    public static void seedDatabaseWithFiftyThousandResumes() {
        String insertSQL = "INSERT INTO resumes (candidate_name, email, phone, resume_text) VALUES (?, ?, ?, ?)";
        Random rand = new Random();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(insertSQL)) {
            
            conn.setAutoCommit(false); // Enable batch execution mode
            System.out.println("Beginning dataset initialization loop...");

            for (int i = 1; i <= 50000; i++) {
                String fName = FIRST_NAMES[rand.nextInt(FIRST_NAMES.length)];
                String lName = LAST_NAMES[rand.nextInt(LAST_NAMES.length)];
                String fullName = fName + " " + lName;
                String email = fName.toLowerCase() + "." + lName.toLowerCase() + i + "@academicnetwork.com";
                String phone = "+1-555-" + (100 + rand.nextInt(900)) + "-" + (1000 + rand.nextInt(9000));
                
                // Build a simulated resume payload
                StringBuilder sb = new StringBuilder();
                sb.append("Resume: ").append(fullName).append("\n");
                sb.append("Objective: Seeking a role as a senior ").append(DOMAINS[rand.nextInt(DOMAINS.length)]).append(".\n");
                sb.append("Skills: ");
                
                // Randomly assign a subset of skills
                int totalSkills = 4 + rand.nextInt(6);
                for (int k = 0; k < totalSkills; k++) {
                    sb.append(SKILL_POOL[rand.nextInt(SKILL_POOL.length)]).append(", ");
                }
                sb.append("\nExperience: Worked at corporate systems for ").append(rand.nextInt(12)).append(" years.\n");
                sb.append("Education: B.S. Computer Science and Software Engineering.\n");

                pstmt.setString(1, fullName);
                pstmt.setString(2, email);
                pstmt.setString(3, phone);
                pstmt.setString(4, sb.toString());
                pstmt.addBatch();

                if (i % 5000 == 0) {
                    pstmt.executeBatch();
                    conn.commit();
                    System.out.println("Batch processing successfully completed: " + i + " rows synced.");
                }
            }
            System.out.println("Database pool initialization complete.");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}