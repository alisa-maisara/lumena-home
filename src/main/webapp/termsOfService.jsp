<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Terms of Service</title>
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

        .tos-section {
            border-left: 3px solid #f3f4f6;
            padding-left: 1.5rem;
            transition: all 0.3s ease;
        }
        
        .tos-section:hover {
            border-left-color: var(--secondary-color);
            background: linear-gradient(90deg, #fafafa 0%, white 100%);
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
                <span class="text-[10px] font-black text-gray-400 uppercase tracking-[0.4em]">Legal Framework</span>
            </div>

            <a href="<%= request.getContextPath() %>/LandingPage.jsp" class="bg-gray-50 text-gray-400 hover:text-gray-600 py-3 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest">
                Back to Home
            </a>
        </div>
    </nav>

    <main class="flex-grow py-12 md:py-20">
        <div class="container mx-auto px-6 max-w-5xl">
            
            <div class="text-center mb-16">
                <p class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.5em] mb-4">Compliance & Agreement</p>
                <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-6">Terms of Service</h1>
                <p class="text-[10px] font-black text-gray-400 uppercase tracking-[0.3em]">
                    Last Updated: 31 January 2026 • LUMENA Global Operations
                </p>
            </div>

            <div class="main-content-box p-8 md:p-16">
                <div class="space-y-16">

                    <div class="tos-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">01</span>
                            Acceptance of Terms
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            By accessing or using the LUMENA platform (the "Service"), you agree to be bound by these Terms of Service ("ToS"), all policies referenced herein, and all applicable laws and regulations. If you disagree with any part of the terms, you may not access the Service.
                        </p>
                        <div class="grid md:grid-cols-2 gap-4 mt-4">
                            <div class="bg-gray-50 p-4 rounded-2xl">
                                <span class="block text-[9px] font-black text-gray-400 uppercase tracking-widest mb-1">Eligibility</span>
                                <p class="text-[11px] font-bold text-gray-600">You must be at least 18 years old to use the Service.</p>
                            </div>
                            <div class="bg-gray-50 p-4 rounded-2xl">
                                <span class="block text-[9px] font-black text-gray-400 uppercase tracking-widest mb-1">Modifications</span>
                                <p class="text-[11px] font-bold text-gray-600">LUMENA reserves the right to modify these ToS at any time.</p>
                            </div>
                        </div>
                    </div>

                    <div class="tos-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">02</span>
                            LUMENA's Role as a Platform
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            LUMENA is a technology platform that connects customers seeking home services ("Customers") with third-party, independent service provider companies and workers ("Partners").
                        </p>
                        <div class="bg-purple-50 p-6 rounded-2xl border border-purple-100">
                            <p class="text-[10px] font-black text-[#9d3bad] uppercase tracking-widest leading-loose">
                                LUMENA DOES NOT directly provide, perform, or supervise any home services. Partners are independent businesses, and the relationship between a Customer and a Partner is solely between those two parties.
                            </p>
                        </div>
                    </div>

                    <div class="tos-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">03</span>
                            Financial and Payment Terms
                        </h2>
                        <div class="space-y-6">
                            <div class="flex gap-4">
                                <i class="fas fa-check-circle text-[#9d3bad] mt-1"></i>
                                <div>
                                    <span class="block text-[10px] font-black text-gray-900 uppercase tracking-widest">Upfront Pricing</span>
                                    <p class="text-xs font-bold text-gray-500">All service quotes are fixed for the scope of work described. Documented approval is required for any adjustments.</p>
                                </div>
                            </div>
                            <div class="flex gap-4">
                                <i class="fas fa-check-circle text-[#9d3bad] mt-1"></i>
                                <div>
                                    <span class="block text-[10px] font-black text-gray-900 uppercase tracking-widest">Secure Tokenization</span>
                                    <p class="text-xs font-bold text-gray-500">Funds are held securely at the time of booking and only released to Partners upon verified job completion.</p>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="tos-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">04</span>
                            Governing Law
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            These Terms shall be governed by the laws of <b>Malaysia</b>. Any dispute arising from these Terms will be subject to the exclusive jurisdiction of the courts of Kuala Lumpur.
                        </p>
                        <div class="pt-8">
                            <a href="<%= request.getContextPath() %>/contactUs.jsp" class="inline-flex items-center text-[10px] font-black deep-purple-text uppercase tracking-widest hover:gap-3 transition-all">
                                Contact Legal Department <i class="fas fa-arrow-right ml-2"></i>
                            </a>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </main>

    <footer class="bg-white border-t border-gray-50 py-10 mt-auto">
        <div class="container mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-6">
            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">© 2025 LUMENA HOME. All rights reserved.</p>
            <div class="flex items-center gap-8">
                <a href="<%= request.getContextPath() %>/privacy.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Privacy Policy</a>
                <a href="<%= request.getContextPath() %>/faq.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Help Center</a>
            </div>
        </div>
    </footer>
</body>
</html>