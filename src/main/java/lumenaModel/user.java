package lumenaModel;
import java.io.Serializable;
import java.sql.Date;

public class user implements Serializable {
    private static final long serialVersionUID = 1L;
    
    private String userId;
    private String email;
    private String password;
    private String address;
    private String phoneNum; // Variable name
    private String nric;
    private Date dob;
    private String profilePicture;
    private String category;
    private String firstName;
    private String lastName;

    public user() {}

    // Getters and Setters
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    
    // CHANGED THIS: removed underscore to match CamelCase standard
    public String getPhoneNum() { return phoneNum; }
    public void setPhoneNum(String phoneNum) { this.phoneNum = phoneNum; }
    
    public String getNric() { return nric; }
    public void setNric(String nric) { this.nric = nric; }
    
    public Date getDob() { return dob; }
    public void setDob(Date dob) { this.dob = dob; }
    
    public String getProfilePicture() { return profilePicture; }
    public void setProfilePicture(String profilePicture) { this.profilePicture = profilePicture; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }
    
    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }
    
}