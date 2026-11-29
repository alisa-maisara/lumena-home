package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import lumenaModel.Booking;
import lumenaModel.payment;
import lumenaEJB.PaymentEJB;
import lumenaEJB.BookingEJB;

@WebServlet("/PaymentServlet")
public class PaymentServlet extends HttpServlet {
    private PaymentEJB paymentEJB = new PaymentEJB();
    private BookingEJB bookingEJB = new BookingEJB();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String restored = request.getParameter("restored");
        if ("true".equals(restored)) {
            // This attribute is what the JSP looks for to show the "Welcome Back" message
            request.setAttribute("showToast", true);
        }
        
        request.getRequestDispatcher("payment.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        
        // Make sure we use the same ID name as your Login Servlet
        String custId = (String) session.getAttribute("user_ID");

        if ("confirmPayment".equals(action)) {
            
            // 1. SECURITY CHECK: If user logged out or session timed out
            if (custId == null) {
                session.setAttribute("pendingMethod", request.getParameter("paymentMethod"));
                response.sendRedirect("custAuth.jsp?from=PaymentServlet");
                return;
            }

            List<Booking> bookingList = (List<Booking>) session.getAttribute("bookingList");
            String method = request.getParameter("paymentMethod");

            if (bookingList != null && !bookingList.isEmpty()) {
                boolean allSuccess = true;

                for (Booking b : bookingList) {
                    b.setCustomerId(custId);
                    b.setStatus("Pending");

                    // 1. Calculate Base Price
                    double baseAmount = b.getPrice(); // Assume this is the fixed_rate from your Service model
                    
                    // 2. Handle Hourly Calculation (If finish_hour exists)
                    if (b.getStartHour() != null && b.getFinishHour() != null) {
                        long diff = b.getFinishHour().getTime() - b.getStartHour().getTime();
                        double hours = diff / (1000.0 * 60 * 60);
                        
                        // If the service is actually hourly (you might need a check here)
                        // baseAmount = baseAmount * hours; 
                    }

                    // 3. Apply 6% Tax
                    double tax = baseAmount * 0.06;
                    double totalWithTax = baseAmount + tax;

                    if (bookingEJB.createBooking(b)) {
                        lumenaModel.payment p = new lumenaModel.payment();
                        p.setBookingId(b.getBookingId());
                        
                        // Use the calculated total with tax
                        p.setAmount(totalWithTax); 
                        p.setPaymentMethod(method);
                        p.setTransactionStatus("Pending");

                        if (!paymentEJB.createPayment(p)) {
                            allSuccess = false;
                            break; 
                        }
                    } else {
                        allSuccess = false;
                        break;
                    }
                }

                // FINAL STEP: REDIRECT
                if (allSuccess) {
                    session.setAttribute("lastPaidBookings", new java.util.ArrayList<>(bookingList));
                    session.removeAttribute("bookingList"); 
                    
                    // REDIRECT to the Servlet, NOT the JSP directly. 
                    // We pick the first booking ID just to give the Servlet a starting point.
                    String firstId = bookingList.get(0).getBookingId();
                    response.sendRedirect("ActivityServlet?action=viewReceipt&bookingID=" + firstId);
                }
            }
        }
    }
}