<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.user, lumenaModel.Booking, java.util.*, java.text.SimpleDateFormat" %>

<%
    // 1. Data Retrieval (Logic Preserved)
    user currentUser = (user) session.getAttribute("user");
    List<Booking> history = (List<Booking>) request.getAttribute("performanceBookings");
    
    if (history == null) {
        response.sendRedirect("workerServlet?view=performance");
        return;
    }
    
    String workerID = currentUser.getUserId();
    
    String fName = "", lName = "";
	fName = (currentUser.getFirstName() != null) ? currentUser.getFirstName() : "";
	lName = (currentUser.getLastName() != null) ? currentUser.getLastName() : "";

    // 2. Performance Logic (Logic Preserved)
    int completedJobsCount = 0;
    double totalEarned = 0;
    double totalStars = 0;
    int ratedCount = 0;
    Map<String, List<Booking>> groupedByName = new HashMap<>();
    
    for(Booking b : history) {
        if("Completed".equalsIgnoreCase(b.getStatus())) {
            completedJobsCount++;
            totalEarned += b.getFixedRate();
            if(b.getRating() > 0) {
                totalStars += b.getRating();
                ratedCount++;
            }
        }
        groupedByName.computeIfAbsent(b.getServiceName(), k -> new ArrayList<>()).add(b);
    }
    
    double avgRating = (ratedCount > 0) ? totalStars / ratedCount : 0.0;
    int totalJobsAssigned = history.size(); 
    double successRate = (totalJobsAssigned > 0) 
                         ? ((double) completedJobsCount / totalJobsAssigned) * 100 
                         : 0.0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Performance Data | LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        body { font-family: 'Poppins', sans-serif; background: #fcfcfc; padding-bottom: 6rem; }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: #9d3bad; }
        
        /* Dashboard Glass Style */
        .glass-card { background: white; border: 1px solid #f3f4f6; border-radius: 2.5rem; }
        
        /* Toggle Switch Styling */
        .toggle-switch { position: relative; display: inline-block; width: 44px; height: 22px; }
        .toggle-switch input { opacity: 0; width: 0; height: 0; }
        .slider {
            position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0;
            background-color: #e5e7eb; transition: .4s; border-radius: 34px;
        }
        .slider:before {
            position: absolute; content: ""; height: 16px; width: 16px; left: 3px; bottom: 3px;
            background-color: white; transition: .4s; border-radius: 50%;
        }
        input:checked + .slider { background-color: #10b981; }
        input:checked + .slider:before { transform: translateX(22px); }

        .stat-card { transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); }
        .stat-card:hover { transform: translateY(-5px); }
    </style>
</head>

<body class="min-h-screen">
    <header class="bg-white border-b sticky top-0 z-30">
        <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Worker ID: <%= workerID %></span>
                    <span class="text-sm font-bold text-gray-800 uppercase"><%= (fName + " " + lName).toUpperCase() %></span>
                </div>
            </div>
            
            <div class="flex items-center space-x-6">
                <div class="flex items-center space-x-2">
                    <span id="status-label" class="text-[10px] font-black text-green-600 uppercase tracking-widest">ONLINE</span>
                    <label class="toggle-switch">
                        <input type="checkbox" id="online-toggle" checked>
                        <span class="slider"></span>
                    </label>
                </div>
                <a href="javascript:void(0);" onclick="openLogoutModal()" class="text-[10px] font-bold text-red-500 hover:bg-red-50 px-4 py-2 rounded-full border border-red-100 transition">LOGOUT</a>
            </div>
        </nav>
    </header>

    <main class="container mx-auto p-6 md:p-8">
        <div id="performance-content">
            <div class="mb-10">
                <h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">Performance Metrics</h1>
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Summary of your professional growth</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-12">
                <div class="stat-card glass-card p-8 border-t-4 border-t-amber-400">
                    <p class="text-[10px] text-gray-400 font-black uppercase tracking-widest mb-4">Service Quality</p>
                    <div class="flex items-center space-x-3">
                        <h3 class="text-4xl font-black text-gray-900 tracking-tight"><%= String.format("%.1f", avgRating) %></h3>
                        <div class="flex flex-col">
                            <i class="fas fa-star text-amber-400 text-sm"></i>
                            <span class="text-[8px] font-bold text-gray-300 uppercase tracking-tighter">Avg Stars</span>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card glass-card p-8 border-t-4 border-t-green-500">
                    <p class="text-[10px] text-gray-400 font-black uppercase tracking-widest mb-4">Gross Earnings</p>
                    <div class="flex items-baseline space-x-1">
                        <span class="text-sm font-black text-gray-400">RM</span>
                        <h3 class="text-4xl font-black text-gray-900 tracking-tight"><%= String.format("%.2f", totalEarned) %></h3>
                    </div>
                </div>

                <div class="stat-card glass-card p-8 border-t-4 border-t-purple-600">
                    <p class="text-[10px] text-gray-400 font-black uppercase tracking-widest mb-4">Success Rate</p>
                    <div class="flex items-baseline justify-between mb-4">
                        <h3 class="text-4xl font-black text-gray-900 tracking-tight"><%= (int) successRate %>%</h3>
                        <span class="text-[9px] font-bold text-gray-400 uppercase"><%= completedJobsCount %> / <%= totalJobsAssigned %> Jobs</span>
                    </div>
                    <div class="w-full bg-gray-50 h-2 rounded-full overflow-hidden">
                        <div class="bg-purple-600 h-full rounded-full" style="width: <%= successRate %>%"></div>
                    </div>
                </div>
            </div>

            <div class="glass-card overflow-hidden">
                <div class="p-8 border-b border-gray-50 flex items-center justify-between">
                    <h2 class="text-sm font-black text-gray-800 uppercase tracking-widest">Service Breakdown</h2>
                    <span class="text-[10px] font-bold text-gray-400">Performance by Category</span>
                </div>
                
                <div class="overflow-x-auto">
                    <table class="w-full text-left">
                        <thead>
                            <tr class="text-[10px] uppercase tracking-[0.15em] text-gray-400 bg-gray-50/50">
                                <th class="p-6 font-bold">Service Category</th>
                                <th class="p-6 font-bold text-center">Quality Score</th>
                                <th class="p-6 font-bold text-center">Revenue Generated</th>
                                <th class="p-6 font-bold text-right">Insights</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-50">
                            <% if (groupedByName == null || groupedByName.isEmpty()) { %>
                                <tr>
                                    <td colspan="4" class="p-16 text-center">
                                        <div class="w-16 h-16 bg-gray-50 rounded-2xl flex items-center justify-center mx-auto mb-4">
                                            <i class="fas fa-inbox text-gray-200 text-xl"></i>
                                        </div>
                                        <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">No service data available yet</p>
                                    </td>
                                </tr>
                            <% } else { 
                                for (Map.Entry<String, List<Booking>> entry : groupedByName.entrySet()) { 
                                    String sName = entry.getKey();
                                    List<Booking> jobs = entry.getValue();
                                    double sStars = 0; int sRated = 0; double sEarned = 0;
                                    for(Booking j : jobs) {
                                        if("Completed".equalsIgnoreCase(j.getStatus())) {
                                            sEarned += j.getFixedRate();
                                            if(j.getRating() > 0) { sStars += j.getRating(); sRated++; }
                                        }
                                    }
                                    double nameAvg = (sRated > 0) ? sStars / sRated : 0.0;
                            %>
                            <tr class="hover:bg-gray-50/50 transition duration-200">
                                <td class="p-6">
                                    <div class="font-bold text-gray-800 text-sm tracking-tight"><%= sName %></div>
                                </td>
                                <td class="p-6 text-center">
                                    <div class="inline-flex items-center px-3 py-1.5 bg-amber-50 text-amber-600 rounded-xl text-[10px] font-black uppercase tracking-widest">
                                        <%= nameAvg > 0 ? String.format("%.1f", nameAvg) : "N/A" %>
                                        <i class="fas fa-star ml-1.5 text-[8px]"></i>
                                    </div>
                                </td>
                                <td class="p-6 text-center font-black text-gray-700 text-sm tracking-tight">
                                    RM <%= String.format("%.2f", sEarned) %>
                                </td>
                                <td class="p-6 text-right">
                                    <a href="workerDashboardServlet?action=viewFeedback&serviceName=<%= java.net.URLEncoder.encode(sName, "UTF-8") %>" 
                                       class="px-4 py-2 rounded-xl bg-purple-50 text-[10px] font-black uppercase tracking-widest text-purple-600 hover:bg-purple-600 hover:text-white transition duration-200">
                                        View Reviews
                                    </a>
                                </td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div id="offline-message" class="hidden glass-card p-20 text-center border-2 border-dashed border-gray-100">
            <div class="w-20 h-20 bg-gray-50 rounded-3xl flex items-center justify-center mx-auto mb-8 text-gray-300">
                <i class="fas fa-eye-slash text-2xl"></i>
            </div>
            <h2 class="text-xl font-black text-gray-900 mb-2">Privacy Mode Active</h2>
            <p class="text-gray-400 text-xs font-bold uppercase tracking-widest mt-2">Go online to view live analytics</p>
        </div>
    </main>
    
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
	                   class="w-full bg-rose-500 hover:bg-rose-600 uppercase text-white font-bold py-4 rounded-2xl transition duration-200 shadow-lg shadow-rose-200">
	                    Yes, Log me out
	                </a>
	                
	                <button onclick="closeLogoutModal()" 
	                        class="w-full bg-gray-50 hover:bg-gray-100 uppercase text-gray-600 font-bold py-4 rounded-2xl transition duration-200">
	                    Nevermind, stay
	                </button>
	            </div>
	        </div>
	    </div>
	</div>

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

    <script>
        // Toggle Logic Preserved
        const toggle = document.getElementById('online-toggle');
        const statusLabel = document.getElementById('status-label');
        const content = document.getElementById('performance-content');
        const offline = document.getElementById('offline-message');

        toggle.addEventListener('change', function() {
            const isOnline = this.checked;
            statusLabel.textContent = isOnline ? 'ONLINE' : 'OFFLINE';
            statusLabel.className = isOnline ? 'text-[10px] font-black text-green-600 uppercase tracking-widest' : 'text-[10px] font-black text-gray-400 uppercase tracking-widest';
            content.classList.toggle('hidden', !isOnline);
            offline.classList.toggle('hidden', isOnline);
        });
        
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
</body>
</html>