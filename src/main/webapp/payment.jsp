<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, lumenaModel.customer, lumenaModel.Booking" %>
<%
    // 1. Data Retrieval
    List<Booking> bookingList = (List<Booking>) session.getAttribute("bookingList");
    if (bookingList == null) {
        bookingList = new ArrayList<Booking>();
    }

    // 2. Financial calculations
    double subtotal = 0.0;
    for (Booking b : bookingList) {
        // Since the Servlet already ran b.setPrice(hourlyTotal),
        // we just sum the prices directly.
        subtotal += b.getPrice();
    }
    
    double taxAmount = subtotal * 0.06;
    double grandTotal = subtotal + taxAmount;
    
    session.setAttribute("grandTotal", grandTotal);
    
    java.text.DecimalFormat df = new java.text.DecimalFormat("0.00");
    String pendingMethod = (String) session.getAttribute("pendingMethod");
    session.removeAttribute("pendingMethod");
    
    java.text.SimpleDateFormat timeFormat = new java.text.SimpleDateFormat("h:mm a");
    java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("dd MMM yyyy");
    
    String tempTxnID = "TXN-" + System.currentTimeMillis() + "-" + session.getId().substring(0,5);
    session.setAttribute("currentTxnID", tempTxnID);
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Secure Payment</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --primary-color: #c1a0e0; --secondary-color: #9d3bad; }
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        
        /* adminDashboard.jsp Styling Constants */
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        
        .main-content-box {
            background: white;
            border-radius: 32px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.04);
        }

        .payment-method { 
            border: 2px solid #f3f4f6; 
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
            cursor: pointer; 
            position: relative;
            background: #fafafa;
        }
        .payment-method:hover { border-color: #c1a0e0; transform: translateY(-2px); }
        .payment-method.active { 
            border-color: var(--secondary-color) !important; 
            background-color: white;
            box-shadow: 0 10px 20px -10px rgba(157, 59, 173, 0.3);
        }
        .payment-method.active::after {
            content: "\f058"; font-family: "Font Awesome 6 Free"; font-weight: 900;
            position: absolute; top: -10px; right: -10px; background: white;
            color: #9d3bad; border-radius: 50%; font-size: 1.4rem;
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

        .custom-scrollbar::-webkit-scrollbar { width: 5px; }
        .custom-scrollbar::-webkit-scrollbar-thumb { background-color: #e5e7eb; border-radius: 10px; }
        
        header { flex-shrink: 0; z-index: 50; }
    </style>
</head>
<body class="min-h-screen">

<header>
    <jsp:include page="navbar.jsp" />
</header>

<% if (request.getAttribute("showToast") != null || request.getParameter("restored") != null) { %>
    <div id="restoreToast" class="fixed top-24 left-1/2 -translate-x-1/2 z-[100] deep-purple-bg text-white px-8 py-4 rounded-2xl shadow-2xl flex items-center gap-4 animate-bounce">
        <div class="bg-white/20 rounded-full p-1.5"><i class="fas fa-check text-xs"></i></div>
        <span class="text-[10px] font-black uppercase tracking-[0.2em]">Session Restored! Continue Payment</span>
    </div>
    <script>setTimeout(() => { document.getElementById('restoreToast').style.display = 'none'; }, 4000);</script>
<% } %>

<main class="container mx-auto p-6 md:p-12 flex justify-center max-w-7xl">
    <div class="main-content-box overflow-hidden grid grid-cols-1 lg:grid-cols-3">
        
        <div class="lg:col-span-2 p-10 md:p-14 border-r border-gray-50">
            <h2 class="text-3xl font-black text-gray-900 tracking-tight mb-2">Payment Method</h2>
            <p class="text-[10px] font-black text-gray-400 uppercase tracking-[0.3em] mb-10">Select your preferred secure gateway</p>
            
            <form id="unified-payment-form" action="PaymentServlet" method="POST" class="space-y-8" onsubmit="return validatePayment(event)">
                <input type="hidden" name="action" value="confirmPayment">
                <input type="hidden" name="paymentMethod" id="selected-method-input">
                <input type="hidden" name="source" value="payment.jsp">

                <div class="grid grid-cols-2 md:grid-cols-4 gap-5 mb-12">
                    <button type="button" id="card-btn" onclick="setMethod('Credit/Debit Card')" class="payment-method p-6 rounded-3xl flex flex-col items-center gap-3">
                        <i class="fas fa-credit-card text-2xl text-gray-400 group-[.active]:text-[#9d3bad]"></i>
                        <span class="text-[9px] font-black text-gray-400 uppercase tracking-widest">Cards</span>
                    </button>
                    <button type="button" id="fpx-btn" onclick="setMethod('Online Banking/FPX')" class="payment-method p-6 rounded-3xl flex flex-col items-center justify-center gap-3">
                        <i class="fas fa-university text-2xl text-gray-400"></i>
                        <span class="text-[9px] font-black text-gray-400 uppercase tracking-widest text-center">FPX</span>
                    </button>
                    <button type="button" id="tng-btn" onclick="setMethod('Touch \'n Go')" class="payment-method p-6 rounded-3xl flex flex-col items-center justify-center gap-3">
                        <i class="fas fa-wallet text-2xl text-gray-400"></i>
                        <span class="text-[9px] font-black text-gray-400 uppercase tracking-widest">TNG</span>
                    </button>
                    <button type="button" id="paypal-btn" onclick="setMethod('PayPal')" class="payment-method p-6 rounded-3xl flex flex-col items-center gap-3">
                        <i class="fab fa-paypal text-2xl text-gray-400"></i>
                        <span class="text-[9px] font-black text-gray-400 uppercase tracking-widest">PayPal</span>
                    </button>
                </div>

                <div id="section-card" class="payment-section hidden space-y-5 animate-in fade-in slide-in-from-top-4 duration-300">
                    <div class="space-y-2">
                        <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">Card Number</label>
                        <input type="text" name="cardNumber" class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700" placeholder="XXXX XXXX XXXX XXXX">
                    </div>
                    <div class="grid grid-cols-2 gap-5">
                        <div class="space-y-2">
                            <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">Expiry Date</label>
                            <input type="text" name="expiry" class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700" placeholder="MM/YY">
                        </div>
                        <div class="space-y-2">
                            <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest ml-1">CVV</label>
                            <input type="text" name="cvc" class="input-field w-full p-4 rounded-2xl text-sm font-bold text-gray-700" placeholder="000">
                        </div>
                    </div>
                </div>

                <div id="section-fpx" class="payment-section hidden animate-in fade-in slide-in-from-top-4 duration-300">
	                <div id="bankWarning" class="hidden mb-6 bg-rose-50 text-rose-600 text-[10px] font-black uppercase tracking-widest p-4 rounded-2xl border border-rose-100 flex items-center">
					    <i class="fas fa-triangle-exclamation mr-3 text-sm"></i> Action Required: Select a bank
					</div>
					
					<label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4 ml-1">Select Your Bank</label>
					<input type="hidden" name="fpxBank" id="selectedBank">
					<div id="bank-container" class="grid grid-cols-1 gap-3 max-h-72 overflow-y-auto pr-3 custom-scrollbar">
                        <div onclick="selectBank('Maybank2u', this)" class="bank-option flex items-center justify-between p-5 border-2 border-gray-50 rounded-2xl cursor-pointer hover:border-purple-200 transition-all bg-gray-50/50 group">
                            <div class="flex items-center gap-4">
                                <div class="w-10 h-10 rounded-xl bg-yellow-400 flex items-center justify-center text-white font-black text-xs">M</div>
                                <span class="text-sm font-black text-gray-700 uppercase tracking-tight">Maybank2u</span>
                            </div>
                            <i class="fas fa-circle-check text-gray-200 group-[.border-[#9d3bad]]:text-[#9d3bad]"></i>
                        </div>
                        <div onclick="selectBank('CIMB Clicks', this)" class="bank-option flex items-center justify-between p-5 border-2 border-gray-50 rounded-2xl cursor-pointer hover:border-purple-200 transition-all bg-gray-50/50 group">
                            <div class="flex items-center gap-4">
                                <div class="w-10 h-10 rounded-xl bg-red-600 flex items-center justify-center text-white font-black text-xs">C</div>
                                <span class="text-sm font-black text-gray-700 uppercase tracking-tight">CIMB Clicks</span>
                            </div>
                            <i class="fas fa-circle-check text-gray-200 group-[.border-[#9d3bad]]:text-[#9d3bad]"></i>
                        </div>
                    </div>
                </div>

                <div id="section-ewallet" class="payment-section hidden animate-in fade-in slide-in-from-top-4 duration-300">
                    <div class="bg-purple-50 p-6 rounded-2xl border border-purple-100 text-purple-600 flex items-center gap-4">
                        <i class="fas fa-shield-halved text-2xl"></i>
                        <p class="text-[10px] font-black uppercase tracking-widest">Redirecting to secure gateway to complete authentication.</p>
                    </div>
                </div>
				
				<div class="relative pt-10 border-t border-gray-50"> 
				    <div id="methodWarning" class="hidden absolute -top-10 left-0 right-0 deep-purple-bg text-white text-[9px] font-black uppercase tracking-widest py-3 rounded-xl text-center animate-bounce z-[100] shadow-2xl">
				        <i class="fas fa-exclamation-circle mr-2"></i> Please select a payment method first!
				    </div>
				
				    <div class="flex flex-col sm:flex-row gap-4">
				        <a href="addSchedule.jsp" class="sm:w-1/3 bg-gray-50 text-gray-400 py-4 rounded-2xl font-black text-[10px] uppercase tracking-widest text-center hover:bg-gray-100 transition-all">
				            CANCEL
				        </a>
				        <button type="submit" class="sm:flex-1 deep-purple-bg text-white py-4 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl shadow-purple-100 flex items-center justify-center gap-3 hover:scale-[1.02] transition-all">
				            <% if (session.getAttribute("user") != null) { %>
				                <i class="fas fa-lock text-sm"></i> CONFIRM & PAY RM <%= df.format(grandTotal) %>
				            <% } else { %>
				                <i class="fas fa-user-circle text-sm"></i> LOGIN & PAY RM <%= df.format(grandTotal) %>
				            <% } %>
				        </button>
				    </div>
				</div>
            </form>
        </div>

        <div class="bg-gray-50/50 p-10 md:p-14">
            <h2 class="text-[11px] font-black text-gray-400 uppercase tracking-[0.3em] mb-10">Order Summary</h2>
            <div class="space-y-6 mb-10 max-h-[400px] overflow-y-auto pr-3 custom-scrollbar">
                <% for (Booking b : bookingList) { 
				    boolean isHourly = b.getService() != null && "per hour".equalsIgnoreCase(b.getService().getPriceUnit());
				    double hours = 0;
				    if (isHourly && b.getStartHour() != null && b.getFinishHour() != null) {
				        long diff = b.getFinishHour().getTime() - b.getStartHour().getTime();
				        hours = diff / (1000.0 * 60 * 60);
				        if (hours <= 0) hours = 1.0;
				    }
				%>
				<div class="flex justify-between items-start group pb-4">
				    <div class="flex flex-col space-y-1">
				        <span class="text-xs font-black text-gray-900 uppercase tracking-tight">
				            <%= (b.getService() != null) ? b.getService().getServiceName() : "Service" %>
				        </span>
				        <div class="flex items-center gap-2">
				            <span class="text-[8px] font-black <%= isHourly ? "text-purple-600 bg-purple-50" : "text-emerald-600 bg-emerald-50" %> px-2 py-0.5 rounded-full uppercase tracking-widest">
				                <%= isHourly ? String.format("%.1f hrs @ RM %.2f", hours, b.getService().getFixedRate()) : "Fixed Rate" %>
				            </span>
				        </div>
				        <div class="flex flex-col text-[10px] text-gray-400 font-bold uppercase tracking-widest">
				            <span><i class="fas fa-calendar-day mr-1 text-[8px]"></i> <%= dateFormat.format(b.getBookingDate()) %></span>
				            <span><i class="fas fa-clock mr-1 text-[8px]"></i> <%= timeFormat.format(b.getStartHour()) %> - <%= timeFormat.format(b.getFinishHour()) %></span>
				        </div>
				    </div>
				    <span class="text-sm font-black text-gray-900">RM <%= df.format(b.getPrice()) %></span>
				</div>
				<% } %>
            </div>
            
            <div class="space-y-4 pt-10 border-t border-gray-100">
                <div class="flex justify-between text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                    <span>Subtotal</span>
                    <span>RM <%= df.format(subtotal) %></span>
                </div>
                <div class="flex justify-between text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                    <span>SST (6%)</span>
                    <span>RM <%= df.format(taxAmount) %></span>
                </div>
                <div class="flex justify-between items-baseline pt-6 border-t border-dashed border-gray-200">
                    <span class="text-[11px] font-black text-gray-900 uppercase tracking-[0.2em]">Grand Total</span>
                    <span class="text-3xl font-black deep-purple-text tracking-tighter">RM <%= df.format(grandTotal) %></span>
                </div>
            </div>
        </div>
    </div>
</main>

<div id="processingOverlay" class="hidden fixed inset-0 z-[200] bg-gray-900/40 backdrop-blur-md flex items-center justify-center p-6">
    <div class="bg-white p-12 rounded-[2.5rem] shadow-2xl flex flex-col items-center max-w-sm w-full text-center">
        <div class="w-16 h-16 border-[6px] border-purple-50 border-t-[#9d3bad] rounded-full animate-spin mb-8"></div>
        <h3 class="text-xl font-black text-gray-900 tracking-tight mb-2">Processing Payment</h3>
        <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">Securing your booking with LUMENA</p>
    </div>
</div>

<script>
	window.onload = function() {
	    const savedMethod = "<%= (session.getAttribute("pendingMethod") != null) ? session.getAttribute("pendingMethod") : "" %>";
	    if (savedMethod) { setMethod(savedMethod); }
	};

    function setMethod(method) {
        document.getElementById('selected-method-input').value = method;
        document.querySelectorAll('.payment-method').forEach(el => el.classList.remove('active'));
        
        let btnId = "";
        if (method === 'Credit/Debit Card') btnId = 'card-btn';
        else if (method === 'Online Banking/FPX') btnId = 'fpx-btn';
        else if (method === 'Touch \'n Go') btnId = 'tng-btn';
        else if (method === 'PayPal') btnId = 'paypal-btn';

        if (btnId) { document.getElementById(btnId).classList.add('active'); }
        
        document.querySelectorAll('.payment-section').forEach(s => s.classList.add('hidden'));
        
        if (method === 'Credit/Debit Card') document.getElementById('section-card').classList.remove('hidden');
        else if (method === 'Online Banking/FPX') document.getElementById('section-fpx').classList.remove('hidden');
        else document.getElementById('section-ewallet').classList.remove('hidden');
    }

    function selectBank(bankName, element) {
        document.getElementById('selectedBank').value = bankName;
        document.getElementById('bankWarning').classList.add('hidden');
        document.querySelectorAll('.bank-option').forEach(opt => opt.classList.remove('border-[#9d3bad]', 'bg-purple-50'));
        element.classList.add('border-[#9d3bad]', 'bg-purple-50');
    }

    function validatePayment(event) {
        const selectedMethod = document.getElementById('selected-method-input').value;
        if (!selectedMethod) {
            event.preventDefault();
            const mw = document.getElementById('methodWarning');
            mw.classList.remove('hidden');
            setTimeout(() => { mw.classList.add('hidden'); }, 3000);
            return false;
        }

        if (selectedMethod === 'Online Banking/FPX' && !document.getElementById('selectedBank').value) {
            event.preventDefault();
            document.getElementById('bankWarning').classList.remove('hidden');
            return false;
        }

        document.getElementById('processingOverlay').classList.remove('hidden');
        return true;
    }
</script>
</body>
</html>