package lumenaDAO;

import lumenaModel.*;
import lumenaDB.DBConnection;
import java.sql.*;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class userDAO {

    public String hashPassword(String password) {
        if (password == null) return null;
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hashedBytes = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : hashedBytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            return password;
        }
    }

    public Object findUserByEmail(String email, String category) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        String sql = "";
        
        System.out.println("[DAO DEBUG] Category received: [" + category + "]");

        try {
            conn = DBConnection.getConnection();

            if ("customer".equalsIgnoreCase(category)) {
                sql = "SELECT u.*, c.first_name, c.last_name FROM USER u JOIN CUSTOMER c ON u.user_ID = c.customer_ID WHERE UPPER(u.email) = UPPER(?)";
            } else if ("worker".equalsIgnoreCase(category)) {
                // ADDED w.is_active to the SELECT statement here
                sql = "SELECT u.*, w.first_name, w.last_name, w.is_active FROM USER u JOIN WORKER w ON u.user_ID = w.worker_ID WHERE UPPER(u.email) = UPPER(?)";
            } else if ("admin".equalsIgnoreCase(category)) {
                sql = "SELECT u.*, a.admin_ID, a.company_ID FROM USER u " +
                      "JOIN ADMINISTRATOR a ON u.user_ID = a.admin_ID " +
                      "WHERE UPPER(u.email) = UPPER(?) AND UPPER(u.user_category) = 'ADMIN'";
            }

            ps = conn.prepareStatement(sql);
            System.out.println("[SQL DEBUG] Running Query: " + sql);
            
            ps.setString(1, email);
            rs = ps.executeQuery();

            if (rs.next()) {
                if ("customer".equalsIgnoreCase(category)) {
                    customer c = new customer();
                    populateBaseUser(c, rs);
                    c.setFirstName(rs.getString("first_name"));
                    c.setLastName(rs.getString("last_name"));
                    return c;
                } else if ("worker".equalsIgnoreCase(category)) {
                    worker w = new worker();
                    // Map the boolean from the database (1=true, 0=false)
                    w.setIsActive(rs.getBoolean("is_active")); 
                    
                    populateBaseUser(w, rs);
                    w.setFirstName(rs.getString("first_name"));
                    w.setLastName(rs.getString("last_name"));
                    return w;
                } else if ("admin".equalsIgnoreCase(category)) {
                    admin a = new admin();
                    populateBaseUser(a, rs);
                    a.setAdminId(rs.getString("admin_ID")); 
                    a.setCompanyId(rs.getString("company_ID"));
                    return a;
                }
            }
        } catch (SQLException e) {
            System.out.println("[DAO ERROR] Exception in findUserByEmail: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); if (ps != null) ps.close(); if (conn != null) conn.close(); } 
            catch (SQLException e) { e.printStackTrace(); }
        }
        return null;
    }

       // HELPER METHOD to map common USER table columns
       private void populateBaseUser(user u, ResultSet rs) throws SQLException {
           u.setUserId(rs.getString("user_ID"));
           u.setEmail(rs.getString("email"));
           u.setPassword(rs.getString("password"));
           u.setAddress(rs.getString("address"));
           u.setPhoneNum(rs.getString("phone_num"));
           u.setNric(rs.getString("NRIC"));
           u.setDob(rs.getDate("user_DOB"));
           u.setProfilePicture(rs.getString("profile_picture"));
       }

    // UPDATED: Login that handles both Hash and Plain-text
       public Object login(String email, String password, String category) {
    	    String loginHash = hashPassword(password);
    	    
    	    // 1. Get the user object first using your existing method
    	    Object userObj = findUserByEmail(email, category);
    	    
    	    if (userObj != null) {
    	        String storedPassword = "";
    	        if (userObj instanceof customer) storedPassword = ((customer)userObj).getPassword();
    	        else if (userObj instanceof worker) storedPassword = ((worker)userObj).getPassword();
    	        else if (userObj instanceof admin) storedPassword = ((admin)userObj).getPassword();

    	        // 2. Verify Password
    	        if (password.equals(storedPassword) || (loginHash != null && loginHash.equals(storedPassword))) {
    	            System.out.println(">>> SUCCESS: Login authorized for " + email);
    	            return userObj;
    	        } else {
    	            System.out.println(">>> FAILED: Password mismatch.");
    	        }
    	    } else {
    	        System.out.println(">>> FAILED: User not found for " + email + " as " + category);
    	    }
    	    return null;
    	}

    public boolean register(user newUser, String category) {
        if (emailExists(newUser.getEmail())) return false;
        
        String newId = generateUserId();
        String sqlUser = "INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, user_category) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        // Choose the secondary table based on the category
        String sqlSecondary = "";
        if ("Admin".equalsIgnoreCase(category)) {
            // current_status is now hardcoded to 'Active'
            sqlSecondary = "INSERT INTO ADMINISTRATOR (admin_ID, current_status) VALUES (?, 'Active')";
        } else if ("Customer".equalsIgnoreCase(category)) {
            sqlSecondary = "INSERT INTO CUSTOMER (customer_ID, first_name, last_name) VALUES (?, ?, ?)";
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Insert into base USER table
                try (PreparedStatement ps1 = conn.prepareStatement(sqlUser)) {
                    ps1.setString(1, newId);
                    ps1.setString(2, newUser.getEmail());
                    ps1.setString(3, hashPassword(newUser.getPassword()));
                    ps1.setString(4, newUser.getAddress());
                    ps1.setString(5, newUser.getPhoneNum());
                    ps1.setString(6, newUser.getNric());
                    ps1.setDate(7, newUser.getDob());
                    ps1.setString(8, category);
                    ps1.executeUpdate();
                }

                // 2. Insert into the specific Role table (ADMINISTRATOR or CUSTOMER)
                try (PreparedStatement ps2 = conn.prepareStatement(sqlSecondary)) {
                    ps2.setString(1, newId);
                    
                    if ("Customer".equalsIgnoreCase(category)) {
                        // Only cast to customer if the category matches
                        customer c = (customer) newUser;
                        ps2.setString(2, c.getFirstName());
                        ps2.setString(3, c.getLastName());
                    } 
                    // Admin insert only uses the ID and the hardcoded 'Active' status
                    ps2.executeUpdate();
                }

                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public String generateUserId() {
        String sql = "SELECT user_ID FROM USER WHERE user_ID LIKE 'U%' ORDER BY CAST(SUBSTRING(user_ID, 2) AS UNSIGNED) DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return "U" + (Integer.parseInt(rs.getString("user_ID").substring(1)) + 1);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return "U1";
    }

    public boolean emailExists(String email) {
        String sql = "SELECT COUNT(*) FROM USER WHERE email = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        } catch (SQLException e) { return false; }
    }
    
    public boolean updatePassword(String email, String newPassword) {
        // 1. HASH THE PASSWORD immediately using your existing DAO method
        String hashedPass = hashPassword(newPassword); 
        
        // 2. Identify which table to update (USER table or specific category table)
        // Since your register method inserts into 'USER', you should update 'USER'
        String sql = "UPDATE USER SET password = ? WHERE email = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, hashedPass);
            ps.setString(2, email);
            
            int rows = ps.executeUpdate();
            return rows > 0; // Returns true if the password was successfully updated
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Add this to your userDAO.java
    public String getUserCategory(String email) {
        String query = "SELECT user_category FROM USER WHERE UPPER(email) = UPPER(?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(query)) {
            
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getString("user_category"); // Returns 'admin', 'worker', or 'customer'
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null; 
    }
}