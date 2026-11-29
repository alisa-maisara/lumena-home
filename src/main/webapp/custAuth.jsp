<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Capture 'from' parameter from URL
    String from = request.getParameter("from");
    if (from == null) from = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>LUMENA HOME | Customer Portal</title>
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
    }
    
    .body-overlay {
        position: fixed;
        top:0; left:0; right:0; bottom:0;
        background: linear-gradient(135deg, rgba(255,255,255,0.8) 0%, rgba(157, 59, 173, 0.2) 100%);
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

    .tab-button {
        padding: 1.25rem 0;
        cursor: pointer; 
        font-weight: 700; 
        transition: all 0.4s ease;
        text-transform: uppercase; 
        letter-spacing: 1px; 
        font-size: 0.75rem;
        color: #9ca3af;
    }
    .tab-active { 
        color: #9d3bad;
        border-bottom: 3px solid #9d3bad; 
    }
    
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
        background: rgba(0, 0, 0, 0.4);
        backdrop-filter: blur(4px);
        z-index: 100;
        align-items: center;
        justify-content: center;
    }
</style>
</head>

<body class="min-h-screen">
	<div class="body-overlay"></div>

	<%
	    if (from == null) from = "";
	    String backUrl = "index";
	    String backText = "Back to Main";
	
	    if (from.toLowerCase().contains("payment")) {
	        backUrl = from; 
	        backText = "Back to Payment";
	    }
	%>
	
	<header class="bg-white/90 backdrop-blur-md border-b sticky top-0 z-50">
        <nav class="container mx-auto px-4 py-4 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Customer Portal</span>
                    <span class="text-sm font-bold text-gray-800 uppercase">LUMENA HOME</span>
                </div>
            </div>
            <a href="<%= backUrl %>" class="text-[10px] font-bold text-gray-500 hover:text-purple-600 px-4 py-2 rounded-full border border-gray-100 transition uppercase tracking-widest">
                <i class="fas fa-home mr-1"></i> <%= backText %>
            </a>
        </nav>
	</header>
	
	<div class="flex justify-center items-start pt-12 pb-20 px-4 relative z-10">
	    <div class="w-full max-w-lg glass-card shadow-2xl overflow-hidden p-8 md:p-10">
	        
	        <div class="flex text-center mb-10 border-b border-gray-100">
	            <div id="register-tab" class="tab-button w-1/2" onclick="showTab('register')">Create Account</div>
	            <div id="login-tab" class="tab-button w-1/2" onclick="showTab('login')">Sign In</div>
	        </div>
	
	        <div class="relative">
	            <form id="register-form" action="authServlet" method="POST" class="space-y-5" onsubmit="return validateRegistration()">
	                <input type="hidden" name="action" value="register">
	                <input type="hidden" name="category" value="customer">
	                <input type="hidden" name="from" value="<%= from %>">
	                
                    <div class="mb-6">
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Start your journey</p>
                        <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">Join LUMENA</h2>
                    </div>

	                <div class="grid grid-cols-2 gap-4">
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">First Name</label>
                            <input type="text" name="firstName" required class="input-field w-full rounded-xl p-3" placeholder="John">
                        </div>
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Last Name</label>
                            <input type="text" name="lastName" required class="input-field w-full rounded-xl p-3" placeholder="Doe">
                        </div>
                    </div>
	                <div>
	                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Email Address</label>
	                    <input type="email" name="email" required class="input-field w-full rounded-xl p-3" placeholder="name@example.com">
	                </div>
	                <div>
					    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Password</label>
					    <div class="relative">
					        <input type="password" id="regPass" name="password" required 
					            class="input-field w-full rounded-xl p-3 pr-12" placeholder="••••••••">
					        <button type="button" onclick="togglePass('regPass', 'eyeReg')" 
					            class="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-400 hover:text-purple-600 transition">
					            <i id="eyeReg" class="fas fa-eye"></i>
					        </button>
					    </div>
					</div>
	                <div>
	                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Service Address</label>
	                    <textarea name="address" rows="2" required class="input-field w-full rounded-xl p-3" placeholder="Street, City, Postcode"></textarea>
	                </div>
                    <div class="grid grid-cols-2 gap-4">
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Phone</label>
                            <input type="tel" name="phone" required class="input-field w-full rounded-xl p-3" placeholder="012-XXXXXXX">
                        </div>
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">NRIC</label>
                            <input type="text" name="nric" required class="input-field w-full rounded-xl p-3" placeholder="XXXXXX-XX-XXXX">
                        </div>
                    </div>
	                <div>
	                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Date of Birth</label>
	                    <input type="date" name="dob" required class="input-field w-full rounded-xl p-3">
	                </div>
	                <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50 uppercase text-sm tracking-widest mt-4">CREATE ACCOUNT</button>
	            </form>
	
	            <form id="login-form" action="authServlet" method="POST" class="space-y-6 hidden">
	                <input type="hidden" name="action" value="login">
	                <input type="hidden" name="category" value="customer">
	                <input type="hidden" name="from" value="<%= from %>">
	                
                    <div class="mb-8">
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Welcome back</p>
                        <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">Customer Login</h2>
                    </div>

	                <div>
	                    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Email Address</label>
	                    <input type="email" name="email" required class="input-field w-full rounded-2xl p-4" placeholder="your@email.com">
	                </div>
	                <div>
					    <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Password</label>
					    <div class="relative">
					        <input type="password" id="loginPass" name="password" required 
					            class="input-field w-full rounded-2xl p-4 pr-12" placeholder="••••••••">
					        <button type="button" onclick="togglePass('loginPass', 'eyeLogin')" 
					            class="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-400 hover:text-purple-600 transition">
					            <i id="eyeLogin" class="fas fa-eye"></i>
					        </button>
					    </div>
					</div>
	                <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50 uppercase text-sm tracking-widest">SIGN IN</button>
	                <a href="forgotPass.jsp" class="block text-center text-[10px] font-bold text-gray-400 uppercase tracking-widest hover:text-purple-600 transition">Forgot your password?</a>
	            </form>
	        </div>
	    </div>
	</div>
	
	<div id="customModal">
	    <div class="bg-white p-8 rounded-[2.5rem] shadow-2xl text-center max-w-sm w-full mx-4 relative z-10 border border-gray-100">
	        <div class="w-20 h-20 bg-purple-50 text-[#9d3bad] rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
                <i class="fas fa-info-circle"></i>
            </div>
            <h3 id="modalTitle" class="text-2xl font-bold text-gray-900 mb-2"></h3>
	        <p id="modalMsg" class="text-gray-500 text-sm mb-8 leading-relaxed"></p>
	        <button onclick="closeMyModal()" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition shadow-lg shadow-purple-200/50 uppercase">Understood</button>
	    </div>
	</div>
	
	<script>
	    let redirectUrl = "";
	
	    function showTab(tabId) {
	        const registerForm = document.getElementById('register-form');
	        const loginForm = document.getElementById('login-form');
	        const registerTab = document.getElementById('register-tab');
	        const loginTab = document.getElementById('login-tab');
	
	        if (tabId === 'register') {
	            registerForm.classList.remove('hidden');
	            loginForm.classList.add('hidden');
	            registerTab.classList.add('tab-active');
	            loginTab.classList.remove('tab-active');
	        } else {
	            loginForm.classList.remove('hidden');
	            registerForm.classList.add('hidden');
	            loginTab.classList.add('tab-active');
	            registerTab.classList.remove('tab-active');
	        }
	    }
	
	    function openMyModal(title, msg, url) {
	        document.getElementById('modalTitle').innerText = title;
	        document.getElementById('modalMsg').innerText = msg;
	        redirectUrl = url;
	        document.getElementById('customModal').style.display = 'flex';
	    }
	
	    function closeMyModal() {
	        if (redirectUrl && redirectUrl.trim() !== "") {
	            window.location.href = redirectUrl;
	        } else {
	            document.getElementById('customModal').style.display = 'none';
	        }
	    }
	
	    window.onload = function() {
	        const urlParams = new URLSearchParams(window.location.search);
	        const currentTab = urlParams.get('tab') || 'login';
	        showTab(currentTab);
	
	        const fromParam = urlParams.get('from') || '';
	
	        if (urlParams.get('loginSuccess') === 'true') {
	            let dest = (fromParam !== "") ? fromParam : 'homeCustomer.jsp'; 
	            let message = "Welcome back to LUMENA!";
	            if (fromParam.includes("PaymentServlet") || fromParam.includes("payment")) {
	                message = "Welcome back! Your payment session has been restored.";
	                if (fromParam.includes("PaymentServlet")) {
	                    dest = "PaymentServlet?restored=true";
	                }
	            }
	            openMyModal("Login Successful", message, dest);
	        } else if (urlParams.get('regSuccess') === 'true') {
	            openMyModal("Registration Successful", "Your account is ready! Please login to continue.", "");
	            showTab('login'); 
	        } else if (urlParams.get('error') === 'invalid') {
	            openMyModal("Login Failed", "Invalid email or password. Please try again.", "");
	        } else if (urlParams.get('error') === 'exists') {
	            openMyModal("Registration Failed", "Email or NRIC already exists in our system.", "");
	        }
	
	        <% if (request.getAttribute("error") != null) { %>
	            openMyModal("Error", "<%= request.getAttribute("error") %>", "");
	        <% } %>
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
	</script>
</body>
</html>