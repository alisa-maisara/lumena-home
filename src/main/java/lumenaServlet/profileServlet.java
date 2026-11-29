package lumenaServlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import lumenaDAO.userDAO;
import lumenaModel.*;
import lumenaEJB.profileEJB;

@WebServlet("/ProfileServlet")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, // 2MB
		maxFileSize = 1024 * 1024 * 10, // 10MB
		maxRequestSize = 1024 * 1024 * 50 // 50MB
)
public class profileServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session = request.getSession();
		user currentUser = (user) session.getAttribute("user");

		// 1. Session Safety Check [cite: 150, 240]
		if (currentUser == null) {
			response.sendRedirect("custAuth.jsp");
			return;
		}

		String action = request.getParameter("action");
		profileEJB ejb = new profileEJB();
		String message = "";
		String error = "";

		try {
			// ACTION 1: Update Profile Details (Merged logic for both roles) [cite: 279]
			if ("updateProfile".equals(action)) {
				String fName = request.getParameter("firstName");
				String lName = request.getParameter("lastName");
				String phone = request.getParameter("phone");
				String address = request.getParameter("address");
				String serviceArea = request.getParameter("serviceArea");

				boolean success;
				if (currentUser instanceof customer) {
					success = ejb.updateCustomerProfile(currentUser.getUserId(), fName, lName, phone, address);
				} else {
					// Call the updated EJB method that includes serviceArea for workers
					success = ejb.updateWorkerProfile(currentUser.getUserId(), fName, lName, phone, address,
							serviceArea);
				}

				if (success) {
					// 1. Update the local session object properties
					currentUser.setPhoneNum(phone);
					currentUser.setAddress(address);

					// ADD THESE LINES TO UPDATE THE NAMES IN THE SESSION
					currentUser.setFirstName(fName);
					currentUser.setLastName(lName);

					// 2. Re-save the updated object to the session
					session.setAttribute("user", currentUser);

					message = "Profile updated successfully!";
				} else {
					error = "Failed to update profile information.";
				}
			}

			// ACTION 2: Change Password [cite: 181]
			else if ("changePassword".equals(action)) {
			    String currentPass = request.getParameter("currentPassword");
			    String newPass = request.getParameter("newPassword");
			    String confirmPass = request.getParameter("confirmPassword");

			    // Create an instance of your DAO to use the hashing helper
			    userDAO dao = new userDAO(); 
			    
			    // We need to hash what the user typed to see if it matches the DB
			    String hashedInputCurrent = dao.hashPassword(currentPass); 

			    if (!newPass.equals(confirmPass)) {
			        error = "New passwords do not match.";
			    } else if (!currentPass.equals(currentUser.getPassword()) && !hashedInputCurrent.equals(currentUser.getPassword())) {
			        // This checks if the typed password matches either the PLAIN or the HASHED version in the session
			        error = "The current password you entered is incorrect.";
			    } else {
			        // Update the password using the DAO method (which already handles hashing!)
			        if (dao.updatePassword(currentUser.getEmail(), newPass)) {
			            // Success! Update the session object with the NEW HASH
			            currentUser.setPassword(dao.hashPassword(newPass)); 
			            message = "Password changed successfully!";
			        } else {
			            error = "Database error while updating password.";
			        }
			    }
			}	

			// ACTION 3: Handle Profile Picture Upload [cite: 277]
			else if ("uploadProfilePicture".equals(action)) {
				Part filePart = request.getPart("profilePicture");
				if (filePart != null && filePart.getSize() > 0) {

					// 1. Path to your ACTUAL Project folder (Permanent storage)
					String srcPath = "C:\\Users\\nurul\\eclipse-workspace\\LumenaHome\\src\\main\\webapp\\profile_picture";

					// 2. Path to the DEPLOYED folder (What the browser currently sees)
					String deployPath = getServletContext().getRealPath("") + File.separator + "profile_picture";

					// Ensure both directories exist
					new File(srcPath).mkdirs();
					new File(deployPath).mkdirs();

					// 3. Generate a unique filename
					String fileName = currentUser.getUserId() + "_" + System.currentTimeMillis() + ".jpg";

					// 4. SAVE TO SOURCE (Permanent)
					filePart.write(srcPath + File.separator + fileName);

					// 5. COPY TO DEPLOYED (Immediate View)
					// We use a simple helper to copy the file so the browser sees it instantly
					File srcFile = new File(srcPath + File.separator + fileName);
					File deployFile = new File(deployPath + File.separator + fileName);

					try (FileInputStream in = new java.io.FileInputStream(srcFile);
							java.io.OutputStream out = new java.io.FileOutputStream(deployFile)) {
						byte[] buffer = new byte[1024];
						int length;
						while ((length = in.read(buffer)) > 0) {
							out.write(buffer, 0, length);
						}
					}

					// 6. Update Database & Session
					// ... existing upload logic ...

					if (ejb.updateProfilePicture(currentUser.getUserId(), fileName)) {
						currentUser.setProfilePicture(fileName);
						session.setAttribute("user", currentUser);
						message = "Profile picture updated successfully!"; // Set local variable
					} else {
						error = "Database update failed."; // Set local variable
					}
				}
			}

			// FIX: Set the session attributes using the variables that were actually
			// populated
			if (!message.isEmpty())
				session.setAttribute("message", message);
			if (!error.isEmpty())
				session.setAttribute("error", error);

			if (currentUser instanceof customer) {
				response.sendRedirect("profile.jsp");
			} else {
				response.sendRedirect("profile_worker.jsp");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect("profile.jsp?error=unexpected");
		}
	}
}