package lumenaModel;

import java.io.Serializable;
import java.util.Date;

public class Booking implements Serializable {
    private static final long serialVersionUID = 1L;
    
    private String bookingId;
    private String description;
    private String status;
    private Date startHour;
    private Date finishHour;
    private Date bookingDate;
    private String customerId;
    private String workerId; 
    private String serviceId;
    private String serviceName;
    private String serviceType;
    private Service service;
    private double price;
    private double fixedRate;
 // Fields joined from CUSTOMER table
    private String customerFirstName;
    private String customerLastName;
    private String address;
    
    // Fields joined from WORKER table (if needed)
    private String workerFirstName;
    private String workerLastName;
    
    // Fields joined from RATING and PAYMENT tables
    private double rating;
    private String ratingComment;
    private String transactionStatus;
    private double totalAmount;

    public Booking() {}

    // Getters and Setters
    public String getBookingId() { return bookingId; }
    public void setBookingId(String bookingId) { this.bookingId = bookingId; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public Date getStartHour() { return startHour; }
    public void setStartHour(Date startHour) { this.startHour = startHour; }
    
    public Date getFinishHour() { return finishHour; }
    public void setFinishHour(Date finishHour) { this.finishHour = finishHour; }
    
    public Date getBookingDate() { return bookingDate; }
    public void setBookingDate(Date bookingDate) { this.bookingDate = bookingDate; }
    
    public String getCustomerId() { return customerId; }
    public void setCustomerId(String customerId) { this.customerId = customerId; }
    
    public String getWorkerId() { return workerId; }
    public void setWorkerId(String workerId) { this.workerId = workerId; }
    
    public String getServiceId() { return serviceId; }
    public void setServiceId(String serviceId) { this.serviceId = serviceId; }
    
    public String getServiceName() {return serviceName; }
    public void setServiceName(String serviceName) { this.serviceName = serviceName; }
    
    public String getServiceType() {return serviceType; }
    public void setServiceType(String serviceType) { this.serviceType = serviceType; }
    
    public Service getService() { return service; }
    public void setService(Service service) { this.service = service; }
    
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    
    public double getFixedRate() { return fixedRate; }
    public void setFixedRate(double fixedRate) { this.fixedRate = fixedRate; }
    
    public String getCustomerFirstName() { return customerFirstName; }
    public void setCustomerFirstName(String customerFirstName) { this.customerFirstName = customerFirstName; }

    public String getCustomerLastName() { return customerLastName; }
    public void setCustomerLastName(String customerLastName) { this.customerLastName = customerLastName; }

    public String getWorkerFirstName() { return workerFirstName; }
    public void setWorkerFirstName(String workerFirstName) { this.workerFirstName = workerFirstName; }

    public String getWorkerLastName() { return workerLastName; }
    public void setWorkerLastName(String workerLastName) { this.workerLastName = workerLastName; }

    public double getRating() { return rating; }
    public void setRating(double rating) { this.rating = rating; }

    public String getRatingComment() { return ratingComment; }
    public void setRatingComment(String ratingComment) { this.ratingComment = ratingComment; }

    public String getTransactionStatus() { return transactionStatus; }
    public void setTransactionStatus(String transactionStatus) { this.transactionStatus = transactionStatus; }

    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

}