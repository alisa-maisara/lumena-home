<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Contact Us</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        :root { --primary-color: #c1a0e0; --secondary-color: #9d3bad; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc; 
        }

        /* adminDashboard.jsp Styling Constants */
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        
        .main-content-box {
            background: white;
            border-radius: 32px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.04);
        }

        .glass-card { 
            background: white; 
            border: 1px solid #f3f4f6; 
            border-radius: 2rem;
            transition: all 0.3s ease;
        }
        .glass-card:hover {
            border-color: #c1a0e0;
            transform: translateY(-4px);
            box-shadow: 0 12px 20px -10px rgba(0,0,0,0.05);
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

        nav { z-index: 50; }
    </style>
</head>

<body class="min-h-screen flex flex-col">

    <nav class="p-6 bg-white border-b border-gray-50 sticky top-0">
	    <div class="container mx-auto flex items-center justify-between px-4 md:px-8">
	        <a href="<%= request.getContextPath() %>/index" class="flex items-center">
	            <img src="images/lumena5.jpg" alt="LUMENA Logo" class="h-8 md:h-9 w-auto">
	        </a>
	        
            <div class="hidden md:block">
                <span class="text-[10px] font-black text-gray-400 uppercase tracking-[0.4em]">Support Channel</span>
            </div>

	        <% if (session.getAttribute("customer") != null || session.getAttribute("partner") != null) { %>
	            <a href="<%= request.getContextPath() %>/messagesChats.jsp" class="deep-purple-bg text-white py-3 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100">
	                Back to Messages
	            </a>
	        <% } else { %>
	            <a href="index" class="bg-gray-50 text-gray-400 hover:text-gray-600 py-3 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest">
	                Back to Home
	            </a>
	        <% } %>
	    </div>
	</nav>

    <main class="flex-grow py-12 md:py-20">
        <div class="container mx-auto px-6 max-w-6xl">
            
            <div class="text-center mb-16">
                <p class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.5em] mb-4">Contact Center</p>
                <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-6">How can we help you?</h1>
                <p class="text-gray-400 font-medium max-w-2xl mx-auto">Our dedicated support team is available to assist you with bookings, technical inquiries, or partnership opportunities.</p>
            </div>

            <div class="grid lg:grid-cols-3 gap-8">
                
                <div class="lg:col-span-2 main-content-box p-8 md:p-12">
                    <h2 class="text-2xl font-black text-gray-900 tracking-tight mb-8">Send Us a Message</h2>
                    <form action="<%= request.getContextPath() %>/ContactUsServlet" method="POST" class="space-y-6">
                        <div class="grid md:grid-cols-2 gap-6">
                            <div>
                                <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">Full Name</label>
                                <input type="text" id="name" name="name" required placeholder="John Doe"
                                       class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700">
                            </div>
                            <div>
                                <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">Email Address</label>
                                <input type="email" id="email" name="email" required placeholder="john@example.com"
                                       class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700">
                            </div>
                        </div>
                        <div>
                            <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">Inquiry Type</label>
                            <div class="relative">
                                <select id="subject" name="subject" required 
                                        class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700 appearance-none cursor-pointer">
                                    <option value="" disabled selected>Select a Category</option>
                                    <option value="booking">New Booking / Quote</option>
                                    <option value="support">Existing Service Support</option>
                                    <option value="partner">Partner/Business Inquiry</option>
                                    <option value="feedback">Feedback / Suggestion</option>
                                </select>
                                <div class="absolute inset-y-0 right-4 flex items-center pointer-events-none text-gray-400">
                                    <i class="fas fa-chevron-down text-xs"></i>
                                </div>
                            </div>
                        </div>
                        <div>
                            <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">Your Message</label>
                            <textarea id="message" name="message" rows="5" required placeholder="Tell us how we can help..."
                                      class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700"></textarea>
                        </div>
                        <button type="button" onclick="validateAndShowToast()" 
						        class="w-full deep-purple-bg text-white text-[11px] font-black uppercase tracking-[0.2em] py-5 rounded-2xl shadow-xl shadow-purple-100 hover:scale-[1.01] transition-all">
						    Submit Inquiry
						</button>
                    </form>
                </div>

                <div class="space-y-6">
                    
                    <div class="glass-card p-8">
                        <div class="w-12 h-12 deep-purple-bg rounded-2xl flex items-center justify-center text-white mb-6 shadow-lg shadow-purple-100">
                            <i class="fas fa-headset text-xl"></i>
                        </div>
                        <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-4">Direct Support</h3>
                        <div class="space-y-4">
                            <div class="flex items-center gap-4">
                                <div class="w-8 h-8 rounded-full bg-purple-50 flex items-center justify-center text-[#9d3bad] text-xs">
                                    <i class="fas fa-envelope"></i>
                                </div>
                                <a href="mailto:support@lumena.com" class="text-xs font-bold text-gray-600 hover:text-[#9d3bad]">support@lumena.com</a>
                            </div>
                            <div class="flex items-center gap-4">
                                <div class="w-8 h-8 rounded-full bg-purple-50 flex items-center justify-center text-[#9d3bad] text-xs">
                                    <i class="fas fa-phone"></i>
                                </div>
                                <span class="text-xs font-bold text-gray-600">+60 3 1234 5678</span>
                            </div>
                        </div>
                        <p class="mt-6 text-[10px] font-bold text-gray-400 uppercase tracking-widest leading-loose">
                            Availability:<br>Mon - Fri, 9AM - 5PM MYT
                        </p>
                    </div>

                    <div class="glass-card p-8">
                        <div class="w-12 h-12 bg-gray-900 rounded-2xl flex items-center justify-center text-white mb-6 shadow-lg shadow-gray-200">
                            <i class="fas fa-building text-xl"></i>
                        </div>
                        <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-4">HQ Address</h3>
                        <p class="text-xs font-bold text-gray-600 leading-relaxed">
                            Unit 10-01, Level 10, Menara Lumena,<br>
                            Jalan Bintang, 50480 Kuala Lumpur,<br>
                            Malaysia
                        </p>
                        <a href="https://maps.google.com/?q=Menara+Lumena" target="_blank" class="inline-flex items-center mt-6 text-[10px] font-black deep-purple-text uppercase tracking-widest hover:gap-3 transition-all">
                            Open in Maps <i class="fas fa-arrow-right ml-2"></i>
                        </a>
                    </div>
                </div>

            </div>
        </div>
    </main>
    
    <div id="dummyToast" class="fixed top-24 left-1/2 -translate-x-1/2 z-[100] hidden bg-gray-900 text-white px-8 py-4 rounded-2xl shadow-2xl flex items-center gap-4 border border-white/10 transition-all duration-500 opacity-0">
	    <div class="bg-green-500 rounded-full p-2"><i class="fas fa-check text-xs text-white"></i></div>
	    <div class="flex flex-col">
	        <span class="text-[11px] font-black uppercase tracking-widest text-white">Inquiry Received</span>
	        <span class="text-[10px] text-gray-400 font-bold">Your inquiry was sent successfully!</span>
	    </div>
	</div>
	
	<div id="errorToast" class="fixed top-24 left-1/2 -translate-x-1/2 z-[100] hidden transition-all duration-500 opacity-0">
	    <div id="errorInner" class="bg-rose-600 text-white px-8 py-4 rounded-2xl shadow-2xl flex items-center gap-4 border border-white/10">
	        <div class="bg-white/20 rounded-full p-2"><i class="fas fa-exclamation-triangle text-xs text-white"></i></div>
	        <div class="flex flex-col text-left">
	            <span class="text-[11px] font-black uppercase tracking-widest text-white">Action Required</span>
	            <span class="text-[10px] text-rose-100 font-bold">Please fill in all details before submitting.</span>
	        </div>
	    </div>
	</div>

    <footer class="bg-white border-t border-gray-50 py-10 mt-auto">
        <div class="container mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-6">
            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">© 2025 LUMENA HOME. Global Operations.</p>
            <div class="flex items-center gap-8">
                <a href="<%= request.getContextPath() %>/faq.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Frequently Asked</a>
                <a href="<%= request.getContextPath() %>/termsOfService.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Terms</a>
            </div>
        </div>
    </footer>
