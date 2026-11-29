<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, lumenaModel.admin, lumenaDAO.adminDAO" %>
<%
    admin user = (admin) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    String companyId = (String) session.getAttribute("companyId");
    String companyName = (String) session.getAttribute("companyName");

    if (user == null || !"Admin".equals(role)) {
        response.sendRedirect("adminAuth.jsp");
        return;
    }

    adminDAO dao = new adminDAO();
    List<Map<String, Object>> bookingList = dao.getBookingHistory(companyId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | <%= companyName %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <style>body { font-family: 'Poppins', sans-serif; }</style>
</head>
<body class="bg-gray-50 pb-24">
    <header class="bg-white border-b sticky top-0 z-30">
	    <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
	        <div class="flex items-center space-x-3">
	            <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
	            <div class="border-l pl-3 border-gray-200">
	                <span class="text-xs font-bold text-gray-400 uppercase block">Booking History</span>
	                <span class="text-sm font-bold text-gray-800 uppercase"><%= companyName %></span>
	            </div>
        	</div>
		    <a href="javascript:void(0);" onclick="openLogoutModal()" class="text-[10px] font-bold text-red-500 hover:bg-red-50 px-4 py-2 rounded-full border border-red-100 transition">
	           LOGOUT
	        </a>
	    </nav>
	</header>

    <main class="p-8">
	    <div>
	        <h1 class="text-2xl font-bold text-gray-800">Booking History</h1>
	        <p class="text-[10px] text-gray-400 uppercase tracking-widest font-bold">Booking Archive for <%= companyName %></p><br>
        </div>
	    <div class="bg-white rounded-2xl shadow-sm border overflow-hidden">
	        <table class="w-full text-left">
	            <thead class="bg-gray-50 border-b">
	                <tr>
	                    <th class="px-6 py-4 text-xs font-bold text-gray-500 uppercase">ID</th>
	                    <th class="px-6 py-4 text-xs font-bold text-gray-500 uppercase">Service</th>
	                    <th class="px-6 py-4 text-xs font-bold text-gray-500 uppercase">Worker</th>
	                    <th class="px-6 py-4 text-xs font-bold text-gray-500 uppercase">Total Paid</th>
	                    <th class="px-6 py-4 text-xs font-bold text-gray-500 uppercase text-right">Status</th>
	                </tr>
	            </thead>
	            <tbody class="divide-y">
	            <% 
	                boolean found = false;
	                if(bookingList != null) { 
	                    for(Map<String, Object> b : bookingList) { 
	                        String status = (String) b.get("status");
	                        Object bookingDate = b.get("date");
	                        
	                        // Filter for archived statuses
	                        if("Completed".equals(status) || "Declined".equals(status) || "Cancelled".equals(status)) {
	                            found = true;
	                            
	                            // Get the payment amount safely
	                            Object amountObj = b.get("totalAmount"); // Ensure this key matches your DAO query
	                            double amount = (amountObj instanceof Double) ? (Double) amountObj : 0.0;
	            %>
	                        <tr class="hover:bg-gray-50 transition-colors">
	                            <td class="px-6 py-4 text-xs font-mono text-gray-400"><%= b.get("id") %></td>
	                            <td class="px-6 py-4">
	                                <div class="text-sm font-bold text-gray-900"><%= b.get("serviceName") %></div>
	                                <div class="text-[10px] text-gray-400 uppercase tracking-tighter">
	                                    <%= bookingDate != null ? bookingDate.toString() : "N/A" %>
	                                </div>
	                            </td>
	                            <td class="px-6 py-4">
	                                <div class="flex items-center space-x-2">
	                                    <div class="w-6 h-6 rounded-full bg-purple-50 flex items-center justify-center text-[10px] text-[#9d3bad] font-bold">
	                                        <%= ((String)b.get("workerName")).charAt(0) %>
	                                    </div>
	                                    <span class="text-xs font-medium text-gray-600"><%= b.get("workerName") %></span>
	                                </div>
	                            </td>
	                            <td class="px-6 py-4">
								    <span class="text-sm font-bold text-gray-800">
								        <%
								            // Use the key "totalAmount" which matches the DAO
								            amountObj = b.get("totalAmount");
								            amount = (amountObj != null) ? (Double)amountObj : 0.0;
								        %>
								        RM <%= String.format("%.2f", amount) %>
								    </span>
								</td>
	                            <td class="px-6 py-4 text-right">
	                                <span class="px-3 py-1 rounded-full text-[10px] font-bold 
	                                    <%= "Completed".equals(status) ? "bg-green-100 text-green-700" : 
	                                        "Declined".equals(status) ? "bg-orange-100 text-orange-700" : "bg-red-100 text-red-700" %>">
	                                    <%= status.toUpperCase() %>
	                                </span>
	                            </td>
	                        </tr>
	            <% 
	                        } 
	                    } 
	                } 
	                
	                if(!found) { 
	            %>
	                    <tr>
	                        <td colspan="5" class="px-6 py-12 text-center">
	                            <div class="flex flex-col items-center">
	                                <i class="fas fa-archive text-gray-200 text-4xl mb-3"></i>
	                                <p class="text-xs font-bold text-gray-400 uppercase tracking-widest">No archived bookings found.</p>
	                            </div>
	                        </td>
	                    </tr>
	            <% } %>
	        </tbody>
	        </table>
	    </div>
	</main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
            <a href="adminDashboard.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-chart-bar text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Performance</span>
            </a>
            <a href="workerAdmin.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-th-large text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Worker</span>
            </a>
            <a href="bookingAdmin.jsp" class="flex flex-col items-center flex-1 text-[#9d3bad]">
                <i class="fas fa-calendar-check text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Booking</span>
            </a>
        </div>
    </nav>
    
    <div id="logoutModal" class="fixed inset-0 z-[100] hidden items-center justify-center p-4">
	    <div class="absolute inset-0 bg-black/40 backdrop-blur-sm transition-opacity" onclick="closeLogoutModal()"></div>
	    
	    <div class="bg-white rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative z-10 transform transition-all border border-gray-100">
	        <div class="text-center">
	            <div class="w-20 h-20 bg-rose-50 text-rose-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
	                <i class="fas fa-sign-out-alt"></i>
	            </div>
	            
	            <h3 class="text-2xl font-bold text-gray-900 mb-2">Wait! Leaving?</h3>
	            <p class="text-gray-500 text-sm mb-8 leading-relaxed">
	                Are you sure you want to log out of LUMENA? You will need to sign back in to get updates on your worker's performances.
	            </p>
	            
	            <div class="flex flex-col space-y-3">
	                <a href="authServlet?action=logout" 
	                   class="w-full bg-rose-500 hover:bg-rose-600 uppercase text-white font-bold py-4 rounded-2xl transition duration-200 shadow-lg shadow-rose-200">
	                    Yes, log me out
	                </a>
	                
	                <button onclick="closeLogoutModal()" 
	                        class="w-full bg-gray-50 hover:bg-gray-100 uppercase text-gray-600 font-bold py-4 rounded-2xl transition duration-200">
	                    Nevermind, stay
	                </button>
	            </div>
	        </div>
	    </div>
	</div>
	
	<script>
		function openLogoutModal() {
	        const modal = document.getElementById('logoutModal');
	        modal.classList.remove('hidden');
	        modal.classList.add('flex'); // Tailwind uses flex for centering
	    }
	
	    // Function to hide the logout modal
	    function closeLogoutModal() {
	        const modal = document.getElementById('logoutModal');
	        modal.classList.add('hidden');
	        modal.classList.remove('flex');
	    }
	</script>
</body>
</html>