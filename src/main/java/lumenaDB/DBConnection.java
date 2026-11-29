package lumenaDB;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Logger;

/**
 * Utility class for establishing and managing the application's database connection.
 * It uses the JDBC DriverManager to connect to MySQL.
 * * NOTE: For production, this should be modified to use JNDI/Connection Pooling.
 */
public class DBConnection {

    // --- Configuration Constants (UPDATE THESE!) ---
    private static final String JDBC_DRIVER = "com.mysql.jdbc.Driver"; 
    // Example: jdbc:mysql://hostname:port/databaseName
    private static final String DB_URL = "jdbc:mysql://localhost:3306/lumena?useSSL=false&allowPublicKeyRetrieval=true";
    private static final String USER = "YOUR_DB_USER";      // Your database username
    private static final String PASS = "YOUR_DB_PASSWORD"; // Your database password
    
    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());

    /**
     * Establishes and returns an active connection to the database.
     * @return A valid java.sql.Connection object, or null if connection fails.
     */
    public static Connection getConnection() {
        Connection conn = null;
        try {
            // 1. Load the JDBC driver (not strictly required for modern drivers, but good for clarity)
            Class.forName(JDBC_DRIVER);
            
            // 2. Establish the connection
            conn = DriverManager.getConnection(DB_URL, USER, PASS);
            LOGGER.info("Database connection successfully established.");
            
        } catch (ClassNotFoundException e) {
            LOGGER.severe("JDBC Driver not found. Ensure the MySQL Connector JAR is in the classpath.");
            e.printStackTrace();
        } catch (SQLException e) {
            LOGGER.severe("Database connection failed. Check URL, User, and Password: " + e.getMessage());
            e.printStackTrace();
        }
        return conn;
    }

    /**
     * Safely closes a database connection object.
     * @param conn The Connection object to close.
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                LOGGER.info("Database connection closed.");
            } catch (SQLException e) {
                LOGGER.warning("Failed to close database connection: " + e.getMessage());
            }
        }
    }
    
    // You can add a main method here to test your connection credentials
    public static void main(String[] args) {
        Connection testConn = getConnection();
        if (testConn != null) {
            System.out.println("TEST SUCCESS: Connection to database works.");
            closeConnection(testConn);
        } else {
            System.out.println("TEST FAILURE: Could not connect to database.");
        }
    }
}
