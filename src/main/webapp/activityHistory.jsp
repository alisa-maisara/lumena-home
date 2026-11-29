<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.customer, lumenaModel.Booking, java.util.List, java.text.SimpleDateFormat" %>

<%
    // Safety check for session
    customer user = (customer) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("custAuth.jsp?tab=login");
        return;
    }

    // Retrieve the history list provided by ActivityServlet
    List<Booking> bookingList = (List<Booking>) request.getAttribute("bookingList");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("EEE, dd MMM yyyy");
    SimpleDateFormat timeFormat = new SimpleDateFormat("h:mm a");
    
    // Unread count logic
    Integer chatUnreadObj = (Integer) request.getAttribute("totalUnreadCount");
    int totalCombinedUnread = (chatUnreadObj != null ? chatUnreadObj : 3) + 3;
    
    lumenaDAO.BookingDAO bookingDAO = new lumenaDAO.BookingDAO();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | History</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">

    <style>
        :root {
            --primary-color: #c1a0e0;
            --secondary-color: #9d3bad;
        }
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc;
            min-height: 100vh;
            padding-bottom: 100px;
        }
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background-color: var(--secondary-color); }
        
        .booking-card { 
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .booking-card:hover {
            transform: translateY(-5px);
        }

        /* 4. Categorized Shadows */
        .card-completed { box-shadow: 0 10px 20px -5px rgba(16, 185, 129, 0.05); }
        .card-muted { opacity: 0.7; box-shadow: none; filter: grayscale(0.2); }
        
        /* 2. Gold Glow for Rated Services */
        .rated-glow { 
            filter: drop-shadow(0 0 8px rgba(250, 204, 21, 0.3));
        }

        /* 3. Empty State Pattern */
        .empty-pattern {
            background-image: radial-gradient(#9d3bad10 1px, transparent 1px);
            background-size: 20px 20px;
        }
    </style>
</head>
<body class="flex flex-col">

    <%@ include file="navbar.jsp" %>

    <main class="container mx-auto px-6 py-10 flex-grow max-w-2xl">
        
        <div class="mb-8">
            <h1 class="text-3xl font-black text-gray-900 tracking-tight uppercase">My Activity</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Past and completed service records</p>
        </div>

        <div class="flex bg-gray-100/50 p-1.5 rounded-[2rem] mb-10 border border-gray-100">
            <a href="ActivityServlet?action=current" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest text-gray-400 hover:text-purple-600 transition-all">
                Ongoing
            </a>
            <a href="ActivityServlet?action=history" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest deep-purple-bg text-white shadow-lg shadow-purple-200">
                History
            </a>
        </div>

        <div class="space-y-6">
            <% if (bookingList != null && !bookingList.isEmpty()) { 
			    for (Booking b : bookingList) { 
			        String statusColor = "bg-gray-100 text-gray-500 border-gray-200"; 
                    String cardStatusClass = "card-muted";
			        boolean isCompleted = false;

			        if ("COMPLETED".equalsIgnoreCase(b.getStatus())) {
			            statusColor = "bg-emerald-50 text-emerald-600 border-emerald-100";
                        cardStatusClass = "card-completed";
                        isCompleted = true;
			        } else if ("CANCELLED".equalsIgnoreCase(b.getStatus())) {
			            statusColor = "bg-rose-50 text-rose-600 border-rose-100";
			        } else if ("DECLINED".equalsIgnoreCase(b.getStatus())) {
			            statusColor = "bg-orange-50 text-orange-600 border-orange-100";
			        }
			%>
                <div class="booking-card p-8 <%= cardStatusClass %>">
                    <div class="flex justify-between items-start mb-6">
                        <div>
                            <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Booking #<%= b.getBookingId() %></span>
                            <h3 class="font-black text-gray-900 text-xl uppercase tracking-tight">
                                <%= b.getServiceName() != null ? b.getServiceName() : "Service Appointment" %>
                            </h3>
                        </div>
                        <span class="px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest border flex items-center gap-2 <%= statusColor %>">
                            <% if(isCompleted) { %><i class="fas fa-check-circle"></i><% } %>
                            <%= b.getStatus() %>
                        </span>
                    </div>

                    <div class="grid grid-cols-2 gap-4 mb-8 bg-gray-50 rounded-[1.5rem] p-4 border border-gray-100">
					    <div class="flex items-center text-gray-500">
					        <i class="far fa-calendar-check mr-3 text-sm"></i>
					        <span class="text-[10px] font-black uppercase tracking-widest">
					            <%= (b.getBookingDate() != null) ? dateFormat.format(b.getBookingDate()) : "No Date" %>
					        </span>
					    </div>
					    
					    <div class="flex items-center text-gray-800">
					        <i class="far fa-clock mr-3 deep-purple-text text-sm"></i>
					        <span class="text-[10px] font-black uppercase tracking-widest">
					            <% if (b.getStartHour() != null) { %>
					                <%= timeFormat.format(b.getStartHour()) %>
					                <% if (b.getFinishHour() != null) { %>
					                    - <%= timeFormat.format(b.getFinishHour()) %>
					                <% } %>
					            <% } else { %>
					                TBD
					            <% } %>
					        </span>
					    </div>
					</div>

                    <div class="flex items-center justify-between gap-4">
					    <a href="ActivityServlet?action=viewDetails&bookingID=<%= b.getBookingId() %>&serviceID=<%= b.getServiceId() %>&source=history" 
						   class="flex-grow border border-gray-100 text-gray-400 py-4 rounded-2xl text-[10px] font-black uppercase tracking-widest text-center hover:bg-gray-50 hover:text-gray-900 transition-all">
						    View Receipt & Details
						</a>
					
					    <% 
					        int userRating = bookingDAO.getRatingValue(b.getBookingId()); 
					        if (userRating != -1) { 
					    %>
					        <div class="flex flex-col items-end shrink-0 rated-glow">
					            <div class="flex text-yellow-400 text-[10px] mb-1">
					                <% for(int i=1; i<=5; i++) { %>
					                    <i class="<%= (i <= userRating) ? "fas" : "far" %> fa-star"></i>
					                <% } %>
					            </div>
					            <span class="text-gray-400 text-[8px] font-black uppercase tracking-[0.1em]">
					                Reviewed
					            </span>
					        </div>
					    <% } else if (isCompleted) { %>
                            <div class="shrink-0 flex items-center">
                                <span class="w-2 h-2 rounded-full bg-yellow-400 animate-pulse mr-2"></span>
                                <span class="text-[9px] font-black text-gray-400 uppercase tracking-widest">Pending Review</span>
                            </div>
                        <% } %>
					</div>
                </div>
            <% } } else { %>
                <div class="text-center py-24 bg-white rounded-[3rem] border-2 border-dashed border-gray-100 empty-pattern">
                    <div class="w-32 h-32 bg-gray-50 rounded-[2.5rem] flex items-center justify-center mx-auto mb-8">
                        <i class="fas fa-folder-open text-4xl text-gray-200"></i>
                    </div>
                    <h3 class="font-black text-gray-900 text-2xl uppercase tracking-tight">History is empty</h3>
                    <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mt-3">Your past service records will appear here.</p>
                </div>
            <% } %>
        </div>
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
	    <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
	        <a href="authServlet?action=search" class="flex flex-col items-center flex-1 transition text-gray-300">
	            <i class="fas fa-home text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Home</span>
	        </a>

	        <a href="ActivityServlet?action=current" class="flex flex-col items-center flex-1 transition text-gray-300">
	            <i class="fas fa-calendar-alt text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Activity</span>
	        </a>

	        <a href="MessagesController?view=chats" class="flex flex-col items-center flex-1 transition text-gray-300">
	            <div class="relative">
	                <i class="fas fa-comments text-xl mb-1"></i>
	                <% if(totalCombinedUnread > 0) { %>
	                    <span class="absolute -top-1 -right-2 bg-rose-500 text-white text-[8px] font-black w-4 h-4 rounded-full flex items-center justify-center border-2 border-white">
	                        <%= totalCombinedUnread %>
	                    </span>
	                <% } %>
	            </div>
	            <span class="text-[10px] font-black uppercase tracking-widest">Messages</span>
	        </a>

	        <a href="profile.jsp" class="flex flex-col items-center flex-1 transition text-gray-300">
	            <i class="fas fa-user-circle text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Profile</span>
	        </a>
	    </div>
	</nav>
	
    <% if("true".equals(request.getParameter("rated"))) { %>
	    <div id="toast-success" class="fixed top-24 left-1/2 -translate-x-1/2 z-[60] flex items-center w-full max-w-xs p-5 bg-white rounded-[2rem] shadow-[0_25px_50px_-12px_rgba(0,0,0,0.15)] border border-gray-50 animate-bounce-short">
	        <div class="flex-shrink-0 flex items-center justify-center w-12 h-12 bg-emerald-50 text-emerald-500 rounded-2xl shadow-inner">
	            <i class="fas fa-check"></i>
	        </div>
	        <div class="ml-4">
	            <p class="text-[10px] font-black text-gray-900 uppercase tracking-widest">Review Sent!</p>
	            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-tight">Thanks for the feedback.</p>
	        </div>
	    </div>
	
	    <style>
	        @keyframes bounce-short {
	            0%, 100% { transform: translate(-50%, 0); }
	            50% { transform: translate(-50%, -10px); }
	        }
	        .animate-bounce-short { animation: bounce-short 0.5s ease-out; }
	    </style>
	
	    <script>
	        setTimeout(() => {
	            const toast = document.getElementById('toast-success');
	            if (toast) {
	                toast.classList.add('opacity-0', 'transition-opacity', 'duration-500');
	                setTimeout(() => toast.remove(), 500);
	            }
	        }, 3000);
	    </script>
	<% } %>
</body>
</html>