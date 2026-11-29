package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import lumenaDAO.BookingDAO;
import lumenaDB.DBConnection;
import lumenaModel.Booking;
import lumenaModel.customer;

@WebServlet("/ActivityServlet")
public class ActivityServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private BookingDAO bookingDAO = new BookingDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        lumenaModel.user baseUser = (lumenaModel.user) session.getAttribute("user");

        if (baseUser == null) {
            response.sendRedirect("custAuth.jsp?tab=login");
            return;
        }

        String action = request.getParameter("action");
        String customerId = baseUser.getUserId();

        if ("history".equalsIgnoreCase(action)) {
            List<String> historyStatuses = Arrays.asList("Completed", "Cancelled", "Canceled", "Declined");
            List<Booking> historyList = bookingDAO.getBookingsByStatus(customerId, historyStatuses);
            request.setAttribute("bookingList", historyList);
            request.getRequestDispatcher("activityHistory.jsp").forward(request, response);

        } else if ("viewDetails".equalsIgnoreCase(action)) {
            String bookingId = request.getParameter("bookingID");
            Booking booking = bookingDAO.getBookingById(bookingId);
            request.setAttribute("booking", booking);

            List<String> closedStatuses = Arrays.asList("Completed", "Cancelled", "Declined");
            if (booking != null && closedStatuses.contains(booking.getStatus())) {
                request.getRequestDispatcher("viewHistoryDetails.jsp").forward(request, response);
            } else {
                request.getRequestDispatcher("viewBookingDetails.jsp").forward(request, response);
            }

        } else if ("viewReceipt".equalsIgnoreCase(action)) {
            String bookingId = request.getParameter("bookingID");
            String source = request.getParameter("source");
            
            // 1. ALWAYS get the fresh booking from DB first
            Booking selectedBooking = bookingDAO.getBookingById(bookingId);
            
            // 2. Look for the group
            List<Booking> sessionGroup = (List<Booking>) session.getAttribute("lastPaidBookings");

            // 3. LOGIC CHANGE: 
            // Only show the group if we are NOT coming from 'current' or 'history' lists
            if (sessionGroup != null && source == null) { 
                // We refresh the group names here
                List<Booking> refreshedGroup = new ArrayList<>();
                for(Booking b : sessionGroup) {
                    refreshedGroup.add(bookingDAO.getBookingById(b.getBookingId()));
                }
                request.setAttribute("receiptGroup", refreshedGroup);
            } else {
                // This handles the "Cancelled" item correctly by forcing individual view
                request.setAttribute("receiptBooking", selectedBooking);
                // Clean up the session so it doesn't haunt other pages
                session.removeAttribute("lastPaidBookings");
            }

            request.getRequestDispatcher("historyReceipt.jsp").forward(request, response);
        } else {
            // --- RESTORE THIS PART: Handles 'current' and default view ---
            List<String> currentStatuses = Arrays.asList("Pending", "Accepted", "En Route", "On Site");
            List<Booking> currentList = bookingDAO.getBookingsByStatus(customerId, currentStatuses);
            
            // This attribute name MUST match what activityCurrent.jsp looks for
            request.setAttribute("bookingList", currentList);
            
            request.getRequestDispatcher("activityCurrent.jsp").forward(request, response);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("cancelBooking".equals(action)) {
            String bID = request.getParameter("bookingID");
            
            // 1. Update Booking Status to 'Cancelled by Customer'
            // 2. Logic to update PAYMENT table status to 'Refunded'
            boolean success = bookingDAO.cancelAndRefund(bID); 
            
            if (success) {
                // Redirect to history with a success message
                response.sendRedirect("ActivityServlet?action=history&status=refunded");
            } else {
                response.sendRedirect("error.jsp?msg=Cancellation failed");
            }
        }
        
        if ("submitRating".equals(action)) {
            String bID = request.getParameter("bookingID");
            String ratingStr = request.getParameter("rating");
            String comment = request.getParameter("comment");

            // Check if there is actually something to save (either a star OR a comment)
            boolean hasRating = (ratingStr != null && !ratingStr.isEmpty());
            boolean hasComment = (comment != null && !comment.trim().isEmpty());

            if (bID != null && (hasRating || hasComment)) {
                // If they skipped stars, we pass 0 to the DAO (which handles the NULL conversion)
                int ratingValue = hasRating ? Integer.parseInt(ratingStr) : 0;
                
                boolean success = bookingDAO.addRating(bID, ratingValue, comment);

                if (success) {
                    response.sendRedirect("ActivityServlet?action=history&rated=true");
                } else {
                    response.sendRedirect("error.jsp?msg=Rating failed");
                }
            } else {
                // If the user submitted a completely blank form, just take them back to history
                response.sendRedirect("ActivityServlet?action=history");
            }
        }
    }
}