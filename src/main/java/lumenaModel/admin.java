package lumenaModel;

public class admin extends user {
    private String currentStatus;
    private String paymentToken;
    private double onboardingFee;
    private String companyId;
    private String adminId;

    public String getCurrentStatus() { return currentStatus; }
    public void setCurrentStatus(String s) { this.currentStatus = s; }
    public String getCompanyId() { return companyId; }
    public void setCompanyId(String c) { this.companyId = c; }
    public String getAdminId() { return adminId; }
    public void setAdminId(String adminId) { this.adminId = adminId; }
}
