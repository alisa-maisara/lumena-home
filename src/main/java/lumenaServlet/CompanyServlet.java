package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lumenaDAO.adminDAO;
import lumenaModel.*;
import lumenaModel.Company;
import java.math.BigDecimal; // Add this import

@WebServlet("/CompanyServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class CompanyServlet extends HttpServlet {
    private adminDAO aDao = new adminDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);

        // 1. Check for 'activate' action FIRST (Payment step)
        if ("activate".equals(action)) {
            String companyId = request.getParameter("companyID");
            
            lumenaDAO.adminDAO dao = new lumenaDAO.adminDAO(); 
            boolean success = dao.updateCompanyActivation(companyId);

            if (success) {
                // Success! Clear session and go to login
            	response.sendRedirect("adminAuth.jsp?tab=login&status=reg_success");
            } else {
                response.sendRedirect("companyActivation.jsp?error=activation_failed");
            }
            return; // Important: Stop execution here
        }

        // 2. Existing Security check for profile setup
        if (session == null || session.getAttribute("pendingAdmin") == null) {
            response.sendRedirect("adminAuth.jsp");
            return;
        }

        // 3. Existing Profile Setup logic
        if ("storeProfile".equals(action)) {
            handleFullRegistration(request, response, session);
        }
    }

    protected void handleFullRegistration(HttpServletRequest request, HttpServletResponse response, HttpSession session) 
            throws ServletException, IOException {
        
        try {
            // Now we cast to 'admin' because that's what we put in the session
            admin adminUser = (admin) session.getAttribute("pendingAdmin");
            
            if (adminUser == null) {
                response.sendRedirect("adminAuth.jsp?error=session_expired");
                return;
            }
            String companyId = aDao.generateNextCompanyID(); 
            
            Company pendingCompany = new Company();
            pendingCompany.setCompanyID(companyId); 
            pendingCompany.setCompanyName(request.getParameter("companyName"));
            pendingCompany.setCompanyPhoneNum(request.getParameter("companyPhoneNum"));
            pendingCompany.setCompanyRegistrationID(request.getParameter("companyRegistrationID"));

            String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            // --- NEW PDF HANDLING START ---
            String ssmPathForDB = "uploads/SSM_" + companyId + ".pdf";
            String insPathForDB = "uploads/INS_" + companyId + ".pdf";

            request.getPart("reg_proof").write(uploadPath + File.separator + "SSM_" + companyId + ".pdf");
            request.getPart("insurance_proof").write(uploadPath + File.separator + "INS_" + companyId + ".pdf");

            // Logo
            Part logoPart = request.getPart("companyLogo");
            String originalLogoName = getFileName(logoPart);
            String logoExt = originalLogoName.contains(".") ? originalLogoName.substring(originalLogoName.lastIndexOf(".")) : ".png";
            String finalLogoName = "LOGO_" + companyId + logoExt;
            logoPart.write(uploadPath + File.separator + finalLogoName);

            // SSM & Insurance
            request.getPart("reg_proof").write(uploadPath + File.separator + "SSM_" + companyId + ".pdf");
            request.getPart("insurance_proof").write(uploadPath + File.separator + "INS_" + companyId + ".pdf");

            // 3. Process Multiple Services using Model
            String[] selectedServices = request.getParameterValues("services"); 
            List<lumenaModel.Service> serviceList = new ArrayList<>(); 

            if (selectedServices != null) {
                for (String type : selectedServices) {
                    String tLower = type.toLowerCase();
                    String[] serviceNames = request.getParameterValues("names_" + tLower);
                    String[] prices = request.getParameterValues("price_" + tLower);
                    String[] units = request.getParameterValues("unit_" + tLower);
                    
                    // Get commission string once per category
                    String commStr = request.getParameter("comm_" + tLower);
                    BigDecimal rawComm = parseSafeBigDecimal(commStr);
                    // Calculate rate once per category: e.g., 10 becomes 0.1000
                    BigDecimal commRate = rawComm.divide(new BigDecimal("100"), 4, java.math.RoundingMode.HALF_UP);

                    if (serviceNames != null) {
                        for (int i = 0; i < serviceNames.length; i++) {
                            if (serviceNames[i] != null && !serviceNames[i].trim().isEmpty()) {
                                lumenaModel.Service s = new lumenaModel.Service();

                                s.setServiceType(type);
                                s.setServiceName(serviceNames[i].trim());

                                // Safety check for price array bounds
                                String pStr = (prices != null && i < prices.length) ? prices[i] : "0";
                                s.setFixedRate(parseSafeBigDecimal(pStr));

                                // Safety check for unit array bounds
                                String uStr = (units != null && i < units.length) ? units[i] : "per job";
                                s.setPriceUnit(uStr);

                                // Set the pre-calculated BigDecimal rate
                                s.setCommissionRate(commRate);
                                s.setCompanyID(companyId);
                                
                                serviceList.add(s);
                            }
                        }
                    }
                }
            }

            // 4. Perform Mega-Transaction in DAO
            String paymentToken = aDao.generatePaymentToken();
            
         // --- DEBUG LOG START ---
            System.out.println("========== REGISTRATION DEBUG ==========");
            System.out.println("1. Admin Object: " + (adminUser != null ? "FOUND" : "NULL!!"));
            if(adminUser != null) System.out.println("   Email: " + adminUser.getEmail());

            System.out.println("2. Company: " + (pendingCompany != null ? pendingCompany.getCompanyName() : "NULL!!"));

            System.out.println("3. Services Count: " + (serviceList != null ? serviceList.size() : "NULL!!"));
            if (serviceList != null && !serviceList.isEmpty()) {
                System.out.println("   First Service: " + serviceList.get(0).getServiceName() + 
                                   " Rate: " + serviceList.get(0).getFixedRate());
            }

            System.out.println("4. Logo Path: " + finalLogoName);
            System.out.println("5. Payment Token: " + paymentToken);
            System.out.println("========================================");
            // --- DEBUG LOG END ---

            // Make sure the first parameter here matches the variable name above!
            boolean success = aDao.registerFullAdminAndCompany(
            	    adminUser, 
            	    pendingCompany, 
            	    serviceList, 
            	    finalLogoName, 
            	    paymentToken,
            	    ssmPathForDB, // New Arg 6
            	    insPathForDB  // New Arg 7
            	);

            System.out.println("6. DAO Result: " + success);

            if (success) {
                session.setAttribute("registeredCompanyID", companyId);
                session.setAttribute("paymentToken", paymentToken);
                response.sendRedirect("companyActivation.jsp");
            } else {
                response.sendRedirect("company_setup_profile.jsp?error=database_error");
            }

        } catch (Exception e) {
            System.err.println("!!! SERVLET CRASHED !!!");
            e.printStackTrace(); // This prints the full error (red text) in your console
            
            // Instead of redirecting, show the error on screen so you can read it
            response.setContentType("text/html");
            response.getWriter().println("<h1>Registration Failed</h1>");
            response.getWriter().println("<pre>");
            e.printStackTrace(response.getWriter());
            response.getWriter().println("</pre>");
            return; 
        }
    }
    
    // Add this helper method at the bottom of your Servlet
    private double parseSafeDouble(String value) {
        try {
            return (value == null || value.trim().isEmpty()) ? 0.0 : Double.parseDouble(value);
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }
    private String getFileName(Part part) {
        if (part == null || part.getSize() == 0) return "default_logo.png";
        String contentDisp = part.getHeader("content-disposition");
        for (String content : contentDisp.split(";")) {
            if (content.trim().startsWith("filename")) {
                return content.substring(content.indexOf("=") + 2, content.length() - 1);
            }
        }
        return "default_logo.png";
    }
    
    private void handleActivation(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String companyId = request.getParameter("companyID");
        String method = request.getParameter("paymentMethod"); // 'card' or 'fpx'
        
        // In a real app, you'd integrate Stripe/Billplz here. 
        // For now, we assume payment is successful.
        adminDAO dao = new adminDAO();
        boolean activated = dao.updateCompanyActivation(companyId);

        if (activated) {
            // Redirect to adminAuth.jsp with the login tab active and a success flag
            response.sendRedirect("adminAuth.jsp?tab=login&activated=true");
        } else {
            response.sendRedirect("payment_page.jsp?error=activation_failed");
        }
    }
    
    private java.math.BigDecimal parseSafeBigDecimal(String value) {
        if (value == null || value.trim().isEmpty()) {
            return java.math.BigDecimal.ZERO;
        }
        try {
            // Remove commas or currency symbols if any exist
            String cleanValue = value.replaceAll("[^\\d.]", "");
            return new java.math.BigDecimal(cleanValue);
        } catch (NumberFormatException e) {
            return java.math.BigDecimal.ZERO;
        }
    }
}