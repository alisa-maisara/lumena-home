package lumenaModel;

import java.io.Serializable;
import java.util.Date;

/**
 * Merged Worker model incorporating user inheritance and full data fields.
 */
public class worker extends user implements Serializable {
    private static final long serialVersionUID = 1L;
    
    private Long workerId;
    private String firstName;
    private String lastName;
    private String roleTitle;  // Matches DB column
    private String serviceArea;
    private Boolean isActive;
    private Date dateJoined;
    private String userId; // Foreign Key link to the user table

    // --- Constructors ---

    public worker() {
        super();
        this.isActive = false;
        this.dateJoined = new Date();
    }

    public worker(Long workerId, String firstName, String lastName, String roleTitle, 
                  String serviceArea, Boolean isActive, Date dateJoined, String userId) {
        super();
        this.workerId = workerId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.roleTitle = roleTitle;
        this.serviceArea = serviceArea;
        this.isActive = isActive;
        this.dateJoined = dateJoined;
        this.userId = userId;
    }

    // --- Getters and Setters ---

    public Long getWorkerId() { return workerId; }
    public void setWorkerId(Long workerId) { this.workerId = workerId; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getRoleTitle() { return roleTitle; }
    public void setRoleTitle(String roleTitle) { this.roleTitle = roleTitle; }
    
    // For backward compatibility with older code using jobTitle
    public String getJobTitle() { return roleTitle; }
    public void setJobTitle(String jobTitle) { this.roleTitle = jobTitle; }

    public String getServiceArea() { return serviceArea; }
    public void setServiceArea(String serviceArea) { this.serviceArea = serviceArea; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }

    public Date getDateJoined() { return dateJoined; }
    public void setDateJoined(Date dateJoined) { this.dateJoined = dateJoined; }

    public String getUserId() { return this.userId; }
    public void setUserId(String userId) { this.userId = userId; }

    // --- Utility Methods ---

    @Override
    public String toString() {
        return "Worker [workerId=" + workerId + ", firstName=" + firstName + ", lastName=" + lastName 
                + ", roleTitle=" + roleTitle + ", serviceArea=" + serviceArea + ", isActive=" + isActive 
                + ", dateJoined=" + dateJoined + ", userId=" + userId + "]";
    }
}