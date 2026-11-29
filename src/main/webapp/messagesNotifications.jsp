<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="lumenaModel.Notification" %>
<%@ page import="lumenaModel.customer" %>
<% 
    customer userObj = (customer) session.getAttribute("user");
    
	//1. Get the list from the request (sent by Servlet)
	List<Notification> notificationsList = (List<Notification>) request.getAttribute("notificationsList");
	
	// 2. If Servlet didn't send it, create the 3 dummy ones
	if (notificationsList == null || notificationsList.isEmpty()) {
	    notificationsList = new ArrayList<>();
	    notificationsList.add(new Notification("Payment Successful", "Your payment for Order #1234 has been confirmed.", "2 hours ago", "fa-check-circle", false));
	    notificationsList.add(new Notification("New Promotion", "Get 20% off on your next booking!", "5 hours ago", "fa-tag", false));
	    notificationsList.add(new Notification("Security Alert", "New login detected.", "Yesterday", "fa-shield-alt", false));
	}
	
	// 3. Calculate Notification unread (should be 2 based on dummy data above)
	int notifUnreadCount = 0;
	for(Notification n : notificationsList) {
	    if(!n.isRead()) notifUnreadCount++;
	}
	
	// 4. Get Chat unread from Servlet (default to 3 if null)
	Integer chatUnreadObj = (Integer) request.getAttribute("totalUnreadCount");
	int chatUnreadCount = (chatUnreadObj != null) ? chatUnreadObj : 3;
	
	// 5. Combined Total (2 + 3 = 5, or however many you have)
	int totalCombinedUnread = chatUnreadCount + notifUnreadCount;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Notifications</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        :root {
            --primary-color: #c1a0e0;
            --secondary-color: #9d3bad;
        }
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc;
        }
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background-color: var(--secondary-color); }
        
        .notification-card {
            background: white;
            border-radius: 2rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .notification-unread {
            background: #ffffff;
            border-color: #f3e8ff;
            box-shadow: 0 10px 15px -3px rgba(157, 59, 173, 0.05);
        }
        .unread-dot {
            width: 8px;
            height: 8px;
            background-color: var(--secondary-color);
            border-radius: 50%;
            display: inline-block;
        }
    </style>
</head>
<body class="min-h-screen flex flex-col pb-24">

    <%@ include file="navbar.jsp" %>
    
    <div class="bg-white px-6 pt-10 pb-6 border-b border-gray-100">
        <div class="container mx-auto max-w-2xl">
            <h1 class="text-3xl font-black text-gray-900 tracking-tight uppercase">Updates</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mt-1">Stay informed on your services</p>
            
            <div class="flex bg-gray-100/50 p-1.5 rounded-[2rem] mt-8 border border-gray-100">
                <a href="MessagesController?view=chats" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest text-gray-400 hover:text-purple-600 transition-all">
                    Chats <span class="ml-1 opacity-75">(<%= chatUnreadCount %>)</span>
                </a>
                <a href="MessagesController?view=notifications" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest deep-purple-bg text-white shadow-lg shadow-purple-200">
                    Notifications
                </a>
            </div>
        </div>
    </div>

    <main class="flex-grow container mx-auto max-w-2xl px-6 py-8">
        <div class="space-y-4">
            <% for (int i = 0; i < notificationsList.size(); i++) { 
    			Notification n = notificationsList.get(i); %>
    
    			<div id="noti-<%= i %>" 
         			 onclick="markAsRead('<%= i %>')" 
         			 class="notification-card p-6 cursor-pointer flex items-start gap-5 <%= n.isRead() ? "opacity-60" : "notification-unread" %>">
        
        			<div id="icon-container-<%= i %>" class="w-12 h-12 rounded-2xl flex items-center justify-center shrink-0 transition-colors <%= n.isRead() ? "bg-gray-50 text-gray-300" : "bg-purple-50 text-purple-600" %>">
            			<i id="icon-<%= i %>" class="fas <%= n.getIconClass() %> text-lg"></i>
                    </div>
            
        			<div class="flex-grow min-w-0">
            			<div class="flex justify-between items-center mb-1">
                			<h3 class="text-sm font-black text-gray-900 uppercase tracking-tight truncate flex items-center gap-2">
                                <% if(!n.isRead()) { %><span class="unread-dot"></span><% } %>
                                <%= n.getTitle() %>
                            </h3>
                			<span class="text-[9px] font-black text-gray-300 uppercase tracking-widest shrink-0 ml-2"><%= n.getTimeAgo() %></span>
            			</div>
            			<p class="text-xs text-gray-500 font-medium leading-relaxed"><%= n.getContent() %></p>
        			</div>
                    <i class="fas fa-chevron-right text-gray-100 text-[10px] self-center ml-2"></i>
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

	        <a href="MessagesController?view=chats" class="flex flex-col items-center flex-1 transition text-[#9d3bad]">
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
	    function markAsRead(index) {
	        const notiElement = document.getElementById('noti-' + index);
	        const iconContainer = document.getElementById('icon-container-' + index);
	        const unreadDot = notiElement.querySelector('.unread-dot');
	        const badge = document.querySelector('.fixed .bg-rose-500');
	
	        if (notiElement.classList.contains('notification-unread')) {
	            // Visual update to "read" state
	            notiElement.classList.remove('notification-unread');
	            notiElement.classList.add('opacity-60');
	            
	            iconContainer.classList.remove('bg-purple-50', 'text-purple-600');
	            iconContainer.classList.add('bg-gray-50', 'text-gray-300');
                
                if(unreadDot) unreadDot.remove();
	
	            // Update Badge
	            if (badge) {
	                let count = parseInt(badge.innerText);
	                if (count > 1) {
	                    badge.innerText = count - 1;
	                } else {
	                    badge.remove();
	                }
	            }
	        }
	    }
	</script>
</body>
</html>