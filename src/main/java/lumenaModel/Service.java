package lumenaModel;

import java.io.Serializable; // 1. Added for Session stability
import java.math.BigDecimal;

public class Service implements Serializable { // Implement Serializable
    private static final long serialVersionUID = 1L; // Recommended version ID

    private String serviceID;
    private String serviceType;
    private String serviceName;
    private BigDecimal fixedRate;
    private String priceUnit;
    private BigDecimal commissionRate;
    private String companyID;
    private double avgRating;
    private int totalReviews;
    
    // 2. Added: Link to the Company object
    // This makes it easy to do service.getCompany().getCompanyName()
    private Company company; 

    // Default Constructor (Keep this! Frameworks need it)
    public Service() {}

    // Constructor with all fields
    public Service(String serviceID, String serviceType, String serviceName, BigDecimal fixedRate, String priceUnit, BigDecimal commissionRate, String companyID) {
        this.serviceID = serviceID;
        this.serviceType = serviceType;
        this.serviceName = serviceName;
        this.fixedRate = fixedRate;
        this.priceUnit = priceUnit;
        this.commissionRate = commissionRate;
        this.companyID = companyID;
    }

    // --- Getters and Setters ---
    
    public String getServiceID() { return serviceID; }
    public void setServiceID(String serviceID) { this.serviceID = serviceID; }

    public String getServiceType() { return serviceType; }
    public void setServiceType(String serviceType) { this.serviceType = serviceType; }

    public String getServiceName() { return serviceName; }
    public void setServiceName(String serviceName) { this.serviceName = serviceName; }

    public BigDecimal getFixedRate() { return fixedRate; }
    public void setFixedRate(BigDecimal fixedRate) { this.fixedRate = fixedRate; }

    public String getPriceUnit() { return priceUnit; }
    public void setPriceUnit(String priceUnit) { this.priceUnit = priceUnit; }

    public BigDecimal getCommissionRate() { return commissionRate; }
    public void setCommissionRate(BigDecimal commissionRate) { this.commissionRate = commissionRate; }

    public String getCompanyID() { return companyID; }
    public void setCompanyID(String companyID) { this.companyID = companyID; }

    public Company getCompany() { return company; }
    public void setCompany(Company company) { this.company = company; }
    
    public double getAvgRating() { return avgRating; }
    public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

    public int getTotalReviews() { return totalReviews; }
    public void setTotalReviews(int totalReviews) { this.totalReviews = totalReviews; }

    @Override
    public String toString() {
        return "Service [ID=" + serviceID + ", Name=" + serviceName + ", Type=" + serviceType + "]";
    }
}