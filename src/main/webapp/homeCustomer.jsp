<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="lumenaModel.customer"%>
<%@ page import="java.util.List" %>
<%@ page import="lumenaModel.Service" %>
<%@ page import="lumenaServlet.MessageControllerServlet" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Customer Homepage</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">

    <style>
        :root {
            --primary-color: #c1a0e0;
            --secondary-color: #9d3bad;
        }
        /* Matching adminDashboard.jsp background  */
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc;
            min-height: 100vh;
            padding-bottom: 72px;
        }
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background-color: var(--secondary-color); }
        
        .bottom-nav {
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            height: 72px;
            box-shadow: 0 -5px 10px rgba(0, 0, 0, 0.05);
            z-index: 50;
        }

        /* Hero section matching dashboard card style [cite: 244, 282] */
		.hero-gradient {
		    background: linear-gradient(135deg, #9d3bad 0%, #c1a0e0 100%);
            border-radius: 2.5rem;
		}
		
		/* Glassmorphism for Search Bar [cite: 134, 170] */
		.glass-search {
		    background: rgba(255, 255, 255, 0.95);
		    backdrop-filter: blur(10px);
		    border: 1px solid #f3f4f6;
            border-radius: 2rem;
		}
		
		/* Category Blocks matching avatar-circle logic [cite: 245, 283] */
		.filter-block {
		    background: white;
		    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
		    border: 1px solid #f3f4f6;
		}
		
		.filter-block:hover {
		    transform: translateY(-5px);
		    background-color: #fcfaff;
		    border-color: var(--secondary-color);
		    box-shadow: 0 10px 15px -3px rgba(157, 59, 173, 0.1);
		}
		
		.scrollbar-hide::-webkit-scrollbar { display: none; }
		.scrollbar-hide { -ms-overflow-style: none; scrollbar-width: none; }
		
		/* Service Card matching admin leaderboard cards [cite: 244, 256, 284] */
		.service-card {
		    background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s ease;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
		}
		
		.service-card:hover {
		    transform: scale(1.01);
		    box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.05);
		}
        
		.active-filter {
		    background-color: var(--secondary-color) !important;
		    border-color: var(--secondary-color) !important;
		}
		.active-filter i, .active-filter span {
		    color: white !important;
		}
    </style>
