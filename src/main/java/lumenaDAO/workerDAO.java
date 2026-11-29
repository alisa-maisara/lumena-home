package lumenaDAO;

import java.sql.*;
import java.util.*;
import lumenaDB.DBConnection;
import lumenaModel.Booking;
import lumenaModel.user;
import lumenaModel.worker;

public class workerDAO {

    // --- Authentication & Security ---

    private String hashPassword(String password) {
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (java.security.NoSuchAlgorithmException e) {
            return password; 
        }
    }

    public user authenticateWorker(String email, String password) {
        String sql = "SELECT u.*, w.first_name, w.last_name, w.date_joined " +
                     "FROM USER u " +
                     "JOIN WORKER w ON u.user_ID = w.worker_ID " +
                     "WHERE u.email = ? AND u.user_category = 'Worker'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                String storedDbPassword = rs.getString("password");
                if (storedDbPassword.equals(password) || storedDbPassword.equals(hashPassword(password))) {
                    worker w = new worker(); 
                    w.setUserId(rs.getString("user_ID"));
                    w.setEmail(rs.getString("email"));
                    w.setAddress(rs.getString("address"));
                    w.setPhoneNum(rs.getString("phone_num")); 
                    w.setNric(rs.getString("NRIC"));
                    w.setCategory("Worker");
                    w.setFirstName(rs.getString("first_name"));
                    w.setLastName(rs.getString("last_name"));
                    w.setDateJoined(rs.getDate("date_joined")); 
                    return w;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // --- Profile Management ---

    public boolean updateProfilePicture(String userId, String fileName) {
        String sql = "UPDATE USER SET profile_picture = ? WHERE user_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, fileName);
            ps.setString(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateContactInfo(String userId, String phone, String address, String serviceArea) {
        String sqlUser = "UPDATE USER SET phone_num = ?, address = ? WHERE user_ID = ?";
        String sqlWorker = "UPDATE WORKER SET service_area = ? WHERE worker_ID = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); 
            try (PreparedStatement psU = conn.prepareStatement(sqlUser);
                 PreparedStatement psW = conn.prepareStatement(sqlWorker)) {
                
                psU.setString(1, phone);
                psU.setString(2, address);
                psU.setString(3, userId);
                int userRows = psU.executeUpdate();
                
                psW.setString(1, serviceArea);
                psW.setString(2, userId);
                int workerRows = psW.executeUpdate();
                
                if (userRows > 0 || workerRows > 0) {
                    conn.commit();
                    return true;
                } else {
                    conn.rollback();
                    return false;
                }
            } catch (SQLException e) {
                conn.rollback();
                e.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // --- Booking & Job Management ---

    public boolean updateBookingStatus(String bookingId, String status) {
        String sql = "UPDATE BOOKING SET status = ? WHERE booking_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setString(2, bookingId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { return false; }
    }

    public List<Booking> getPendingBookings(String workerId) {
        String sql = "SELECT b.*, s.service_name, s.fixed_rate, c.first_name, c.last_name " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "WHERE b.worker_ID = ? AND b.status = 'Pending'";
        return executeBookingQuery(sql, workerId);
    }

    public List<Booking> getScheduledBookings(String workerId) {
        String sql = "SELECT b.*, s.service_name, s.service_type, s.fixed_rate, c.first_name, c.last_name, NULL as rating_value " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "WHERE b.worker_ID = ? AND b.status != 'Pending' " +
                     "ORDER BY b.booking_date ASC, b.start_hour ASC";
        return executeBookingQuery(sql, workerId);
    }
    
    public List<Booking> getWorkerPerformanceHistory(String workerId) {
        String sql = "SELECT b.*, s.service_type, s.service_name, s.fixed_rate, " +
                     "c.first_name, c.last_name, r.rating_value " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " +
                     "WHERE b.worker_ID = ? AND b.status IN ('Completed', 'Canceled') " +
                     "ORDER BY b.booking_date DESC";
        return executeBookingQuery(sql, workerId); 
    }

    public List<Booking> getWorkerSchedule(String workerId) {
        String sql = "SELECT b.*, s.service_name, s.service_type, s.fixed_rate, " +
                     "c.first_name, c.last_name, r.rating_value " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " + 
                     "WHERE b.worker_ID = ? AND b.status IN ('Accepted', 'En Route', 'On Site') " + 
                     "ORDER BY b.booking_date ASC, b.start_hour ASC";
        return executeBookingQuery(sql, workerId);
    }

    public List<Booking> getAvailableJobsForWorker(String workerId) {
        String sql = "SELECT b.*, s.service_name, s.service_type, s.fixed_rate, c.first_name, c.last_name, NULL as rating_value " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "WHERE b.status = 'Pending' ORDER BY b.booking_date ASC";
        return executeBookingQuery(sql, null);
    }

    // --- Query Helper ---

    private List<Booking> executeBookingQuery(String sql, String param) {
        List<Booking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (param != null) ps.setString(1, param);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    b.setBookingId(rs.getString("booking_ID"));
                    b.setServiceName(rs.getString("service_name"));
                    
                    // Added check for service_type column to avoid "Column not found"
                    try { b.setServiceType(rs.getString("service_type")); } catch (SQLException e) {}
                    
                    b.setFixedRate(rs.getDouble("fixed_rate"));
                    b.setBookingDate(rs.getDate("booking_date"));
                    b.setStatus(rs.getString("status"));
                    b.setCustomerFirstName(rs.getString("first_name"));
                    b.setCustomerLastName(rs.getString("last_name"));
                    b.setStartHour(rs.getTime("start_hour")); 

                    // Handle Rating
                    try {
                        int rVal = rs.getInt("rating_value"); 
                        b.setRating(rs.wasNull() ? 0 : rVal);
                    } catch (SQLException e) {
                        b.setRating(0);
                    }
                    
                    list.add(b);
                }
            }
        } catch (SQLException e) { 
            e.printStackTrace();
        }
        return list;
    }
    
    public String getWorkerServiceArea(String workerId) {
        // Corrected: Selecting from WORKER table
        String sql = "SELECT service_area FROM WORKER WHERE worker_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, workerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String area = rs.getString("service_area");
                    return (area != null) ? area : "Not Set";
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "Not Set";
    }
    
    public List<Map<String, String>> getServicesByWorker(String workerId) {
        List<Map<String, String>> services = new ArrayList<>();
        // Joining SERVICE table with your WORKERSERVICES table
        String sql = "SELECT s.service_name, s.service_type, s.fixed_rate, s.price_unit " +
                     "FROM SERVICE s " +
                     "JOIN WORKERSERVICE ws ON s.service_ID = ws.service_ID " +
                     "WHERE ws.user_ID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, workerId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, String> service = new HashMap<>();
                // These keys ("name", "type", etc.) match your profile_worker.jsp
                service.put("name", rs.getString("service_name"));
                service.put("type", rs.getString("service_type"));
                service.put("rate", String.format("%.2f", rs.getDouble("fixed_rate")));
                service.put("unit", rs.getString("price_unit"));
                services.add(service);
            }
        } catch (SQLException e) {
            System.err.println("Error in getServicesByWorker: " + e.getMessage());
            e.printStackTrace();
        }
        return services;
    }
}