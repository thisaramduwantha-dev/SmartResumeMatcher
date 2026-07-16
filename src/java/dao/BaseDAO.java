// පරණ com.smartresume.dao අයින් කරලා කෙළින්ම dao විතරක් දැම්මා
package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

// නිවැරදි කරන ලද DBConnection import එක
import config.DBConnection;

public abstract class BaseDAO {
    protected Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    protected void closeResources(Connection c, PreparedStatement p, ResultSet r) {
        try { if (r != null) r.close(); } catch (Exception e) {}
        try { if (p != null) p.close(); } catch (Exception e) {}
        try { if (c != null) c.close(); } catch (Exception e) {}
    }
}