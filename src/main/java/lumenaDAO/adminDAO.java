package lumenaDAO;

import java.sql.*;
import lumenaModel.*;
import java.util.*;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import lumenaDB.DBConnection;

public class adminDAO {
	
	protected Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    // Helper method for SHA-256 Hashing (Built-in Java)
    private String hashPassword(String password) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(password.getBytes());
            StringBuilder hexString = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException(e);
        }
    }

    public Map<String, String> authenticateAdmin(String email, String password) {
        // We check for user_category = 'Admin' and ensure the company is active
        String sql = "SELECT u.user_ID, u.email, u.password, u.user_category, a.company_ID, c.company_name " +
                     "FROM USER u " +
                     "JOIN ADMINISTRATOR a ON u.user_ID = a.admin_ID " +
                     "JOIN COMPANY c ON a.company_ID = c.company_ID " +
                     "WHERE u.email = ? AND u.user_category = 'Admin' AND c.activation_status = 1";
        
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                String storedDbPassword = rs.getString("password");
                String hashedInput = hashPassword(password);

                if (storedDbPassword.equals(hashedInput)) {
                    Map<String, String> adminData = new HashMap<>();
                    adminData.put("adminId", rs.getString("user_ID"));
                    adminData.put("companyId", rs.getString("company_ID"));
                    adminData.put("companyName", rs.getString("company_name"));
                    adminData.put("role", rs.getString("user_category")); // 'Admin'
                    return adminData;
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }

    public Map<String, Object> getDashboardKPIs(String companyId) {
        Map<String, Object> kpis = new HashMap<>();
        // SQL ini kini menyemak Status Bayaran DAN Status Booking
        String sql = "SELECT SUM(p.total_amount) as total_rev, COUNT(p.payment_ID) as total_jobs " +
                     "FROM PAYMENT p " +
                     "JOIN BOOKING b ON p.booking_id = b.booking_id " +
                     "JOIN WORKER w ON b.worker_ID = w.worker_ID " +
                     "WHERE p.transaction_status = 'Paid' " + // Bayaran Berjaya
                     "AND b.status = 'Completed' " +          // Kerja Selesai
                     "AND w.company_ID = ?";
        
        try (Connection conn = getConnection(); 
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kpis.put("totalRevenue", rs.getDouble("total_rev"));
                    kpis.put("totalJobsCompleted", rs.getInt("total_jobs"));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return kpis;
    }

    public boolean toggleWorkerStatus(String id) {
        // Guna 1 - is_active untuk paksa pertukaran 0/1
        String sql = "UPDATE WORKER SET is_active = (1 - IFNULL(is_active, 0)) WHERE worker_ID = ?";
        try (Connection conn = getConnection(); 
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, id);
            int result = ps.executeUpdate();
            
            // Print kat console untuk debug
            if(result > 0) {
                System.out.println("DEBUG: Berjaya update worker ID: " + id);
            } else {
                System.out.println("DEBUG: Gagal! Worker ID tak jumpa: " + id);
            }
            
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean addWorker(Map<String, String> data, List<String> filePaths, String adminId, String companyId) {
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false); 

            // 1. Generate User ID
            String userId = generateNextUserID(conn); 

            // 2. INSERT INTO USER
            String userSql = "INSERT INTO USER (user_ID, email, password, address, phone_num, NRIC, user_DOB, user_category) " +
                             "VALUES (?, ?, ?, ?, ?, ?, ?, 'Worker')";
            try (PreparedStatement psUser = conn.prepareStatement(userSql)) {
                psUser.setString(1, userId);
                psUser.setString(2, data.get("email"));
                psUser.setString(3, hashPassword(data.get("password"))); 
                psUser.setString(4, data.get("address"));
                psUser.setString(5, data.get("phone"));
                psUser.setString(6, data.get("ic"));
                psUser.setString(7, data.get("dob"));
                psUser.executeUpdate();
            }

            // 3. INSERT INTO WORKER (No service_ID here per your schema)
            String workerSql = "INSERT INTO WORKER (worker_ID, first_name, last_name, job_title, service_area, is_active, date_joined, company_ID) " +
                               "VALUES (?, ?, ?, ?, ?, TRUE, CURDATE(), ?)";
            try (PreparedStatement psWorker = conn.prepareStatement(workerSql)) {
                psWorker.setString(1, userId);
                psWorker.setString(2, data.get("fName"));
                psWorker.setString(3, data.get("lName"));
                psWorker.setString(4, data.get("serviceCategory")); // e.g., 'Cleaning'
                psWorker.setString(5, data.get("serviceArea"));
                psWorker.setString(6, companyId);
                psWorker.executeUpdate();
            }

            // 4. INSERT INTO WORKERSERVICE (This links the worker to the service)
            String wsSql = "INSERT INTO WORKERSERVICE (service_ID, user_ID, is_qualified) VALUES (?, ?, TRUE)";
            try (PreparedStatement psWs = conn.prepareStatement(wsSql)) {
                psWs.setString(1, data.get("jobTitle")); // This is the service_ID from the dropdown
                psWs.setString(2, userId);
                psWs.executeUpdate();
            }

            // 5. INSERT INTO CERTIFICATES
            if (filePaths != null && !filePaths.isEmpty()) {
                String certSql = "INSERT INTO CERTIFICATES (worker_ID, company_ID, uploaded_by_admin_ID, cert_name, file_path) VALUES (?, ?, ?, ?, ?)";
                try (PreparedStatement psCert = conn.prepareStatement(certSql)) {
                    for (String path : filePaths) {
                        psCert.setString(1, userId);
                        psCert.setString(2, companyId);
                        psCert.setString(3, adminId);
                        String originalName = path.substring(path.lastIndexOf("_") + 1);
                        psCert.setString(4, originalName); 
                        psCert.setString(5, path);
                        psCert.addBatch();
                    }
                    psCert.executeBatch();
                }
            }

            conn.commit(); 
            return true;

        } catch (SQLException e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) {}
            e.printStackTrace(); 
            return false;
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
        }
    }

    public List<Map<String, Object>> getBookingHistory(String companyId) {
        List<Map<String, Object>> history = new ArrayList<>();
        
        String sql = "SELECT b.booking_ID, b.booking_date, b.status, p.total_amount, " + 
                     "s.service_name, w.first_name, w.last_name " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN WORKER w ON b.worker_ID = w.worker_ID " +
                     "LEFT JOIN PAYMENT p ON b.booking_ID = p.booking_id " +
                     "WHERE w.company_ID = ? ORDER BY b.booking_date DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getString("booking_ID"));
                    row.put("date", rs.getDate("booking_date"));
                    row.put("status", rs.getString("status"));
                    row.put("serviceName", rs.getString("service_name"));
                    row.put("workerName", rs.getString("first_name") + " " + rs.getString("last_name"));
                    
                    // --- FIX STARTS HERE ---
                    // Get the double value from database
                    double total = rs.getDouble("total_amount");
                    
                    // Put it in the map using the key "totalAmount"
                    // Do NOT format it as a String here; format it in the JSP instead
                    row.put("totalAmount", total); 
                    
                    history.add(row);
                }
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return history;
    }
    
    public List<Map<String, Object>> getWorkerPerformance(String companyId) {
        List<Map<String, Object>> performance = new ArrayList<>();
        
        // Query ini hanya mengira Booking yang 'Completed' DAN Payment yang 'Paid'
        String sql = "SELECT w.first_name, w.last_name, " +
                     "IFNULL(perf.total_jobs, 0) as total_jobs, " +
                     "IFNULL(perf.total_revenue, 0.0) as revenue, " + 
                     "IFNULL(perf.avg_rating, 0.0) as avg_rating " +
                     "FROM WORKER w " +
                     "LEFT JOIN (" +
                     "    SELECT b.worker_ID, " +
                     "           COUNT(b.booking_ID) as total_jobs, " +
                     "           SUM(p.total_amount) as total_revenue, " +
                     "           AVG(r.rating_value) as avg_rating " +
                     "    FROM BOOKING b " +
                     "    INNER JOIN PAYMENT p ON b.booking_ID = p.booking_id " +
                     "    LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " +
                     "    WHERE b.status = 'Completed' " +  // Filter Booking Selesai
                     "    AND p.transaction_status = 'Paid' " + // Filter Duit Masuk
                     "    GROUP BY b.worker_ID " +
                     ") perf ON w.worker_ID = perf.worker_ID " +
                     "WHERE w.company_ID = ? " +
                     "ORDER BY revenue DESC";
        
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("workerName", rs.getString("first_name") + " " + rs.getString("last_name"));
                    row.put("totalJobs", rs.getInt("total_jobs"));
                    row.put("revenue", rs.getDouble("revenue"));
                    row.put("avgRating", rs.getDouble("avg_rating"));
                    performance.add(row);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return performance;
    }
    
    public double getCompanyAverageRating(String companyId) {
        double avg = 0.0;
        String sql = "SELECT AVG(r.rating_value) as purata " +
                     "FROM RATING r " +
                     "JOIN BOOKING b ON r.booking_ID = b.booking_ID " +
                     "JOIN WORKER w ON b.worker_ID = w.worker_ID " +
                     "WHERE w.company_ID = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) avg = rs.getDouble("purata");
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return avg;
    }
    
    // Logic for S11, S12 sequence
    public String generateServiceId() {
    	String sql = "SELECT service_ID FROM SERVICE ORDER BY CAST(SUBSTRING(service_ID, 2) AS UNSIGNED) DESC LIMIT 1";
	    try (Connection conn = getConnection(); Statement st = conn.createStatement(); ResultSet rs = st.executeQuery(sql)) {
	        if (rs.next()) {
	            int num = Integer.parseInt(rs.getString(1).substring(1));
	            return "S" + (num + 1);
	        }
	    } catch (SQLException e) { e.printStackTrace(); }
	    return "S11"; // Start from S11 as requested
	}

    public String generateNextCompanyID() {
	    String sql = "SELECT company_ID FROM COMPANY ORDER BY CAST(SUBSTRING(company_ID, 2) AS UNSIGNED) DESC LIMIT 1";
	    try (Connection conn = getConnection(); Statement st = conn.createStatement(); ResultSet rs = st.executeQuery(sql)) {
	        if (rs.next()) {
	            int num = Integer.parseInt(rs.getString(1).substring(1));
	            return String.format("C%02d", num + 1);
	        }
	    } catch (SQLException e) { e.printStackTrace(); }
	    return "C01";
	}

    // Fungsi untuk jana ID User/Worker (Contoh: U16)
    private String generateNextUserID(Connection conn) throws SQLException {
        // We use the 'conn' passed from addWorker to stay within the same transaction
        String sql = "SELECT user_ID FROM USER WHERE user_ID LIKE 'U%' ORDER BY CAST(SUBSTRING(user_ID, 2) AS UNSIGNED) DESC LIMIT 1";
        
        try (Statement stmt = conn.createStatement(); 
             ResultSet rs = stmt.executeQuery(sql)) {
            
            if (rs.next()) {
                String lastIdStr = rs.getString("user_ID").substring(1); // Removes the 'U'
                int lastId = Integer.parseInt(lastIdStr);
                return "U" + (lastId + 1);
            }
        }
        return "U1"; // Default starting ID if the table is empty
    }
 		
    public List<Map<String, Object>> getWorkerListByCompany(String companyId) {
        List<Map<String, Object>> list = new ArrayList<>();
        // Simple query: One row per worker, no JOINs needed for the main table
        String sql = "SELECT worker_ID, first_name, last_name, service_area, is_active " +
                     "FROM WORKER WHERE company_ID = ?";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("worker_ID", rs.getString("worker_ID"));
                    row.put("name", rs.getString("first_name") + " " + rs.getString("last_name"));
                    row.put("serviceArea", rs.getString("service_area"));
                    row.put("is_active", rs.getBoolean("is_active"));
                    list.add(row);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }
    
    public String generatePaymentToken() {
    	String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
	    StringBuilder sb = new StringBuilder("TOKEN_");
	    Random rnd = new Random();
	    
	    // Jana 2 huruf rawak (Contoh: AB)
	    for (int i = 0; i < 2; i++) {
	        sb.append(chars.charAt(rnd.nextInt(chars.length())));
	    }
	    sb.append("_");
	    // Jana 3 nombor rawak (Contoh: 111)
	    sb.append(String.format("%03d", rnd.nextInt(1000)));
	    
	    return sb.toString();
	}
    
    public String getCompanyIdByAdmin(String adminId) {
    	String foundId = null;
	    String sql = "SELECT company_ID FROM ADMINISTRATOR WHERE admin_ID = ?";
	    try (Connection conn = lumenaDB.DBConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, adminId);
	        try (ResultSet rs = ps.executeQuery()) {
	            if (rs.next()) {
	                foundId = rs.getString("company_ID");
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return foundId;
	}
    
    public String getCompanyName(String companyId) {
    	String name = "LUMENA PARTNER";
	    String sql = "SELECT company_name FROM COMPANY WHERE company_ID = ?";
	    try (Connection conn = lumenaDB.DBConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, companyId);
	        try (ResultSet rs = ps.executeQuery()) {
	            if (rs.next()) {
	                name = rs.getString("company_name");
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return name;
    }
    
    // Tambah method ni juga kalau belum ada untuk fungsi buang tu
    public boolean deleteWorkerCertificate(String certId) {
        // MATCHING YOUR SCHEMA: Table is CERTIFICATES, PK is cert_ID
        String sql = "DELETE FROM CERTIFICATES WHERE cert_ID = ?"; 
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, certId);
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean registerFullAdminAndCompany(admin adminData, Company comp, List<lumenaModel.Service> services, String logo, String paymentToken, String ssmPath, String insPath) {
        String userEmail = adminData.getEmail();
        String companyId = generateNextCompanyID(); 
        
        // 1. UPDATE existing Administrator record
        String sqlUpdateAdmin = "UPDATE ADMINISTRATOR SET current_status = 'Active', payment_token = ?, onboarding_fee = 5.00, company_ID = ? WHERE admin_id = (SELECT user_ID FROM USER WHERE email = ?)";
        
        // 2. INSERT brand new Company (Updated to include ssm_path and license_path)
        // Ensure these column names (ssm_path, license_path) match your MySQL table exactly
        String sqlCompany = "INSERT INTO COMPANY (company_ID, company_name, company_logo, company_phone_num, ssm_path, license_path, company_registration_ID, activation_status) VALUES (?, ?, ?, ?, ?, ?, ?, FALSE)";
        
        // 3. INSERT the Services
        String sqlService = "INSERT INTO SERVICE (service_ID, service_type, service_name, fixed_rate, price_unit, commission_rate, company_ID) VALUES (?, ?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            // STEP 1: Insert the Company
            try (PreparedStatement psComp = conn.prepareStatement(sqlCompany)) {
                psComp.setString(1, companyId);
                psComp.setString(2, comp.getCompanyName());
                psComp.setString(3, logo);
                psComp.setString(4, comp.getCompanyPhoneNum());
             // New columns
                psComp.setString(5, ssmPath); 
                psComp.setString(6, insPath);
                psComp.setString(7, comp.getCompanyRegistrationID());
                psComp.executeUpdate();
            }

            // STEP 2: Update the Administrator
            try (PreparedStatement psAdmin = conn.prepareStatement(sqlUpdateAdmin)) {
                psAdmin.setString(1, paymentToken);
                psAdmin.setString(2, companyId);
                psAdmin.setString(3, userEmail); 
                psAdmin.executeUpdate();
            }

            // STEP 3: Batch Insert Services
            if (services != null && !services.isEmpty()) {
                String startId = generateServiceId();
                int nextIdNum = Integer.parseInt(startId.substring(1));
                
                try (PreparedStatement psServ = conn.prepareStatement(sqlService)) {
                    for (int i = 0; i < services.size(); i++) {
                        lumenaModel.Service s = services.get(i);
                        psServ.setString(1, "S" + (nextIdNum + i));
                        psServ.setString(2, s.getServiceType());
                        psServ.setString(3, s.getServiceName());
                        psServ.setBigDecimal(4, s.getFixedRate());
                        psServ.setString(5, s.getPriceUnit());
                        psServ.setBigDecimal(6, s.getCommissionRate());
                        psServ.setString(7, companyId);
                        psServ.addBatch();
                    }
                    psServ.executeBatch();
                }
            }

            conn.commit();
            return true;
            
        } catch (SQLException e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (SQLException e) {}
        }
    }
    
    // 1. Method sedia ada anda (Untuk dropdown Kategori)
    public List<String> getCompanyServiceCategories(String companyId) {
    	List<String> categories = new ArrayList<>();
	    String sql = "SELECT DISTINCT service_type FROM SERVICE WHERE company_ID = ?";
	    try (Connection conn = getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, companyId);
	        try (ResultSet rs = ps.executeQuery()) {
	            while (rs.next()) {
	                categories.add(rs.getString("service_type"));
	            }
	        }
	    } catch (SQLException e) { e.printStackTrace(); }
	    return categories;
    }
    
    // 2. TAMBAH INI: Untuk dropdown Service Name (Dropdown kedua)
    public List<String> getServiceNamesByCategory(String companyId, String category) {
    	List<String> names = new ArrayList<>();
	    String sql = "SELECT service_name FROM SERVICE WHERE company_ID = ? AND service_type = ?";
	    try (Connection conn = getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, companyId);
	        ps.setString(2, category);
	        try (ResultSet rs = ps.executeQuery()) {
	            while (rs.next()) {
	                names.add(rs.getString("service_name"));
	            }
	        }
	    } catch (SQLException e) { e.printStackTrace(); }
	    return names;
    }
    
    public List<Map<String, String>> getServicesByCompanyAndCategory(String companyId, String category) {
        List<Map<String, String>> list = new ArrayList<>();
        // This query is correct as long as your DB columns are service_ID and service_name
        String sql = "SELECT service_ID, service_name FROM SERVICE WHERE company_ID = ? AND service_type = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            ps.setString(2, category);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> map = new HashMap<>();
                    map.put("id", rs.getString("service_ID"));   // Key is "id"
                    map.put("name", rs.getString("service_name")); // Key is "name"
                    list.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public boolean activateCompanyAccount(String companyId, String paymentToken) {
        // 1. Update Company status
        // 2. Update the Administrator table with the payment token
        String sqlCompany = "UPDATE COMPANY SET activation_status = TRUE WHERE company_ID = ?";
        String sqlAdmin = "UPDATE ADMINISTRATOR SET payment_token = ? WHERE company_ID = ?";

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false); // Transactional

            try (PreparedStatement ps1 = conn.prepareStatement(sqlCompany)) {
                ps1.setString(1, companyId);
                ps1.executeUpdate();
            }

            try (PreparedStatement ps2 = conn.prepareStatement(sqlAdmin)) {
                ps2.setString(1, paymentToken);
                ps2.setString(2, companyId);
                ps2.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ex) {}
            e.printStackTrace();
            return false;
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException e) {}
        }
    }
    
    public boolean updateCompanyActivation(String companyId) {
        // Using 1 instead of TRUE to be safe across all SQL versions
        String sql = "UPDATE COMPANY SET activation_status = 1 WHERE company_ID = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, companyId);
            int rows = ps.executeUpdate();
            
            System.out.println("[DB DEBUG] Updating Company: " + companyId);
            System.out.println("[DB DEBUG] Rows affected: " + rows);
            
            return rows > 0;
        } catch (SQLException e) {
            System.err.println("[DB ERROR] Failed to update activation_status: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
 // 1. Fetch all services assigned to a specific worker
    public List<String> getWorkerSpecializations(String workerId) {
        List<String> services = new ArrayList<>();
        // We join SERVICE with WORKERSERVICE to get the names for a specific user_ID
        String sql = "SELECT s.service_name FROM SERVICE s " +
                     "JOIN WORKERSERVICE ws ON s.service_ID = ws.service_ID " +
                     "WHERE ws.user_ID = ?";
                     
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, workerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    services.add(rs.getString("service_name"));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return services;
    }

    // 2. Fetch all certificates uploaded for a specific worker
    public List<Map<String, String>> getWorkerCertificates(String workerId) {
        List<Map<String, String>> certs = new ArrayList<>();
        String sql = "SELECT cert_ID, cert_name, file_path FROM CERTIFICATES WHERE worker_ID = ?";
        
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, workerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> cert = new HashMap<>();
                    cert.put("cert_ID", rs.getString("cert_ID"));
                    cert.put("name", rs.getString("cert_name"));
                    cert.put("path", rs.getString("file_path"));
                    certs.add(cert);
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return certs;
    }

    public void updateWorkerStatus(String id) {
        // 1 minus current value flips it (1-1=0, 1-0=1). 
        // IFNULL handles new workers who might have a null status.
        String sql = "UPDATE WORKER SET is_active = (1 - IFNULL(is_active, 0)) WHERE worker_ID = ?";
        
        try (Connection conn = getConnection(); 
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, id);
            ps.executeUpdate();
            System.out.println("DEBUG: Status flipped for " + id);
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
    }
    
    public boolean updateWorkerInfo(String id, String nric, String phone, String area) {
        String sqlUser = "UPDATE USER SET NRIC = ?, phone_num = ? WHERE user_ID = ?";
        String sqlWorker = "UPDATE WORKER SET service_area = ? WHERE worker_ID = ?";
        
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false); // Start transaction
            try (PreparedStatement ps1 = conn.prepareStatement(sqlUser);
                 PreparedStatement ps2 = conn.prepareStatement(sqlWorker)) {
                
                ps1.setString(1, nric);
                ps1.setString(2, phone);
                ps1.setString(3, id);
                ps1.executeUpdate();

                ps2.setString(1, area);
                ps2.setString(2, id);
                ps2.executeUpdate();

                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                e.printStackTrace();
                return false;
            }
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }
    
    public Map<String, Object> getWorkerBasicInfo(String workerId) {
        Map<String, Object> info = new HashMap<>();
        // This SQL combines personal data from USER and employment data from WORKER
        String sql = "SELECT u.NRIC, u.phone_num, u.address, w.service_area, w.is_active " +
                     "FROM USER u JOIN WORKER w ON u.user_ID = w.worker_ID " +
                     "WHERE u.user_ID = ?";
        
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, workerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    info.put("NRIC", rs.getString("NRIC"));
                    info.put("phone_num", rs.getString("phone_num"));
                    info.put("address", rs.getString("address"));
                    info.put("service_area", rs.getString("service_area"));
                    // Convert the boolean status to a String for your frontend logic
                    info.put("is_active", rs.getBoolean("is_active") ? "Active" : "Inactive");
                }
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return info;
    }
    
    public List<Map<String, Object>> getWorkerRevenuePerformance(String companyId) {
        List<Map<String, Object>> performance = new ArrayList<>();
        // This query sums up payments for bookings associated with each worker in the company
        String sql = "SELECT CONCAT(w.first_name, ' ', w.last_name) AS workerName, " +
                     "SUM(p.total_amount) AS revenue " +
                     "FROM WORKER w " +
                     "JOIN BOOKING b ON w.worker_ID = b.worker_ID " +
                     "JOIN PAYMENT p ON b.booking_ID = p.booking_id " +
                     "WHERE w.company_ID = ? AND p.transaction_status = 'Paid' " +
                     "GROUP BY w.worker_ID, w.first_name, w.last_name " +
                     "ORDER BY revenue DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, companyId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("workerName", rs.getString("workerName"));
                map.put("revenue", rs.getDouble("revenue"));
                performance.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return performance;
    }
    
    public String getCompanyLogo(String companyId) {
        String logoPath = null;
        String sql = "SELECT company_logo FROM COMPANY WHERE company_ID = ?";
        
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, companyId);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    logoPath = rs.getString("company_logo");
                }
            }
        } catch (SQLException e) {
            System.out.println("Error fetching company logo: " + e.getMessage());
            e.printStackTrace();
        }
        
        // Return empty string if null to prevent "null" showing in <img> src
        return (logoPath != null) ? logoPath : "";
    }
}