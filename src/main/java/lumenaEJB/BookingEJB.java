package lumenaEJB;

import lumenaModel.Booking;
import lumenaDAO.BookingDAO;
import java.util.List;

public class BookingEJB {
    
    private final BookingDAO bookingDAO = new BookingDAO();
    
    public boolean createBooking(Booking booking) {
        // 1. Generate the next sequential ID
        if (booking.getBookingId() == null || booking.getBookingId().isEmpty()) {
            booking.setBookingId(generateNextBookingId());
        }

        // 2. Default status
        if (booking.getStatus() == null) {
            booking.setStatus("Pending");
        }

        // 3. Conflict Detection
        List<Booking> existing = bookingDAO.checkAvailability(
            booking.getServiceId(), 
            booking.getBookingDate()
        );
        
        for (Booking eb : existing) {
            if (hasTimeConflict(booking, eb)) {
                return false; 
            }
        }
        
        return bookingDAO.createBooking(booking);
    }
    
    public boolean updateStatus(String bookingId, String status) {
        return bookingDAO.updateBookingStatus(bookingId, status);
    }
    /**
     * Logic to generate the next ID (e.g., if max is B015, next is B016)
     */
    private String generateNextBookingId() {
        List<Booking> all = bookingDAO.getAllBookings();
        int maxId = 20; // Set this to 15 so the first generated ID (maxId + 1) is 16
        
        for (Booking b : all) {
            try {
                int currentIdNum = Integer.parseInt(b.getBookingId().substring(1));
                if (currentIdNum > maxId) {
                    maxId = currentIdNum;
                }
            } catch (Exception e) {}
        }
        return String.format("B%03d", maxId + 1); // Returns B016 if table is empty
    }

    private boolean hasTimeConflict(Booking newB, Booking existB) {
        return newB.getStartHour().before(existB.getFinishHour()) &&
               newB.getFinishHour().after(existB.getStartHour());
    }

    public List<Booking> getAllBookings() {
        return bookingDAO.getAllBookings();
    }
}