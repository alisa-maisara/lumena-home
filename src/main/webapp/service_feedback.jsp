<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.user, lumenaModel.Booking, java.util.*, java.text.SimpleDateFormat" %>

<%
	lumenaModel.user currentUser = (lumenaModel.user) session.getAttribute("user");
	String userRole = (String) session.getAttribute("role");
	
	if (currentUser == null || !"worker".equalsIgnoreCase(userRole)) {
	    response.sendRedirect("workerAuth.jsp");
	    return;
	}
    String serviceName = request.getParameter("serviceName");
    // Logic Preserved: In a real scenario, you'd fetch this list from your servlet/DAO
    List<Booking> reviews = (List<Booking>) request.getAttribute("serviceReviews");
    
    if (serviceName == null) {
        response.sendRedirect("workerDashboardServlet?action=performance");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Feedback | LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background: #fcfcfc; padding-bottom: 6rem; }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: #9d3bad; }
        
        /* Dashboard Glass Style */
        .glass-card { background: white; border: 1px solid #f3f4f6; border-radius: 2.5rem; }
        
        .review-card { transition: all 0.3s ease; }
        .review-card:hover { border-color: #9d3bad; transform: translateY(-2px); }
        
        .star-rating { color: #fbbf24; }
    </style>
</head>
<body class="min-h-screen">

    <header class="bg-white border-b sticky top-0 z-30">
        <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
            <div class="flex items-center space-x-4">
                <a href="workerDashboardServlet?action=performance" class="w-10 h-10 flex items-center justify-center rounded-xl bg-gray-50 text-gray-400 hover:text-purple-600 transition">
                    <i class="fas fa-arrow-left"></i>
                </a>
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Customer Feedback</span>
                    <span class="text-sm font-bold text-gray-800 uppercase"><%= serviceName %></span>
                </div>
            </div>
        </nav>
    </header>

    <main class="container mx-auto p-6 md:p-8">
        <div class="mb-10">
            <h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">Service Reviews</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Insights from your completed sessions</p>
        </div>

        <div class="space-y-6 max-w-4xl">
            <% 
            if (reviews == null || reviews.isEmpty()) { 
            %>
                <div class="glass-card p-20 text-center border-2 border-dashed border-gray-100">
                    <div class="w-20 h-20 bg-gray-50 rounded-3xl flex items-center justify-center mx-auto mb-6 text-gray-200">
                        <i class="fas fa-comment-slash text-2xl"></i>
                    </div>
                    <h2 class="text-lg font-black text-gray-900 mb-2">No Reviews Yet</h2>
                    <p class="text-gray-400 text-[10px] font-bold uppercase tracking-widest">Feedback will appear here after customers rate your work</p>
                </div>
            <% 
            } else { 
                for (Booking b : reviews) {
            %>
                <div class="glass-card p-8 review-card shadow-sm shadow-gray-100/50">
                    <div class="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-6">
                        <div class="flex items-center gap-4">
                            <div class="w-12 h-12 rounded-2xl bg-purple-50 flex items-center justify-center text-purple-600">
                                <i class="fas fa-user-circle text-xl"></i>
                            </div>
                            <div>
                                <p class="font-black text-gray-900 tracking-tight"><%= b.getCustomerFirstName() %> <%= b.getCustomerLastName() %></p>
                                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.15em]">
                                    <% if (b.getBookingDate() != null) { %>
                                        <%= new SimpleDateFormat("EEE, dd MMM yyyy").format(b.getBookingDate()) %>
                                    <% } else { %>
                                        Date Unavailable
                                    <% } %>
                                </p>
                            </div>
                        </div>
                        
                        <div class="flex items-center self-start md:self-center gap-1 bg-amber-50 px-4 py-2 rounded-2xl">
                            <span class="text-amber-600 font-black text-sm"><%= b.getRating() %></span>
                            <div class="flex gap-0.5 ml-1">
                                <% for(int i=0; i<5; i++) { %>
                                    <i class="fas fa-star text-[10px] <%= (i < b.getRating()) ? "text-amber-400" : "text-gray-200" %>"></i>
                                <% } %>
                            </div>
                        </div>
                    </div>
                    
                    <div class="bg-gray-50/50 p-6 rounded-3xl border border-gray-50 relative">
                        <i class="fas fa-quote-left text-gray-100 absolute top-4 left-4 text-2xl"></i>
                        <p class="text-gray-600 text-sm italic leading-relaxed relative z-10 pl-2">
                            <%= (b.getRatingComment() != null && !b.getRatingComment().isEmpty()) ? b.getRatingComment() : "Customer left a rating without a specific comment." %>
                        </p>
                    </div>
                </div>
            <% 
                } 
            } 
            %>
        </div>
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto px-6">
            <a href="workerDashboardServlet?action=dashboard" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-th-large text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Jobs</span>
            </a>
            <a href="workerDashboardServlet?action=viewSchedule" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-calendar-check text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Schedule</span>
            </a>
            <a href="workerDashboardServlet?action=performance" class="flex flex-col items-center flex-1 text-purple-600">
                <i class="fas fa-chart-bar text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Data</span>
            </a>
            <a href="profile_worker.jsp" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-user text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Me</span>
            </a>
        </div>
    </nav>

</body>
</html>