</head>
<body class="flex flex-col">

    <%
	    if (session.getAttribute("user") == null) {
	        response.sendRedirect("custAuth.jsp?tab=login");
	        return;
	    }
	%>

	<%@ include file="navbar.jsp" %>
	
	<%
	    String addr = (loggedInUser != null && loggedInUser.getAddress() != null) 
	                  ? loggedInUser.getAddress() : "Location not set";
		Integer chatUnreadObj = (Integer) request.getAttribute("totalUnreadCount");
		int chatUnreadCount = (chatUnreadObj != null) ? chatUnreadObj : 3; 
		int totalCombinedUnread = chatUnreadCount + 3;
	%>

    <% if ("true".equals(request.getParameter("added"))) { %>
	    <div id="toast" class="fixed top-24 left-1/2 transform -translate-x-1/2 z-[100] bg-emerald-500 text-white px-8 py-4 rounded-2xl shadow-2xl flex items-center animate-bounce font-bold">
	        <i class="fas fa-check-circle mr-3 text-xl"></i> Service added to your list!
	    </div>
	    <script>
	        setTimeout(() => { document.getElementById('toast').style.opacity = '0'; }, 2500);
	        setTimeout(() => { document.getElementById('toast').style.display = 'none'; }, 3000);
	    </script>
	<% } %>

    <main class="container mx-auto px-6 py-8 flex-grow">
    
        <div class="mb-12 p-10 hero-gradient text-white shadow-xl relative overflow-hidden">
	        <div class="relative z-10">
                <p class="text-[10px] text-purple-100 font-bold uppercase tracking-[0.2em] mb-1">Welcome back</p>
	            <h1 class="text-3xl md:text-5xl font-black mb-2 leading-tight"><%= fName %>! 👋</h1>
	            <p class="text-purple-100 text-sm opacity-90 max-w-md font-medium uppercase tracking-widest">
	                Find your premium home professional today. 
	            </p>
	        </div>
	        <div class="absolute -right-16 -bottom-16 w-64 h-64 bg-white opacity-10 rounded-full"></div>
	    </div>
	
	    <div class="relative -mt-20 mb-14 z-20 px-4">
	        <div class="glass-search p-5 shadow-2xl flex flex-col md:flex-row items-center gap-3">
	            <div class="relative flex-grow w-full">
	                <i class="fas fa-map-marker-alt absolute left-5 top-1/2 -translate-y-1/2 text-purple-400"></i>
	                <% 
	                    String displayLocation = (request.getAttribute("searchedLocation") != null) ?
	                    (String)request.getAttribute("searchedLocation") : addr; 
	                %>
	                <input type="text" id="locationInput" value="<%= displayLocation %>" 
	                       placeholder="Enter your area (e.g. Shah Alam)" 
	                       class="w-full pl-12 pr-12 py-5 bg-gray-50 border-none rounded-2xl text-gray-700 focus:ring-2 focus:ring-[#9d3bad] font-semibold transition-all">
	                
	                <button id="clearSearch" onclick="clearSearchField()" 
	                        class="absolute right-5 top-1/2 -translate-y-1/2 text-gray-300 hover:text-red-500 <%= displayLocation.isEmpty() ? "hidden" : "" %>">
	                    <i class="fas fa-times-circle"></i>
	                </button>
	            </div>
	            
	            <button id="searchBtn" onclick="performSearch()" class="deep-purple-bg text-white py-5 px-12 rounded-2xl font-black uppercase tracking-widest shadow-lg hover:opacity-95 transition-all flex items-center justify-center min-w-[180px] group">
	                <span id="searchBtnText" class="flex items-center">
	                    <i class="fas fa-search mr-2 group-hover:scale-110 transition-transform"></i> Find Help
	                </span>
	                <span id="searchBtnSpinner" class="hidden">
	                    <i class="fas fa-circle-notch animate-spin mr-2"></i> Searching...
	                </span>
	            </button>
	        </div>
	    </div>
		
		<div class="mb-14">
		    <div class="flex justify-start md:justify-center space-x-5 overflow-x-auto pb-6 scrollbar-hide px-2">
		        
		        <div id="filter-all" onclick="filterByCategory('')" class="filter-block flex-shrink-0 w-32 h-32 rounded-3xl flex flex-col items-center justify-center text-center cursor-pointer shadow-sm">
		            <i class="fas fa-th-large text-2xl text-gray-400 mb-2"></i>
		            <span class="text-[10px] font-black text-gray-600 uppercase tracking-widest">All Services</span>
		        </div>
		
		        <div id="filter-Maintenance" onclick="filterByCategory('Maintenance')" class="filter-block flex-shrink-0 w-32 h-32 rounded-3xl flex flex-col items-center justify-center text-center cursor-pointer shadow-sm">
		            <i class="fas fa-wrench text-2xl text-purple-600 mb-2"></i>
		            <span class="text-[10px] font-black text-gray-600 uppercase tracking-widest">Maintenance</span>
		        </div>
		
		        <div id="filter-Plumbing" onclick="filterByCategory('Plumbing')" class="filter-block flex-shrink-0 w-32 h-32 rounded-3xl flex flex-col items-center justify-center text-center cursor-pointer shadow-sm">
		            <i class="fas fa-faucet text-2xl text-purple-600 mb-2"></i>
		            <span class="text-[10px] font-black text-gray-600 uppercase tracking-widest">Plumbing</span>
		        </div>
		
		        <div id="filter-Cleaning" onclick="filterByCategory('Cleaning')" class="filter-block flex-shrink-0 w-32 h-32 rounded-3xl flex flex-col items-center justify-center text-center cursor-pointer shadow-sm">
		            <i class="fas fa-broom text-2xl text-purple-600 mb-2"></i>
		            <span class="text-[10px] font-black text-gray-600 uppercase tracking-widest">Cleaning</span>
		        </div>
		        
		    </div>
		</div>

	    <div class="flex items-center justify-between mb-8">
            <div>
	            <h2 class="text-2xl font-black text-gray-900 tracking-tight uppercase">Available Services</h2>
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Verified Professionals Only</p>
            </div>
	    </div>
	
	    <div class="grid grid-cols-1 gap-6">
	        <%
	            List<Service> services = (List<Service>) request.getAttribute("serviceList");
	            if (services != null && !services.isEmpty()) {
	                for (Service s : services) {
	                    double avgRating = s.getAvgRating();
	                    int reviewCount = s.getTotalReviews();
	        %>
	        <div class="service-card p-6 flex flex-col md:flex-row justify-between items-center gap-8">
	            <div class="flex-grow">
	                <div class="flex items-center gap-2 mb-3">
	                    <span class="bg-emerald-50 text-emerald-600 text-[10px] font-black px-3 py-1.5 rounded-xl uppercase tracking-widest">Verified Provider</span>
	                </div>
	                <h3 class="text-2xl font-black text-gray-900 mb-1"><%= s.getServiceName() %></h3>
	                
	                <div class="flex items-center gap-2 mb-5">
	                    <div class="flex text-yellow-400 text-xs">
	                        <% for(int i=1; i<=5; i++) { %>
	                            <i class="<%= i <= avgRating ? "fas" : "far" %> fa-star"></i>
	                        <% } %>
	                    </div>
	                    <span class="text-gray-400 text-[11px] font-black uppercase tracking-tighter">(<%= String.format("%.1f", avgRating) %> • <%= reviewCount %> Reviews)</span>
	                </div>
	
	                <div class="flex items-baseline gap-2">
	                    <span class="text-3xl font-black deep-purple-text">RM <%= String.format("%.2f", s.getFixedRate()) %></span>
	                    <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest"><%= s.getPriceUnit() %></span>
	                </div>
	            </div>
	
	            <div class="flex flex-col gap-3 w-full md:w-64">
	                <form action="BookingServlet" method="POST">
	                    <input type="hidden" name="action" value="addAndSchedule">
	                    <input type="hidden" name="serviceId" value="<%= s.getServiceID() %>">
	                    <button type="submit" class="w-full py-4 deep-purple-bg text-white rounded-2xl font-black uppercase tracking-widest text-xs shadow-lg shadow-purple-200/50 hover:opacity-90 transition-all active:scale-95">
	                        Book Now
	                    </button>
	                </form>
	
	                <div class="flex gap-3">
	                    <form action="BookingServlet" method="POST" class="flex-1">
	                        <input type="hidden" name="action" value="addSchedule">
	                        <input type="hidden" name="serviceId" value="<%= s.getServiceID() %>">
						    <input type="hidden" name="source" value="homeCustomer.jsp"> 
	                        <button type="submit" class="w-full py-3.5 border border-gray-100 text-gray-400 rounded-2xl font-black hover:bg-gray-50 hover:text-purple-600 transition-all">
	                            <i class="fas fa-plus"></i>
	                        </button>
	                    </form>
	                    <a href="MessagesController?view=chats" 
	                       class="flex-1 py-3.5 border border-gray-100 text-gray-400 rounded-2xl font-black text-center hover:bg-gray-50 hover:text-purple-600 transition-all flex items-center justify-center">
	                       <i class="far fa-comment-dots"></i>
	                    </a>
	                </div>
	            </div>
	        </div>
	        <%
	                }
	            } else {
	        %>
	        <div class="text-center py-20 bg-white rounded-[2.5rem] border border-gray-100 shadow-sm">
	            <div class="w-20 h-20 bg-gray-50 rounded-2xl flex items-center justify-center mx-auto mb-6 text-gray-300 text-3xl">
	                <i class="fas fa-search"></i>
	            </div>
	            <h3 class="text-xl font-black text-gray-900 mb-1 uppercase tracking-tight">No services found</h3>
	            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-widest">Try searching for a different area or service type.</p>
	        </div>
	        <% } %>
	    </div>
	</main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
	    <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
	        
	        <a href="authServlet?action=search" 
	           class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("homeCustomer.jsp") || request.getQueryString() != null && request.getQueryString().contains("action=search") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <i class="fas fa-home text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Home</span>
	        </a>
	
	        <a href="ActivityServlet?action=current" 
	           class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("ActivityServlet") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <i class="fas fa-calendar-alt text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Activity</span>
	        </a>
	
	        <a href="MessagesController?view=chats" 
	           class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("MessagesController") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <div class="relative">
	                <i class="fas fa-comments text-xl mb-1"></i>
	                <% if(totalCombinedUnread > 0) { %>
	                    <span class="absolute -top-1 -right-2 bg-red-500 text-white text-[8px] font-black w-4 h-4 rounded-full flex items-center justify-center border-2 border-white">
	                        <%= totalCombinedUnread %>
	                    </span>
	                <% } %>
	            </div>
	            <span class="text-[10px] font-black uppercase tracking-widest">Messages</span>
	        </a>
	
	        <a href="profile.jsp" 
	           class="flex flex-col items-center flex-1 transition <%= request.getRequestURI().contains("profile.jsp") ? "text-[#9d3bad]" : "text-gray-300" %>">
	            <i class="fas fa-user-circle text-xl mb-1"></i>
	            <span class="text-[10px] font-black uppercase tracking-widest">Profile</span>
	        </a>
	        
	    </div>
	</nav>

<a href="addSchedule.jsp" class="fixed bottom-24 right-6 z-50 deep-purple-bg shadow-2xl hover:scale-110 transition flex items-center justify-center w-14 h-14 rounded-2xl">
    <i class="fas fa-calendar-plus text-white text-xl"></i>
</a>

    <script>
	    function filterByCategory(categoryName) {
	        const location = document.getElementById('locationInput').value;
	        window.location.href = "authServlet?action=search&category=" + encodeURIComponent(categoryName) + "&location=" + encodeURIComponent(location);
	    }
    	
    	function clearSearchField() {
    	    const input = document.getElementById('locationInput');
    	    input.value = ""; 
    	    performSearch(); 
    	}

    	document.getElementById('locationInput').addEventListener('input', function() {
    	    const clearBtn = document.getElementById('clearSearch');
    	    if (this.value.length > 0) {
    	        clearBtn.classList.remove('hidden');
    	    } else {
    	        clearBtn.classList.add('hidden');
    	    }
    	}); 	
    	
    	document.getElementById('locationInput').addEventListener('keypress', function (e) {
            if (e.key === 'Enter') {
                performSearch();
            }
        });

        function performSearch() {
            const loc = document.getElementById('locationInput').value;
            const btn = document.getElementById('searchBtn');
            const text = document.getElementById('searchBtnText');
            const spinner = document.getElementById('searchBtnSpinner');

            btn.disabled = true;
            btn.classList.add('opacity-75', 'cursor-not-allowed');
            text.classList.add('hidden');
            spinner.classList.remove('hidden');

            window.location.href = "authServlet?action=search&location=" + encodeURIComponent(loc);
        }
        
        window.onload = function() {
            const urlParams = new URLSearchParams(window.location.search);
            const activeCat = urlParams.get('category');

            let targetId = "filter-all"; 
            
            // Updated logic to match new categories
            if (activeCat === 'Maintenance') targetId = "filter-Maintenance";
            else if (activeCat === 'Plumbing') targetId = "filter-Plumbing";
            else if (activeCat === 'Cleaning') targetId = "filter-Cleaning";

            const activeElement = document.getElementById(targetId);
            if (activeElement) {
                activeElement.classList.add('active-filter');
            }
        };
    </script>

</body>
</html>