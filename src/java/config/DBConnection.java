// පරණ com.smartresume.config අයින් කරලා කෙළින්ම config විතරක් දැම්මා
package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // ඔයාගේ ඩේටාබේස් එකේ නම smart_resume_db විය යුතුයි. Password එක root නෙමෙයි නම් වෙනස් කරන්න.
    private static final String URL = "jdbc:mysql://localhost:3306/smart_resume_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = ""; 

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("CRITICAL: MySQL Database driver missing from runtime classpath.", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}