</body>
<script>
function validateAndShowToast() {
    const name = document.getElementById('name').value;
    const email = document.getElementById('email').value;
    const subject = document.getElementById('subject').value;
    const message = document.getElementById('message').value;
    
    const successToast = document.getElementById('dummyToast');
    const errorToast = document.getElementById('errorToast');

    // 1. Validation Logic
    if (name.trim() === "" || email.trim() === "" || subject === "" || message.trim() === "") {
        triggerToast(errorToast);
        return;
    }

    // 2. Success Logic
    triggerToast(successToast);
    document.querySelector('form').reset();
}

function triggerToast(toastElement) {
    const inner = toastElement.querySelector('div'); // Get the inner styled box
    
    toastElement.classList.remove('hidden');
    
    setTimeout(() => {
        toastElement.classList.add('opacity-100');
        // We keep the horizontal centering fixed
        toastElement.style.transform = "translateX(-50%) translateY(10px)";
        
        if(toastElement.id === 'errorToast') {
            inner.classList.add('animate-bounce'); // Bounce the inner part only
        }
    }, 10);

    setTimeout(() => {
        toastElement.classList.remove('opacity-100');
        setTimeout(() => {
            toastElement.classList.add('hidden');
            inner.classList.remove('animate-bounce');
        }, 500);
    }, 3000);
}
</script>
</html>