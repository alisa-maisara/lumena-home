package lumenaDAO;

import lumenaModel.Service;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
// 1. REMOVED: jakarta.annotation.Resource and javax.sql.DataSource imports

public class ServiceDAO {

	private Connection getConnection() throws SQLException {
	    try {
	        // Force the driver to load
	        Class.forName("com.mysql.jdbc.Driver"); 
	        // Replace with your actual database name, username, and password
	        return DriverManager.getConnection("jdbc:mysql://localhost:3306/lumena?useSSL=false&allowPublicKeyRetrieval=true", "YOUR_DB_USER", "YOUR_DB_PASSWORD");
	    } catch (ClassNotFoundException e) {
	        throw new SQLException(e);
	    }
	}

    // 4. ADDED: Dynamic Search Logic for your Landing Page
    public List<String> getUniqueServiceTypes() {
        List<String> types = new ArrayList<>();
        String sql = "SELECT DISTINCT service_type FROM SERVICE ORDER BY service_type ASC";
        
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                types.add(rs.getString("service_type"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return types;
    }

    private Service mapRowToService(ResultSet rs) throws SQLException {
        return new Service(
            rs.getString("service_ID"),
            rs.getString("service_type"),
            rs.getString("service_name"),
            rs.getBigDecimal("fixed_rate"),
            rs.getString("price_unit"),
            rs.getBigDecimal("commission_rate"),
            rs.getString("company_ID")
        );
    }

    // --- CRUD Operations (Rest of your original code) ---

    public void create(Service service) {
        String sql = "INSERT INTO SERVICE (service_ID, service_type, service_name, fixed_rate, price_unit, commission_rate, company_ID) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, service.getServiceID());
            stmt.setString(2, service.getServiceType());
            stmt.setString(3, service.getServiceName());
            stmt.setBigDecimal(4, service.getFixedRate());
            stmt.setString(5, service.getPriceUnit());
            stmt.setBigDecimal(6, service.getCommissionRate());
            stmt.setString(7, service.getCompanyID());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error creating service.", e); 
        }
    }

    public Service read(String serviceID) {
        String sql = "SELECT * FROM SERVICE WHERE service_ID = ?";
        Service service = null;
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, serviceID);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    service = mapRowToService(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error reading service.", e); 
        }
        return service;
    }
    
    public List<Service> readAll() {
        String sql = "SELECT * FROM SERVICE";
        List<Service> services = new ArrayList<>();
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                services.add(mapRowToService(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error reading all services.", e); 
        }
        return services;
    }
    
    public void update(Service service) {
        String sql = "UPDATE SERVICE SET service_type=?, service_name=?, fixed_rate=?, price_unit=?, commission_rate=?, company_ID=? WHERE service_ID=?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, service.getServiceType());
            stmt.setString(2, service.getServiceName());
            stmt.setBigDecimal(3, service.getFixedRate());
            stmt.setString(4, service.getPriceUnit());
            stmt.setBigDecimal(5, service.getCommissionRate());
            stmt.setString(6, service.getCompanyID());
            stmt.setString(7, service.getServiceID());
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error updating service.", e);
        }
    }

