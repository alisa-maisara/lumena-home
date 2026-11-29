<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Careers</title>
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
            background: #fafafa; 
            border: 1px solid #f3f4f6; 
            border-radius: 2rem;
            transition: all 0.3s ease;
        }
        .glass-card:hover {
            background: white;
            border-color: #c1a0e0;
            transform: translateY(-4px);
            box-shadow: 0 12px 20px -10px rgba(0,0,0,0.05);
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
	        
            <div class="hidden lg:flex items-center space-x-8">
                <a href="<%= request.getContextPath() %>/services.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:text-[#9d3bad]">Services</a>
                <a href="<%= request.getContextPath() %>/pricing.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:text-[#9d3bad]">Pricing</a>
                <a href="<%= request.getContextPath() %>/aboutUs.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:text-[#9d3bad]">About</a>
            </div>

	        <div class="flex items-center space-x-4">
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=login" class="text-[10px] font-black text-gray-400 uppercase tracking-widest px-4">Login</a>
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=register" class="deep-purple-bg text-white py-3 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100">
                    Join Us
                </a>
            </div>
	    </div>
	</nav>

    <main class="flex-grow py-12 md:py-20">
        <div class="container mx-auto px-6 max-w-6xl">
            
            <div class="text-center mb-16">
                <p class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.5em] mb-4">Talent Acquisition</p>
                <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-6">Build the future with LUMENA</h1>
                <p class="text-gray-400 font-medium max-w-2xl mx-auto">We're looking for innovative thinkers and skilled professionals to redefine the home service industry.</p>
            </div>

            <div class="main-content-box p-8 md:p-16 mb-16 relative overflow-hidden">
                <div class="relative z-10 flex flex-col items-center text-center">
                    <span class="text-[10px] font-black text-[#9d3bad] uppercase tracking-[0.4em] mb-6">Partnership Opportunity</span>
                    <h2 class="text-3xl md:text-4xl font-black text-gray-900 tracking-tight mb-6">Become a Certified Service Partner</h2>
                    <p class="text-gray-500 font-bold text-sm max-w-3xl leading-relaxed mb-10">
                        Gain instant access to thousands of local jobs, simplify your payments, and manage your schedule effortlessly. 
                        We handle the logistics so you can focus on the craftsmanship.
                    </p>
                    <a href="<%= request.getContextPath() %>/adminAuth.jsp?tab=register" class="deep-purple-bg text-white text-[11px] font-black uppercase tracking-[0.2em] py-5 px-12 rounded-2xl shadow-xl shadow-purple-200 hover:scale-[1.02] transition-all">
                        Start Your Partnership <i class="fas fa-arrow-right ml-2"></i>
                    </a>

                    <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mt-16 w-full pt-10 border-t border-gray-50">
                        <div class="flex flex-col items-center">
                            <div class="w-10 h-10 rounded-xl bg-purple-50 flex items-center justify-center text-[#9d3bad] mb-4"><i class="fas fa-calendar-check"></i></div>
                            <span class="text-[10px] font-black text-gray-900 uppercase tracking-widest">Flexible Scheduling</span>
                        </div>
                        <div class="flex flex-col items-center">
                            <div class="w-10 h-10 rounded-xl bg-purple-50 flex items-center justify-center text-[#9d3bad] mb-4"><i class="fas fa-shield-halved"></i></div>
                            <span class="text-[10px] font-black text-gray-900 uppercase tracking-widest">Guaranteed Payments</span>
                        </div>
                        <div class="flex flex-col items-center">
                            <div class="w-10 h-10 rounded-xl bg-purple-50 flex items-center justify-center text-[#9d3bad] mb-4"><i class="fas fa-location-dot"></i></div>
                            <span class="text-[10px] font-black text-gray-900 uppercase tracking-widest">Local Job Leads</span>
                        </div>
                    </div>
                </div>
            </div>

            <div>
                <div class="flex items-center justify-between mb-8">
                    <h3 class="text-sm font-black text-gray-900 uppercase tracking-[0.3em]">HQ Openings</h3>
                    <div class="h-[1px] bg-gray-100 flex-grow ml-6"></div>
                </div>

                <div class="grid md:grid-cols-2 gap-8">
                    <div class="glass-card p-8">
                        <span class="text-[9px] font-black text-[#9d3bad] uppercase tracking-widest mb-2 block">Technology</span>
                        <h4 class="text-lg font-black text-gray-900 tracking-tight mb-4">Software Engineering</h4>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed mb-6">Openings for Full-Stack Developers and Mobile App Specialists. Requirements: Strong Java/JSP knowledge.</p>
                        <a href="mailto:careers@lumena.com?subject=Inquiry: Software Engineering" class="text-[10px] font-black deep-purple-text uppercase tracking-widest hover:underline">Apply for Role →</a>
                    </div>

                    <div class="glass-card p-8">
                        <span class="text-[9px] font-black text-[#9d3bad] uppercase tracking-widest mb-2 block">Management</span>
                        <h4 class="text-lg font-black text-gray-900 tracking-tight mb-4">Customer Support Manager</h4>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed mb-6">Lead our support team and manage the service chat system. Looking for strong leadership skills.</p>
                        <a href="mailto:careers@lumena.com?subject=Inquiry: Customer Support" class="text-[10px] font-black deep-purple-text uppercase tracking-widest hover:underline">Apply for Role →</a>
                    </div>
                </div>

                <p class="text-center mt-12 text-[10px] font-black text-gray-400 uppercase tracking-[0.2em]">
                    Don't see your role? Send your CV to <a href="mailto:careers@lumena.com" class="text-[#9d3bad] hover:underline">careers@lumena.com</a>
                </p>
            </div>
        </div>
    </main>

    <footer class="bg-white border-t border-gray-50 py-10 mt-auto">
        <div class="container mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-6">
            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">© 2025 LUMENA HOME. All rights reserved.</p>
            <div class="flex items-center gap-8">
                <a href="<%= request.getContextPath() %>/contactUs.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Contact Us</a>
                <a href="<%= request.getContextPath() %>/privacy.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Global Policy</a>
            </div>
        </div>
    </footer>
</body>
</html>