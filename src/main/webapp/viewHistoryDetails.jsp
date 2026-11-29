<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.Booking, java.text.SimpleDateFormat" %>
<%
    Booking b = (Booking) request.getAttribute("booking");
    if (b == null) { 
        response.sendRedirect("ActivityServlet?action=history"); 
        return; 
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");
    SimpleDateFormat timeFmt = new SimpleDateFormat("hh:mm a");
    
    // Status Logic
    String status = b.getStatus();
    boolean isCancelled = "Cancelled".equalsIgnoreCase(status);
    boolean isDeclined = "Declined".equalsIgnoreCase(status);
    boolean isCompleted = "Completed".equalsIgnoreCase(status);
    
    // UI colors based on status
    String statusClass = "text-emerald-500 bg-emerald-50 border-emerald-100";
    if (isCancelled) statusClass = "text-rose-500 bg-rose-50 border-rose-100";
    if (isDeclined) statusClass = "text-orange-500 bg-orange-50 border-orange-100";
    
	lumenaDAO.BookingDAO bookingDAO = new lumenaDAO.BookingDAO();
    int existingRating = bookingDAO.getRatingValue(b.getBookingId());
    boolean hasBeenRated = (existingRating != -1);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | Booking History</title>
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
        .deep-purple-bg { background-color: var(--secondary-color); }
        .deep-purple-text { color: var(--secondary-color); }
        
        .glass-card {
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
        }

        /* Rating Star Animation */
        .star-rating label:hover,
        .star-rating label:hover ~ label,
        .star-rating input:checked ~ label {
            color: #fbbf24;
        }
    </style>
</head>
<body class="flex flex-col pb-24">
    <%@ include file="navbar.jsp" %>

    <main class="container mx-auto px-6 py-10 max-w-lg flex-grow">
        <a href="ActivityServlet?action=history" class="inline-flex items-center text-gray-400 mb-8 font-black text-[10px] uppercase tracking-[0.2em] hover:text-purple-600 transition-colors">
            <i class="fas fa-arrow-left mr-2"></i> Back to History
        </a>

        <div class="glass-card p-8 md:p-10">
            <div class="mb-10">
                <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Service Record</span>
                <h1 class="text-3xl font-black text-gray-900 uppercase tracking-tight leading-tight"><%= b.getServiceName() %></h1>
                <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mt-2">BOOKING ID: <%= b.getBookingId() %></p>
            </div>

            <% if (isDeclined) { %>
                <div class="mb-8 bg-orange-50 border border-orange-100 rounded-[2rem] p-6 flex items-start">
                    <div class="w-10 h-10 rounded-xl bg-white flex items-center justify-center shadow-sm mr-4 shrink-0">
                        <i class="fas fa-info-circle text-orange-500"></i>
                    </div>
                    <div>
                        <p class="text-[10px] font-black text-orange-800 uppercase tracking-widest">No providers found</p>
                        <p class="text-xs text-orange-600/80 mt-1 leading-relaxed font-medium">We couldn't assign a worker for this request. A full refund has been issued to your original payment method.</p>
                    </div>
                </div>
            <% } %>

            <div class="space-y-6">
                <div class="flex justify-between items-center border-b border-gray-50 pb-5">
                    <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest">Status</span>
                    <span class="px-4 py-1.5 rounded-lg text-[10px] font-black uppercase tracking-widest border <%= statusClass %>">
                        <%= status %>
                    </span>
                </div>
                <div class="flex justify-between items-center border-b border-gray-50 pb-5">
				    <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest">Time Slot</span>
				    <span class="text-sm font-black text-gray-800 uppercase tracking-tight">
				        <% if (b.getStartHour() != null) { %>
				            <%= timeFmt.format(b.getStartHour()) %>
				            <% if (b.getFinishHour() != null) { %>
				                <span class="mx-1 text-gray-300">-</span> 
				                <%= timeFmt.format(b.getFinishHour()) %>
				            <% } %>
				        <% } else { %>
				            N/A
				        <% } %>
				    </span>
				</div>
            </div>

            <a href="ActivityServlet?action=viewReceipt&bookingID=<%= b.getBookingId() %>" 
               class="mt-10 w-full flex items-center justify-center gap-3 border border-gray-100 py-5 rounded-2xl text-[10px] font-black text-gray-400 uppercase tracking-widest hover:bg-gray-50 hover:text-gray-900 transition-all">
                <i class="fas fa-file-invoice-dollar text-sm"></i> View Payment Receipt
            </a>
        </div>

        <% if(isCompleted) { %>
		    <div class="mt-8 glass-card p-8 md:p-10">
		        <% if (hasBeenRated) { %>
		            <div class="text-center py-4">
		                <div class="w-16 h-16 bg-emerald-50 text-emerald-500 rounded-3xl flex items-center justify-center mx-auto mb-6 shadow-inner">
		                    <i class="fas fa-check text-xl"></i>
		                </div>
		                <h3 class="font-black text-gray-900 uppercase tracking-tight text-xl mb-2">Review Submitted</h3>
		                <div class="flex justify-center space-x-1 text-yellow-400 mb-4">
		                    <% for(int i=1; i<=5; i++) { %>
		                        <i class="<%= (i <= existingRating) ? "fas" : "far" %> fa-star text-lg"></i>
		                    <% } %>
		                </div>
		                <p class="text-[10px] text-gray-400 font-black uppercase tracking-widest">Feedback Recorded</p>
		            </div>
		        <% } else { %>
		            <div class="text-center mb-8">
                        <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Feedback</span>
                        <h3 class="text-2xl font-black text-gray-900 uppercase tracking-tight">Rate Service</h3>
                    </div>

		            <form action="ActivityServlet" method="POST">
		                <input type="hidden" name="action" value="submitRating">
		                <input type="hidden" name="bookingID" value="<%= b.getBookingId() %>">
		                
		                <div class="flex flex-row-reverse justify-center gap-2 mb-8 star-rating">
		                    <% for(int i=5; i>=1; i--) { %>
		                        <input type="radio" name="rating" value="<%=i%>" id="s<%=i%>" class="hidden peer" required>
		                        <label for="s<%=i%>" class="text-4xl text-gray-100 cursor-pointer transition-all duration-300 hover:scale-125">
		                            <i class="fas fa-star"></i>
		                        </label>
		                    <% } %>
		                </div>

		                <textarea name="comment" 
                                  class="w-full bg-gray-50 border border-gray-100 rounded-[1.5rem] p-6 text-sm font-medium outline-none mb-6 focus:ring-2 focus:ring-purple-100 focus:bg-white transition-all resize-none" 
                                  rows="3"
                                  placeholder="How was the professional's performance?"></textarea>
		                
                        <button type="submit" 
                                class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl shadow-purple-200 hover:opacity-95 transition-all active:scale-[0.98]">
                            Submit Review
                        </button>
		            </form>
		        <% } %>
		    </div>
		<% } %>
    </main>
</body>
</html>