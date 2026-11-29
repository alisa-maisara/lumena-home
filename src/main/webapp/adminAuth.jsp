<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Partner Admin Portal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        body { 
            font-family: 'Poppins', sans-serif;
            /* Restoring original background  */
            background-image: url('images/cleaning.jpg');
            background-repeat: no-repeat;
            background-size: cover;      
            background-attachment: fixed;
        }
        
        /* Overlay to ensure readability while keeping the image  */
        .body-overlay {
            position: fixed;
            top:0; left:0; right:0; bottom:0;
            background: linear-gradient(135deg, rgba(255,255,255,0.8) 0%, rgba(157, 59, 173, 0.2) 100%);
            z-index: 0;
        }

        /* Dashboard-style cards [cite: 15, 18, 65] */
        .glass-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 2.5rem; /* Dashboard rounded corners [cite: 24] */
        }

        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background-color: #9d3bad; }

        /* Unified Tab Styling [cite: 59, 61] */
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
        
        /* Dashboard-style input fields [cite: 62, 63] */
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
    </style>
</head>

<body class="min-h-screen">
    <div class="body-overlay"></div>

    <div id="toast-container" class="fixed top-5 right-5 z-[100] transform transition-all duration-500 translate-x-full hidden">
    	<div class="bg-white border-l-4 border-emerald-500 shadow-2xl rounded-2xl p-4 flex items-center gap-4 min-w-[300px]">
	        <div class="bg-emerald-100 p-2 rounded-full">
	            <i class="fas fa-check-circle text-emerald-600 text-xl"></i>
	        </div>
            <div>
                <p id="toast-message" class="text-sm font-bold text-gray-800"></p>
            </div>
	        <button onclick="hideToast()" class="ml-auto text-gray-300 hover:text-gray-500">
	            <i class="fas fa-times"></i>
	        </button>
	    </div>
	</div>

    <header class="bg-white/90 backdrop-blur-md border-b sticky top-0 z-50">
        <nav class="container mx-auto px-4 py-4 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Partner Portal</span>
                    <span class="text-sm font-bold text-gray-800 uppercase">LUMENA HOME</span>
                </div>
            </div>
            <a href="LandingPage.jsp" class="text-[10px] font-bold text-gray-500 hover:text-purple-600 px-4 py-2 rounded-full border border-gray-100 transition uppercase tracking-widest">
                <i class="fas fa-home mr-1"></i> Back to Main
            </a>
        </nav>
	</header>

    <div class="flex justify-center items-start pt-12 pb-20 px-4 relative z-10">
        <div class="w-full max-w-lg glass-card shadow-2xl overflow-hidden p-8 md:p-10">
            
            <div class="flex text-center mb-10 border-b border-gray-100">
            	<div id="register-tab" class="tab-button w-1/2" onclick="showTab('register')">Partner Join</div>
                <div id="login-tab" class="tab-button w-1/2" onclick="showTab('login')">Sign In</div>
            </div>

            <div class="relative">
               

                <form id="login-form" action="authServlet" method="POST" class="space-y-6">
                    <input type="hidden" name="action" value="login">
                    <input type="hidden" name="role" value="Admin">
                    
                    <div class="mb-8">
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Welcome back</p>
                        <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">Partner Login</h2>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Business Email</label>
                        <input type="email" name="email" required class="input-field w-full rounded-2xl p-4" placeholder="e.g., admin@company.com">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Password</label>
                        <div class="relative">
                            <input type="password" id="loginPass" name="password" required 
                                  class="input-field w-full rounded-2xl p-4 pr-12" placeholder="••••••••">
                            <button type="button" onclick="togglePass('loginPass', 'eyeLogin')" 
                                class="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-400 hover:text-purple-600">
                                <i id="eyeLogin" class="fas fa-eye"></i>
                            </button>
                        </div>
                    </div>
                    <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50">SIGN IN</button>
	                <a href="forgotPass.jsp?from=admin" class="block text-center text-[10px] font-bold text-gray-400 uppercase tracking-widest hover:text-purple-600 transition">Forgot Password?</a>
                </form>

                <form id="register-form" action="authServlet" method="POST" class="space-y-5 hidden">
                    <input type="hidden" name="action" value="register">
                    <input type="hidden" name="role" value="Admin">
                    
                    <div class="mb-6">
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Join Lumena</p>
                        <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">Partner Join</h2>
                    </div>

                    <div class="space-y-4">
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">NRIC / Passport</label>
                            <input type="text" name="nric" placeholder="e.g., 900101-14-5511" required class="input-field w-full rounded-xl p-3">
                        </div>
                        <div class="grid grid-cols-2 gap-4">
                            <div>
                                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Phone</label>
                                <input type="tel" name="phone" placeholder="e.g., 012-3456789" required class="input-field w-full rounded-xl p-3">
                            </div>
                            <div>
                                <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Date of Birth</label>
                                <input type="date" name="dob" required class="input-field w-full rounded-xl p-3">
                            </div>
                        </div>
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Office Address</label>
                            <textarea name="address" required rows="2" class="input-field w-full rounded-xl p-3" placeholder="Company location"></textarea>
                        </div>
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Admin Email</label>
                            <input type="email" name="email" placeholder="e.g., admin@company.com" required class="input-field w-full rounded-xl p-3">
                        </div>
                        <div>
                            <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-1">Create Password</label>
                            <div class="relative">
                                <input type="password" id="regPass" name="password" placeholder="••••••••" required class="input-field w-full rounded-xl p-3 pr-12">
                                <button type="button" onclick="togglePass('regPass', 'eyeReg')" class="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-400">
                                    <i id="eyeReg" class="fas fa-eye"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                    <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition mt-4 uppercase shadow-lg shadow-purple-200/50">Register & Setup</button>
                </form>
            </div>
        </div>
    </div>
    
    <div id="myModal" class="fixed inset-0 z-[100] hidden items-center justify-center p-4">
	    <div class="absolute inset-0 bg-black/40 backdrop-blur-sm" onclick="closeMyModal()"></div>
	    <div class="bg-white rounded-[2.5rem] p-8 max-w-sm w-full shadow-2xl relative z-10 border border-gray-100">
	        <div class="text-center">
	            <div id="modalIconContainer" class="w-20 h-20 bg-rose-50 text-rose-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
	                <i id="icon-error" class="fas fa-lock hidden"></i>
	                <i id="icon-success" class="fas fa-check-circle hidden"></i>
	                <i id="icon-warning" class="fas fa-exclamation-triangle hidden"></i>
	                <i id="icon-info" class="fas fa-paper-plane hidden"></i>
	            </div>
	            
	            <h3 id="modalTitle" class="text-2xl font-bold text-gray-900 mb-2">Alert</h3>
	            <p id="modalMessage" class="text-gray-500 text-sm mb-8 leading-relaxed"></p>
	            
	            <button onclick="closeMyModal()" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition mt-4 uppercase shadow-lg shadow-purple-200/50">
	                Understood
	            </button>
	        </div>
	    </div>
	</div>

    <script>
	    // 1. Tab Switching Logic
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
	
	    // 2. Password Visibility Toggle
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
	
	    // 3. Modal Controls (Enhanced to fix icon rendering)
	    function openMyModal(title, message, type = 'error', colorClass = 'text-rose-500', bgColorClass = 'bg-rose-50') {
		    const modal = document.getElementById('myModal');
		    document.getElementById('modalTitle').innerText = title;
		    document.getElementById('modalMessage').innerText = message;
		    
		    // Hide all icons first
		    document.getElementById('icon-error').classList.add('hidden');
		    document.getElementById('icon-success').classList.add('hidden');
		    document.getElementById('icon-warning').classList.add('hidden');
		    document.getElementById('icon-info').classList.add('hidden');
		
		    // Show only the one we need
		    let activeIconId = 'icon-error'; // default
		    if (type === 'success') activeIconId = 'icon-success';
		    if (type === 'warning') activeIconId = 'icon-warning';
		    if (type === 'info') activeIconId = 'icon-info';
		    
		    document.getElementById(activeIconId).classList.remove('hidden');
		
		    // Update colors
		    const container = document.getElementById('modalIconContainer');
		    container.className = `w-20 h-20 ${bgColorClass} ${colorClass} rounded-full flex items-center justify-center mx-auto mb-6 text-3xl`;
		
		    modal.classList.remove('hidden');
		    modal.classList.add('flex');
		}
	
	    function closeMyModal() {
	        const modal = document.getElementById('myModal');
	        modal.classList.add('hidden');
	        modal.classList.remove('flex');
	    }
	
	    // 4. THE BRAIN: Handles all URL and Request parameters
	    window.onload = function() {
	        const urlParams = new URLSearchParams(window.location.search);
	        const status = urlParams.get('status');
	        const errorParam = urlParams.get('error');
	        const requestedTab = urlParams.get('tab');
	
	        // Automatic Tab Switching
	        if (requestedTab === 'login' || status === 'activated' || status === 'login_failed' || errorParam === 'invalid' || status === 'reg_success') {
	            showTab('login');
	        } else {
	            showTab('register');
	        }
	
	        // Logic for Warning/Success Modals
	        if (status === 'activated') {
			    openMyModal("Account Activated", "Please log in.", "success", "text-emerald-500", "bg-emerald-50");
			} else if (status === 'reg_success') {
			    openMyModal("Registration Received", "Reviewing details.", "info", "text-blue-500", "bg-blue-50");
			} else if (status === 'login_failed' || errorParam === 'invalid') {
			    openMyModal("Login Failed", "Invalid email or password.", "error", "text-rose-500", "bg-rose-50");
			}
	
	        // Handle direct Request Attributes (from server-side request.setAttribute)
	        <% if(request.getAttribute("error") != null) { %>
	            openMyModal("Attention", "<%= request.getAttribute("error") %>", "fa-exclamation-triangle", "text-rose-500", "bg-rose-50");
	        <% } %>
	
	        // Clean the URL
	        if (status || requestedTab || errorParam) {
	            window.history.replaceState({}, document.title, window.location.pathname);
	        }
	    };
	</script>
</body>
</html>