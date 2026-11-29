package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import lumenaDAO.workerDAO;
import lumenaModel.Booking;
import lumenaModel.user;
import lumenaModel.worker;

@WebServlet("/workerDashboardServlet")
public class workerDashboardServlet extends HttpServlet {
    private workerDAO dao = new workerDAO();
    private lumenaDAO.BookingDAO bookingDAO = new lumenaDAO.BookingDAO(); // Use the new DAO logic

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        // Use the base user class first to avoid casting errors
        lumenaModel.user userObj = (session != null) ? (lumenaModel.user) session.getAttribute("user") : null;
        
        if (userObj == null) {
            response.sendRedirect("workerAuth.jsp"); 
            return;
        }

        String workerID = userObj.getUserId();
        // --- ADD THESE LINES HERE ---
        String action = request.getParameter("action");
        String view = request.getParameter("view");

        // Translation logic: if 'view' is used instead of 'action'
        if (action == null && view != null) {
            if ("schedule".equals(view)) {
                action = "viewSchedule";
            } else if ("performance".equals(view)) {
                action = "performance";
            }
        }
        if (action == null) action = "dashboard"; // Default action

        System.out.println("DEBUG Servlet: Action is " + action + " for Worker " + workerID);

        if ("viewSchedule".equals(action)) {
            List<Booking> schedule = bookingDAO.getWorkerSchedule(workerID); 
            request.setAttribute("scheduledBookings", schedule);
            request.getRequestDispatcher("schedule_worker.jsp").forward(request, response);
        } 
        else if ("performance".equals(action)) {
            List<Booking> performanceData = bookingDAO.getWorkerPerformanceHistory(workerID);
            request.setAttribute("performanceBookings", performanceData);
            request.getRequestDispatcher("performance_worker.jsp").forward(request, response);
        }
        // --- ADD THIS NEW BLOCK HERE ---
        else if ("viewFeedback".equals(action)) {
            String serviceName = request.getParameter("serviceName");
            // Ensure workerID is retrieved correctly from the session user
            
            List<Booking> reviews = bookingDAO.getServiceFeedback(workerID, serviceName);
            
            // Check if reviews is actually null here
            System.out.println("Feedback for " + serviceName + ": Found " + (reviews != null ? reviews.size() : 0));

            request.setAttribute("serviceReviews", reviews);
            request.setAttribute("selectedServiceName", serviceName);
            request.getRequestDispatcher("service_feedback.jsp").forward(request, response);
        }
        else if ("dashboard".equals(action)) {
            // --- 1. CLEANUP EXPIRED DATA FIRST ---
            // This turns old 'Pending' jobs into 'Declined'/'Refunded'
            bookingDAO.cleanupExpiredBookings();

            // --- 2. FETCH ONLY FRESH AVAILABLE JOBS ---
            // Use your new method that joins SERVICE/CUSTOMER and filters by date
            List<Booking> pending = bookingDAO.getAvailablePendingBookings();
            
            System.out.println("DEBUG Servlet: Fresh List Size: " + (pending != null ? pending.size() : 0));
            
            request.setAttribute("pendingBookings", pending);
            request.getRequestDispatcher("workerDashboard.jsp").forward(request, response);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        lumenaModel.worker currentWorker = (lumenaModel.worker) session.getAttribute("user");

        if (currentWorker == null) {
            response.sendRedirect("workerAuth.jsp?error=session");
            return;
        }

        String workerId = currentWorker.getUserId();
        String bookingID = request.getParameter("bookingId");
        String action = request.getParameter("action");
        String serviceID = request.getParameter("serviceId");

        // Default redirect
        String redirectTarget = "workerDashboardServlet?action=dashboard"; 

        if (bookingID != null && action != null) {
            // FIX: Match the action sent by your JSP Modal (update_Accepted)
            if ("accept".equals(action) || "update_Accepted".equals(action)) {
                
                // This is the CRITICAL call that saves the Worker ID to the DB
                boolean success = bookingDAO.acceptJob(bookingID, workerId);
                
                if (success) {
                    session.setAttribute("message", "Job Accepted! Get ready to work.");
                    redirectTarget = "workerDashboardServlet?action=viewSchedule";
                } else {
                    session.setAttribute("error", "Job is no longer available.");
                }
            } 
            else if ("decline".equals(action) || "update_Declined".equals(action)) {
                bookingDAO.declineJob(bookingID, workerId, serviceID);
                session.setAttribute("message", "Job declined.");
            } 
            else if (action.startsWith("update_")) {
                String newStatus = action.replace("update_", "");
                bookingDAO.updateBookingStatus(bookingID, newStatus);
                redirectTarget = "workerDashboardServlet?action=viewSchedule";
            }
        }
        
        response.sendRedirect(redirectTarget);
    }
}
