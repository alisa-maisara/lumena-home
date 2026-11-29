<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.customer" %>
<%
	//1. Get the generic object
	Object sessionUser = session.getAttribute("user");
	String userRole = (String) session.getAttribute("role");
	
	// 2. We only care if it's a 'customer' role and the object exists
	customer loggedInUser = null;
	if (sessionUser instanceof lumenaModel.customer && "customer".equalsIgnoreCase(userRole)) {
	    loggedInUser = (customer) sessionUser;
	}
	
	boolean isLogged = (loggedInUser != null);
	
	// 3. Extract names safely
	String fName = "", lName = "", custID = "";
    if (isLogged) {
        fName = (loggedInUser.getFirstName() != null) ? loggedInUser.getFirstName() : "";
        lName = (loggedInUser.getLastName() != null) ? loggedInUser.getLastName() : "";
        Object idObj = session.getAttribute("user_ID");
        custID = (idObj != null) ? idObj.toString() : "N/A";
    }
%>

<style>
    :root {
        --primary-color: #c1a0e0; 
        --secondary-color: #9d3bad;
    }
    .deep-purple-text { color: var(--secondary-color); }
    .deep-purple-bg { background-color: var(--secondary-color); }
    .accent-color { color: var(--primary-color); }
    .accent-bg { background-color: var(--primary-color); }
    
    .nav-sticky {
        position: sticky;
        top: 0;
        z-index: 50;
        background-color: white;
        box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
    }
</style>

<nav class="h-[80px] w-full bg-white shadow-md flex items-center px-4 sticky top-0 z-50">
    <div class="container mx-auto flex items-center justify-between">
        
        <% if (!isLogged) { %>
            <div class="flex items-center space-x-10">
                <a href="<%= request.getContextPath() %>/index" class="flex items-center text-3xl font-extrabold deep-purple-text">
                    <img src="images/lumena5.jpg" alt="LUMENA Logo" class="h-8 md:h-10 w-auto mr-2">
                </a>
                <div class="hidden md:flex items-center space-x-8 text-base font-semibold">
                    <a href="<%= request.getContextPath() %>/services.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">SERVICES</a>
                    <a href="<%= request.getContextPath() %>/pricing.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">PRICING</a>
                    <a href="<%= request.getContextPath() %>/aboutUs.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">ABOUT US</a>
                </div>
            </div>
            <div class="flex items-center space-x-4 text-base font-semibold">
                <a href="<%= request.getContextPath() %>/adminAuth.jsp?tab=register" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em] border-r border-[#9d3bad] pr-4">Register as Partner</a>
                <a href="<%= request.getContextPath() %>/workerAuth.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">Partner Login</a>
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=register" class="white-bg text-[#9d3bad] py-1 px-6 rounded-2xl transition duration-300 text-[10px] border-[#9d3bad] font-black uppercase tracking-widest shadow-lg shadow-purple-200">REGISTER</a>
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=login" class="deep-purple-bg text-white py-1 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-200">LOGIN</a>
            </div>

        <% } else { %>
		    <div class="flex items-center justify-between w-full">
		        
		        <div class="flex items-center space-x-4">
		            <a href="<%= request.getContextPath() %>/homeCustomer.jsp">
		                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
		            </a>
		            <div class="border-l pl-4 border-gray-200">
		                <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block mb-0.5">
		                   Customer ID: <%= custID %>
		                </span>
		                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">
		                    <%= (fName + " " + lName).toUpperCase() %>
		                </span>
		            </div>
		        </div>
		        
		        <div>
		            <a href="javascript:void(0);" onclick="openLogoutModal()" 
		               class="text-[10px] font-black text-rose-500 hover:bg-rose-50 px-6 py-2.5 rounded-full border border-rose-100 transition uppercase tracking-[0.2em]">
		                LOGOUT
		            </a>
		        </div>
		
		    </div>
		<% } %>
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
                Are you sure you want to log out of Lumena? You will need to sign back in to get updates on your bookings.
            </p>
            
            <div class="flex flex-col space-y-3">
                <a href="authServlet?action=logout" 
                   class="w-full bg-rose-500 hover:bg-rose-600 text-white font-bold py-4 rounded-2xl uppercase transition duration-200 shadow-lg shadow-rose-200">
                    Yes, Log me out
                </a>
                
                <button onclick="closeLogoutModal()" 
                        class="w-full bg-gray-50 hover:bg-gray-100 text-gray-600 font-bold py-4 rounded-2xl uppercase transition duration-200">
                    Nevermind, stay
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    function openLogoutModal() {
        const modal = document.getElementById('logoutModal');
        modal.style.display = 'flex';
        // Prevent scrolling background
        document.body.style.overflow = 'hidden';
    }

    function closeLogoutModal() {
        const modal = document.getElementById('logoutModal');
        modal.style.display = 'none';
        // Restore scrolling
        document.body.style.overflow = 'auto';
    }

    // Close on Escape key
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') closeLogoutModal();
    });
</script>