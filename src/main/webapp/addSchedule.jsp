<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, lumenaDB.DBConnection, java.util.*, java.text.DecimalFormat, lumenaModel.Booking" %>
<%
    List<lumenaModel.Booking> bookedServices = (List<lumenaModel.Booking>) session.getAttribute("bookingList");
    if (bookedServices == null) { bookedServices = new ArrayList<lumenaModel.Booking>(); }

    Object userObj = session.getAttribute("user");
    boolean isLoggedIn = (userObj instanceof lumenaModel.customer);
    String browseLink = isLoggedIn ? "homeCustomer.jsp" : "ServiceServlet?action=search";
    
    double totalServicePrice = 0.0;
    // JUST ONE LOOP HERE
    for (lumenaModel.Booking b : bookedServices) {
        totalServicePrice += b.getPrice(); 
    }

    double taxRate = 0.06; 
    double totalTax = totalServicePrice * taxRate;
    double grandTotal = totalServicePrice + totalTax;
    
    DecimalFormat df = new DecimalFormat("0.00");
    java.text.SimpleDateFormat timeFormat = new java.text.SimpleDateFormat("h:mm a");
    java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("dd MMM yyyy");
    
    // This sends the CLEAN price to the payment page
    session.setAttribute("grandTotal", grandTotal);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>LUMENA HOME | Scheduled Services</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

    <style>
        :root { --primary-color: #c1a0e0; --secondary-color: #9d3bad; }

        html, body {
            height: 100vh !important;
            width: 100vw !important;
            margin: 0 !important;
            padding: 0 !important;
            overflow: hidden !important;
            font-family: 'Poppins', sans-serif;
            background-color: #fcfcfc;
        }

        body { display: flex; flex-direction: column; }
        header { flex-shrink: 0; z-index: 50; }
        main { flex: 1; display: flex; overflow: hidden; }

        .dashboard-container { display: flex; width: 100%; height: 100%; }

        .main-content-box {
            background: white;
            border-radius: 24px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
            display: flex;
            flex-direction: column;
            height: 100%;
            overflow: hidden;
        }

        .content-left {
            flex: 1;
            display: flex;
            flex-direction: column;
            padding: 2rem 3rem;
            height: calc(100vh - 80px);
            overflow: hidden;
        }

        .summary-sidebar {
            width: 420px;
            background-color: white;
            border-left: 1px solid #f3f4f6;
            display: flex;
            flex-direction: column;
            overflow-y: auto;
            padding: 2.5rem;
            flex-shrink: 0;
        }

        .tab-container {
            display: flex;
            gap: 12px;
            padding: 4px;
            background: #f9fafb;
            border-radius: 16px;
            margin-bottom: 24px;
            flex-shrink: 0;
        }

        .tab-button {
            padding: 10px 20px;
            color: #9ca3af;
            font-size: 10px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.1em;
            border-radius: 12px;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .tab-button.active {
            background: white;
            color: var(--secondary-color);
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .glass-card { 
            background: white; 
            border: 2px solid #eee; 
            border-radius: 2rem;
            padding: 2rem;
        }
        
        .deep-purple-text { color: var(--secondary-color); }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        
        .am-pm-toggle.am-pm-active { background: #9d3bad !important; color: white !important; }

        @keyframes shake {
		    0%, 100% { transform: translateX(0); }
		    25% { transform: translateX(-8px); }
		    75% { transform: translateX(8px); }
		}
		.shake { animation: shake 0.4s ease-in-out; }

        /* 1. Pulse for unset items */
        .pulse-warning { animation: pulse-soft 2s infinite; }
        @keyframes pulse-soft {
            0%, 100% { border-color: #f3f4f6; }
            50% { border-color: #fecaca; background-color: #fffafb; }
        }
    </style>
</head>
<body>

<header>
    <jsp:include page="navbar.jsp" />
</header>

<main>
    <div class="dashboard-container">
        <div class="content-left">
            <div class="flex items-center justify-between mb-6 flex-shrink-0">
                <h1 class="text-3xl font-black text-gray-900 tracking-tight">Scheduled Services</h1>
                <% if (!isLoggedIn) { %>
                    <span class="text-[9px] font-black bg-amber-50 text-amber-600 px-3 py-1 rounded-full border border-amber-100 uppercase tracking-widest">
                        <i class="fas fa-user-slash mr-1"></i> Guest Mode
                    </span>
                <% } %>
            </div>
            
            <div class="main-content-box p-8">
                <% if (bookedServices.isEmpty()) { %>
				    <div class="text-center py-20 flex-grow flex flex-col justify-center items-center">
				        <div class="w-20 h-20 bg-gray-50 text-gray-200 rounded-3xl flex items-center justify-center mb-6">
                            <i class="fas fa-calendar-xmark text-3xl"></i>
                        </div>
				        <h3 class="text-sm font-black text-gray-400 uppercase tracking-widest">Your list is empty</h3>
				        <a href="<%= browseLink %>" class="mt-8 deep-purple-bg text-white px-10 py-4 rounded-2xl font-black text-[10px] uppercase tracking-widest shadow-xl shadow-purple-100">
				            <%= isLoggedIn ? "Explore Services" : "Browse Services" %>
				        </a>
				    </div>
				<% } else { %>
                    <div class="tab-container">
                        <% for (int i = 0; i < bookedServices.size(); i++) { 
                            lumenaModel.Booking b = bookedServices.get(i);
                            boolean isScheduled = (b.getBookingDate() != null && b.getStartHour() != null);
                        %>
                            <button class="tab-button <%= i == 0 ? "active" : "" %>" onclick="openTab(event, 'service<%= i %>')">
                                <span class="w-2 h-2 rounded-full <%= isScheduled ? "bg-emerald-400" : "bg-rose-400 animate-pulse" %>"></span>
                                Item #<%= i + 1 %>
                            </button>
                        <% } %>
                    </div>

                    <div class="flex-grow overflow-y-auto pr-2 custom-scrollbar">
                        <% for (int i = 0; i < bookedServices.size(); i++) {
                            lumenaModel.Booking b = bookedServices.get(i);
                            String serviceId = b.getServiceId();
                            double servicePrice = b.getPrice();
                            boolean needsDate = (b.getBookingDate() == null);
                            boolean needsTime = (b.getStartHour() == null);
                        %>
                        <div id="service<%= i %>" class="tab-content <%= i == 0 ? "active" : "hidden" %>">
                            <div class="glass-card">
                                <div class="flex justify-between items-start mb-8">
                                    <div>
                                        <p class="text-[10px] font-black text-[#9d3bad] uppercase tracking-widest mb-1">Service Selected</p>
                                        <h3 class="text-3xl font-black text-gray-900 tracking-tight"><%= (b.getService() != null) ? b.getService().getServiceName() : serviceId %></h3>
                                    </div>
                                    <form action="BookingServlet" method="POST">
                                        <input type="hidden" name="action" value="removeSchedule">
                                        <input type="hidden" name="serviceIndex" value="<%= i %>">
                                        <button type="submit" class="w-10 h-10 rounded-xl bg-rose-50 text-rose-500 flex items-center justify-center hover:bg-rose-500 hover:text-white transition-all">
                                            <i class="fas fa-trash-can text-sm"></i>
                                        </button>
                                    </form>
                                </div>

								<div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-8">
								    <div class="p-6 bg-gray-50 rounded-2xl border border-gray-100 <%= needsDate ? "pulse-warning border-dashed" : "" %>">
								        <p class="text-[9px] font-black text-gray-400 uppercase tracking-widest mb-3">Appointment Date</p>
								        <div class="flex items-center text-gray-900 font-bold">
								            <i class="fas fa-calendar <%= needsDate ? "text-rose-300" : "deep-purple-text" %> mr-3"></i> 
								            <%= (b.getBookingDate() != null) ? dateFormat.format(b.getBookingDate()) : "Not set" %>
								        </div>
								    </div>
								    
								    <div class="p-6 bg-gray-50 rounded-2xl border border-gray-100 <%= needsTime ? "pulse-warning border-dashed" : "" %>">
								        <p class="text-[9px] font-black text-gray-400 uppercase tracking-widest mb-3">Time Window</p>
								        <div class="flex items-center text-gray-900 font-bold">
								            <i class="fas fa-clock <%= needsTime ? "text-rose-300" : "deep-purple-text" %> mr-3"></i> 
								            <% if (b.getStartHour() != null) { %>
								                <%= timeFormat.format(b.getStartHour()) %>
								                <% if (b.getFinishHour() != null) { %> - <%= timeFormat.format(b.getFinishHour()) %> <% } %>
								            <% } else { %>
								                Not set
								            <% } %>
								        </div>
								    </div>
								</div>

                                <div class="flex items-center justify-between p-6 bg-purple-50 rounded-2xl border border-purple-100 mb-8">
                                    <span class="text-xs font-black deep-purple-text uppercase tracking-widest">Estimated Price</span>
                                    <span class="text-xl font-black text-gray-900 tracking-tight">RM <%= df.format(servicePrice) %></span>
                                </div>

                                <button onclick="openTimePicker(<%= i %>, '<%= serviceId %>')" class="w-full py-4 bg-white border-2 border-purple-100 deep-purple-text rounded-2xl font-black text-[10px] uppercase tracking-widest hover:bg-gray-50 transition-all">
                                    <i class="fas fa-pen-to-square mr-2"></i> Update Appointment Info
                                </button>
                            </div>
                        </div>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>

        <aside class="summary-sidebar">
            <h2 class="text-[12px] font-black text-gray-400 uppercase tracking-[0.3em] mb-8">Booking Summary</h2>
            
            <div class="flex-grow space-y-3">
			    <% for (int i = 0; i < bookedServices.size(); i++) {
			        lumenaModel.Booking b = bookedServices.get(i);
			        boolean isHourly = b.getService() != null && "per hour".equalsIgnoreCase(b.getService().getPriceUnit());
			        
			        // Calculate duration for display
			        double hours = 0;
			        if (b.getStartHour() != null && b.getFinishHour() != null) {
			            long diff = b.getFinishHour().getTime() - b.getStartHour().getTime();
			            hours = diff / (1000.0 * 60 * 60);
			            if (hours <= 0) hours = 1.0; 
			        }
			    %>
			    <div class="p-4 rounded-2xl border border-gray-50 bg-gray-50/50">
			        <div class="flex justify-between items-start mb-1">
			            <span class="text-[11px] font-bold text-gray-600 truncate pr-4">
			                <%= (b.getService() != null) ? b.getService().getServiceName() : b.getServiceId() %>
			            </span>
			            <span class="font-black text-gray-900 text-xs">RM <%= df.format(b.getPrice()) %></span>
			        </div>
			        
			        <% if (isHourly && hours > 0) { %>
			            <div class="flex justify-between items-center">
			                <span class="text-[9px] text-purple-400 font-bold uppercase tracking-wider">
			                    <i class="fas fa-clock mr-1"></i> <%= String.format("%.1f", hours) %> Hours
			                </span>
			                <span class="text-[9px] text-gray-400 italic">
			                    (RM <%= df.format(b.getService().getFixedRate()) %>/hr)
			                </span>
			            </div>
			        <% } %>
			    </div>
			    <% } %>
			    
			    <a href="<%= browseLink %>" class="w-full py-4 mt-4 border-2 border-dashed border-gray-200 rounded-2xl text-gray-400 font-black text-[10px] uppercase tracking-widest flex items-center justify-center hover:border-purple-200 hover:text-purple-400 transition">
			        <i class="fas fa-plus mr-2"></i> Add More Services
			    </a>
			</div>

            <div class="mt-10 pt-8 border-t border-gray-100">
                <div class="space-y-3 mb-8">
                    <div class="flex justify-between text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                        <span>Subtotal</span>
                        <span>RM <%= df.format(totalServicePrice) %></span>
                    </div>
                    <div class="flex justify-between text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                        <span>SST (6%)</span>
                        <span>RM <%= df.format(totalTax) %></span>
                    </div>
                    <div class="flex justify-between items-baseline pt-4">
                        <span class="text-[11px] font-black text-gray-900 uppercase tracking-widest">Grand Total</span>
                        <span class="text-3xl font-black deep-purple-text tracking-tighter">RM <%= df.format(grandTotal) %></span>
                    </div>
                </div>
				
				<form action="BookingServlet" method="POST" id="finalForm" onsubmit="return validateCheckout(event)">
				    <input type="hidden" name="action" value="confirmBooking">
				    
				    <div class="relative">
					    <div id="checkoutWarning" class="hidden absolute -top-14 left-0 right-0 deep-purple-bg text-white text-[9px] font-black uppercase tracking-widest py-3 rounded-xl text-center animate-bounce z-[100] shadow-2xl">
					        <span id="warningMsg">Your list is empty!</span>
					        <div class="absolute -bottom-1 left-1/2 -translate-x-1/2 w-3 h-3 deep-purple-bg rotate-45"></div>
					    </div>
				
				        <button type="submit" id="checkoutBtn"
				                class="w-full py-5 rounded-2xl font-black text-[11px] uppercase tracking-[0.2em] shadow-xl transition-all
				                <%= (bookedServices.isEmpty()) ? "bg-gray-200 text-gray-400" : "deep-purple-bg text-white hover:scale-[1.02] shadow-purple-100" %>">
				            <%= isLoggedIn ? "Proceed to Checkout" : "View Summary & Pay" %>
				        </button>
				    </div>
				</form>
            </div>
        </aside>
    </div>
</main>

<div id="timePickerModal" class="hidden fixed inset-0 z-50 flex items-center justify-center p-4">
    <div class="absolute inset-0 bg-gray-900/40 backdrop-blur-md" onclick="closeTimePicker()"></div>
    <div class="relative bg-white rounded-[2.5rem] w-full max-w-md shadow-2xl overflow-hidden border border-white/20">
        <div class="deep-purple-bg p-8 text-white flex justify-between items-end">
            <div>
                <p class="text-[10px] font-black uppercase tracking-[0.3em] opacity-70 mb-1">Appointment</p>
                <h3 class="font-black text-2xl tracking-tight">Set Schedule</h3>
            </div>
            <div id="durationBadge" class="bg-white/20 backdrop-blur px-3 py-1 rounded-full text-[9px] font-black uppercase tracking-widest hidden">
                Duration: <span id="durationValue">0</span>h
            </div>
        </div>
        
        <div class="p-10">
	        <div id="modalWarning" class="hidden bg-rose-50 text-rose-600 text-[10px] font-black uppercase tracking-widest p-4 rounded-xl mb-6 flex items-center border border-rose-100">
			    <i class="fas fa-triangle-exclamation mr-3"></i> <span id="modalWarningText">Select both Date and Time</span>
			</div>
			
			<label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">1. Pick Date</label>
			<input type="date" id="modal-date" class="w-full p-4 bg-gray-50 border border-gray-100 rounded-2xl mb-8 font-bold text-gray-700 focus:outline-none focus:border-purple-300">
	            
            <label class="block text-[10px] font-black text-gray-400 uppercase tracking-widest mb-3 ml-1">2. Time Range</label>
				<div class="space-y-4 mb-10">
				    <div class="flex items-center justify-between bg-purple-50 p-4 rounded-2xl border border-purple-100">
				        <span class="text-[10px] font-black text-purple-400 uppercase ml-2">Start</span>
				        <div class="flex items-center gap-2">
				            <input type="number" id="time-hour" onchange="calculateDuration()" min="1" max="12" value="09" class="w-10 text-center text-xl font-black bg-transparent">
				            <span class="font-bold">:</span>
				            <input type="number" id="time-minute" onchange="calculateDuration()" min="0" max="59" value="00" step="15" class="w-10 text-center text-xl font-black bg-transparent">
				            <div class="flex flex-col gap-1">
				                <button id="am-toggle" onclick="setAmPm('AM')" class="am-pm-toggle px-2 py-1 rounded text-[9px] font-black border border-purple-200">AM</button>
				                <button id="pm-toggle" onclick="setAmPm('PM')" class="am-pm-toggle px-2 py-1 rounded text-[9px] font-black border border-purple-200">PM</button>
				            </div>
				        </div>
				    </div>
				
				    <div class="flex items-center justify-between bg-gray-50 p-4 rounded-2xl border border-gray-100">
				        <span class="text-[10px] font-black text-gray-400 uppercase ml-2">End</span>
				        <div class="flex items-center gap-2">
				            <input type="number" id="finish-hour" onchange="calculateDuration()" min="1" max="12" value="11" class="w-10 text-center text-xl font-black bg-transparent">
				            <span class="font-bold">:</span>
				            <input type="number" id="finish-minute" onchange="calculateDuration()" min="0" max="59" value="00" step="15" class="w-10 text-center text-xl font-black bg-transparent">
				            <div class="flex flex-col gap-1">
				                <button id="fam-toggle" onclick="setFinishAmPm('AM')" class="am-pm-toggle px-2 py-1 rounded text-[9px] font-black border border-gray-200">AM</button>
				                <button id="fpm-toggle" onclick="setFinishAmPm('PM')" class="am-pm-toggle px-2 py-1 rounded text-[9px] font-black border border-gray-200 am-pm-active">PM</button>
				            </div>
				        </div>
				    </div>
				</div>
            <button onclick="saveSelectedTime()" class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black text-[11px] uppercase tracking-widest shadow-xl shadow-purple-100">
                Confirm Appointment
            </button>
        </div>
    </div>
</div>

<script>
	let selectedAmPm = 'AM';
	let finishAmPm = 'PM';
	let currentServiceIndex = 0;

    // 4. Modal Duration Calculator
    function calculateDuration() {
        let startH = parseInt(document.getElementById('time-hour').value);
        let startM = parseInt(document.getElementById('time-minute').value);
        let endH = parseInt(document.getElementById('finish-hour').value);
        let endM = parseInt(document.getElementById('finish-minute').value);

        if (selectedAmPm === 'PM' && startH < 12) startH += 12;
        if (selectedAmPm === 'AM' && startH === 12) startH = 0;
        if (finishAmPm === 'PM' && endH < 12) endH += 12;
        if (finishAmPm === 'AM' && endH === 12) endH = 0;

        let startTotal = (startH * 60) + startM;
        let endTotal = (endH * 60) + endM;
        let diff = endTotal - startTotal;

        const badge = document.getElementById('durationBadge');
        const val = document.getElementById('durationValue');
        const warning = document.getElementById('modalWarning');
        const warningText = document.getElementById('modalWarningText');

        if (diff > 0) {
            badge.classList.remove('hidden');
            badge.classList.replace('bg-rose-500', 'bg-white/20');
            val.innerText = (diff / 60).toFixed(1);
            warning.classList.add('hidden');
            return true;
        } else {
            badge.classList.remove('hidden');
            badge.classList.replace('bg-white/20', 'bg-rose-500');
            val.innerText = "!";
            warningText.innerText = "End time must be after start time";
            warning.classList.remove('hidden');
            return false;
        }
    }

	function setFinishAmPm(p) {
	    finishAmPm = p;
	    document.getElementById('fam-toggle').classList.toggle('am-pm-active', p === 'AM');
	    document.getElementById('fpm-toggle').classList.toggle('am-pm-active', p === 'PM');
        calculateDuration();
	}
	
    function openTab(evt, tabId) {
        document.querySelectorAll('.tab-content').forEach(t => t.classList.add('hidden'));
        document.querySelectorAll('.tab-button').forEach(b => b.classList.remove('active'));
        document.getElementById(tabId).classList.remove('hidden');
        evt.currentTarget.classList.add('active');
    }

    function setAmPm(p) {
        selectedAmPm = p;
        document.getElementById('am-toggle').classList.toggle('am-pm-active', p === 'AM');
        document.getElementById('pm-toggle').classList.toggle('am-pm-active', p === 'PM');
        calculateDuration();
    }

    function openTimePicker(idx, sid) {
        currentServiceIndex = idx;
        document.getElementById('timePickerModal').classList.remove('hidden');
        setAmPm('AM');
        calculateDuration();
    }

    function closeTimePicker() {
        document.getElementById('timePickerModal').classList.add('hidden');
    }

    function saveSelectedTime() {
        if(!calculateDuration()) return; // Prevent saving if invalid

        const dInput = document.getElementById('modal-date');
        const hInput = document.getElementById('time-hour');
        const mInput = document.getElementById('time-minute');
        const fhInput = document.getElementById('finish-hour');
        const fmInput = document.getElementById('finish-minute');
        
        const d = dInput.value;
        let h = parseInt(hInput.value);
        let fh = parseInt(fhInput.value);

        if (!d) {
            document.getElementById('modalWarning').classList.remove('hidden');
            document.getElementById('modalWarningText').innerText = "Select a date first";
            return;
        }

        if (selectedAmPm === 'PM' && h < 12) h += 12;
        if (selectedAmPm === 'AM' && h === 12) h = 0;
        const startTime24 = (h < 10 ? '0'+h : h) + ":" + mInput.value.padStart(2, '0');

        if (finishAmPm === 'PM' && fh < 12) fh += 12;
        if (finishAmPm === 'AM' && fh === 12) fh = 0;
        const finishTime24 = (fh < 10 ? '0'+fh : fh) + ":" + fmInput.value.padStart(2, '0');

        const f = document.createElement('form');
        f.method = 'POST'; 
        f.action = 'BookingServlet';
        
        const params = { 
            action: 'updateDateTime', 
            serviceIndex: currentServiceIndex, 
            rawDate: d, 
            rawTime: startTime24,
            finishTime: finishTime24
        };

        for (let k in params) {
            const i = document.createElement('input'); 
            i.type = 'hidden'; i.name = k; i.value = params[k];
            f.appendChild(i);
        }
        document.body.appendChild(f); 
        f.submit();
    }

    function validateCheckout(e) {
        const listSize = <%= bookedServices.size() %>;
        const warning = document.getElementById('checkoutWarning');
        const warningMsg = document.getElementById('warningMsg');
        const checkoutBtn = document.getElementById('checkoutBtn');

        if (listSize === 0) {
            e.preventDefault();
            warningMsg.innerText = "Your list is empty!";
            warning.classList.remove('hidden');
            setTimeout(() => warning.classList.add('hidden'), 3000);
            return false;
        }

        const serviceDetails = document.querySelectorAll('.glass-card p, .glass-card div');
        let missingSchedule = false;
        
        serviceDetails.forEach(el => {
            if (el.innerText.includes("Not set")) {
                missingSchedule = true;
            }
        });

        if (missingSchedule) {
            e.preventDefault();
            warningMsg.innerText = "Please set Date & Time for ALL services!";
            warning.classList.remove('hidden');
            checkoutBtn.classList.add('shake');
            setTimeout(() => {
                warning.classList.add('hidden');
                checkoutBtn.classList.remove('shake');
            }, 3000);
            return false;
        }
        return true; 
    }
</script>
</body>
</html>