<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="lumenaModel.Service" %>
<%@ page import="lumenaEJB.ServiceEJB" %>

<%
    // 1. DATA FROM SERVLET (Forwarded from ServiceServlet)
    List<Service> services = (List<Service>) request.getAttribute("services");
    String selectedType = (String) request.getAttribute("selectedType");
    String locationSearch = (String) request.getAttribute("locationSearch");

    // 2. FALLBACK: If user accesses page directly, fetch all services via EJB
    if (services == null) {
        ServiceEJB serviceEJB = new ServiceEJB();
        services = serviceEJB.getFilteredServices(null, null);
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Services List</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        
        /* adminDashboard.jsp Styling Constants */
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        .accent-color { color: #c1a0e0; }
        
        .main-content-box {
            background: white;
            border-radius: 24px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .glass-card { 
            background: white; 
            border: 2px solid #eee; 
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .input-field {
            transition: all 0.2s ease;
            border: 1px solid #f3f4f6;
            background-color: #fafafa;
        }
        .input-field:focus {
            border-color: #9d3bad;
            background-color: #fff;
            box-shadow: 0 0 0 4px rgba(157, 59, 173, 0.1);
            outline: none;
        }

        .floating-cart { 
            position: fixed; bottom: 30px; right: 30px; width: 64px; height: 64px; 
            border-radius: 20px; display: flex; align-items: center; justify-content: center; z-index: 50; 
        }
    </style>
</head>
<body class="min-h-screen flex flex-col pb-20">

    <nav class="p-4 shadow-lg bg-white sticky top-0 z-20">
        <div class="container mx-auto flex items-center justify-between">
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
        </div>
    </nav>
    
    <% if ("true".equals(request.getParameter("added"))) { %>
	    <div id="toast" class="fixed top-24 right-5 z-50 deep-purple-bg text-white px-8 py-4 rounded-2xl shadow-2xl flex items-center animate-bounce font-bold text-xs uppercase tracking-widest">
	        <i class="fas fa-check-circle mr-3"></i> Service added to your list!
	    </div>
	    <script>
	        setTimeout(() => { document.getElementById('toast').style.display = 'none'; }, 3000);
	    </script>
	<% } %>

<main class="container mx-auto px-4 py-12 flex-grow max-w-6xl">
    <form method="GET" action="ServiceServlet" class="main-content-box flex flex-col md:flex-row items-center justify-center gap-6 mb-16 p-8 bg-white">
        <input type="hidden" name="action" value="search">
        
        <div class="w-full md:flex-1">
            <label class="block text-[10px] font-black deep-purple-text uppercase tracking-widest mb-2 ml-1">Service Type</label>
            <select name="serviceType" class="input-field w-full p-4 rounded-xl text-sm font-bold text-gray-700 appearance-none">
                <option value="">All Categories</option>
                <option value="Cleaning" <%= "Cleaning".equals(selectedType) ? "selected" : "" %>>Cleaning</option>
                <option value="Plumbing" <%= "Plumbing".equals(selectedType) ? "selected" : "" %>>Plumbing</option>
                <option value="Maintenance" <%= "Maintenance".equals(selectedType) ? "selected" : "" %>>Maintenance</option>
            </select>
        </div>
        
        <div class="w-full md:flex-1">
            <label class="block text-[10px] font-black deep-purple-text uppercase tracking-widest mb-2 ml-1">Location</label>
            <div class="relative">
                <input type="text" name="location" placeholder="e.g. Shah Alam" 
                       value="<%= locationSearch != null ? locationSearch : "" %>" 
                       class="input-field w-full p-4 rounded-xl text-sm font-bold text-gray-700">
                <i class="fas fa-location-dot absolute right-4 top-1/2 -translate-y-1/2 text-purple-200"></i>
            </div>
        </div>

        <div class="w-full md:w-auto self-end">
            <button type="submit" class="deep-purple-bg text-white py-4 px-10 rounded-xl font-black text-[10px] uppercase tracking-[0.2em] hover:opacity-90 transition w-full shadow-xl shadow-purple-100">
                <i class="fas fa-magnifying-glass mr-2"></i> SEARCH
            </button>
        </div>
    </form>
    
    <div class="mb-10 px-2">
        <h2 class="text-3xl font-black text-gray-900 tracking-tight">
            <%= (locationSearch == null || locationSearch.isEmpty()) ? "All Available Services" : "Results in " + locationSearch %>
        </h2>
        <div class="h-1 w-20 deep-purple-bg mt-2 rounded-full"></div>
    </div>
    
    <div class="grid grid-cols-1 gap-6">
        <%
            if (services != null && !services.isEmpty()) {
                for (Service s : services) {
        %>
        <div class="glass-card p-8 rounded-[2.5rem] flex flex-col md:flex-row justify-between items-center group">
            <div class="flex-1 w-full">
                <div class="flex items-center gap-3 mb-3">
                    <span class="bg-purple-50 text-[#9d3bad] text-[9px] font-black px-3 py-1 rounded-full uppercase tracking-widest border border-purple-100">
                        <%= s.getServiceType() %>
                    </span>
                </div>
                <h3 class="text-2xl font-black text-gray-900 tracking-tight group-hover:deep-purple-text transition-colors duration-300">
                    <%= s.getServiceName() %>
                </h3>
                
                <div class="flex items-center space-x-3 mt-2">
                    <div class="flex text-yellow-400 text-[10px]">
                    <% 
                        int fullStars = (int) s.getAvgRating();
                        for(int i=0; i<5; i++) {
                            if(i < fullStars) { %> <i class="fas fa-star mr-0.5"></i> <% } 
                            else { %> <i class="far fa-star mr-0.5"></i> <% }
                        } 
                    %>
                    </div>
                    <span class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                        <%= String.format("%.1f", s.getAvgRating()) %> Rating • <%= s.getTotalReviews() %> Reviews
                    </span>
                </div>

                <div class="mt-6 flex items-baseline gap-1">
                    <span class="text-3xl font-black text-gray-900 tracking-tighter">
                        RM<%= s.getFixedRate() != null ? String.format("%.2f", s.getFixedRate()) : "0.00" %>
                    </span>
                    <span class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">/ <%= s.getPriceUnit() %></span>
                </div>
            </div>

            <div class="flex flex-col sm:flex-row md:flex-col gap-3 mt-8 md:mt-0 w-full md:w-auto">
			    <form action="<%= request.getContextPath() %>/BookingServlet" method="POST" class="w-full">
			        <input type="hidden" name="action" value="addAndSchedule">
			        <input type="hidden" name="serviceId" value="<%= s.getServiceID() %>">
			        <button type="submit" class="deep-purple-bg text-white py-4 px-8 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] w-full shadow-lg shadow-purple-100 hover:-translate-y-1 transition-all">
			            Schedule Now
			        </button>
			    </form>
			
			    <form action="<%= request.getContextPath() %>/BookingServlet" method="POST" class="w-full">
			        <input type="hidden" name="action" value="addSchedule">
			        <input type="hidden" name="serviceId" value="<%= s.getServiceID() %>">
			        <button type="submit" class="bg-white deep-purple-text border-2 border-purple-100 py-4 px-8 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] w-full hover:bg-gray-50 transition-all">
			            <i class="fas fa-plus mr-2"></i> Add to List
			        </button>
			    </form>
			</div>
        </div>
        <%
                }
            } else {
        %>
        <div class="main-content-box py-24 text-center">
            <div class="w-20 h-20 bg-gray-50 text-gray-200 rounded-3xl flex items-center justify-center mx-auto mb-6">
                <i class="fas fa-search-location text-3xl"></i>
            </div>
            <h3 class="text-lg font-black text-gray-900 tracking-tight">No services match your search</h3>
            <p class='text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mt-2'>Try a different location or check your spelling</p>
            <a href="ServiceServlet?action=search" class="mt-6 inline-block deep-purple-text font-black text-[10px] uppercase tracking-widest hover:underline">Reset Search</a>
        </div>
        <% } %>
    </div>
</main>

<a href="addSchedule.jsp" class="floating-cart deep-purple-bg shadow-2xl shadow-purple-300 hover:scale-110 hover:-rotate-3 transition-all">
    <i class="fas fa-calendar-days text-white text-xl"></i>
</a>

</body>
</html>