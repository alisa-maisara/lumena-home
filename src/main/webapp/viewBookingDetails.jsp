<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.Booking, java.text.SimpleDateFormat" %>
<%
    Booking booking = (Booking) request.getAttribute("booking");
    if (booking == null) { 
        response.sendRedirect("ActivityServlet?action=current"); 
        return; 
    }
    
    SimpleDateFormat fullDate = new SimpleDateFormat("EEEE, dd MMM yyyy");
    SimpleDateFormat timeOnly = new SimpleDateFormat("hh:mm a");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | Booking Details</title>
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
        }
        .deep-purple-text { color: var(--secondary-color); } 
        .deep-purple-bg { background-color: var(--secondary-color); } 
        
        .detail-card {
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
        }
    </style>
</head>
<body class="flex flex-col">
    <%@ include file="navbar.jsp" %>

    <main class="container mx-auto px-6 py-10 max-w-lg flex-grow">
        <a href="ActivityServlet?action=current" class="inline-flex items-center text-gray-400 mb-8 font-black text-[10px] uppercase tracking-[0.2em] hover:text-purple-600 transition-colors">
            <i class="fas fa-arrow-left mr-2"></i> Back to Activity
        </a>

        <div class="detail-card p-8 md:p-10">
            <div class="flex justify-between items-start mb-10">
                <div>
                    <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Service Details</span>
                    <h1 class="text-3xl font-black text-gray-900 uppercase tracking-tight">
                        <%= booking.getServiceName() != null ? booking.getServiceName() : "Service" %>
                    </h1>
                    <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mt-2">BOOKING ID: <%= booking.getBookingId() %></p>
                </div>
                <span class="px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest bg-purple-50 deep-purple-text border border-purple-100">
                    <%= booking.getStatus() %>
                </span>
            </div>

            <div class="space-y-8">
                <div class="flex items-center p-6 bg-gray-50 rounded-[2rem] border border-gray-100">
                    <div class="w-12 h-12 rounded-2xl deep-purple-bg flex items-center justify-center text-white mr-5 shadow-lg shadow-purple-100">
                        <i class="fas fa-calendar-day"></i>
                    </div>
                    <div>
                        <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">Appointment Schedule</p>
                        <p class="text-sm font-black text-gray-800 uppercase">
                            <%= (booking.getBookingDate() != null) ? fullDate.format(booking.getBookingDate()) : "Date TBD" %>
                        </p>
                        <p class="text-xs font-bold text-purple-600 mt-0.5 uppercase">
                            at <%= (booking.getStartHour() != null) ? timeOnly.format(booking.getStartHour()) : "TBD" %>
                        </p>
                    </div>
                </div>

                <div class="pt-2">
                    <h3 class="text-[10px] font-black text-gray-400 uppercase tracking-[0.2em] mb-3">Request Description</h3>
                    <div class="bg-white border border-gray-100 p-6 rounded-3xl">
                        <p class="text-gray-600 text-sm leading-relaxed font-medium">
                            <%= booking.getDescription() != null ? booking.getDescription() : "No description provided." %>
                        </p>
                    </div>
                    <div class="mt-4 flex items-center gap-2">
                        <span class="w-1.5 h-1.5 rounded-full deep-purple-bg"></span>
                        <p class="text-[10px] text-gray-300 font-black uppercase tracking-widest">Catalog Code: <%= booking.getServiceId() %></p>
                    </div>
                </div>
            </div>
        </div>

        <div class="mt-10 space-y-4">
            <button onclick="goToChat('<%= booking.getBookingId() %>', '<%= booking.getWorkerId() %>')" 
                    class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl shadow-purple-200 flex items-center justify-center hover:opacity-95 transition-all active:scale-[0.98]">
                <i class="fas fa-comment-dots mr-2 text-sm"></i> Chat with Worker
            </button>
            
			<% 
			    String status = booking.getStatus();
			    boolean isActionable = !"Cancelled".equalsIgnoreCase(status) 
			                        && !"Completed".equalsIgnoreCase(status)
			                        && !"En Route".equalsIgnoreCase(status) 
			                        && !"On Site".equalsIgnoreCase(status);
			
			    if (isActionable) { 
			%>
			    <button onclick="showCancelModal()" class="w-full text-rose-500 font-black text-[10px] uppercase tracking-[0.2em] py-4 hover:bg-rose-50 rounded-2xl transition-all">
			        Cancel Booking
			    </button>
			<% } else if ("En Route".equalsIgnoreCase(status) || "On Site".equalsIgnoreCase(status)) { %>
			    <div class="flex items-center justify-center gap-2 py-4">
                    <i class="fas fa-lock text-gray-300 text-xs"></i>
                    <p class="text-center text-[10px] text-gray-400 font-black uppercase tracking-widest">
                        Cancellation unavailable during service
                    </p>
                </div>
			<% } %>
        </div>
    </main>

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
                <button onclick="closeAlert()" class="w-full deep-purple-bg text-white font-black py-4 rounded-2xl shadow-lg shadow-purple-100 hover:opacity-90 transition-all uppercase tracking-widest text-[10px]">
                    Got it
                </button>
            </div>
        </div>
    </div>

    <div id="cancelModal" class="fixed inset-0 z-[100] hidden flex items-center justify-center bg-black/40 backdrop-blur-sm px-4">
	    <div class="bg-white rounded-[2.5rem] p-10 max-w-sm w-full shadow-2xl transform transition-all scale-95 border border-gray-100">
	        <div class="flex flex-col items-center text-center">
	            <div class="w-20 h-20 bg-rose-50 rounded-3xl flex items-center justify-center mb-6">
	                <i class="fas fa-exclamation-triangle text-3xl text-rose-500"></i>
	            </div>
	            <h3 class="text-2xl font-black text-gray-900 mb-2 uppercase tracking-tight">Cancel Booking?</h3>
	            <p class="text-gray-400 text-xs font-bold uppercase tracking-widest leading-relaxed mb-8">
	                This action cannot be undone. Any paid amounts will be refunded to your account automatically.
	            </p>
	            <div class="flex flex-col w-full space-y-3">
	                <button onclick="confirmCancellation()" class="w-full bg-rose-500 text-white font-black py-4 rounded-2xl shadow-lg shadow-rose-200 hover:bg-rose-600 transition-all uppercase tracking-widest text-[10px]">
	                    Yes, Cancel It
	                </button>
	                <button onclick="closeCancelModal()" class="w-full bg-gray-50 text-gray-600 font-black py-4 rounded-2xl hover:bg-gray-100 transition-all uppercase tracking-widest text-[10px]">
	                    Nevermind
	                </button>
	            </div>
	        </div>
	    </div>
	</div>

    <form id="cancelForm" action="ActivityServlet" method="POST" style="display:none;">
        <input type="hidden" name="action" value="cancelBooking">
        <input type="hidden" name="bookingID" value="<%= booking.getBookingId() %>">
    </form>

    <script>
	    function goToChat(bookingID, workerID) {
	        if (!workerID || workerID === 'null' || workerID === '') {
	            showWorkerAlert();
	            return;
	        }
	        window.location.href = 'MessagesController?view=chats';
	    }
	
	    function showWorkerAlert() {
	        const modal = document.getElementById('customAlert');
	        modal.classList.remove('hidden');
	        setTimeout(() => modal.firstElementChild.classList.replace('scale-95', 'scale-100'), 10);
	    }
	    function closeAlert() {
	        const modal = document.getElementById('customAlert');
	        modal.firstElementChild.classList.replace('scale-100', 'scale-95');
	        setTimeout(() => modal.classList.add('hidden'), 200);
	    }
	
	    function showCancelModal() {
	        const modal = document.getElementById('cancelModal');
	        modal.classList.remove('hidden');
	        setTimeout(() => modal.firstElementChild.classList.replace('scale-95', 'scale-100'), 10);
	    }
	    function closeCancelModal() {
	        const modal = document.getElementById('cancelModal');
	        modal.firstElementChild.classList.replace('scale-100', 'scale-95');
	        setTimeout(() => modal.classList.add('hidden'), 200);
	    }
	    function confirmCancellation() {
	        document.getElementById('cancelForm').submit();
	    }
	</script>
</body>
</html>