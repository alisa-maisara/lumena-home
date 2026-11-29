<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.Booking, lumenaModel.customer, java.util.List, java.text.SimpleDateFormat, java.util.Date" %>

<%
    // Safety check for session
    customer userSession = (customer) session.getAttribute("user");
    if (userSession == null) {
        response.sendRedirect("custAuth.jsp?tab=login");
        return;
    }

    // Retrieve the list provided by ActivityServlet
    List<Booking> bookingList = (List<Booking>) request.getAttribute("bookingList");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("EEE, dd MMM yyyy");
    SimpleDateFormat timeFormat = new SimpleDateFormat("h:mm a");
    
    // Unread count logic
    Integer chatUnreadObj = (Integer) request.getAttribute("totalUnreadCount");
    int totalCombinedUnread = (chatUnreadObj != null) ? chatUnreadObj + 3 : 6;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Activity</title>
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
        
        /* Dashboard Card Style */
        .booking-card {
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
        }
        .booking-card:hover {
            transform: translateY(-5px);
        }

        /* 2. Urgency Glows: Status-based attention seekers */
        .glow-pending { box-shadow: 0 15px 30px -5px rgba(249, 115, 22, 0.15); border-top: 4px solid #fb923c; }
        .glow-active { box-shadow: 0 15px 30px -5px rgba(157, 59, 173, 0.15); }
        .glow-default { box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.02); }

        /* 1. Pulse Animation for Live Status */
        .status-pulse {
            display: inline-block;
            width: 8px;
            height: 8px;
            border-radius: 50%;
            margin-right: 6px;
            position: relative;
        }
        .status-pulse::after {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            border-radius: 50%;
            animation: status-ping 1.5s cubic-bezier(0, 0, 0.2, 1) infinite;
            background-color: currentColor;
        }
        @keyframes status-ping {
            75%, 100% { transform: scale(2.5); opacity: 0; }
        }

        /* 3. Empty State Background Pattern */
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
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Manage your ongoing service appointments</p>
        </div>

        <div class="flex bg-gray-100/50 p-1.5 rounded-[2rem] mb-10 border border-gray-100">
            <a href="ActivityServlet?action=current" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest deep-purple-bg text-white shadow-lg shadow-purple-200">
                Ongoing
            </a>
            <a href="ActivityServlet?action=history" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest text-gray-400 hover:text-purple-600 transition-all">
                History
            </a>
        </div>

        <div class="space-y-6">
            <% if (bookingList != null && !bookingList.isEmpty()) { 
                for (Booking b : bookingList) { 
                    String statusColor = "bg-gray-100 text-gray-50 border-gray-200"; 
                    String glowClass = "glow-default";
                    boolean isLive = false;

                    if ("Pending".equalsIgnoreCase(b.getStatus())) {
                        statusColor = "bg-orange-50 text-orange-600 border-orange-100";
                        glowClass = "glow-pending";
                    } else if ("Accepted".equalsIgnoreCase(b.getStatus())) {
                        statusColor = "bg-blue-50 text-blue-600 border-blue-100";
                        glowClass = "glow-active";
                    } else if ("En Route".equalsIgnoreCase(b.getStatus()) || "On Site".equalsIgnoreCase(b.getStatus())) {
                        statusColor = "bg-purple-50 text-purple-600 border-purple-100";
                        glowClass = "glow-active";
                        isLive = true; // Trigger Pulse
                    }
            %>
                <div class="booking-card p-8 <%= glowClass %>">
                    <div class="flex justify-between items-start mb-6">
                        <div>
                            <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Booking #<%= b.getBookingId() %></span>
                            <h3 class="font-black text-gray-900 text-xl uppercase tracking-tight">
                                <%= b.getServiceName() != null ? b.getServiceName() : "Service Appointment" %>
                            </h3>
                        </div>
                        <span class="px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest border flex items-center <%= statusColor %>">
                            <% if(isLive) { %>
                                <span class="status-pulse"></span>
                            <% } %>
                            <%= b.getStatus() %>
                        </span>
                    </div>

                    <div class="flex items-center p-5 bg-gray-50 rounded-[2rem] mb-8 border border-gray-100">
					    <div class="w-12 h-12 rounded-2xl deep-purple-bg flex items-center justify-center text-white mr-4 shadow-lg shadow-purple-100">
                            <i class="fas fa-calendar-day"></i>
                        </div>
					    <div>
					        <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">Schedule Details</p>
					        <p class="text-sm font-black text-gray-800 uppercase">
					            <%= (b.getBookingDate() != null) ? dateFormat.format(b.getBookingDate()) : "Date TBD" %>
					        </p>
					        <p class="text-xs font-bold text-purple-600 mt-0.5">
							    <% if (b.getStartHour() != null) { %>
							        <%= timeFormat.format(b.getStartHour()) %> 
							        <% if (b.getFinishHour() != null) { %>
							            - <%= timeFormat.format(b.getFinishHour()) %>
							        <% } %>
							    <% } else { %>
							        TIME TO BE DETERMINED
							    <% } %>
							</p>
					    </div>
					</div>

                    <div class="flex flex-col space-y-3">
					    <div class="flex space-x-3">
					        <a href="ActivityServlet?action=viewDetails&bookingID=<%= b.getBookingId() %>&serviceID=<%= b.getServiceId() %>"
							   class="relative z-10 flex-1 border border-gray-100 text-gray-400 py-4 rounded-2xl text-[10px] font-black uppercase tracking-widest text-center hover:bg-gray-50 hover:text-gray-900 transition-all">
							    View Details
							</a>
					        <button onclick="goToChat('<%= b.getBookingId() %>', '<%= b.getWorkerId() %>')" 
					                class="flex-1 deep-purple-bg text-white py-4 rounded-2xl text-[10px] font-black uppercase tracking-widest text-center hover:opacity-90 shadow-lg shadow-purple-200 transition-all">
					            Chat Worker
					        </button>
					    </div>
					
					    <a href="ActivityServlet?action=viewReceipt&bookingID=<%= b.getBookingId() %>&source=current" 
					       class="w-full flex items-center justify-center gap-2 py-4 rounded-2xl border-2 border-dashed border-purple-100 text-purple-400 font-black text-[10px] uppercase tracking-[0.2em] hover:bg-purple-50 hover:border-purple-200 transition-all">
					        <i class="fas fa-file-invoice-dollar text-sm"></i>
					        View Receipt
					    </a>
					</div>
                </div>
            <% } } else { %>
                <div class="text-center py-24 bg-white rounded-[3rem] border-2 border-dashed border-gray-100 empty-pattern">
                    <div class="w-32 h-32 bg-white rounded-[2.5rem] shadow-xl shadow-purple-50 flex items-center justify-center mx-auto mb-8 transform -rotate-6">
                        <i class="fas fa-calendar-plus text-4xl text-purple-200"></i>
                    </div>
                    <h3 class="font-black text-gray-900 text-2xl uppercase tracking-tight">Start your journey</h3>
                    <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mt-3 max-w-[200px] mx-auto leading-relaxed">
                        You have no active appointments at the moment.
                    </p>
                    <a href="authServlet?action=search" class="inline-block mt-10 bg-gray-900 text-white px-10 py-4 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl hover:bg-purple-600 transition-all active:scale-95">
                        Book a Service
                    </a>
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

	        <a href="ActivityServlet?action=current" class="flex flex-col items-center flex-1 transition text-[#9d3bad]">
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

    <script>
        function goToChat(bookingID, workerID) {
        	if (!workerID || workerID === 'null' || workerID === '') {
                showAlert();
                return;
            }
            window.location.href = 'MessagesController?view=chats';
        }
        
        function showAlert() {
            const modal = document.getElementById('customAlert');
            modal.classList.remove('hidden');
            setTimeout(() => {
                modal.firstElementChild.classList.remove('scale-95');
                modal.firstElementChild.classList.add('scale-100');
            }, 10);
        }

        function closeAlert() {
            const modal = document.getElementById('customAlert');
            modal.firstElementChild.classList.remove('scale-100');
            modal.firstElementChild.classList.add('scale-95');
            setTimeout(() => {
                modal.classList.add('hidden');
            }, 200);
        }
    </script>

    <div id="customAlert" class="fixed inset-0 z-[100] hidden flex items-center justify-center bg-black/40 backdrop-blur-sm px-4">
	    <div class="bg-white rounded-[2.5rem] p-10 max-w-sm w-full shadow-2xl transform transition-all scale-95 border border-gray-100">
	        <div class="flex flex-col items-center text-center">
	            <div class="w-20 h-20 bg-purple-50 rounded-3xl flex items-center justify-center mb-6">
	                <i class="fas fa-user-clock text-3xl deep-purple-text"></i>
	            </div>
	            <h3 class="text-2xl font-black text-gray-900 mb-2 uppercase tracking-tight">Assigning Worker</h3>
	            <p class="text-gray-400 text-xs font-bold uppercase tracking-widest leading-relaxed mb-8">
	                A worker will be assigned shortly. Chat will open once confirmed!
	            </p>
	            <button onclick="closeAlert()" 
	                    class="w-full deep-purple-bg text-white font-black py-4 rounded-2xl shadow-lg shadow-purple-100 hover:opacity-90 transition-all uppercase tracking-widest text-[10px]">
	                Got it
	            </button>
	        </div>
	    </div>
	</div>
</body>
</html>