package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.*;
import java.util.ArrayList;
import java.util.List;
import lumenaDAO.ServiceDAO;
import lumenaEJB.BookingEJB;
import lumenaModel.Booking;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private BookingEJB bookingEJB = new BookingEJB();
    private ServiceDAO serviceDAO = new ServiceDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // This ensures that any GET requests (like page refreshes or accidental links) 
        // are processed by your logic in doPost.
        doPost(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        
        // Always retrieve the "cart" list
        List<Booking> bookingList = (List<Booking>) session.getAttribute("bookingList");
        if (bookingList == null) {
            bookingList = new ArrayList<>();
        }

        // --- STEP 1: INITIAL SELECTION ---
        if (action == null || action.isEmpty()) {
            String serviceId = request.getParameter("serviceId");
            if (serviceId != null && !serviceId.isEmpty()) {
                session.setAttribute("selectedServiceId", serviceId);
                response.sendRedirect("schedule.jsp"); 
            } else {
                response.sendRedirect("error.jsp?msg=Invalid service selection");
            }
            return;
        }

        // --- STEP 2: ADD TO LIST (Flexible/Nullable Date & Time) ---
        if ("addSchedule".equals(action) || "addAndSchedule".equals(action)) {
            try {
                String serviceId = request.getParameter("serviceId");
                String sourcePage = request.getParameter("source");
                
                if (serviceId == null || serviceId.isEmpty()) {
                    serviceId = (String) session.getAttribute("selectedServiceId");
                }

                if (serviceId == null) {
                    response.sendRedirect("displayServices.jsp?msg=Session timeout");
                    return;
                }

                int existingIndex = -1;
                for (int i = 0; i < bookingList.size(); i++) {
                    if (bookingList.get(i).getServiceId().equals(serviceId)) {
                        existingIndex = i;
                        break;
                    }
                }

                if (existingIndex == -1) {
                    lumenaModel.Service serviceDetails = serviceDAO.getServiceById(serviceId);
                    
                    if (serviceDetails != null) {
                        Booking b = new Booking();
                        b.setServiceId(serviceId);
                        b.setService(serviceDetails); 

                        // FIX: Check BigDecimal from serviceDetails and convert to double
                        if (serviceDetails.getFixedRate() != null) {
                            b.setPrice(serviceDetails.getFixedRate().doubleValue()); 
                        } else {
                            b.setPrice(0.0); 
                        }

                        bookingList.add(b);
                        session.setAttribute("bookingList", bookingList);
                        existingIndex = bookingList.size() - 1; 
                    } else {
                        response.sendRedirect("error.jsp?msg=Service not found");
                        return;
                    }
                }

                // 3. REDIRECT
                if ("addAndSchedule".equals(action)) {
                    // This button always goes to the scheduling page
                    response.sendRedirect("addSchedule.jsp?autoOpen=" + existingIndex + "&id=" + serviceId);
                } else {
                    // For "Add to List", we check where they came from
                    if (sourcePage != null && !sourcePage.isEmpty()) {
                        // If they came from homeCustomer.jsp, send them back there
                        response.sendRedirect(sourcePage + "?added=true");
                    } else {
                        // Fallback to ServiceServlet if no source is specified
                        response.sendRedirect("ServiceServlet?action=search&added=true");
                    }
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("error.jsp?msg=Error: " + e.getMessage());
            }
            return;
        }

        // --- STEP 3: REMOVE FROM LIST ---
        if ("removeSchedule".equals(action)) {
            String indexStr = request.getParameter("serviceIndex");
            if (indexStr != null) {
                int index = Integer.parseInt(indexStr);
                if (index >= 0 && index < bookingList.size()) {
                    bookingList.remove(index);
                }
            }
            session.setAttribute("bookingList", bookingList);
            response.sendRedirect("addSchedule.jsp");
            return;
        }
        
     // --- STEP 4: UPDATE DATE/TIME (From Modal) ---
        if ("updateDateTime".equals(action)) {
            try {
                int index = Integer.parseInt(request.getParameter("serviceIndex"));
                String rawDate = request.getParameter("rawDate");
                String rawTime = request.getParameter("rawTime");
                String finishTime = request.getParameter("finishTime");

                if (index >= 0 && index < bookingList.size()) {
                    Booking b = bookingList.get(index);
                    
                    java.text.SimpleDateFormat dateParser = new java.text.SimpleDateFormat("yyyy-MM-dd");
                    java.text.SimpleDateFormat timeParser = new java.text.SimpleDateFormat("HH:mm");

                    if (rawDate != null) b.setBookingDate(dateParser.parse(rawDate));
                    if (rawTime != null) b.setStartHour(timeParser.parse(rawTime));
                    
                    // 1. Set the Finish Time first
                    if (finishTime != null && !finishTime.isEmpty()) {
                        b.setFinishHour(timeParser.parse(finishTime));
                    } else if (b.getStartHour() != null) {
                        long finishMillis = b.getStartHour().getTime() + (2 * 60 * 60 * 1000);
                        b.setFinishHour(new java.util.Date(finishMillis));
                    }

                    // --- ADDED PRICING LOGIC START ---
                    if (b.getService() != null) {
                        double baseRate = b.getService().getFixedRate().doubleValue();
                        
                        if ("per hour".equalsIgnoreCase(b.getService().getPriceUnit()) && b.getStartHour() != null && b.getFinishHour() != null) {
                            // Calculate the difference in hours
                            long diffMillis = b.getFinishHour().getTime() - b.getStartHour().getTime();
                            double hours = diffMillis / (1000.0 * 60 * 60);

                            // Ensure minimum 1 hour charge if the duration is too short/invalid
                            if (hours <= 0) hours = 1.0; 
                            
                            b.setPrice(baseRate * hours);
                        } else {
                            // Reset to flat base rate if it's not an hourly service
                            b.setPrice(baseRate);
                        }
                    }
                    // --- ADDED PRICING LOGIC END ---
                    
                    session.setAttribute("bookingList", bookingList);
                }
                response.sendRedirect("addSchedule.jsp");
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("error.jsp?msg=Update Error: " + e.getMessage());
            }
            return;
        }

        // --- STEP 5: CONFIRM & SAVE ALL (Final Checkout) ---
        if ("confirmBooking".equals(action)) {
            if (bookingList.isEmpty()) {
                response.sendRedirect("addSchedule.jsp?msg=Empty");
                return;
            }

            // 1. Validation check for dates/times
            for (Booking b : bookingList) {
                if (b.getBookingDate() == null || b.getStartHour() == null || b.getFinishHour() == null) {
                    response.sendRedirect("addSchedule.jsp?msg=Please set dates and finish times");
                    return;
                }
            }

            // 2. Financial Calculations
            double subtotal = 0.0;

            for (Booking b : bookingList) {
                // Start with the base rate from the service table
                double baseRate = b.getService().getFixedRate().doubleValue();
                double finalItemPrice = baseRate; 

                // 3. Check for Hourly Pricing
                if (b.getService() != null && "per hour".equalsIgnoreCase(b.getService().getPriceUnit())) {
                    long diff = b.getFinishHour().getTime() - b.getStartHour().getTime();
                    double hours = diff / (1000.0 * 60 * 60);

                    // Minimum 1-hour charge logic (optional but recommended)
                    if (hours <= 0) hours = 1.0; 
                    
                    finalItemPrice = baseRate * hours;
                }

                // 4. Update the Booking object with the actual calculated price
                b.setPrice(finalItemPrice); 
                subtotal += finalItemPrice;
            }

            // 5. Apply Tax
            double tax = subtotal * 0.06;
            double grandTotal = subtotal + tax;

            // 6. Save to Session
            session.setAttribute("subtotal", subtotal);
            session.setAttribute("grandTotal", grandTotal);
            session.setAttribute("bookingList", bookingList); 

            response.sendRedirect("payment.jsp");
            return;
        }
    }
}