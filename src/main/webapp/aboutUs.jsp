<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | About Us</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc; 
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        /* adminDashboard.jsp Styling Constants */
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        .accent-color { color: #c1a0e0; }
        .accent-bg { background-color: #c1a0e0; }
        
        .glass-card { 
            background: white; 
            border: 2px solid #eee; 
            transition: all 0.3s ease;
        }
        
        .main-content-box {
            background: white;
            border-radius: 24px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .section-tag {
            text-align: center;
            font-size: 10px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.3em;
            color: #9ca3af;
            margin-bottom: 0.5rem;
        }
    </style>
</head>

<body class="flex flex-col min-h-screen">

<header class="bg-white sticky top-0 z-10">
    <nav class="p-4 shadow-lg bg-white relative z-30 shrink-0">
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
</header>
    
    <main class="container mx-auto px-6 py-16 flex-grow max-w-6xl">
        <div class="text-center mb-16">
            <h1 class="text-5xl font-black text-gray-900 tracking-tight mb-4">About Us</h1>
            <p class="text-[10px] text-purple-600 font-bold uppercase tracking-[0.3em]">Connecting homes with trusted mastery</p>
        </div>

        <div class="main-content-box p-10 md:p-16 mb-12 text-center bg-white">
            <h2 class="text-[12px] font-black deep-purple-text uppercase tracking-widest mb-6">Our Mission</h2>
            <p class="text-xl md:text-2xl text-gray-800 leading-relaxed font-medium tracking-tight">
                To empower local service workers by providing a reliable platform that connects them efficiently with customers, ensuring 
                <span class="deep-purple-text font-black">Trust</span>, 
                <span class="deep-purple-text font-black">Transparency</span>, and 
                <span class="deep-purple-text font-black">Satisfaction</span>.
            </p>
        </div>
        
        <div class="mb-20">
            <div class="section-tag">For Our Customers</div>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <div class="glass-card p-8 rounded-[2rem] hover:border-purple-200">
                    <div class="w-12 h-12 bg-purple-50 text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-handshake"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Trust & Safety</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">Fully vetted and background-checked workers to guarantee peace of mind.</p>
                </div>
                <div class="glass-card p-8 rounded-[2rem] hover:border-purple-200">
                    <div class="w-12 h-12 bg-purple-50 text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-tools"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Expert Service</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">Certified professionals with proven expertise in home maintenance and repairs.</p>
                </div>
                <div class="glass-card p-8 rounded-[2rem] hover:border-purple-200">
                    <div class="w-12 h-12 bg-purple-50 text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-mobile-screen-button"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Simple Booking</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">Find and manage your services through an intuitive, modern interface.</p>
                </div>
            </div>
        </div>
        
        <div class="mb-20">
            <div class="section-tag">For Our Workers</div>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                <div class="main-content-box p-8 border-none bg-gray-50/50">
                    <div class="w-12 h-12 bg-white shadow-sm text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-dollar-sign"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Reliable Income</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">Steady stream of job requests and streamlined payment management.</p>
                </div>
                <div class="main-content-box p-8 border-none bg-gray-50/50">
                    <div class="w-12 h-12 bg-white shadow-sm text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-clock"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Full Flexibility</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">Set your own working hours and choose the jobs that fit your schedule.</p>
                </div>
                <div class="main-content-box p-8 border-none bg-gray-50/50">
                    <div class="w-12 h-12 bg-white shadow-sm text-[#9d3bad] rounded-xl flex items-center justify-center mb-6">
                        <i class="fas fa-headset"></i>
                    </div>
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-widest mb-3">Dedicated Support</h3>
                    <p class="text-gray-500 text-sm leading-relaxed">24/7 in-app support and professional development resources.</p>
                </div>
            </div>
        </div>
        
        <div class="text-center mt-12 mb-12 py-12 border-t border-gray-100">
            <h2 class="text-xl font-black text-gray-900 uppercase tracking-widest mb-8">Ready to get started?</h2>
            <div class="flex flex-col md:flex-row justify-center gap-6">
                <a href="<%= request.getContextPath() %>/displayServices.jsp" class="deep-purple-bg text-white px-10 py-4 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl shadow-purple-100 hover:opacity-90 transition-all transform hover:-translate-y-1">
                    Book a Service <i class="fas fa-home ml-2"></i>
                </a>
                <a href="<%= request.getContextPath() %>/adminAuth.jsp" class="bg-white border-2 border-[#9d3bad] deep-purple-text px-10 py-4 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] hover:bg-gray-50 transition-all transform hover:-translate-y-1">
                    Join as a Partner <i class="fas fa-wrench ml-2"></i>
                </a>
            </div>
        </div>

    </main>
    
    <footer class="deep-purple-bg text-white py-8 text-center">
        <div class="text-[10px] font-bold uppercase tracking-[0.2em] opacity-80">
            &copy; 2026 LUMENA HOME. All rights reserved. | 
            <a href="<%= request.getContextPath() %>/contactUs.jsp" class="hover:underline accent-color">Contact Us</a>
        </div>
    </footer>
</body>
</html>