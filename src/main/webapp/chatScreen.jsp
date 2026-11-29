<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="lumenaModel.customer" %>
<% 
    customer userObj = (customer) session.getAttribute("user");
    String customerName = (userObj != null) ? userObj.getFirstName() : "there";
    String workerName = request.getParameter("workerName");
    if (workerName == null) workerName = "LUMENA Support";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | Chat with <%= workerName %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root {
            --primary-color: #c1a0e0;
            --secondary-color: #9d3bad;
        }
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc;
            height: 100vh;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background-color: var(--secondary-color); }
        
        #chatContainer {
            flex: 1;
            overflow-y: auto;
            padding: 24px;
            background-color: #fcfcfc;
            display: flex;
            flex-direction: column;
            gap: 16px;
            scroll-behavior: smooth;
        }
        
        /* Message Bubble Styles matching the Dashboard aesthetic */
        .msg-wrapper { display: flex; width: 100%; }
        .msg-user { justify-content: flex-end; }
        .msg-bot { justify-content: flex-start; }
        
        .bubble {
            padding: 14px 20px;
            max-width: 85%;
            font-size: 13px;
            font-weight: 500;
            line-height: 1.5;
            word-wrap: break-word;
        }
        .bubble-user { 
            background-color: var(--secondary-color); 
            color: white; 
            border-radius: 1.5rem 1.5rem 0.25rem 1.5rem;
            shadow: 0 10px 15px -3px rgba(157, 59, 173, 0.2);
        }
        .bubble-bot { 
            background-color: white; 
            color: #1f2937; 
            border-radius: 1.5rem 1.5rem 1.5rem 0.25rem;
            border: 1px solid #f3f4f6;
            shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
        }

        .support-card {
            border-radius: 2rem;
            border: 1px solid #f3f4f6;
            background: white;
        }
    </style>
</head>
<body>

    <header class="p-6 bg-white border-b border-gray-100 flex items-center shrink-0 z-10">
        <a href="MessagesController?view=chats" class="mr-4 w-10 h-10 flex items-center justify-center rounded-xl hover:bg-gray-50 text-gray-400 transition-colors">
            <i class="fas fa-arrow-left"></i>
        </a>
        <div>
            <h1 class="font-black text-gray-900 uppercase tracking-tight leading-none"><%= workerName %></h1>
            <div class="flex items-center gap-1.5 mt-1">
                <span class="w-1.5 h-1.5 rounded-full bg-emerald-500 animate-pulse"></span>
                <p class="text-[9px] font-black text-gray-400 uppercase tracking-[0.15em]">Online</p>
            </div>
        </div>
    </header>

    <% if ("LUMENA Support".equalsIgnoreCase(workerName)) { %>
        <div class="px-6 py-4 bg-white border-b border-gray-100 shrink-0">
            <div class="support-card p-6 shadow-sm">
                <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4">Quick Actions</p>
                <div class="flex flex-wrap gap-2 mb-6">
                    <button onclick="askQuickQuestion('How do I track my booking?')" class="border-2 border-purple-50 text-purple-600 px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest hover:bg-purple-600 hover:text-white transition-all">Track Booking</button>
                    <button onclick="askQuickQuestion('Can I change my service date?')" class="border-2 border-purple-50 text-purple-600 px-4 py-2 rounded-xl text-[10px] font-black uppercase tracking-widest hover:bg-purple-600 hover:text-white transition-all">Change Date</button>
                </div>
                
                <div class="flex flex-col gap-3">
                    <textarea id="supportInput" 
                              class="w-full bg-gray-50 border-none rounded-2xl p-4 text-xs font-medium focus:ring-2 focus:ring-purple-100 resize-none outline-none" 
                              rows="2" 
                              placeholder="Describe your issue..."></textarea>
                    <button onclick="sendSupportMessage()" class="deep-purple-bg text-white py-4 rounded-2xl text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100 hover:opacity-90 transition-all active:scale-[0.98]">
                        <i class="fas fa-paper-plane mr-2"></i> Send to Support
                    </button>
                </div>
            </div>
        </div>
    <% } %>

    <div id="chatContainer">
        <% if (!"LUMENA Support".equalsIgnoreCase(workerName)) { %>
            <div class="msg-wrapper msg-bot">
                <div class="bubble bubble-bot">
                    Hello <span class="text-purple-600 font-bold"><%= customerName %></span>, I am from <span class="font-bold"><%= workerName %></span>. How can I help you today?
                </div>
            </div>
        <% } %>
    </div>

    <% if (!"LUMENA Support".equalsIgnoreCase(workerName)) { %>
    <div class="bg-white border-t border-gray-100 p-6 pb-10 shrink-0">
        <div class="flex items-center gap-4 bg-gray-50 p-2 rounded-[2rem] border border-gray-100">
            <button class="w-10 h-10 flex items-center justify-center text-gray-400 hover:text-purple-600 transition-colors">
                <i class="fas fa-plus-circle text-xl"></i>
            </button>
            <input type="text" id="messageInput" 
                   onkeypress="if(event.key === 'Enter') sendFakeMessage()"
                   placeholder="Write a message..." 
                   class="flex-grow bg-transparent border-none px-2 py-3 text-xs font-semibold text-gray-700 outline-none placeholder:text-gray-300">
            <button onclick="sendFakeMessage()" class="w-12 h-12 deep-purple-bg text-white rounded-[1.25rem] flex items-center justify-center shadow-lg shadow-purple-100 active:scale-90 transition-all">
                <i class="fas fa-paper-plane text-sm"></i>
            </button>
        </div>
    </div>
    <% } %>

    <script>
        function appendMessage(text, isUser) {
            const container = document.getElementById('chatContainer');
            if (!container) return;

            const wrapper = document.createElement('div');
            wrapper.className = isUser ? "msg-wrapper msg-user animate-in slide-in-from-right duration-300" : "msg-wrapper msg-bot animate-in slide-in-from-left duration-300";

            const bubble = document.createElement('div');
            bubble.className = isUser ? "bubble bubble-user shadow-lg shadow-purple-100" : "bubble bubble-bot shadow-sm";
            bubble.innerText = text;

            wrapper.appendChild(bubble);
            container.appendChild(wrapper);

            container.scrollTop = container.scrollHeight;
        }

        function askQuickQuestion(q) {
            appendMessage(q, true);
            setTimeout(() => {
                let r = q.includes('track') ? "You can track the live status of your service in the 'Activity' tab." : "Certainly! Please provide your Booking ID so I can assist you better.";
                appendMessage(r, false);
            }, 800);
        }

        function sendSupportMessage() {
            const el = document.getElementById('supportInput');
            if(el.value.trim()) {
                appendMessage(el.value, true);
                el.value = "";
                setTimeout(() => appendMessage("LUMENA Support: We've received your request. An agent will be with you shortly.", false), 1000);
            }
        }

        function sendFakeMessage() {
            const el = document.getElementById('messageInput');
            if(el.value.trim()) {
                appendMessage(el.value, true);
                el.value = "";
                setTimeout(() => appendMessage("Worker: Noted on that! I'll update you as soon as possible.", false), 1000);
            }
        }

        // Auto-scroll on load
        window.onload = () => {
            const container = document.getElementById('chatContainer');
            container.scrollTop = container.scrollHeight;
        }
    </script>
</body>
</html>