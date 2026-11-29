package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import lumenaModel.*;
import lumenaDAO.userDAO;
import lumenaEJB.AuthenticationEJB;
import java.net.URLEncoder;
import java.util.List;

@WebServlet("/authServlet")
public class authServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private AuthenticationEJB authEJB = new AuthenticationEJB();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Simply pass the GET request to the same processing logic
        processRequest(request, response);
        
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Keep your existing doPost logic
        String action = request.getParameter("action");
        String email = request.getParameter("email");
        
        System.out.println("\n[SERVER EVENT] POST Action: " + action);
        processRequest(request, response);
    }

    private void processRequest(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("search".equals(action)) {
            handleSearch(request, response);
        } 
        else if ("login".equals(action)) {
            handleLogin(request, response);
        } 
        else if ("register".equals(action)) {
            handleRegistration(request, response);
        }
        else if ("forgotPassword".equals(action)) {
            handleForgotPassword(request, response);
        }
        else if ("resetPassword".equals(action)) {
            handleResetPassword(request, response);
        }
        else if ("logout".equals(action)) {
            handleLogout(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        userDAO dao = new userDAO(); 
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        // --- FIX STARTS HERE ---
        String category = request.getParameter("category");
        if (category == null) {
            category = request.getParameter("role"); // Capture the 'Admin' value from your JSP
        }
        
        // Safety: If it's STILL null, we can't search, so redirect back
        if (category == null) {
            System.out.println("[ERROR] No category or role found in request!");
            response.sendRedirect("adminAuth.jsp?error=missing_role");
            return;
        }
        // --- FIX ENDS HERE ---
        String fromPage = request.getParameter("from");

        System.out.println("[LOGIN STEP] Calling DAO.findUserByEmail...");
        Object userObj = dao.findUserByEmail(email, category);
        
        String storedPassword = null;
        if (userObj != null) {
            if (userObj instanceof customer) storedPassword = ((customer)userObj).getPassword();
            else if (userObj instanceof worker) storedPassword = ((worker)userObj).getPassword();
            else if (userObj instanceof admin) storedPassword = ((admin)userObj).getPassword();

            // VERIFICATION (Checking for both Plain Text and Hash)
            boolean isPlainMatch = password.equals(storedPassword);
            boolean isHashMatch = PasswordUtils.verify(password, storedPassword);

            if (isPlainMatch || isHashMatch) {
            	
            	// Check if the user is a worker and if they are active
                if (userObj instanceof worker) {
                    worker w = (worker) userObj;
                    
                    // If isActive is false, block them immediately
                    if (!w.getIsActive()) { 
                        System.out.println("[AUTH BLOCK] Deactivated worker attempted login: " + email);
                        response.sendRedirect("workerAuth.jsp?error=deactivated");
                        return; // STOP the code here so no session is created
                    }
                }
            	HttpSession session = request.getSession();
            	// PRINT THESE TO YOUR IDE CONSOLE
            	System.out.println("[SESSION START] ID: " + session.getId());
            	System.out.println("[SESSION START] Timeout is set to: " + session.getMaxInactiveInterval() + " seconds");

            	session.setAttribute("user", userObj);
                session.setAttribute("role", category);

                // DYNAMIC REDIRECT
                if ("customer".equalsIgnoreCase(category)) {
                    session.setAttribute("user_ID", ((customer)userObj).getUserId());
                    if ("PaymentServlet".equals(fromPage)) {
                        response.sendRedirect("PaymentServlet?restored=true");
                    } else {
                        response.sendRedirect("homeCustomer.jsp?loginSuccess=true");
                    }
                } 
                else if ("worker".equalsIgnoreCase(category)) {
                    // Change this to whatever your worker landing page is called
                    response.sendRedirect("workerDashboardServlet");
                }
                else if ("admin".equalsIgnoreCase(category)) {
                    // --- ADD THIS LINE ---
                    // Extract the ID from the admin object and store it specifically as "adminId"
                    session.setAttribute("adminId", ((admin)userObj).getAdminId()); 
                    
                    // If you also need the company ID for logic in other servlets:
                    session.setAttribute("companyId", ((admin)userObj).getCompanyId());
                    
                    response.sendRedirect("adminDashboard.jsp?loginSuccess=true");
                }
                return; 
            } else {
                System.out.println("[LOGIN FAIL] Password mismatch for: " + email);
            }
        } else {
            System.out.println("[LOGIN FAIL] No record found for: " + email);
        }

        // --- START BULLETPROOF REDIRECT ---
        // We re-fetch the parameter directly from the request here to be 100% sure
        String failRole = request.getParameter("category"); 
        if (failRole == null) failRole = request.getParameter("role"); // Fallback check

        String targetPage = "custAuth.jsp"; // Default

        if (failRole != null) {
            if (failRole.equalsIgnoreCase("admin")) {
                targetPage = "adminAuth.jsp";
            } else if (failRole.equalsIgnoreCase("worker")) {
                targetPage = "workerAuth.jsp";
            }
        }

        System.out.println("[DEBUG] Redirecting failed login for " + failRole + " to " + targetPage);
        response.sendRedirect(targetPage + "?error=invalid&tab=login");
    }

    private void handleRegistration(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String role = request.getParameter("role"); 
        if (role == null) role = "Customer"; 
        String category = request.getParameter("category");
        if (category == null) {
            category = request.getParameter("role"); // Fallback to "role"
        }

        // 1. Create the correct SPECIFIC object based on role
        user newUser;
        if ("Admin".equalsIgnoreCase(role)) {
            newUser = new admin(); // Use the admin model!
        } else {
            newUser = new customer();
        }

        // 2. Populate fields (These work because they are in the 'user' parent class)
        newUser.setEmail(request.getParameter("email"));
        newUser.setPassword(request.getParameter("password"));
        newUser.setAddress(request.getParameter("address"));
        newUser.setPhoneNum(request.getParameter("phone"));
        newUser.setNric(request.getParameter("nric"));
        
        String dobStr = request.getParameter("dob");
        if (dobStr != null && !dobStr.isEmpty()) {
            newUser.setDob(java.sql.Date.valueOf(dobStr));
        }

        // 3. Save to DB and Session
        if (authEJB.register(newUser, role)) {
            if ("Admin".equalsIgnoreCase(role)) {
                HttpSession session = request.getSession();
                // This puts the 'admin' object into the session
                session.setAttribute("pendingAdmin", newUser); 
                response.sendRedirect("company_setup_profile.jsp");
            } else {
                // For Customers, redirect to login with success message
                String redirectUrl = "custAuth.jsp?tab=login&regSuccess=true";
                String fromPage = request.getParameter("from");
                if (fromPage != null && !fromPage.isEmpty()) {
                    redirectUrl += "&from=" + java.net.URLEncoder.encode(fromPage, "UTF-8");
                }
                response.sendRedirect(redirectUrl);
            }
        } else {
            // Handle Error (Email exists)
            String errorUrl = "Admin".equalsIgnoreCase(role) ? "adminAuth.jsp" : "custAuth.jsp";
            response.sendRedirect(errorUrl + "?tab=register&error=exists");
        }
    }

    private void handleForgotPassword(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String from = request.getParameter("from");

        // Directly check the DB via EJB
        if (authEJB.checkEmailExists(email)) {
            // Email found! Tell the JSP to show Stage 2 (New Password fields)
            request.setAttribute("showResetForm", "true");
            request.setAttribute("email", email);
            request.setAttribute("message", "Account verified. Please enter your new password below.");
        } else {
            // Email not found
            request.setAttribute("error", "No account found with that email address.");
        }
        
        request.setAttribute("from", from);
        request.getRequestDispatcher("forgotPass.jsp").forward(request, response);
    }

    private void handleResetPassword(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        String from = request.getParameter("from");

        // Validation checks (keep your existing logic)
        if (newPassword == null || newPassword.length() < 8) {
            request.setAttribute("error", "Password must be at least 8 characters.");
            request.setAttribute("email", email);
            request.setAttribute("showResetForm", "true");
            request.getRequestDispatcher("forgotPass.jsp").forward(request, response);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match.");
            request.setAttribute("email", email);
            request.setAttribute("showResetForm", "true");
            request.getRequestDispatcher("forgotPass.jsp").forward(request, response);
            return;
        }

        // Logic for successful reset
        if (authEJB.resetPassword(email, newPassword)) {
            request.setAttribute("message", "Password reset successful! You can now login.");
            
            // --- NEW LOGIC START ---
            // 1. Get user category to determine where they should go next
            String category = authEJB.getUserCategory(email); 
            String targetLogin = "custAuth.jsp?tab=login"; // Default

            if ("admin".equalsIgnoreCase(category)) {
                targetLogin = "adminAuth.jsp";
            } else if ("worker".equalsIgnoreCase(category)) {
                targetLogin = "workerAuth.jsp";
            }
            
            // 2. Pass this URL to forgotPass.jsp for the Modal "Continue" button
            request.setAttribute("redirectUrl", targetLogin);
            // --- NEW LOGIC END ---
            
        } else {
            request.setAttribute("error", "Failed to reset password. Please try again.");
            request.setAttribute("email", email);
            request.setAttribute("showResetForm", "true");
        }
        
        // Updated to the new file name
        request.getRequestDispatcher("forgotPass.jsp").forward(request, response);
    }

    private void handleLogout(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
        response.sendRedirect("index");
    }

    private void handleSearch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String location = request.getParameter("location"); // The customer's input area
        String category = request.getParameter("category");

        location = (location != null) ? location.trim() : "";
        category = (category != null) ? category.trim() : "";

        lumenaDAO.ServiceDAO sDao = new lumenaDAO.ServiceDAO();
        
        // This call specifically triggers the WORKER.service_area filter in your DAO 
        List<lumenaModel.Service> results = sDao.getDetailedServices(category, location);

        request.setAttribute("serviceList", results);
        request.setAttribute("searchedLocation", location);
        request.getRequestDispatcher("homeCustomer.jsp").forward(request, response);
    }
}