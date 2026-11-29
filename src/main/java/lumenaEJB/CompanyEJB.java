package lumenaEJB;

import lumenaModel.Company; // <--- Import from your Model Package
import lumenaDAO.CompanyDAO; // <--- Import from your DAO Package
import java.util.List;
import java.util.UUID; 

/**
 * Service Layer class for managing Company business logic.
 * It coordinates data access (using CompanyDAO) and applies business rules.
 */
public class CompanyEJB {

    // Initialize the DAO directly (Simple Java way for a group project)
    private CompanyDAO companyDAO; 

    public CompanyEJB() {
        // Instantiate the DAO, which is responsible for DB interaction
        this.companyDAO = new CompanyDAO();
    }
    
    // --- Business Methods ---

    public boolean registerNewCompany(Company company) {
        // 1. Basic Data Validation (Service Layer Responsibility)
        if (company.getCompanyName() == null || company.getCompanyName().trim().isEmpty() ||
            company.getCompanyRegistrationID() == null || company.getCompanyRegistrationID().trim().isEmpty()) {
            System.err.println("Validation failed: Company Name and Registration ID are required.");
            return false;
        }

        // 2. Generate Company ID 
        if (company.getCompanyID() == null || company.getCompanyID().isEmpty()) {
            String newID = "C" + UUID.randomUUID().toString().substring(0, 7).toUpperCase();
            company.setCompanyID(newID);
        }
        
        // 3. Set defaults
        company.setActivationStatus(true); 

        // 4. Delegate to the DAO for persistence (Data Access Responsibility)
        boolean success = companyDAO.insertCompany(company);
        
        if (success) {
            System.out.println("Company registered successfully with ID: " + company.getCompanyID());
        }
        
        return success;
    }

    public Company getCompanyProfile(String companyID) {
        return companyDAO.getCompanyByID(companyID); 
    }
    
    public List<Company> listAllCompanies() {
        return companyDAO.getAllCompanies();
    }
    
    public boolean updateCompany(Company company) {
        // Business Rule example: Logging an activity
        if (!company.isActivationStatus()) {
             System.out.println("Warning: Updating details for an inactive company.");
        }
        
        return companyDAO.updateCompany(company);
    }
    
    public boolean setCompanyActivationStatus(String companyID, boolean activateStatus) {
        Company company = companyDAO.getCompanyByID(companyID);
        if (company == null) {
            return false;
        }
        company.setActivationStatus(activateStatus);
        return companyDAO.updateCompany(company);
    }
}
