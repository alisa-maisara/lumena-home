<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Worker Portal</title>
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
    </style>
</head>

<body class="min-h-screen">
    <div class="body-overlay"></div>

    <div id="toast-container" class="fixed top-5 right-5 z-[100] transform transition-all duration-500 translate-x-full hidden">
    	<div id="toast-bg" class="bg-white border-l-4 border-emerald-500 shadow-2xl rounded-2xl p-4 flex items-center gap-4 min-w-[300px]">
	        <div id="toast-icon-bg" class="bg-emerald-100 p-2 rounded-full">
	            <i id="toast-icon" class="fas fa-check-circle text-emerald-600 text-xl"></i>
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
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Specialist Portal</span>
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
                <div class="tab-button w-full tab-active">Worker Access</div>
            </div>

            <div class="relative">
                <form id="login-form" action="authServlet" method="POST" class="space-y-6">
                    <input type="hidden" name="action" value="login">
                    <input type="hidden" name="category" value="worker">
                    
                    <div class="mb-8">
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em] mb-1">Welcome Specialist</p>
                        <h2 class="text-2xl font-extrabold text-gray-900 tracking-tight">Worker Login</h2>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Work Email</label>
                        <input type="email" name="email" required class="input-field w-full rounded-2xl p-4" placeholder="e.g., worker@lumena.com">
                    </div>
                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase tracking-wider mb-2">Password</label>
                        <div class="relative">
                            <input type="password" id="workerPass" name="password" required 
                                  class="input-field w-full rounded-2xl p-4 pr-12" placeholder="••••••••">
                            <button type="button" onclick="togglePass('workerPass', 'eyeIcon')" 
                                class="absolute inset-y-0 right-0 pr-4 flex items-center text-gray-400 hover:text-purple-600">
                                <i id="eyeIcon" class="fas fa-eye"></i>
                            </button>
                        </div>
                    </div>
                    
                    <button type="submit" class="w-full deep-purple-bg text-white font-bold py-4 rounded-2xl hover:opacity-90 transition duration-300 shadow-lg shadow-purple-200/50">SIGN IN</button>
	                
                    <a href="forgotPass.jsp?from=worker" class="block text-center text-[10px] font-bold text-gray-400 uppercase tracking-widest hover:text-purple-600 transition">Forgot Password?</a>
                </form>
            </div>
        </div>
    </div>

    
    <script>
        // Existing Function 1: Toggle Password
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

        // Existing Function 2: Show Toast (Now styled for Success/Error)
	    function showToast(message, type = 'success') {
		    const toast = document.getElementById('toast-container');
            const toastBg = document.getElementById('toast-bg');
            const toastIcon = document.getElementById('toast-icon');
            const toastIconBg = document.getElementById('toast-icon-bg');
            const msgEl = document.getElementById('toast-message');
            
            msgEl.innerText = message;
            
            // Set styles based on type
            if(type === 'error') {
                toastBg.classList.replace('border-emerald-500', 'border-rose-500');
                toastIconBg.classList.replace('bg-emerald-100', 'bg-rose-100');
                toastIcon.classList.replace('fa-check-circle', 'fa-exclamation-circle');
                toastIcon.classList.replace('text-emerald-600', 'text-rose-600');
            } else {
                toastBg.classList.replace('border-rose-500', 'border-emerald-500');
                toastIconBg.classList.replace('bg-rose-100', 'bg-emerald-100');
                toastIcon.classList.replace('fa-exclamation-circle', 'fa-check-circle');
                toastIcon.classList.replace('text-rose-600', 'text-emerald-600');
            }

		    toast.classList.remove('hidden');
		    setTimeout(() => {
		        toast.classList.remove('translate-x-full');
		        toast.classList.add('translate-x-0');
		    }, 10);
	        setTimeout(hideToast, 5000);
	    }
	
	    function hideToast() {
	        const toast = document.getElementById('toast-container');
	        toast.classList.add('translate-x-full');
	        toast.classList.remove('translate-x-0');
	        setTimeout(() => { toast.classList.add('hidden'); }, 500);
	    }
	
	    window.onload = function() {
		    const urlParams = new URLSearchParams(window.location.search);
		    const error = urlParams.get('error');
		    const status = urlParams.get('status');
		
		    if (error === 'invalid') {
		        showToast("Invalid credentials. Please contact HR.", "error");
		    } else if (error === 'deactivated') {
                showToast("Access Denied. Account is inactive.", "error");
            } else if (status === 'reg_success') {
		        showToast("Registration successful! You may now log in.", "success");
		    }
		
		    if (status || error) {
		        window.history.replaceState({}, document.title, window.location.pathname);
		    }
		};
    </script>
</body>
</html>