<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Capture 'from' parameter to know which login page to link back to
    String from = request.getParameter("from");
    if (from == null) from = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Account Recovery</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        body { 
            font-family: 'Poppins', sans-serif;
            background-image: url('images/cleaning.jpg');
            background-repeat: no-repeat;
            background-size: cover;      
            background-attachment: fixed;
            background-position: center;
        }
        
        .body-overlay {
            position: fixed;
            top:0; left:0; right:0; bottom:0;
            background: linear-gradient(135deg, rgba(255,255,255,0.85) 0%, rgba(157, 59, 173, 0.2) 100%);
            z-index: 0;
        }

        .glass-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 2.5rem;
        }

        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background-color: #9d3bad; }

        .input-field {
            transition: all 0.3s ease;
            border: 1px solid #f3f4f6;
            background-color: #f9fafb;
        }
        .input-field:focus {
            border-color: #9d3bad;
            box-shadow: 0 0 0 4px rgba(157, 59, 173, 0.1);
            outline: none;
        }

        #customModal {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(8px);
            z-index: 100;
            align-items: center;
            justify-content: center;
        }
    </style>
</head>

<body class="min-h-screen">
    <div class="body-overlay"></div>

    <%
        // Logic for the "Back" button preserved exactly
        String backUrl = "custAuth.jsp?tab=login";
        String backText = "Back to Login";
        if ("admin".equalsIgnoreCase(from)) {
            backUrl = "adminAuth.jsp?tab=login";
        } else if ("worker".equalsIgnoreCase(from)) {
            backUrl = "workerAuth.jsp";
        } else if (from.toLowerCase().contains("payment")) {
            backUrl = from;
            backText = "Back to Payment";
        }
    %>

    <header class="bg-white/90 backdrop-blur-md border-b sticky top-0 z-50">
	    <nav class="container mx-auto px-4 py-4 flex items-center justify-between">
	        <div class="flex items-center space-x-3">
	            <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
	            <div class="border-l pl-3 border-gray-200">
	                <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Account Recovery</span>
	                <span class="text-sm font-bold text-gray-800 uppercase">LUMENA HOME</span>
	            </div>
	        </div>
	        
	        <a href="<%= backUrl %>" class="text-[10px] font-bold text-gray-500 hover:text-purple-600 px-4 py-2 rounded-full border border-gray-100 transition uppercase tracking-widest">
	            <i class="fas fa-arrow-left mr-1"></i> <%= backText %>
	        </a>
	    </nav>
	</header>

    <div class="flex justify-center items-start pt-16 pb-20 px-4 relative z-10">
        <div class="w-full max-w-lg glass-card shadow-2xl overflow-hidden p-8 md:p-12">
            
            <% boolean showReset = "true".equals(request.getAttribute("showResetForm")); %>

            <div class="text-center mb-10">
                <div class="w-16 h-16 bg-purple-50 text-[#9d3bad] rounded-2xl flex items-center justify-center mx-auto mb-6 transform rotate-3">
                    <i class="fas <%= showReset ? "fa-key" : "fa-shield-alt" %> text-2xl"></i>
                </div>
             
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Security Verification</p>
                <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">
                    <%= showReset ? "Set New Password" : "Reset Your Access" %>
                </h2>
            </div>

            <% if (!showReset) { %>
                <form action="authServlet" method="POST" class="space-y-6">
                    <input type="hidden" name="action" value="forgotPassword">
                    <input type="hidden" name="from" value="<%= from %>">
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Registered Email</label>
                        <input type="email" name="email" required 
                               class="input-field w-full rounded-2xl p-4 text-sm" 
                               placeholder="e.g. user@lumena.com">
                    </div>
                    
                    <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50 uppercase text-xs tracking-widest">
                        Verify Identity
                    </button>
                </form>
            <% } else { %>
                <form action="authServlet" method="POST" class="space-y-6">
                    <input type="hidden" name="action" value="resetPassword">
                    <input type="hidden" name="email" value="<%= request.getAttribute("email") %>">
                    <input type="hidden" name="from" value="<%= from %>">
              
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">New Password</label>
                        <div class="relative">
                            <input type="password" id="newPass" name="newPassword" required 
                                   class="input-field w-full rounded-2xl p-4 text-sm" placeholder="••••••••">
                            <button type="button" onclick="togglePass('newPass', 'eyeNew')" class="absolute inset-y-0 right-4 flex items-center text-gray-300 hover:text-purple-600">
                                <i id="eyeNew" class="fas fa-eye"></i>
                            </button>
                        </div>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Confirm Password</label>
                        <input type="password" id="confirmPass" name="confirmPassword" required 
                               class="input-field w-full rounded-2xl p-4 text-sm" placeholder="••••••••">
                    </div>

                    <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50 uppercase text-xs tracking-widest">
                        Update Password
                    </button>
                </form>
            <% } %>
        </div>
    </div>

    <div id="customModal">
        <div class="bg-white p-8 rounded-[2.5rem] shadow-2xl text-center max-w-sm w-full mx-4 relative z-50 border border-gray-100">
            <div id="modalIconContainer" class="w-20 h-20 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
                <i id="modalIcon" class="fas fa-check-circle"></i>
            </div>
            <h3 id="modalTitle" class="text-2xl font-bold text-gray-900 mb-2"></h3>
            <p id="modalMsg" class="text-gray-500 text-sm mb-8 leading-relaxed"></p>
            <button onclick="closeMyModal()" class="w-full deep-purple-bg text-white py-4 rounded-2xl font-bold hover:opacity-90 transition text-xs uppercase tracking-widest">Continue</button>
        </div>
    </div>

    <script>
        let redirectUrl = "";
        
        function openMyModal(title, msg, url) {
            const modal = document.getElementById('customModal');
            const iconContainer = document.getElementById('modalIconContainer');
            const icon = document.getElementById('modalIcon');
            
            document.getElementById('modalTitle').innerText = title;
            document.getElementById('modalMsg').innerText = msg;
            redirectUrl = url;

            // Simple check to change icon color if it's an error
            if(title.toLowerCase().includes("error")) {
                iconContainer.className = "w-20 h-20 bg-rose-50 text-rose-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl";
                icon.className = "fas fa-exclamation-circle";
            } else {
                iconContainer.className = "w-20 h-20 bg-emerald-50 text-emerald-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl";
                icon.className = "fas fa-check-circle";
            }

            modal.style.display = 'flex';
        }

        function closeMyModal() {
            if (redirectUrl) window.location.href = redirectUrl;
            else document.getElementById('customModal').style.display = 'none';
        }

        function togglePass(inputId, iconId) {
            const input = document.getElementById(inputId);
            const icon = document.getElementById(iconId);
            if (input.type === "password") {
                input.type = "text";
                icon.classList.replace('fa-eye', 'fa-eye-slash');
            } else {
                input.type = "password";
                icon.classList.replace('fa-eye-slash', 'fa-eye');
            }
        }

        window.onload = function() {
            <% if (request.getAttribute("message") != null) { 
                   String msg = (String)request.getAttribute("message"); 
                   String rUrl = (String)request.getAttribute("redirectUrl");
            %>
                openMyModal("Success!", "<%= msg %>", "<%= rUrl != null ? rUrl : "" %>");
            <% } %>

            <% if (request.getAttribute("error") != null) { %>
                openMyModal("Error", "<%= request.getAttribute("error") %>", "");
            <% } %>
        };
    </script>
</body>
</html>