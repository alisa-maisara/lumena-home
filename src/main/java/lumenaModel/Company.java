package lumenaModel;

import java.io.*;
import java.util.*;
import java.math.*;

public class Company{

    // --- 1. PRIVATE FIELDS (Instance Variables) ---
    private String companyID;
    private String companyName;
    private String companyLogo;
    private String companyPhoneNum;
    private String ssmPath;
    private String licensePath;
    private String companyRegistrationID;
    private boolean activationStatus; // Maps to BOOLEAN in SQL
    private List<Service> services;

    // --- 2. NO-ARGUMENT CONSTRUCTOR (REQUIRED FOR JAVABEAN) ---
    /**
     * Default constructor.
     */
    public Company() {
        // Initialization can be done here if needed, but often left empty.
    }

    // --- 3. FULL CONSTRUCTOR (OPTIONAL, FOR CONVENIENCE) ---
    /**
     * Full constructor for creating a Company object with all data.
     */
    public Company(String companyID, String companyName, String companyLogo, 
                   String companyPhoneNum, String companyRegistrationID, boolean activationStatus) {
        this.companyID = companyID;
        this.companyName = companyName;
        this.companyLogo = companyLogo;
        this.companyPhoneNum = companyPhoneNum;
        this.companyRegistrationID = companyRegistrationID;
        this.activationStatus = activationStatus;
    }


    // --- 4. PUBLIC GETTER AND SETTER METHODS ---

    public String getCompanyID() {
        return companyID;
    }

    public void setCompanyID(String companyID) {
        this.companyID = companyID;
    }

    public String getCompanyName() {
        return companyName;
    }

    public void setCompanyName(String companyName) {
        this.companyName = companyName;
    }

    public String getCompanyLogo() {
        return companyLogo;
    }

    public void setCompanyLogo(String companyLogo) {
        this.companyLogo = companyLogo;
    }

    public String getCompanyPhoneNum() {
        return companyPhoneNum;
    }

    public void setCompanyPhoneNum(String companyPhoneNum) {
        this.companyPhoneNum = companyPhoneNum;
    }
    
    public String getSsmPath() {
    	return ssmPath;
    }
    
    public void setSsmPath(String ssmPath) {
    	this.ssmPath = ssmPath;
    }

    public String getLicensePath() {
    	return licensePath;
    }
    
    public void setLicensePath(String licensePath) {
    	this.licensePath = licensePath;
    }
    public String getCompanyRegistrationID() {
        return companyRegistrationID;
    }

    public void setCompanyRegistrationID(String companyRegistrationID) {
        this.companyRegistrationID = companyRegistrationID;
    }

    /**
     * Getter for boolean field. Standard Java practice often uses 'is' prefix.
     */
    public boolean isActivationStatus() {
        return activationStatus;
    }

    /**
     * Setter for boolean field.
     */
    public void setActivationStatus(boolean activationStatus) {
        this.activationStatus = activationStatus;
    }
    
    public List<Service> getServices() {
        return services;
    }

    public void setServices(List<Service> services) {
        this.services = services;
    }
    
    /**
     * Utility method to calculate the lowest fixed rate among all services offered.
     */
    public BigDecimal getStartingPrice() {
        if (services == null || services.isEmpty()) {
            return BigDecimal.ZERO;
        }
        
        BigDecimal minPrice = null;
        for (Service service : services) {
            if (service.getFixedRate() != null) {
                if (minPrice == null || service.getFixedRate().compareTo(minPrice) < 0) {
                    minPrice = service.getFixedRate();
                }
            }
        }
        return minPrice != null ? minPrice : BigDecimal.ZERO;
    }
    
    // --- OPTIONAL: toString() method for easy debugging ---
    public String toString() {
        return "Company{" +
                "companyID='" + companyID + '\'' +
                ", companyName='" + companyName + '\'' +
                ", companyRegistrationID='" + companyRegistrationID + '\'' +
                ", activationStatus=" + activationStatus +
                '}';
    }
}