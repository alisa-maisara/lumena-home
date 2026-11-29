<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Privacy Policy</title>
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

        .policy-section {
            border-left: 3px solid #f3f4f6;
            padding-left: 1.5rem;
            transition: all 0.3s ease;
        }
        
        .policy-section:hover {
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
                <span class="text-[10px] font-black text-gray-400 uppercase tracking-[0.4em]">Privacy & Data Protection</span>
            </div>

            <a href="<%= request.getContextPath() %>/LandingPage.jsp" class="bg-gray-50 text-gray-400 hover:text-gray-600 py-3 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest">
                Back to Home
            </a>
        </div>
    </nav>

    <main class="flex-grow py-12 md:py-20">
        <div class="container mx-auto px-6 max-w-5xl">
            
            <div class="text-center mb-16">
                <p class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.5em] mb-4">Security Protocol</p>
                <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-6">Privacy Policy</h1>
                <p class="text-[10px] font-black text-gray-400 uppercase tracking-[0.3em]">
                    Effective Date: 27 December 2025 • LUMENA Data Governance
                </p>
            </div>

            <div class="main-content-box p-8 md:p-16">
                <div class="space-y-16">

                    <div class="policy-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">01</span>
                            Information We Collect
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            We collect information required to facilitate service bookings, communication, and payment processing. This includes:
                        </p>
                        <div class="grid md:grid-cols-2 gap-4 mt-4">
                            <div class="bg-gray-50 p-4 rounded-2xl">
                                <span class="block text-[9px] font-black text-gray-400 uppercase tracking-widest mb-1">Identity Data</span>
                                <p class="text-[11px] font-bold text-gray-600">Name, email, and contact details encrypted at rest.</p>
                            </div>
                            <div class="bg-gray-50 p-4 rounded-2xl">
                                <span class="block text-[9px] font-black text-gray-400 uppercase tracking-widest mb-1">Payment Tokens</span>
                                <p class="text-[11px] font-bold text-gray-600">Secure tokens provided by PCI-compliant processors.</p>
                            </div>
                        </div>
                    </div>

                    <div class="policy-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">02</span>
                            How We Use Data
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            Your data is used strictly to operate, maintain, and improve our services:
                        </p>
                        <ul class="space-y-3">
                            <li class="flex items-start gap-3">
                                <i class="fas fa-circle-check text-[#9d3bad] text-xs mt-1"></i>
                                <span class="text-[11px] font-bold text-gray-600">Facilitating matches between Customers and nearby Partners.</span>
                            </li>
                            <li class="flex items-start gap-3">
                                <i class="fas fa-circle-check text-[#9d3bad] text-xs mt-1"></i>
                                <span class="text-[11px] font-bold text-gray-600">Processing secure payments via the tokenization method.</span>
                            </li>
                            <li class="flex items-start gap-3">
                                <i class="fas fa-circle-check text-[#9d3bad] text-xs mt-1"></i>
                                <span class="text-[11px] font-bold text-gray-600">Internal analysis to refine the platform user interface.</span>
                            </li>
                        </ul>
                    </div>

                    <div class="policy-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">03</span>
                            Disclosure & Sharing
                        </h2>
                        <p class="text-xs font-bold text-gray-500 leading-relaxed">
                            We share your personal data only as necessary to provide the service:
                        </p>
                        <div class="bg-purple-50 p-6 rounded-2xl border border-purple-100">
                            <p class="text-[10px] font-black text-[#9d3bad] uppercase tracking-widest leading-loose">
                                We share only essential contact and location data with assigned Partners. We NEVER sell your raw data or card details to third-party marketers.
                            </p>
                        </div>
                    </div>

                    <div class="policy-section space-y-4">
                        <h2 class="text-sm font-black text-gray-900 uppercase tracking-widest flex items-center">
                            <span class="w-8 h-8 rounded-lg deep-purple-bg text-white flex items-center justify-center text-[10px] mr-4">04</span>
                            Data Security
                        </h2>
                        <div class="grid md:grid-cols-2 gap-6">
                            <div class="flex gap-4">
                                <i class="fas fa-shield-halved text-[#9d3bad] mt-1"></i>
                                <div>
                                    <span class="block text-[10px] font-black text-gray-900 uppercase tracking-widest">SSL Encryption</span>
                                    <p class="text-xs font-bold text-gray-500">All data transmissions are protected using 256-bit SSL technology.</p>
                                </div>
                            </div>
                            <div class="flex gap-4">
                                <i class="fas fa-lock text-[#9d3bad] mt-1"></i>
                                <div>
                                    <span class="block text-[10px] font-black text-gray-900 uppercase tracking-widest">Access Controls</span>
                                    <p class="text-xs font-bold text-gray-500">Strict internal auditing prevents unauthorized employee access.</p>
                                </div>
                            </div>
                        </div>
                        <div class="pt-8">
                            <a href="<%= request.getContextPath() %>/contactUs.jsp" class="inline-flex items-center text-[10px] font-black deep-purple-text uppercase tracking-widest hover:gap-3 transition-all">
                                Contact Privacy Officer <i class="fas fa-arrow-right ml-2"></i>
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
                <a href="<%= request.getContextPath() %>/termsOfService.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Terms of Service</a>
                <a href="<%= request.getContextPath() %>/faq.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Help Center</a>
            </div>
        </div>
    </footer>
</body>
</html>