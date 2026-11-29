package lumenaServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.*;
import lumenaDAO.adminDAO;
import lumenaModel.Company;
import lumenaModel.user;

/**
 * Servlet implementation class adminServlet
 * Handles Worker Management, AJAX updates, and Certificate Uploads.
 */
@WebServlet("/adminServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class adminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        adminDAO dao = new adminDAO();
        HttpSession session = request.getSession();
        
        String companyId = (String) session.getAttribute("companyId");
        String adminId = (String) session.getAttribute("adminId");
        
        if (action == null) return;
        
        if ("getServicesByCategory".equals(action)) {
            String category = request.getParameter("category");
            List<Map<String, String>> services = dao.getServicesByCompanyAndCategory(companyId, category);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            StringBuilder json = new StringBuilder("[");
            if (services != null) {
                for (int i = 0; i < services.size(); i++) {
                    Map<String, String> s = services.get(i);
                    
                    // FIX: Use "id" and "name" because that's what adminDAO.java uses
                    String sId = s.get("id"); 
                    String sName = s.get("name");

                    // Null check to prevent crashes
                    if (sName == null) sName = "Unknown Service";

                    json.append("{")
                        .append("\"service_ID\":\"").append(sId).append("\",")
                        .append("\"service_name\":\"").append(sName.replace("\"", "\\\"")).append("\"")
                        .append("}");
                    if (i < services.size() - 1) json.append(",");
                }
            }
            json.append("]");
            response.getWriter().write(json.toString());
            return;
        }
        
        if ("addWorker".equals(action)) {
            Map<String, String> data = new HashMap<>();
            data.put("fName", request.getParameter("first_name"));
            data.put("lName", request.getParameter("last_name"));
            data.put("email", request.getParameter("email"));
            data.put("password", request.getParameter("password"));
            data.put("address", request.getParameter("address"));
            data.put("phone", request.getParameter("phone_num"));
            data.put("ic", request.getParameter("NRIC"));
            data.put("dob", request.getParameter("user_DOB"));
            data.put("serviceArea", request.getParameter("service_area"));
            data.put("serviceCategory", request.getParameter("service_type"));
            data.put("jobTitle", request.getParameter("job_title")); 

            List<String> filePaths = new ArrayList<>();
            String uploadPath = getServletContext().getRealPath("/certs");
            
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            for (Part part : request.getParts()) {
                if (part.getName().equals("certificates") && part.getSize() > 0) {
                    String fileName = UUID.randomUUID().toString() + "_" + part.getSubmittedFileName();
                    part.write(uploadPath + File.separator + fileName);
                    filePaths.add("certs/" + fileName);
                }
            }

            boolean success = dao.addWorker(data, filePaths, adminId, companyId);
            response.sendRedirect("workerAdmin.jsp?" + (success ? "success=workerAdded" : "error=failedToAdd"));
            return;
        }
        
        // =========================================================
        // ACTION 3: Fetch Worker Details (AJAX for Side Drawer)
        // =========================================================
        if ("getWorkerFullDetails".equals(action)) {
            String workerId = request.getParameter("workerId");
            if (workerId != null) workerId = workerId.trim().toUpperCase();

            // 1. Fetch data from DAO
            Map<String, Object> basicInfo = dao.getWorkerBasicInfo(workerId);
            List<String> specs = dao.getWorkerSpecializations(workerId);
            List<Map<String, String>> certs = dao.getWorkerCertificates(workerId);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            StringBuilder json = new StringBuilder("{");
            
            // 2. Append the new basic info fields
            json.append("\"NRIC\":\"").append(basicInfo.getOrDefault("NRIC", "")).append("\",");
            json.append("\"phone_num\":\"").append(basicInfo.getOrDefault("phone_num", "")).append("\",");
            json.append("\"address\":\"").append(basicInfo.getOrDefault("address", "")).append("\",");
            json.append("\"service_area\":\"").append(basicInfo.getOrDefault("service_area", "")).append("\",");
            json.append("\"is_active\":\"").append(basicInfo.getOrDefault("is_active", "Inactive")).append("\",");

            // 3. Keep existing specializations and certificates logic
            json.append("\"specializations\": [");
            for (int i = 0; i < specs.size(); i++) {
                json.append("\"").append(specs.get(i).replace("\"", "\\\"")).append("\"");
                if (i < specs.size() - 1) json.append(",");
            }
            json.append("], \"certificates\": [");
            for (int i = 0; i < certs.size(); i++) {
                Map<String, String> c = certs.get(i); // Fix: Use String here
                json.append("{")
                	.append("\"id\":\"").append(c.get("cert_ID")).append("\",")
                    .append("\"name\":\"").append(c.get("name").replace("\"", "\\\"")).append("\",")
                    .append("\"path\":\"").append(c.get("path").replace("\\", "/")).append("\"}");
                if (i < certs.size() - 1) json.append(",");
            }
            json.append("]}");

            response.getWriter().write(json.toString());
            return; 
        }

        // =========================================================
        // ACTION 4: Update Existing Worker Details
        // =========================================================
        if ("updateWorkerDetails".equals(action)) {
            String workerId = request.getParameter("workerId");
            String nric = request.getParameter("NRIC");
            String phone = request.getParameter("phone_num");
            String area = request.getParameter("service_area");

            dao.updateWorkerInfo(workerId, nric, phone, area);
            response.setStatus(HttpServletResponse.SC_OK);
            return;
        }

        // =========================================================
        // ACTION 5: Toggle Status (Active/Inactive)
        // =========================================================
        if ("updateWorkerStatus".equals(action)) {
            String workerId = request.getParameter("workerId");
            dao.updateWorkerStatus(workerId); // No status parameter needed
            response.setStatus(HttpServletResponse.SC_OK);
            return;
        }
        if ("deleteCertificate".equals(action)) {
            String certId = request.getParameter("certId");
            boolean deleted = dao.deleteWorkerCertificate(certId); 
            if (deleted) {
                response.setStatus(HttpServletResponse.SC_OK);
            } else {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
            return; // Crucial to stop processing
        }
    }
}