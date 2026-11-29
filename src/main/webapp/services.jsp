<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Our Services</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* Keep page exactly 100% height as requested */
        html, body { 
            height: 100vh; 
            margin: 0; 
            overflow: hidden; 
        }
        body { 
            font-family: 'Poppins', sans-serif; 
            background-color: #fcfcfc;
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
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .glass-card:hover {
            transform: translateY(-5px);
            border-color: #c1a0e0;
            box-shadow: 0 10px 25px -5px rgba(157, 59, 173, 0.1);
        }

        header { flex-shrink: 0; }
    </style>
</head>
<body>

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

    <header class="py-12 bg-white border-b border-gray-100">
        <div class="max-w-4xl mx-auto text-center px-4">
            <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-2">Our Services</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.3em]">Expert solutions tailored for your home.</p>
        </div>
    </header>

    <main class="flex-grow flex items-center justify-center p-6 overflow-hidden">
        <div class="max-w-7xl mx-auto w-full">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8 lg:gap-12">
                
                <div class="glass-card rounded-[2.5rem] p-10 flex flex-col items-center text-center group">
                    <div class="w-16 h-16 bg-purple-50 text-[#9d3bad] rounded-2xl flex items-center justify-center mb-8 group-hover:scale-110 transition-transform duration-300">
                        <i class="fas fa-broom text-2xl"></i>
                    </div>
                    <h3 class="text-[12px] font-black text-gray-400 uppercase tracking-widest mb-3">Professional</h3>
                    <h2 class="text-2xl font-black text-gray-900 tracking-tight mb-4">Cleaning</h2>
                    <p class="text-gray-500 text-sm leading-relaxed mb-10">Professional cleaning to make your living space sparkle and shine.</p>
                    <a href="<%= request.getContextPath() %>/displayServices.jsp?category=Cleaning" 
                       class="mt-auto py-3 px-8 rounded-2xl deep-purple-bg text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100 hover:opacity-90 transition-all">
                        Explore Category →
                    </a>
                </div>

                <div class="glass-card rounded-[2.5rem] p-10 flex flex-col items-center text-center group">
                    <div class="w-16 h-16 bg-purple-50 text-[#9d3bad] rounded-2xl flex items-center justify-center mb-8 group-hover:scale-110 transition-transform duration-300">
                        <i class="fas fa-faucet text-2xl"></i>
                    </div>
                    <h3 class="text-[12px] font-black text-gray-400 uppercase tracking-widest mb-3">Technical</h3>
                    <h2 class="text-2xl font-black text-gray-900 tracking-tight mb-4">Plumbing</h2>
                    <p class="text-gray-500 text-sm leading-relaxed mb-10">Expert repairs for pipes, leaks, and all your water systems.</p>
                    <a href="<%= request.getContextPath() %>/displayServices.jsp?category=Plumbing" 
                       class="mt-auto py-3 px-8 rounded-2xl deep-purple-bg text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100 hover:opacity-90 transition-all">
                        Explore Category →
                    </a>
                </div>

                <div class="glass-card rounded-[2.5rem] p-10 flex flex-col items-center text-center group">
                    <div class="w-16 h-16 bg-purple-50 text-[#9d3bad] rounded-2xl flex items-center justify-center mb-8 group-hover:scale-110 transition-transform duration-300">
                        <i class="fas fa-tools text-2xl"></i>
                    </div>
                    <h3 class="text-[12px] font-black text-gray-400 uppercase tracking-widest mb-3">General</h3>
                    <h2 class="text-2xl font-black text-gray-900 tracking-tight mb-4">Maintenance</h2>
                    <p class="text-gray-500 text-sm leading-relaxed mb-10">Handyman services to keep your home running smoothly every day.</p>
                    <a href="<%= request.getContextPath() %>/displayServices.jsp?category=Maintenance" 
                       class="mt-auto py-3 px-8 rounded-2xl deep-purple-bg text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100 hover:opacity-90 transition-all">
                        Explore Category →
                    </a>
                </div>

            </div>
        </div>
    </main>
</body>
</html>