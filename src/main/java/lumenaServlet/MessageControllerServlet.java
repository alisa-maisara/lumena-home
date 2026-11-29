package lumenaServlet;

import lumenaModel.Chat;
import lumenaModel.Notification;
import lumenaModel.customer; // Ensure this matches your lowercase filename
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lumenaDB.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/MessagesController")
public class MessageControllerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
    	      throws ServletException, IOException {
    	    
    	    HttpSession session = request.getSession();
    	    customer cust = (customer) session.getAttribute("user");

    	    // Fallback for testing
    	    if (cust == null) {
    	        cust = new customer();
    	        cust.setFirstName("Alex");
    	        cust.setLastName("Customer");
    	    }
    	    request.setAttribute("customer", cust);

    	    List<Chat> chats = new ArrayList<>();
    	    chats.add(new Chat("LUMENA Support", "Your ticket #402 has been resolved.", "5 Dec", 0, "support"));
    	    chats.add(new Chat("BrightClean Solutions", "Thanks! See you tomorrow.", "4 Dec", 1, "worker"));
    	    chats.add(new Chat("EcoFix Malaysia", "Is 3 PM still okay for the repair?", "Today", 2, "worker"));
    	    int chatUnread = 3; // 0 + 1 + 2

    	    List<Notification> notifications = new ArrayList<>();
    	    notifications.add(new Notification("Service Confirmation", "Your booking for AC repair is confirmed.", "Just now", "fa-tools", false));
    	    notifications.add(new Notification("New Promotion", "Get 20% off on your next deep cleaning!", "5 hours ago", "fa-tag", false));
    	    notifications.add(new Notification("Security Alert", "A new login was detected from a Chrome browser.", "Yesterday", "fa-shield-alt", false));
    	    int notifUnread = 3; // All three are 'false' (unread)

    	    // Send BOTH to the request regardless of the view
    	    request.setAttribute("chatsList", chats);
    	    request.setAttribute("notificationsList", notifications);
    	    request.setAttribute("totalUnreadCount", chatUnread); // For the "Chats (3)" label
    	    request.setAttribute("totalCombinedUnread", chatUnread + notifUnread); // Should be 6

    	    String action = request.getParameter("view");
    	    if ("notifications".equalsIgnoreCase(action)) {
    	        request.getRequestDispatcher("messagesNotifications.jsp").forward(request, response);
    	    } else {
    	        request.getRequestDispatcher("messagesChats.jsp").forward(request, response);
    	    }
    	}
}