package lumenaEJB;

import lumenaDB.DBConnection;
import java.sql.*;

public class profileEJB {

    // 1. Fetch Customer Details (Joins User and Customer tables)
    public String[] getCustomerDetails(String userId) {
        String sql = "SELECT c.first_name, c.last_name, u.phone_num, u.address " +
                     "FROM Customer c JOIN USER u ON c.customer_ID = u.user_ID " +
                     "WHERE c.customer_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, userId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return new String[]{
                    rs.getString("first_name"), 
                    rs.getString("last_name"), 
                    rs.getString("phone_num"), 
                    rs.getString("address")
                };
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 2. Update Customer Profile (Uses Transactions for safety)
    public boolean updateCustomerProfile(String userId, String fName, String lName, String phone, String address) {
        String sqlUser = "UPDATE USER SET phone_num = ?, address = ? WHERE user_ID = ?";
        String sqlCust = "UPDATE Customer SET first_name = ?, last_name = ? WHERE customer_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Start Transaction
            
            try (PreparedStatement psUser = conn.prepareStatement(sqlUser);
                 PreparedStatement psCust = conn.prepareStatement(sqlCust)) {
                
                // Update USER table
                psUser.setString(1, phone);
                psUser.setString(2, address);
                psUser.setString(3, userId);
                psUser.executeUpdate();

                // Update Customer table
                psCust.setString(1, fName);
                psCust.setString(2, lName);
                psCust.setString(3, userId);
                psCust.executeUpdate();

                conn.commit(); // Save both changes
                return true;
            } catch (SQLException e) {
                conn.rollback(); // Undo everything if one fails
                e.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 3. Update Worker Profile
    public boolean updateWorkerProfile(String userId, String fName, String lName, String phone, String address, String serviceArea) {
        String sqlUser = "UPDATE USER SET phone_num = ?, address = ? WHERE user_ID = ?";
        // Corrected: Updating the WORKER table
        String sqlWorker = "UPDATE WORKER SET first_name = ?, last_name = ?, service_area = ? WHERE worker_ID = ?";
        
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false); // Transactional safety
            
            try (PreparedStatement psUser = conn.prepareStatement(sqlUser);
                 PreparedStatement psWork = conn.prepareStatement(sqlWorker)) {
                
                // Update USER table
                psUser.setString(1, phone);
                psUser.setString(2, address);
                psUser.setString(3, userId);
                psUser.executeUpdate();
                
                // Update WORKER table
                psWork.setString(1, fName);
                psWork.setString(2, lName);
                psWork.setString(3, serviceArea);
                psWork.setString(4, userId);
                psWork.executeUpdate();
                
                conn.commit();
                return true;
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

    // 4. Update Password (Targeting the USER table)
    public boolean updatePassword(String userId, String newPassword) {
        String sql = "UPDATE USER SET password = ? WHERE user_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, newPassword);
            ps.setString(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // 5. Get Profile Picture Filename
    public String getProfilePictureFilename(String userId) {
        String sql = "SELECT profile_picture FROM USER WHERE user_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getString("profile_picture");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // 6. Check if user has a custom picture
    public boolean hasCustomProfilePicture(String userId) {
        String filename = getProfilePictureFilename(userId);
        return filename != null && !filename.trim().isEmpty() && !filename.equals("default.png");
    }

    // 7. Update Profile Picture in Database
    public boolean updateProfilePicture(String userId, String filename) {
        String sql = "UPDATE USER SET profile_picture = ? WHERE user_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, filename);
            ps.setString(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}