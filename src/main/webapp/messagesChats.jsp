<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="lumenaModel.Chat" %>
<%@ page import="lumenaModel.customer" %>
<%@ page import="lumenaModel.Notification" %>
<% 
    lumenaModel.customer cust = (lumenaModel.customer) request.getAttribute("customer");
	if (cust == null) { 
    	cust = (lumenaModel.customer) session.getAttribute("user"); 
	}
    if (cust == null) {
        cust = new lumenaModel.customer();
        cust.setFirstName("GUEST");
        cust.setLastName("USER");
    }
    
    String customerName = cust.getFirstName() + " " + cust.getLastName(); 

    List<Chat> chatsList = (List<Chat>) request.getAttribute("chatsList");
    Integer totalChatUnread = (Integer) request.getAttribute("totalUnreadCount");
    int chatUnreadCount = (totalChatUnread != null) ? totalChatUnread : 0;

    List<Notification> notifList = (List<Notification>) request.getAttribute("notificationsList");
    int notifUnreadCount = 0;
    if (notifList != null) {
        for(Notification n : notifList) { if(!n.isRead()) notifUnreadCount++; }
    } else {
        notifUnreadCount = 3; 
    }

    int totalCombinedUnread = chatUnreadCount + notifUnreadCount;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Chats</title>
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
        
        .chat-card {
            background: white;
            border-radius: 2rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .chat-card:hover {
            transform: translateY(-2px);
            border-color: #e5e7eb;
            box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.04);
        }
    </style>
</head>
<body class="min-h-screen flex flex-col pb-24">

    <%@ include file="navbar.jsp" %>
    
    <div class="bg-white px-6 pt-10 pb-6 border-b border-gray-100">
        <div class="container mx-auto max-w-2xl">
            <h1 class="text-3xl font-black text-gray-900 tracking-tight uppercase">Messages</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mt-1">Chat with your service providers</p>
            
            <div class="flex bg-gray-100/50 p-1.5 rounded-[2rem] mt-8 border border-gray-100">
                <a href="MessagesController?view=chats" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest deep-purple-bg text-white shadow-lg shadow-purple-200">
                    Chats <span class="ml-1 opacity-75">(<%= chatUnreadCount %>)</span>
                </a>
                <a href="MessagesController?view=notifications" class="flex-1 py-4 text-center rounded-[1.5rem] text-[10px] font-black uppercase tracking-widest text-gray-400 hover:text-purple-600 transition-all">
                    Notifications
                </a>
            </div>
        </div>
    </div>

    <main class="flex-grow container mx-auto max-w-2xl px-6 py-8">
    	<% 
        	if (chatsList != null && !chatsList.isEmpty()) {
            	for (Chat chat : chatsList) {
                	String chatUrl = "chatScreen.jsp?workerName=" + java.net.URLEncoder.encode(chat.getParticipantName(), "UTF-8");
    	%>
                	<a href="<%= chatUrl %>" class="chat-card flex items-center p-5 mb-4 group">
                        <div class="w-14 h-14 rounded-2xl bg-purple-50 flex items-center justify-center text-purple-500 mr-5 shrink-0 group-hover:scale-110 transition-transform">
                            <i class="fas fa-user-circle text-2xl"></i>
                        </div>

                    	<div class="flex-1 min-w-0">
                            <div class="flex justify-between items-start mb-1">
                        	    <h3 class="text-sm font-black text-gray-900 uppercase tracking-tight truncate"><%= chat.getParticipantName() %></h3>
                                <span class="text-[9px] font-black text-gray-300 uppercase tracking-widest ml-2"><%= chat.getLastMessageTime() %></span>
                            </div>
                        	<p class="text-xs text-gray-500 truncate font-medium"><%= chat.getLastMessage() %></p> 
                    	</div>

                    	<% if (chat.getUnreadCount() > 0) { %>
                        	<span class="ml-4 bg-rose-500 text-white text-[10px] font-black w-6 h-6 rounded-xl flex items-center justify-center shadow-lg shadow-rose-100">
                            	<%= chat.getUnreadCount() %>
                        	</span>
                    	<% } %>
                        <i class="fas fa-chevron-right text-gray-200 ml-4 text-xs"></i>
                	</a>
    	<%
            	} 
        	} else { 
    	%>
        	<div class="text-center py-20 bg-white rounded-[2.5rem] border border-gray-100 mt-4">
                <div class="w-20 h-20 bg-gray-50 rounded-[2rem] flex items-center justify-center mx-auto mb-6">
                    <i class="fas fa-comments text-2xl text-gray-200"></i>
                </div>
                <h3 class="font-black text-gray-900 text-lg uppercase tracking-tight">No active chats</h3>
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-widest mt-2">Start a conversation from your active bookings.</p>
            </div>
    	<% } %>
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
        document.addEventListener('DOMContentLoaded', () => {
            const headerDisplayNameElement = document.getElementById('headerDisplayName');
            if (headerDisplayNameElement) { 
                headerDisplayNameElement.textContent = "<%= customerName %>".toUpperCase();
            }
        });
    </script>
</body>
</html>