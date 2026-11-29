package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lumenaEJB.ServiceEJB;
import lumenaModel.Service;

import java.io.IOException;
import java.util.List;

/**
 * Servlet implementation class ServiceServlet
 * Handles service-related requests for the Landing Page and Search results.
 */
@WebServlet("/ServiceServlet")
public class ServiceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Manually create the ServiceEJB instance (Standard Tomcat doesn't support @EJB)
    private ServiceEJB serviceEJB = new ServiceEJB();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");

        // If no action is provided, we assume it's for the Landing Page dropdown
        if (action == null || action.equals("populateSearch")) {
            handleLandingPage(request, response);
        } 
        else if (action.equals("search")) {
            handleSearch(request, response);
        }
     // Inside ServiceServlet.java
        else if ("selectService".equals(action)) {
            String serviceId = request.getParameter("serviceId");
            
            // Fetch full service details to store in session
            Service selected = serviceEJB.getServiceByID(serviceId);
            
            HttpSession session = request.getSession();
            session.setAttribute("selectedService", selected);
            session.setAttribute("pendingPayment", true); // Flag for authServlet
            
            // Send them to the guest payment page
            response.sendRedirect("payment.jsp");
        }
    }

    /**
     * Fetches unique service types for the Landing Page dropdown.
     */
    private void handleLandingPage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        List<String> serviceTypes = serviceEJB.getUniqueServiceTypes();
        request.setAttribute("serviceTypes", serviceTypes);
        
        // Forward back to LandingPage.jsp
        request.getRequestDispatcher("LandingPage.jsp").forward(request, response);
    }

    /**
     * Handles the search button click.
     */
    // Update handleSearch in lumenaServlet.ServiceServlet
    private void handleSearch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Capture from search bar [cite: 26, 29]
        String selectedService = request.getParameter("serviceType");
        String selectedLocation = request.getParameter("location");

        // Get the data from EJB
        List<Service> services = serviceEJB.getFilteredServices(selectedService, selectedLocation);

        // Pass data to JSP [cite: 2]
        request.setAttribute("services", services);
        request.setAttribute("locationSearch", selectedLocation);
        request.setAttribute("selectedType", selectedService);

        // Use FORWARD so the JSP can access the 'services' list [cite: 2]
        request.getRequestDispatcher("displayServices.jsp").forward(request, response);
    }
}