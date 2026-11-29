<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | FAQ</title>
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

        /* Accordion-specific styles */
        .accordion-item {
            background: #fafafa;
            border-radius: 20px;
            margin-bottom: 12px;
            border: 1px solid #f3f4f6;
            transition: all 0.3s ease;
        }
        
        .accordion-item.item-active {
            background: white;
            border-color: #c1a0e0;
            box-shadow: 0 4px 15px rgba(157, 59, 173, 0.05);
        }

        .accordion-header {
            padding: 1.5rem;
            cursor: pointer;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .accordion-content {
            max-height: 0;
            overflow: hidden;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            padding: 0 1.5rem;
        }

        .accordion-content.active {
            padding-bottom: 1.5rem;
        }

        .accordion-icon {
            width: 32px;
            height: 32px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 10px;
            background: white;
            color: #9ca3af;
            transition: all 0.3s;
            font-size: 0.8rem;
        }
        
        .item-active .accordion-icon {
            background: var(--secondary-color);
            color: white;
            transform: rotate(180deg);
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
                <span class="text-[10px] font-black text-gray-400 uppercase tracking-[0.4em]">Frequently Asked Questions</span>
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
        <div class="container mx-auto px-6 max-w-4xl">
            
            <div class="text-center mb-16">
                <p class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.5em] mb-4">Support & FAQ</p>
                <h1 class="text-4xl md:text-5xl font-black text-gray-900 tracking-tight mb-6">Need Help? We've Got Answers.</h1>
                <p class="text-gray-400 font-medium max-w-2xl mx-auto">Find quick solutions to common questions regarding our booking process, safety standards, and payment security.</p>
            </div>

            <div class="main-content-box p-8 md:p-12">
                <div id="faq-container" class="space-y-10">
                    
                    <section>
                        <h2 class="text-[11px] font-black text-gray-400 uppercase tracking-[0.3em] mb-6 flex items-center">
                            <i class="fas fa-calendar-check mr-3 text-[#9d3bad]"></i> Booking & Services
                        </h2>
                        
                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">How do I book a service?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    You can book directly from the homepage by selecting a service and entering your location. Our system provides instant quotes based on your needs.
                                </p>
                            </div>
                        </div>

                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">What type of services do you offer?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    LUMENA connects you with professional companies for services including Plumbing, Electrical repairs, Home Cleaning, and general Handyman work.
                                </p>
                            </div>
                        </div>
                    </section>
                    
                    <section>
                        <h2 class="text-[11px] font-black text-gray-400 uppercase tracking-[0.3em] mb-6 flex items-center">
                            <i class="fas fa-shield-halved mr-3 text-[#9d3bad]"></i> Safety & Quality
                        </h2>

                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">Are your service providers vetted?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    Yes. We only partner with <b>legally registered companies</b> that undergo extensive vetting, including license verification, insurance confirmation, and background checks on all employed workers.
                                </p>
                            </div>
                        </div>

                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">What happens if I'm not satisfied?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    Your satisfaction is guaranteed. Please contact our support team immediately. We will investigate the issue and work with the partner company to ensure the work is corrected or a resolution is found.
                                </p>
                            </div>
                        </div>
                    </section>

                    <section>
                        <h2 class="text-[11px] font-black text-gray-400 uppercase tracking-[0.3em] mb-6 flex items-center">
                            <i class="fas fa-credit-card mr-3 text-[#9d3bad]"></i> Payments
                        </h2>

                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">How does Upfront Pricing work?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    When you input your service details, our system calculates a firm quote based on the partner's fixed rates. This price is what you pay. No hidden fees or surprise charges.
                                </p>
                            </div>
                        </div>

                        <div class="accordion-item">
                            <div class="accordion-header">
                                <span class="text-sm font-black text-gray-800 uppercase tracking-tight">Is my payment information secure?</span>
                                <div class="accordion-icon"><i class="fas fa-chevron-down"></i></div>
                            </div>
                            <div class="accordion-content">
                                <p class="text-xs font-bold text-gray-500 leading-relaxed border-l-2 border-purple-200 pl-4">
                                    Absolutely. We use a secure <b>tokenization</b> process. Your sensitive card details are never stored on our servers; they are converted into a unique token for safe transactions.
                                </p>
                            </div>
                        </div>
                    </section>

                </div>
            </div>
            
        </div>
    </main>

    <footer class="bg-white border-t border-gray-50 py-10 mt-auto">
        <div class="container mx-auto px-8 flex flex-col md:flex-row justify-between items-center gap-6">
            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest">© 2025 LUMENA HOME. All rights reserved.</p>
            <div class="flex items-center gap-8">
                <a href="<%= request.getContextPath() %>/contactUs.jsp" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Get in Touch</a>
                <a href="#" class="text-[10px] font-black text-gray-400 uppercase tracking-widest hover:deep-purple-text">Privacy Policy</a>
            </div>
        </div>
    </footer>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const items = document.querySelectorAll('.accordion-item');

            items.forEach(item => {
                const header = item.querySelector('.accordion-header');
                const content = item.querySelector('.accordion-content');

                header.addEventListener('click', () => {
                    const isActive = content.classList.contains('active');

                    // Close all other active items
                    items.forEach(otherItem => {
                        const otherContent = otherItem.querySelector('.accordion-content');
                        otherItem.classList.remove('item-active');
                        otherContent.classList.remove('active');
                        otherContent.style.maxHeight = '0';
                    });

                    // Toggle the current item
                    if (!isActive) {
                        item.classList.add('item-active');
                        content.classList.add('active');
                        content.style.maxHeight = content.scrollHeight + 'px';
                    }
                });
            });
        });
    </script>
</body>
</html>