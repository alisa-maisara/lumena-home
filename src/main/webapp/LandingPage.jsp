<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.List"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        
        /* adminDashboard.jsp Style Definitions */
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        .accent-color { color: #c1a0e0; }
        .accent-bg { background-color: #c1a0e0; }
        
        .glass-card { background: white; border: 2px solid #eee; }
        .main-content-box {
            background: white;
            border-radius: 24px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        /* Hero Background with Overlay */
        #hero {
            background-image: url('images/cleaning.jpg');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            position: relative;
        }
        .hero-overlay {
            position: absolute;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(255, 255, 255, 0.85); /* Light overlay to match admin feel */
            z-index: 0;
        }

        /* Input Styling to match Admin Portal */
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

        .select-wrapper { position: relative; z-index: 10; }
        .select-wrapper::after {
            content: "\f0d7";
            font-family: 'Font Awesome 6 Free';
            font-weight: 900;
            position: absolute;
            top: 50%; right: 1rem;
            transform: translateY(-50%);
            pointer-events: none;
            color: #9d3bad;
        }
    </style>
</head>

<body class="min-h-screen flex flex-col">

    <nav class="p-4 shadow-lg bg-white sticky top-0 z-20">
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

    <main class="flex-grow">
        
        <section id="hero" class="relative pt-24 pb-32">
            <div class="hero-overlay"></div>
            <div class="container mx-auto px-4 relative z-10">
                <div class="text-center mb-16">
                    <p class="text-[12px] text-purple-600 font-bold uppercase tracking-[0.3em] mb-4">Mastering Household Needs</p>
                    <h1 class="text-5xl md:text-7xl font-black text-gray-900 tracking-tighter mb-6">
                        Vetted Services.<br><span class="deep-purple-text">Zero Risks.</span>
                    </h1>
                    <p class="text-gray-500 max-w-2xl mx-auto text-lg font-medium">
                        Effortless, trusted mastery over all household needs, guaranteeing peace of mind from cleaning to maintenance.
                    </p>
                </div>

                <div class="max-w-4xl mx-auto main-content-box p-8 bg-white/90 backdrop-blur-md">
                    <form action="ServiceServlet" method="GET" class="flex flex-col md:flex-row items-center gap-6">
                        <input type="hidden" name="action" value="search">
        
                        <div class="w-full md:flex-1">
                            <label class="block text-[10px] font-black deep-purple-text uppercase tracking-widest mb-2 ml-1">What do you need?</label>
                            <div class="select-wrapper">
                                <select name="serviceType" required class="input-field w-full rounded-2xl p-4 text-sm appearance-none font-bold text-gray-700">
                                    <option value="" disabled selected>Select a Service...</option>
                                    <% 
                                        List<String> serviceTypes = (List<String>) request.getAttribute("serviceTypes");
                                        if (serviceTypes != null) {
                                            for (String type : serviceTypes) {
                                    %>
                                        <option value="<%= type %>"><%= type %></option>
                                    <% 
                                            } 
                                        } else { 
                                    %>
                                        <option value="">No services available</option>
                                    <% } %>
                                </select>
                            </div>
                        </div>

                        <div class="w-full md:flex-1">
                            <label class="block text-[10px] font-black deep-purple-text uppercase tracking-widest mb-2 ml-1">Where are you?</label>
                            <div class="relative">
                                <input type="text" name="location" placeholder="e.g. Malacca" required 
                                    class="input-field w-full rounded-2xl p-4 text-sm font-bold text-gray-700">
                                <i class="fas fa-location-dot absolute right-4 top-1/2 -translate-y-1/2 text-purple-300"></i>
                            </div>
                        </div>

                        <div class="w-full md:w-auto md:self-end">
                            <button type="submit" class="w-full md:w-auto deep-purple-bg text-white font-black py-4 px-10 rounded-2xl text-xs uppercase tracking-[0.2em] shadow-xl shadow-purple-200 hover:opacity-90 transition-all duration-300">
                                BOOK NOW
                            </button>
                        </div>
                    </form>
                </div>
                
                <div class="flex flex-wrap justify-center gap-8 mt-12 text-gray-400 font-bold text-[10px] uppercase tracking-widest">
                    <span class="flex items-center gap-2"><i class="fas fa-check-circle text-green-500"></i> Background-Checked Pros</span>
                    <span class="flex items-center gap-2"><i class="fas fa-check-circle text-green-500"></i> Upfront Pricing</span>
                    <span class="flex items-center gap-2"><i class="fas fa-check-circle text-green-500"></i> Payment Secured</span>
                </div>
            </div>
        </section>

        <section id="how-it-works" class="py-24 bg-white">
            <div class="container mx-auto px-4 text-center">
                <div class="mb-16">
                    <h2 class="text-3xl font-black text-gray-900 tracking-tight">How It Works</h2>
                    <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Simple three-step process</p>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-3 gap-8"> 
                    <div class="glass-card p-10 rounded-[2.5rem] hover:border-purple-200 transition-colors">
                        <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-2xl flex items-center justify-center mx-auto mb-6 text-xl">
                            <i class="fas fa-search"></i>
                        </div>
                        <h3 class="text-sm font-black text-gray-800 uppercase tracking-widest mb-4">Search & Quote</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">Tell us what you need and see prices instantly with upfront transparency.</p>
                    </div>
                    <div class="glass-card p-10 rounded-[2.5rem] hover:border-purple-200 transition-colors">
                        <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-2xl flex items-center justify-center mx-auto mb-6 text-xl">
                            <i class="fas fa-calendar-check"></i>
                        </div>
                        <h3 class="text-sm font-black text-gray-800 uppercase tracking-widest mb-4">Schedule & Secure</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">Choose a time and securely authorize payment using tokenization technology.</p>
                    </div>
                    <div class="glass-card p-10 rounded-[2.5rem] hover:border-purple-200 transition-colors">
                        <div class="w-12 h-12 bg-purple-50 text-purple-600 rounded-2xl flex items-center justify-center mx-auto mb-6 text-xl">
                            <i class="fas fa-house-chimney"></i>
                        </div>
                        <h3 class="text-sm font-black text-gray-800 uppercase tracking-widest mb-4">Service Delivered</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">A certified specialist arrives to complete your job to professional standards.</p>
                    </div>
                </div>
            </div>
        </section>
        
        <section id="why-lumena" class="py-24 bg-gray-50/50">
            <div class="container mx-auto px-4 text-center">
                <div class="mb-16">
                    <h2 class="text-3xl font-black text-gray-900 tracking-tight">Why LUMENA?</h2>
                    <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">The Partner Advantage</p>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
                    <div class="main-content-box p-10 text-left">
                        <h3 class="text-sm font-black deep-purple-text uppercase tracking-widest mb-4">Vetted Professionals</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">We partner exclusively with certified, insured service companies, not unverified individuals.</p>
                    </div>
                    <div class="main-content-box p-10 text-left">
                        <h3 class="text-sm font-black deep-purple-text uppercase tracking-widest mb-4">Quality Guaranteed</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">We only list companies with high customer ratings and mandatory compliance certificates.</p>
                    </div>
                    <div class="main-content-box p-10 text-left">
                        <h3 class="text-sm font-black deep-purple-text uppercase tracking-widest mb-4">Secure Payments</h3>
                        <p class="text-gray-500 text-sm leading-relaxed">Payments are held securely and only released upon successful job completion.</p>
                    </div>
                </div>
            </div>
        </section>
    </main>

    <footer id="footer-section" class="deep-purple-bg text-white py-12 mt-auto">
        <div class="container mx-auto px-4 grid grid-cols-2 md:grid-cols-5 gap-8">
            <div>
                <h4 class="text-lg font-bold mb-4 accent-color">Company</h4>
                <ul class="space-y-2 text-sm">
                    <li><a href="<%= request.getContextPath() %>/aboutUs.jsp" class="hover:underline">About Us</a></li>
                    <li><a href="<%= request.getContextPath() %>/contactUs.jsp" class="hover:underline">Contact Us</a></li>
                    <li><a href="<%= request.getContextPath() %>/careers.jsp" class="hover:underline">Careers</a></li>
                    <li><a href="<%= request.getContextPath() %>/faq.jsp" class="hover:underline">FAQ</a></li> 
                </ul>
            </div>
            <div>
                <h4 class="text-lg font-bold mb-4 accent-color">Legal</h4>
                <ul class="space-y-2 text-sm">
                    <li><a href="<%= request.getContextPath() %>/termsOfService.jsp" class="hover:underline">Terms of Service</a></li>
                    <li><a href="<%= request.getContextPath() %>/privacy.jsp" class="hover:underline">Privacy Policy</a></li>
                </ul>
            </div>
            <div class="col-span-2 md:col-span-1">
                <h4 class="text-lg font-bold mb-4 accent-color">For Partners</h4>
                <ul class="space-y-2 text-sm">
                    <li><a href="<%= request.getContextPath() %>/adminAuth.jsp?tab=register" class="hover:underline">Register as Partner</a></li>
                    <li><a href="<%= request.getContextPath() %>/workerAuth.jsp" class="hover:underline">Partner Login</a></li>
                </ul>
            </div>
            <div class="md:col-span-2">
                <h4 class="text-lg font-bold mb-4 accent-color">Secure Payment</h4>
                <p class="text-sm">We accept Visa, MasterCard, FPX, PayPal, TNG, and ensure all payments are secured via tokenization.</p>
                <div class="mt-4 text-xs text-gray-300">&copy; 2026 LUMENA HOME. All rights reserved.</div>
            </div>
        </div>
    </footer>

    <div class="fixed bottom-6 right-6 z-50">
        <button id="open-chat-button" class="deep-purple-bg text-white w-14 h-14 rounded-full shadow-2xl flex items-center justify-center hover:opacity-90 transition duration-300 transform hover:scale-105">
            <i class="fas fa-question-circle text-2xl"></i> 
        </button>
    </div>

    <div id="support-modal" class="fixed inset-0 bg-gray-900 bg-opacity-50 flex justify-end items-end p-4 z-[99] hidden">
        <div class="bg-white rounded-xl shadow-2xl w-full max-w-sm transform transition-transform duration-300 translate-y-full" id="modal-content">
            <div class="p-4 deep-purple-bg text-white rounded-t-xl flex justify-between items-center">
                <h3 class="text-lg font-bold">LUMENA Support</h3>
                <button id="close-chat-button" class="text-white hover:text-gray-200"><i class="fas fa-times text-xl"></i></button>
            </div>
            <div class="p-5 space-y-4">
                <div class="border border-gray-300 rounded-lg p-4 bg-gray-50">
                    <p class="font-semibold deep-purple-text mb-2 text-sm">Live Chat with Customer Service</p>
                    <textarea class="w-full border border-gray-300 rounded-md p-2 text-xs focus:ring-purple-400 outline-none" rows="2" placeholder="Start typing..."></textarea>
                    <button class="mt-2 w-full deep-purple-bg text-white py-2 rounded-md text-xs font-bold uppercase tracking-widest">Send Message</button>
                </div>
                <div class="space-y-2">
                    <a href="<%= request.getContextPath() %>/faq.jsp" class="flex items-center space-x-3 text-gray-700 text-sm font-bold"><i class="fas fa-info-circle"></i><span>FAQ</span></a>
                    <a href="<%= request.getContextPath() %>/contactUs.jsp" class="flex items-center space-x-3 text-gray-700 text-sm font-bold"><i class="fas fa-envelope"></i><span>Contact Us</span></a>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const openButton = document.getElementById('open-chat-button');
            const closeButton = document.getElementById('close-chat-button');
            const modal = document.getElementById('support-modal');
            const modalContent = document.getElementById('modal-content');

            function openModal() {
                modal.classList.remove('hidden');
                setTimeout(() => { modalContent.style.transform = 'translateY(0)'; }, 10);
            }
            function closeModal() {
                modalContent.style.transform = 'translateY(100%)';
                setTimeout(() => { modal.classList.add('hidden'); }, 300);
            }
            openButton.addEventListener('click', openModal);
            closeButton.addEventListener('click', closeModal);
            modal.addEventListener('click', function(e) { if (e.target === modal) closeModal(); });
        });
    </script>
</body>
</html>