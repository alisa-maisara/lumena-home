package lumenaDAO;

import lumenaModel.Booking;
import lumenaDB.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

	public boolean createBooking(Booking booking) {
	    String sql = "INSERT INTO BOOKING (booking_ID, description, status, start_hour, finish_hour, booking_date, customer_ID, worker_ID, service_ID, declined_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
	    try (Connection conn = DBConnection.getConnection();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {
	        
	        pstmt.setString(1, booking.getBookingId());
	        pstmt.setString(2, (booking.getDescription() != null) ? booking.getDescription() : "Service Appointment");
	        pstmt.setString(3, booking.getStatus());

	        // --- FIX: Convert java.util.Date to java.sql.Time/Date ---
	        if (booking.getStartHour() != null) {
	            pstmt.setTime(4, new java.sql.Time(booking.getStartHour().getTime()));
	        } else {
	            pstmt.setNull(4, java.sql.Types.TIME);
	        }

	        if (booking.getFinishHour() != null) {
	            pstmt.setTime(5, new java.sql.Time(booking.getFinishHour().getTime()));
	        } else {
	            pstmt.setNull(5, java.sql.Types.TIME);
	        }

	        if (booking.getBookingDate() != null) {
	            pstmt.setDate(6, new java.sql.Date(booking.getBookingDate().getTime()));
	        } else {
	            pstmt.setNull(6, java.sql.Types.DATE);
	        }
	        // -------------------------------------------------------

	        pstmt.setString(7, booking.getCustomerId());
	        
	        if (booking.getWorkerId() == null || booking.getWorkerId().isEmpty()) {
	            pstmt.setNull(8, java.sql.Types.VARCHAR);
	        } else {
	            pstmt.setString(8, booking.getWorkerId());
	        }
	        
	        pstmt.setString(9, booking.getServiceId());
	        pstmt.setString(10, ""); // Initialize empty decline list
	        
	        return pstmt.executeUpdate() > 0;
	    } catch (SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}

    // --- WORKER DASHBOARD: GET AVAILABLE JOBS ---
    public List<Booking> getAvailableJobs(String workerId) {
        List<Booking> list = new ArrayList<>();
        
        // b = Booking, s = Service, c = Customer (for name), u = User (for address), ws = WorkerService
        String sql = "SELECT b.booking_ID, b.service_ID, b.booking_date, b.start_hour, b.finish_hour, " +
                     "s.service_name, s.fixed_rate, c.first_name, u.address " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " + 
                     "JOIN USER u ON b.customer_ID = u.user_ID " + 
                     "JOIN WORKERSERVICE ws ON b.service_ID = ws.service_ID " +
                     "WHERE b.status = 'Pending' " +
                     "AND b.worker_ID IS NULL " + 
                     "AND ws.user_ID = ? " +
                     "AND ws.is_qualified = 1 " + 
                     "AND (b.declined_by IS NULL OR b.declined_by NOT LIKE ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            String cleanId = workerId.trim();
            pstmt.setString(1, cleanId); 
            pstmt.setString(2, "%," + cleanId + ",%"); 

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    b.setBookingId(rs.getString("booking_ID"));
                    b.setServiceId(rs.getString("service_ID")); 
                    b.setBookingDate(rs.getDate("booking_date"));
                    b.setStartHour(rs.getTime("start_hour"));
                    b.setFinishHour(rs.getTime("finish_hour"));
                    b.setServiceName(rs.getString("service_name"));
                    
                    // Pulling from the two different tables:
                    b.setCustomerFirstName(rs.getString("first_name")); // From CUSTOMER table
                    b.setAddress(rs.getString("address"));             // From USER table
                    
                    b.setPrice(rs.getDouble("fixed_rate")); 
                    list.add(b);
                }
            }
            System.out.println("DEBUG DAO: Successfully fetched " + list.size() + " jobs with split-table data.");
        } catch (SQLException e) {
            System.err.println("SQL Error: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    public boolean acceptJob(String bookingId, String workerId) {
        // Using INNER JOIN for MySQL reliability
        String sql = "UPDATE BOOKING b " +
                     "INNER JOIN WORKERSERVICE ws ON b.service_ID = ws.service_ID " +
                     "SET b.status = 'Accepted', b.worker_ID = ? " +
                     "WHERE b.booking_ID = ? " +
                     "AND b.status = 'Pending' " +
                     "AND b.worker_ID IS NULL " +
                     "AND ws.user_ID = ? " +
                     "AND ws.is_qualified = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            // --- PUT THE DEBUG STUFF HERE ---
            System.out.println("DEBUG: Attempting Update");
            System.out.println("DEBUG: Booking ID: " + bookingId);
            System.out.println("DEBUG: Worker ID: " + workerId);
            
            pstmt.setString(1, workerId); 
            pstmt.setString(2, bookingId); 
            pstmt.setString(3, workerId); 
            
            int rowsAffected = pstmt.executeUpdate();
            
            System.out.println("DEBUG: Rows affected in DB: " + rowsAffected);
            // --------------------------------
            
            return rowsAffected > 0;
        } catch (SQLException e) { 
            System.err.println("SQL Error in acceptJob: " + e.getMessage());
            e.printStackTrace(); 
            return false; 
        }
    }

    // --- WORKER ACTION: DECLINE ---
    public boolean declineJob(String bookingId, String workerId, String serviceId) {
        // 1. Update the decline list (ensure we wrap the workerId in commas for the NOT LIKE check)
        String updateDecline = "UPDATE BOOKING SET declined_by = CONCAT(COALESCE(declined_by, ','), ?, ',') WHERE booking_ID = ?";
        String countQual = "SELECT COUNT(*) FROM WORKERSERVICE WHERE service_ID = ? AND is_qualified = TRUE";
        String getList = "SELECT declined_by FROM BOOKING WHERE booking_ID = ?";

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement(updateDecline);
                 PreparedStatement ps2 = conn.prepareStatement(countQual);
                 PreparedStatement ps3 = conn.prepareStatement(getList)) {
                
                // Step 1: Record this worker's decline
                ps1.setString(1, workerId);
                ps1.setString(2, bookingId);
                ps1.executeUpdate();

                // Step 2: Get the Total number of workers qualified for this specific service
                ps2.setString(1, serviceId);
                ResultSet rs1 = ps2.executeQuery();
                int totalQual = rs1.next() ? rs1.getInt(1) : 0;

                // Step 3: Get the actual updated string from the DB to count accurately
                ps3.setString(1, bookingId);
                ResultSet rs2 = ps3.executeQuery();
                int currentDeclines = 0;
                if (rs2.next()) {
                    String dList = rs2.getString("declined_by");
                    if (dList != null && !dList.isEmpty()) {
                        // We split by commas and filter out empty strings to get the true count
                        currentDeclines = (int) java.util.Arrays.stream(dList.split(","))
                                                .filter(s -> !s.isEmpty())
                                                .count();
                    }
                }

                // Step 4: If everyone has declined, close the job and process refund
                // We use >= just in case of data inconsistencies
                if (currentDeclines >= totalQual && totalQual > 0) {
                    // Internal call to your existing processRefund method
                    // This updates BOOKING to 'Declined' and PAYMENT to 'Refunded'
                    processRefund(bookingId, "Declined");
                }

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

    public boolean processRefund(String bookingId, String finalStatus) {
        String sqlB = "UPDATE BOOKING SET status = ? WHERE booking_ID = ?";
        String sqlP = "UPDATE PAYMENT SET transaction_status = 'Refunded' WHERE booking_ID = ?"; // Check column name casing
        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psB = conn.prepareStatement(sqlB);
                 PreparedStatement psP = conn.prepareStatement(sqlP)) {
                
                // Update Booking Status
                psB.setString(1, finalStatus);
                psB.setString(2, bookingId);
                psB.executeUpdate();
                
                // Update Payment Status
                psP.setString(1, bookingId); // Matches the WHERE clause in sqlP
                psP.executeUpdate();
                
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

    // --- EXISTING UTILITY METHODS ---

    public boolean updateBookingStatus(String bookingId, String newStatus) { // Changed to boolean
        String sqlUpdateStatus = "UPDATE BOOKING SET status = ? WHERE booking_ID = ?";
        String sqlUpdatePayment = "";

        if ("Completed".equalsIgnoreCase(newStatus)) {
            sqlUpdatePayment = "UPDATE PAYMENT SET transaction_status = 'Paid' WHERE booking_ID = ?";
        } else if ("Cancelled".equalsIgnoreCase(newStatus) || "Declined".equalsIgnoreCase(newStatus)) {
            sqlUpdatePayment = "UPDATE PAYMENT SET transaction_status = 'Refunded' WHERE booking_ID = ?";
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);
            
            // 1. Update Booking Status
            try (PreparedStatement ps = conn.prepareStatement(sqlUpdateStatus)) {
                ps.setString(1, newStatus);
                ps.setString(2, bookingId);
                ps.executeUpdate();
            }

            // 2. Update Transaction Status
            if (!sqlUpdatePayment.isEmpty()) {
                try (PreparedStatement psPay = conn.prepareStatement(sqlUpdatePayment)) {
                    psPay.setString(1, bookingId);
                    psPay.executeUpdate();
                }
            }
            
            conn.commit();
            return true; // SUCCESS!
        } catch (SQLException e) {
            e.printStackTrace();
            // If it fails, you might want to call conn.rollback() here
            return false; // FAILURE!
        }
    }
    // 1. UPDATE THIS: To support ActivityServlet
    public List<Booking> getBookingsByStatus(String customerId, List<String> statuses) {
        List<Booking> list = new ArrayList<>();
        StringBuilder placeholders = new StringBuilder();
        for (int i = 0; i < statuses.size(); i++) {
            placeholders.append("?");
            if (i < statuses.size() - 1) placeholders.append(",");
        }

        // Changed: JOIN USER u instead of CUSTOMER c
        String sql = "SELECT b.booking_ID, b.service_ID, b.status, b.booking_date, b.start_hour, b.finish_hour, " +
                "b.worker_ID, b.customer_ID, s.service_name " + // Explicitly naming worker_ID
                "FROM BOOKING b " +
                "LEFT JOIN SERVICE s ON b.service_ID = s.service_ID " +
                "JOIN USER u ON b.customer_ID = u.user_ID " + 
                "WHERE b.customer_ID = ? AND b.status IN (" + placeholders.toString() + ") " +
                "ORDER BY b.booking_date DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, customerId);
            for (int i = 0; i < statuses.size(); i++) pstmt.setString(i + 2, statuses.get(i));
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Booking b = new Booking();
                b.setBookingId(rs.getString("booking_ID"));
                b.setStatus(rs.getString("status"));
                b.setServiceName(rs.getString("service_name"));
                b.setWorkerId(rs.getString("worker_ID"));
                b.setServiceId(rs.getString("service_ID"));
                b.setBookingDate(rs.getTimestamp("booking_date"));
                b.setStartHour(rs.getTimestamp("start_hour"));
                b.setFinishHour(rs.getTimestamp("finish_hour"));
                
                list.add(b);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }

    // 2. UPDATE THIS: To support viewDetails action
    public Booking getBookingById(String bookingId) {
        Booking b = null;
        // Ensure we JOIN with the SERVICE table to get the name
        String sql = "SELECT b.*, s.service_name, s.fixed_rate " +
                     "FROM BOOKING b " +
                     "LEFT JOIN SERVICE s ON b.service_ID = s.service_ID " + 
                     "WHERE b.booking_ID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, bookingId);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                b = new Booking();
                b.setBookingId(rs.getString("booking_ID"));
                
                // THIS IS THE LINE THAT FIXES YOUR NULL:
                b.setServiceName(rs.getString("service_name")); 
                
                b.setStatus(rs.getString("status"));
                b.setBookingDate(rs.getTimestamp("booking_date"));
                b.setStartHour(rs.getTimestamp("start_hour"));
                b.setFinishHour(rs.getTimestamp("finish_hour"));
                
                // Also populate the internal Service object just in case
                lumenaModel.Service s = new lumenaModel.Service();
                s.setServiceName(rs.getString("service_name"));
                s.setFixedRate(rs.getBigDecimal("fixed_rate") != null ? rs.getBigDecimal("fixed_rate") : java.math.BigDecimal.ZERO);
                b.setService(s);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return b;
    }
    
    /**
     * Fetches all bookings to help EJB calculate the next sequential ID
     */
    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT booking_ID FROM BOOKING"; // We only need the ID for generation
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                Booking b = new Booking();
                b.setBookingId(rs.getString("booking_ID"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Checks for overlapping time slots for a specific service on a specific date
     */
    public List<Booking> checkAvailability(String serviceId, java.util.Date bookingDate) {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT * FROM BOOKING WHERE service_ID = ? AND booking_date = ? AND status != 'Cancelled'";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, serviceId);
            
            // Convert java.util.Date to java.sql.Date for the query
            if (bookingDate != null) {
                pstmt.setDate(2, new java.sql.Date(bookingDate.getTime()));
            } else {
                pstmt.setNull(2, java.sql.Types.DATE);
            }

            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Booking b = new Booking();
                b.setStartHour(rs.getTimestamp("start_hour"));
                b.setFinishHour(rs.getTimestamp("finish_hour"));
                b.setStatus(rs.getString("status"));
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    // 3. UPDATE THIS: To fix Worker Performance
    public List<Booking> getWorkerPerformanceHistory(String workerId) {
        // Added JOIN CUSTOMER c to get first_name and last_name
        // Added u.address to the SELECT list
        String sql = "SELECT b.*, s.service_type, s.service_name, s.fixed_rate, " +
                     "c.first_name, c.last_name, u.address, r.rating_value " +
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " + // Names are here
                     "JOIN USER u ON b.customer_ID = u.user_ID " +        // Address is here
                     "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " +
                     "WHERE b.worker_ID = ? AND b.status IN ('Completed', 'Cancelled') " +
                     "ORDER BY b.booking_date DESC";
        
        return executeBookingQuery(sql, workerId); 
    }

    public List<Booking> getWorkerSchedule(String workerId) {
        // Note the spaces at the end of each line " " 
        String sql = "SELECT b.*, s.service_name, s.service_type, s.fixed_rate, " +
                     "c.first_name, c.last_name, u.address, r.rating_value " + // Added u.address
                     "FROM BOOKING b " +
                     "LEFT JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "LEFT JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "LEFT JOIN USER u ON b.customer_ID = u.user_ID " + // Join User for address
                     "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " + 
                     "WHERE b.worker_ID = ? " + 
                     "AND b.status IN ('Accepted', 'En Route', 'On Site', 'Completed', 'Cancelled') " + 
                     "ORDER BY b.booking_date ASC, b.start_hour ASC";
        
        
        return executeBookingQuery(sql, workerId.trim());
    }
    
    private List<Booking> executeBookingQuery(String sql, String... params) {
        List<Booking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            if (params != null) {
                for (int i = 0; i < params.length; i++) {
                    ps.setString(i + 1, params[i]);
                }
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    
                    // ... (Existing mapping for ID, Date, Status, etc.) ...
                    b.setBookingId(rs.getString("booking_ID"));
                    b.setStatus(rs.getString("status"));
                    b.setServiceName(rs.getString("service_name"));
                    try {
                        // Attempt to get the rate
                        b.setFixedRate(rs.getDouble("fixed_rate"));
                    } catch (SQLException e) {
                        // If it's not in the SQL (like on the Feedback page), just set to 0 and move on
                        b.setFixedRate(0.0);
                    }
                    b.setCustomerFirstName(rs.getString("first_name"));
                    b.setCustomerLastName(rs.getString("last_name"));
                    // 1. Time mapping
                    b.setStartHour(rs.getTimestamp("start_hour")); 
                    b.setFinishHour(rs.getTimestamp("finish_hour"));

                    // 2. Address mapping (Check that the column name in DB is 'address')
                    try {
                        b.setAddress(rs.getString("address"));
                    } catch (SQLException e) {
                        // If the SQL query didn't select 'address', just ignore it!
                        b.setAddress(null); 
                    }
                    
                    try {
                        // Look for review_date first
                        java.sql.Date revDate = rs.getDate("review_date");
                        if (revDate != null) {
                            b.setBookingDate(revDate); 
                        } else {
                            // Fallback to booking_date if no review date exists
                            b.setBookingDate(rs.getTimestamp("booking_date"));
                        }
                    } catch (SQLException e) {
                        // If 'review_date' isn't in the SQL (like on the Dashboard), use booking_date
                        try {
                            b.setBookingDate(rs.getTimestamp("booking_date"));
                        } catch (SQLException e2) {
                            b.setBookingDate(null);
                        }
                    }

                    // --- ADD THESE LINES HERE ---
                    try {
                        // This bridges the DB column to your Java Model
                        String comment = rs.getString("rating_comment");
                        b.setRatingComment(comment);
                    } catch (SQLException e) {
                        // Prevents crash if the column isn't in a specific SQL query
                        b.setRatingComment(""); 
                    }
                    // ----------------------------

                    // Handle Rating Value
                    double rVal = rs.getDouble("rating_value"); 
                    if (rs.wasNull()) {
                        b.setRating(0.0);
                    } else {
                        b.setRating(rVal);
                    }
                    
                    list.add(b);
                }
            }
        } catch (SQLException e) { 
            System.err.println("SQL Execution Error in BookingDAO: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }
    	
    public boolean cancelAndRefund(String bookingId) {
        // We reuse processRefund and pass "Cancelled" as the final status
        return processRefund(bookingId, "Cancelled");
    }
    
    public void cleanupExpiredBookings() {
        // We join BOOKING with PAYMENT to update both tables at once
        String sql = "UPDATE BOOKING b " +
                     "INNER JOIN PAYMENT p ON b.booking_ID = p.booking_id " +
                     "SET b.status = 'Declined', " +
                     "    p.transaction_status = 'Refunded' " +
                     "WHERE b.status = 'Pending' " +
                     "AND b.booking_date < CURDATE()";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            int rowsAffected = ps.executeUpdate();
            if (rowsAffected > 0) {
                // rowsAffected in an UPDATE JOIN counts changes across both tables
                System.out.println("LUMENA SYSTEM: Cleaned up and refunded " + rowsAffected + " records.");
            }
        } catch (SQLException e) {
            System.err.println("Cleanup Error: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    public List<Booking> getAvailablePendingBookings() {
        List<Booking> list = new ArrayList<>();
        // We pull 'fixed_rate' from the SERVICE table via the JOIN
        String sql = "SELECT b.*, s.service_name, s.fixed_rate, c.first_name, c.last_name, u.address AS location " +
                "FROM BOOKING b " +
                "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                "JOIN USER u ON c.customer_ID = u.user_ID " + // Join USER to get the address
                "WHERE b.status = 'Pending' " +
                "AND b.worker_ID IS NULL " +
                "AND b.booking_date >= CURDATE() " + 
                "ORDER BY b.booking_date ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Booking b = new Booking();
                b.setBookingId(rs.getString("booking_ID"));
                b.setServiceId(rs.getString("service_ID"));
                b.setCustomerId(rs.getString("customer_ID"));
                b.setBookingDate(rs.getTimestamp("booking_date"));
                b.setStartHour(rs.getTimestamp("start_hour"));
                b.setFinishHour(rs.getTimestamp("finish_hour"));
                b.setStatus(rs.getString("status"));
                b.setAddress(rs.getString("location")); 
                
                // MAP PRICE FROM THE JOINED TABLE
                b.setPrice(rs.getDouble("fixed_rate")); 
                
                b.setServiceName(rs.getString("service_name"));
                b.setCustomerFirstName(rs.getString("first_name"));
                b.setCustomerLastName(rs.getString("last_name"));
                
                list.add(b);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    public List<Booking> getServiceFeedback(String workerId, String serviceName) {
        String sql = "SELECT b.*, s.service_name, c.first_name, c.last_name, " +
                     "r.rating_value, r.rating_comment, r.review_date " + // Corrected name
                     "FROM BOOKING b " +
                     "JOIN SERVICE s ON b.service_ID = s.service_ID " +
                     "JOIN CUSTOMER c ON b.customer_ID = c.customer_ID " +
                     "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID " +
                     "WHERE b.worker_ID = ? AND UPPER(TRIM(s.service_name)) = UPPER(TRIM(?)) " +
                     "ORDER BY r.review_date DESC"; // Corrected name
        
        return executeBookingQuery(sql, workerId, serviceName);
    }
    
    public boolean addRating(String bookingID, int value, String comment) {
        String nextID = "R001";
        String idQuery = "SELECT rating_ID FROM RATING ORDER BY rating_ID DESC LIMIT 1";
        
        // We keep NOW() for the date, assuming if they hit submit, we track the time
        String sql = "INSERT INTO RATING (rating_ID, rating_value, rating_comment, review_date, booking_ID) VALUES (?, ?, ?, NOW(), ?)";
        
        try (Connection conn = DBConnection.getConnection()) {
            // 1. Generate ID (R006 logic)
            try (PreparedStatement psId = conn.prepareStatement(idQuery);
                 ResultSet rs = psId.executeQuery()) {
                if (rs.next()) {
                    String lastID = rs.getString("rating_ID");
                    int numericPart = Integer.parseInt(lastID.substring(1));
                    nextID = String.format("R%03d", numericPart + 1);
                }
            }

            // 2. Insert with Null Handling
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, nextID);
                
                // Handle rating_value: If 0 (no stars picked), set as NULL
                if (value <= 0) {
                    ps.setNull(2, java.sql.Types.INTEGER);
                } else {
                    ps.setInt(2, value);
                }
                
                // Handle rating_comment: If empty, set as NULL
                if (comment == null || comment.trim().isEmpty()) {
                    ps.setNull(3, java.sql.Types.VARCHAR);
                } else {
                    ps.setString(3, comment);
                }
                
                ps.setString(4, bookingID);
                
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean isRated(String bookingID) {
        String sql = "SELECT 1 FROM RATING WHERE booking_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next(); // Returns true if a rating exists
            }
        } catch (SQLException e) {
            return false;
        }
    }
    
    public int getRatingValue(String bookingID) {
        String sql = "SELECT rating_value FROM RATING WHERE booking_ID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    // If the value was NULL in DB, rs.getInt returns 0
                    return rs.getInt("rating_value");
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return -1; // -1 means no rating found
    }
}