package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lumenaEJB.ServiceEJB;
import java.io.IOException;
import java.util.List;

/**
 * This is the Controller for your main website entry point.
 * Access this via http://localhost:8080/YourProjectName/index
 */
@WebServlet("/index")
public class LandingPageController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Manually create the ServiceEJB instance for standard Tomcat
    private ServiceEJB serviceEJB = new ServiceEJB();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            // 1. Fetch dynamic service types from DB to fill the search bar dropdown
            List<String> serviceTypes = serviceEJB.getUniqueServiceTypes();
            
            // 2. Store the list in the request object so the JSP can "see" it
            request.setAttribute("serviceTypes", serviceTypes);
            
            // 3. Forward the user to the LandingPage.jsp
            request.getRequestDispatcher("LandingPage.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            // Optional: Redirect to an error page if the database is down
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database connection failed.");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}