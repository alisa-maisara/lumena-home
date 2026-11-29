package lumenaEJB;

import lumenaDAO.userDAO;
import lumenaModel.*;

public class AuthenticationEJB {
    private userDAO dao = new userDAO();

    // --- SHARED METHODS (Admin, Worker, Customer) ---

    public boolean initiatePasswordReset(String email) {
        // If they exist in ANY table, we can start the reset
        return dao.emailExists(email);
    }

    public boolean resetPassword(String email, String newPassword) {
        // The DAO updatePassword we wrote earlier handles checking all tables
        return dao.updatePassword(email, newPassword);
    }

    public String getUserCategory(String email) {
        return dao.getUserCategory(email);
    }

    public boolean checkEmailExists(String email) {
        return dao.emailExists(email);
    }

    // --- CATEGORY SPECIFIC METHODS ---

    public boolean register(user newUser, String category) {
        // This now correctly passes "Admin" or "Customer" to the dynamic DAO method
        return dao.register(newUser, category);
    }
}