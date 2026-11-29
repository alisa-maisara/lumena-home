package lumenaDAO;

import lumenaModel.Company;
import lumenaDB.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CompanyDAO {

    // --- SQL Statements Updated with ssm_path and license_path ---
    private static final String INSERT_COMPANY_SQL = 
        "INSERT INTO COMPANY (company_ID, company_name, company_logo, company_phone_num, " +
        "ssm_path, license_path, company_registration_ID, activation_status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String SELECT_COMPANY_BY_ID = 
        "SELECT * FROM COMPANY WHERE company_ID = ?";

    private static final String SELECT_ALL_COMPANIES = 
        "SELECT * FROM COMPANY ORDER BY company_name";

    private static final String UPDATE_COMPANY_SQL = 
        "UPDATE COMPANY SET company_name=?, company_logo=?, company_phone_num=?, " +
        "ssm_path=?, license_path=?, company_registration_ID=?, activation_status=? WHERE company_ID=?";

    // --- Mapping database columns to the Company JavaBean ---
    private Company mapRowToCompany(ResultSet rs) throws SQLException {
        Company company = new Company();
        company.setCompanyID(rs.getString("company_ID"));
        company.setCompanyName(rs.getString("company_name"));
        company.setCompanyLogo(rs.getString("company_logo"));
        company.setCompanyPhoneNum(rs.getString("company_phone_num"));
        // --- NEW FIELDS ---
        // Ensure your Company.java model has these fields and getters/setters!
        company.setSsmPath(rs.getString("ssm_path"));
        company.setLicensePath(rs.getString("license_path"));
        
        company.setCompanyRegistrationID(rs.getString("company_registration_ID"));
        company.setActivationStatus(rs.getBoolean("activation_status"));
        
 
        return company;
    }

    // --- C: Create ---
    public boolean insertCompany(Company company) {
        boolean rowInserted = false;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(INSERT_COMPANY_SQL)) {

            ps.setString(1, company.getCompanyID());
            ps.setString(2, company.getCompanyName());
            ps.setString(3, company.getCompanyLogo());
            ps.setString(4, company.getCompanyPhoneNum());
            ps.setString(4, company.getSsmPath());     // New Column
            ps.setString(5, company.getLicensePath());
            ps.setString(6, company.getCompanyRegistrationID());
            ps.setBoolean(7, company.isActivationStatus()); 

            rowInserted = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rowInserted;
    }

    // --- R: Read All ---
    public List<Company> getAllCompanies() {
        List<Company> companies = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SELECT_ALL_COMPANIES);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                companies.add(mapRowToCompany(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return companies;
    }

    // --- U: Update ---
    public boolean updateCompany(Company company) {
        boolean rowUpdated = false;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(UPDATE_COMPANY_SQL)) {
            
            ps.setString(1, company.getCompanyName());
            ps.setString(2, company.getCompanyLogo());
            ps.setString(3, company.getCompanyPhoneNum());
            ps.setString(4, company.getSsmPath());     // New Column
            ps.setString(5, company.getLicensePath());
            ps.setString(6, company.getCompanyRegistrationID());
            ps.setBoolean(7, company.isActivationStatus()); 
            ps.setString(8, company.getCompanyID());   // WHERE clause

            rowUpdated = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rowUpdated;
    }
    public Company getCompanyByID(String companyID) {
        Company company = null;
        String sql = "SELECT * FROM COMPANY WHERE company_ID = ?";
        
        try (Connection conn = lumenaDB.DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, companyID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    company = new Company();
                    company.setCompanyID(rs.getString("company_ID"));
                    company.setCompanyName(rs.getString("company_name"));
                    company.setCompanyLogo(rs.getString("company_logo"));
                    company.setCompanyPhoneNum(rs.getString("company_phone_num"));
                    company.setCompanyRegistrationID(rs.getString("company_registration_ID"));
                    company.setActivationStatus(rs.getBoolean("activation_status"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return company;
    }
}