    public void delete(String serviceID) {
        String sql = "DELETE FROM SERVICE WHERE service_ID = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, serviceID);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("Error deleting service.", e);
        }
    }
    
 // Method for searching only by location (Search Bar)
    public List<Service> getServicesByLocation(String location) {
        List<Service> services = new ArrayList<>();
        String sql;
        boolean isLocationEmpty = (location == null || location.trim().isEmpty());

        if (isLocationEmpty) {
            // If no location, show ALL services regardless of worker availability
            sql = "SELECT * FROM SERVICE";
        } else {
            // If location exists, filter by worker area
            sql = "SELECT DISTINCT s.* FROM SERVICE s " +
                  "JOIN WORKERSERVICE ws ON s.service_ID = ws.service_ID " +
                  "JOIN WORKER w ON ws.user_ID = w.worker_ID " +
                  "WHERE w.service_area LIKE ? AND w.is_active = TRUE";
        }

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            if (!isLocationEmpty) {
                stmt.setString(1, "%" + location.trim() + "%");
            }

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    services.add(mapRowToService(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return services;
    }

    public List<Service> getServicesByLocationAndCategory(String location, String category) {
        List<Service> services = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT DISTINCT s.* FROM SERVICE s ");
        
        boolean hasLocation = (location != null && !location.trim().isEmpty());
        boolean hasCategory = (category != null && !category.trim().isEmpty());

        if (hasLocation) {
            sql.append("JOIN WORKERSERVICE ws ON s.service_ID = ws.service_ID ");
            sql.append("JOIN WORKER w ON ws.user_ID = w.worker_ID ");
            sql.append("WHERE w.service_area LIKE ? AND w.is_active = TRUE ");
            if (hasCategory) sql.append("AND s.service_type = ?");
        } else if (hasCategory) {
            sql.append("WHERE s.service_type = ?");
        }

        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            
            int paramIdx = 1;
            if (hasLocation) {
                stmt.setString(paramIdx++, "%" + location.trim() + "%");
            }
            if (hasCategory) {
                stmt.setString(paramIdx++, category);
            }

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    services.add(mapRowToService(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return services;
    }
    
 // Method to get average rating for a specific service
    public double getAverageRating(String serviceID) {
        String sql = "SELECT AVG(r.rating_value) as avg_rating " +
                     "FROM RATING r " +
                     "JOIN BOOKING b ON r.booking_ID = b.booking_ID " +
                     "WHERE b.service_ID = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, serviceID);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("avg_rating");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Method to count total reviews
    public int getReviewCount(String serviceID) {
        String sql = "SELECT COUNT(*) as total FROM RATING r " +
                     "JOIN BOOKING b ON r.booking_ID = b.booking_ID " +
                     "WHERE b.service_ID = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, serviceID);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt("total");
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }
    
    // Special method for Pricing Page to show Company Names
    public List<Service> readAllWithCompany() {
        String sql = "SELECT s.*, c.company_name FROM SERVICE s " +
                     "JOIN COMPANY c ON s.company_ID = c.company_ID";
        List<Service> services = new ArrayList<>();
        
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                // Use your existing mapper for the Service fields
                Service s = mapRowToService(rs);
                
                // Create a Company object and set the name from the JOIN
                lumenaModel.Company comp = new lumenaModel.Company();
                comp.setCompanyID(rs.getString("company_ID"));
                comp.setCompanyName(rs.getString("company_name"));
                
                // Link it to the service
                s.setCompany(comp);
                
                services.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return services;
    }
    
 // Add to lumenaDAO.ServiceDAO
    public List<Service> getDetailedServices(String type, String location) {
        List<Service> services = new ArrayList<>();
        // The same SQL logic from your JSP 
        StringBuilder sql = new StringBuilder(
            "SELECT s.*, AVG(CAST(r.rating_value AS FLOAT)) as avg_rating, COUNT(r.rating_ID) as total_reviews " +
            "FROM SERVICE s " +
            "LEFT JOIN BOOKING b ON s.service_ID = b.service_ID " +
            "LEFT JOIN RATING r ON b.booking_ID = r.booking_ID "
        );

        boolean hasLocation = (location != null && !location.isEmpty());
        boolean hasType = (type != null && !type.isEmpty());

        // Joining WORKER table only if location is searched [cite: 6, 7]
        if (hasLocation) {
            sql.append("INNER JOIN WORKERSERVICE ws ON s.service_ID = ws.service_ID ");
            sql.append("INNER JOIN WORKER w ON ws.user_ID = w.worker_ID ");
            sql.append("WHERE w.service_area LIKE ? ");
            if (hasType) sql.append("AND s.service_type = ? ");
        } else if (hasType) {
            sql.append("WHERE s.service_type = ? ");
        }

        sql.append(" GROUP BY s.service_ID, s.service_name, s.fixed_rate, s.service_type, s.price_unit");

        try (Connection conn = getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            
            int paramIndex = 1;
            if (hasLocation) {
                pstmt.setString(paramIndex++, "%" + location.trim() + "%");
                if (hasType) pstmt.setString(paramIndex++, type);
            } else if (hasType) {
                pstmt.setString(paramIndex++, type);
            }

            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                Service s = new Service();
                s.setServiceID(rs.getString("service_ID"));
                s.setServiceName(rs.getString("service_name"));
                s.setFixedRate(rs.getBigDecimal("fixed_rate"));
                s.setServiceType(rs.getString("service_type"));
                s.setPriceUnit(rs.getString("price_unit")); // <--- Ensure this is here
                
                // Add these to ensure the Service object is "Complete"
                s.setCommissionRate(rs.getBigDecimal("commission_rate"));
                s.setCompanyID(rs.getString("company_ID"));
                
                s.setAvgRating(rs.getDouble("avg_rating"));
                s.setTotalReviews(rs.getInt("total_reviews"));
                services.add(s);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return services;
    }
    
    public Service getServiceById(String serviceID) {
        String sql = "SELECT * FROM SERVICE WHERE service_ID = ?";
        Service service = null;
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, serviceID);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    // We use your existing mapper
                    service = mapRowToService(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return service;
    }
}