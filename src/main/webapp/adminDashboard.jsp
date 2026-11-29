<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="lumenaModel.admin" %>
<%@ page import="lumenaDAO.adminDAO" %>
<%
    // 1. Session & Security
    admin user = (admin) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    
    if (user == null || !"Admin".equals(role)) {
        response.sendRedirect("adminAuth.jsp");
        return;
    }
    
    String adminIdentifier = user.getUserId();

    adminDAO dao = new adminDAO();
    
    // 2. Fix: Retrieve missing Company information using existing DAO methods
    String companyId = (String) session.getAttribute("companyId");
    String companyName = (String) session.getAttribute("companyName");

    if (companyId == null) {
        // Fetch ID using admin's unique user_ID (e.g., U13)
        companyId = dao.getCompanyIdByAdmin(user.getUserId());
        session.setAttribute("companyId", companyId);
    }

    if (companyName == null && companyId != null) {
        // Fetch Name using the companyId found above
        companyName = dao.getCompanyName(companyId);
        session.setAttribute("companyName", companyName);
    }
    
    // Revenue and Jobs
    Map<String, Object> kpis = dao.getDashboardKPIs(companyId);
    List<Map<String, Object>> performanceList = dao.getWorkerRevenuePerformance(companyId);
    double revenue = (kpis != null && kpis.get("totalRevenue") != null) ? (double) kpis.get("totalRevenue") : 0.0;
    int totalJobs = (kpis != null && kpis.get("totalJobsCompleted") != null) ? (int) kpis.get("totalJobsCompleted") : 0;
    double avgRating = dao.getCompanyAverageRating(companyId);

    String activeTab = request.getParameter("tab") != null ? request.getParameter("tab") : "performance";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | <%= companyName %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        .deep-purple-bg { background-color: #9d3bad; }
        .glass-card { background: white; border: 2px solid #eee; }
        .revenue-bar {
	        height: 100%;
	        background: linear-gradient(90deg, #9d3bad, #702a7c); /* Deep purple gradient */
	        border-radius: 9999px;
	        transition: width 1.5s cubic-bezier(0.1, 0.5, 0.2, 1); /* Smooth slide-in */
	    }
	    .main-content-box {
	        background: white;
	        border-radius: 24px;
	        border: 1px solid #f3f4f6;
	        box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
	    }
	    .leaderboard-card {
	        background: white;
	        border-radius: 2.5rem;
	        border: 1px solid #f3f4f6;
	        box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.02);
	    }
	    .avatar-circle {
	        width: 40px;
	        height: 40px;
	        display: flex;
	        align-items: center;
	        justify-center;
	        border-radius: 12px;
	        font-weight: 700;
	        font-size: 0.75rem;
	        text-transform: uppercase;
	    }
	    /* Dynamic gradient for the bars */
	    .revenue-bar-fill {
	        height: 100%;
	        border-radius: 9999px;
	        background: linear-gradient(90deg, #9d3bad 0%, #c1a0e0 100%);
	        box-shadow: 0 2px 4px rgba(157, 59, 173, 0.2);
	    }
    </style>
</head>
<body class="min-h-screen pb-24">

    <header class="bg-white border-b sticky top-0 z-30">
	    <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
	        <div class="flex items-center space-x-3">
	            <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
	            <div class="border-l pl-3 border-gray-200">
	                <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">
	                   Admin ID: <%= adminIdentifier %>
	                </span>
	                <span class="text-sm font-bold text-gray-800 uppercase">
	                    <%= (companyName != null) ? companyName : "Partner Portal" %>
	                </span>
	            </div>
	        </div>
	        
	        <a href="javascript:void(0);" onclick="openLogoutModal()" class="text-[10px] font-bold text-red-500 hover:bg-red-50 px-4 py-2 rounded-full border border-red-100 transition">
	            LOGOUT
	        </a>
	    </nav>
	</header>

    <main class="container mx-auto p-6 md:p-8">
        <% if ("performance".equals(activeTab)) { %>
            <div class="mb-8">
                <h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">Analytics Overview</h1>
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Key Performance Indicators</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div class="glass-card p-8 rounded-[2.5rem] shadow-sm">
                    <div class="w-12 h-12 bg-green-50 text-green-600 rounded-2xl flex items-center justify-center mb-6">
                        <i class="fas fa-coins text-xl"></i>
                    </div>
                    <h3 class="text-gray-400 text-[10px] font-bold uppercase tracking-widest mb-1">Total Revenue</h3>
                    <p class="text-3xl font-black text-gray-900">RM <%= String.format("%.2f", revenue) %></p>
                </div>

                <div class="glass-card p-8 rounded-[2.5rem] shadow-sm">
                    <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-2xl flex items-center justify-center mb-6">
                        <i class="fas fa-briefcase text-xl"></i>
                    </div>
                    <h3 class="text-gray-400 text-[10px] font-bold uppercase tracking-widest mb-1">Completed Jobs</h3>
                    <p class="text-3xl font-black text-gray-900"><%= totalJobs %></p>
                </div>

                <div class="glass-card p-8 rounded-[2.5rem] shadow-sm">
                    <div class="w-12 h-12 bg-yellow-50 text-yellow-600 rounded-2xl flex items-center justify-center mb-6">
                        <i class="fas fa-star text-xl"></i>
                    </div>
                    <h3 class="text-gray-400 text-[10px] font-bold uppercase tracking-widest mb-1">Avg Rating</h3>
                    <p class="text-3xl font-black text-gray-900"><%= String.format("%.1f", avgRating) %> <span class="text-sm text-gray-400">/ 5.0</span></p>
                </div>
                
                <div class="main-content-box p-8 bg-white rounded-[2.5rem] border border-gray-100 shadow-sm mt-8 col-span-full">
				    <div class="flex flex-col md:flex-row md:items-center justify-between mb-8 gap-4">
				        <div>
				            <h3 class="text-xl font-black text-gray-900 tracking-tight">Specialist Revenue Leaderboard</h3>
				            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Individual contribution tracking</p>
				        </div>
				        <div class="flex items-center gap-2 bg-purple-50 px-4 py-2 rounded-2xl">
				            <i class="fas fa-bullseye deep-purple-text text-xs"></i>
				            <span class="text-[10px] font-black deep-purple-text uppercase tracking-widest">Monthly Target: RM 2,000.00</span>
				        </div>
				    </div>
				
				    <div class="space-y-4">
				        <% 
				            if(performanceList != null && !performanceList.isEmpty()) { 
				                int rank = 1;
				                for(Map<String, Object> p : performanceList) { 
				                    Object revObj = p.get("revenue");
				                    double rev = (revObj != null) ? (Double) revObj : 0.0;
				                    double width = Math.min((rev / 2000) * 100, 100); 
				                    String name = (String)p.get("workerName");
				                    // Get first initial for avatar
				                    String initial = (name != null && !name.isEmpty()) ? name.substring(0,1).toUpperCase() : "?";
				        %>
				            <div class="group flex items-center gap-6 p-4 rounded-3xl hover:bg-gray-50 transition-all duration-300 border border-transparent hover:border-gray-100">
				                <div class="flex items-center gap-4 min-w-[100px]">
				                    <span class="text-sm font-black text-gray-300 group-hover:text-purple-600 transition-colors">#<%= rank++ %></span>
				                    <div class="w-10 h-10 rounded-xl bg-purple-100 flex items-center justify-center text-purple-600 font-bold text-xs">
				                        <%= initial %>
				                    </div>
				                </div>
				
				                <div class="flex-grow">
				                    <div class="flex justify-between items-center mb-2">
				                        <span class="text-xs font-bold text-gray-700 uppercase tracking-wide"><%= name %></span>
				                        <div class="flex items-center gap-2">
				                            <span class="text-[10px] text-gray-400 font-bold uppercase">Revenue</span>
				                            <span class="text-sm font-black deep-purple-text">RM <%= String.format("%.2f", rev) %></span>
				                        </div>
				                    </div>
				                    <div class="w-full bg-gray-100 rounded-full h-3 overflow-hidden">
				                        <div class="revenue-bar transition-all duration-1000" style="width: <%= width %>%"></div>
				                    </div>
				                </div>
				
				                <div class="hidden md:block min-w-[60px] text-right">
				                    <span class="text-[10px] font-black text-gray-400"><%= (int)width %>%</span>
				                </div>
				            </div>
				        <% 
				                } 
				            } else { 
				        %>
				            <div class="text-center py-16">
				                <i class="fas fa-users-slash text-gray-200 text-5xl mb-4"></i>
				                <p class="text-gray-400 text-xs font-bold uppercase tracking-widest">No specialist data found</p>
				            </div>
				        <% } %>
				    </div>
				</div>
            </div>
        <% } else { %>
            <div class="flex flex-col items-center justify-center py-24 text-gray-300">
                <i class="fas fa-layer-group text-5xl mb-4"></i>
                <p class="text-xs font-bold uppercase tracking-[0.3em]">Section coming soon</p>
            </div>
        <% } %>
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 z-40 h-20">
	    <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
	        <a href="adminDashboard.jsp" class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("adminDashboard.jsp") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <i class="fas fa-chart-bar text-xl mb-1"></i>
	            <span class="text-[10px] font-bold uppercase tracking-widest">Performance</span>
	        </a>
	
	        <a href="workerAdmin.jsp" class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("workerAdmin.jsp") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <i class="fas fa-th-large text-xl mb-1"></i>
	            <span class="text-[10px] font-bold uppercase tracking-widest">Worker</span>
	        </a>
	
	        <a href="bookingAdmin.jsp" class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("bookingAdmin.jsp") ? "text-[#9d3bad]" : "text-gray-300" %>">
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

</body>
</html>