<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.user, lumenaModel.Booking, java.util.*, java.text.SimpleDateFormat" %>

<%
    // 1. Authentication Check (Logic Preserved)
    lumenaModel.user currentUser = (lumenaModel.user) session.getAttribute("user");
    String userRole = (String) session.getAttribute("role");
    
    if (currentUser == null || !"worker".equalsIgnoreCase(userRole)) {
        response.sendRedirect("workerAuth.jsp");
        return;
    }
    
    String workerID = currentUser.getUserId();

    // 2. Data Retrieval
    List<Booking> allScheduled = (List<Booking>) request.getAttribute("scheduledBookings");
    if (allScheduled == null) {
        response.sendRedirect("workerDashboardServlet?action=viewSchedule");
        return;
    }
    
    String fName = "", lName = "";
	fName = (currentUser.getFirstName() != null) ? currentUser.getFirstName() : "";
	lName = (currentUser.getLastName() != null) ? currentUser.getLastName() : "";

    // 3. Logic: Today/Canceled vs Upcoming (Logic Preserved)
    SimpleDateFormat checkDateFmt = new SimpleDateFormat("yyyyMMdd");
    String todayStr = checkDateFmt.format(new Date());
    
    Calendar cal = Calendar.getInstance();
    cal.set(Calendar.HOUR_OF_DAY, 0); cal.set(Calendar.MINUTE, 0);
    cal.set(Calendar.SECOND, 0); cal.set(Calendar.MILLISECOND, 0);
    java.util.Date midnightToday = cal.getTime();

    List<Booking> todayJobs = new ArrayList<>();
    List<Booking> upcomingJobs = new ArrayList<>();
    List<Booking> pastJobs = new ArrayList<>();

    for (Booking b : allScheduled) {
        if (b.getBookingDate() == null) continue;
        String bookingDateStr = checkDateFmt.format(b.getBookingDate());
        String status = b.getStatus();

        if ("En Route".equalsIgnoreCase(status) || "On Site".equalsIgnoreCase(status)) {
            todayJobs.add(b);
        } else if ("Completed".equalsIgnoreCase(status) || "Cancelled".equalsIgnoreCase(status)) {
            pastJobs.add(b);
        } else if (bookingDateStr.equals(todayStr)) {
            todayJobs.add(b);
        } else if (b.getBookingDate().after(new Date())) {
            upcomingJobs.add(b);
        } else {
            pastJobs.add(b); 
        }
    }

    SimpleDateFormat timeFmt = new SimpleDateFormat("hh:mm a");
    SimpleDateFormat dateDisplayFmt = new SimpleDateFormat("EEE, dd MMM");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Schedule | LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: 'Poppins', sans-serif; background: #fcfcfc; padding-bottom: 6rem; }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: #9d3bad; }
        
        /* Dashboard Glass Style */
        .glass-card { background: white; border: 1px solid #f3f4f6; border-radius: 2.5rem; }

        .toggle-switch { position: relative; display: inline-block; width: 44px; height: 22px; }
        .toggle-switch input { opacity: 0; width: 0; height: 0; }
        .slider {
            position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0;
            background-color: #e5e7eb; transition: .4s; border-radius: 34px;
        }
        .slider:before {
            position: absolute; content: ""; height: 16px; width: 16px; left: 3px; bottom: 3px;
            background-color: white; transition: .4s; border-radius: 50%;
        }
        input:checked + .slider { background-color: #10b981; }
        input:checked + .slider:before { transform: translateX(22px); }

        .status-badge { padding: 6px 12px; border-radius: 12px; font-size: 10px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.5px; }
        .status-accepted { background: #eff6ff; color: #1e40af; }
        .status-enroute { background: #fffbeb; color: #92400e; }
        .status-onsite { background: #eef2ff; color: #3730a3; }
        .status-completed { background: #ecfdf5; color: #065f46; }
        .status-cancelled { background: #fef2f2; color: #b91c1c; }

        #chat-popup { display: none; position: fixed; bottom: 100px; right: 24px; width: 340px; height: 480px; background: white; box-shadow: 0 25px 50px -12px rgba(0,0,0,0.15); border-radius: 2rem; flex-direction: column; z-index: 1000; border: 1px solid #f1f1f1; overflow: hidden; }
        .chat-header { background: #9d3bad; color: white; padding: 20px; display: flex; justify-content: space-between; align-items: center; }
    </style>
</head>

<body class="min-h-screen">
    <header class="bg-white border-b sticky top-0 z-30">
        <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Worker ID: <%= workerID %></span>
                    <span class="text-sm font-bold text-gray-800 uppercase"><%= (fName + " " + lName).toUpperCase() %></span>
                </div>
            </div>
            
            <div class="flex items-center space-x-6">
                <div class="flex items-center space-x-2">
                    <span id="status-label" class="text-[10px] font-black text-green-600 uppercase tracking-widest">ONLINE</span>
                    <label class="toggle-switch">
                        <input type="checkbox" id="online-toggle" checked>
                        <span class="slider"></span>
                    </label>
                </div>
                <a href="javascript:void(0);" onclick="openLogoutModal()" class="text-[10px] font-bold text-red-500 hover:bg-red-50 px-4 py-2 rounded-full border border-red-100 transition">LOGOUT</a>
            </div>
        </nav>
    </header>

    <main class="container mx-auto p-6 md:p-8">
        <div class="mb-10">
            <h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">Work Schedule</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Manage your active sessions</p>
        </div>

        <div id="offline-message" class="hidden glass-card p-16 text-center border-2 border-dashed border-gray-100">
            <div class="w-20 h-20 bg-gray-50 text-gray-300 rounded-3xl flex items-center justify-center mx-auto mb-6">
                <i class="fas fa-moon text-3xl"></i>
            </div>
            <h2 class="text-xl font-black text-gray-900 mb-2">Schedule Hidden</h2>
            <p class="text-gray-400 text-sm">Toggle online to view your appointments.</p>
        </div>

        <div id="schedule-content" class="space-y-10">
            <section class="glass-card p-8">
                <div class="flex items-center justify-between mb-8">
                    <div>
                        <h2 class="text-lg font-black text-gray-800 tracking-tight">Today's Agenda</h2>
                        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-widest">Active & Pending</p>
                    </div>
                    <div class="bg-purple-50 px-4 py-2 rounded-xl">
                        <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest"><%= todayJobs.size() %> Jobs</span>
                    </div>
                </div>

                <div class="overflow-x-auto">
                    <table class="w-full text-left">
                        <thead>
                            <tr class="text-[10px] uppercase tracking-[0.15em] text-gray-400 border-b border-gray-50">
                                <th class="pb-4 font-bold">Timeline</th>
                                <th class="pb-4 font-bold">Customer Info</th>
                                <th class="pb-4 font-bold">Service Detail</th>
                                <th class="pb-4 font-bold">Status</th>
                                <th class="pb-4 font-bold text-right">Actions</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-50">
                            <% for(Booking b : todayJobs) { 
                                String status = b.getStatus();
                                String statusClass = "status-" + status.toLowerCase().replace(" ", "");
                            %>
                            <tr class="group">
                                <td class="py-6">
								    <div class="text-sm font-black text-gray-900 tracking-tight">
                                        <%= (b.getStartHour() != null) ? timeFmt.format(b.getStartHour()) : "N/A" %>
                                    </div>
								</td>
								<td class="py-6">
								    <div class="text-sm font-bold text-gray-800"><%= b.getCustomerFirstName() %></div>
								    <% if (b.getBookingDate() != null && b.getBookingDate().before(midnightToday)) { %>
								        <span class="text-[8px] bg-rose-50 text-rose-500 px-2 py-0.5 rounded-md font-black uppercase tracking-widest">Overdue</span>
								    <% } %>
								    <div class="text-[10px] text-gray-400 font-medium mt-1 truncate max-w-[150px]"><%= b.getAddress() %></div>
								</td>
                                <td class="py-6">
								    <div class="text-sm text-gray-700 font-semibold"><%= b.getServiceName() %></div>
								    <div class="mt-1 flex items-center gap-1.5">
								        <div class="w-1.5 h-1.5 rounded-full <%= "Paid".equalsIgnoreCase(b.getTransactionStatus()) ? "bg-green-500" : "bg-amber-400" %>"></div>
								        <span class="text-[9px] font-black uppercase tracking-widest text-gray-400">
								            <%= (b.getTransactionStatus() != null) ? b.getTransactionStatus() : "Pending" %>
								        </span>
								    </div>
								</td>
                                <td class="py-6"><span class="status-badge <%= statusClass %>"><%= status %></span></td>
                                <td class="py-6 text-right">
                                    <div class="flex justify-end gap-2">
                                        <% if ("Accepted".equalsIgnoreCase(status)) { %>
                                            <button onclick="updateStatus('<%= b.getBookingId() %>', 'En Route')" class="px-4 py-2.5 rounded-xl deep-purple-bg text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-100">Start Trip</button>
                                        <% } else if ("En Route".equalsIgnoreCase(status)) { %>
                                            <button onclick="updateStatus('<%= b.getBookingId() %>', 'On Site')" class="px-4 py-2.5 rounded-xl bg-amber-500 text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-amber-100">Arrived</button>
                                        <% } else if ("On Site".equalsIgnoreCase(status)) { %>
                                            <button onclick="updateStatus('<%= b.getBookingId() %>', 'Completed')" class="px-4 py-2.5 rounded-xl bg-emerald-500 text-white text-[10px] font-black uppercase tracking-widest shadow-lg shadow-emerald-100">Finish</button>
                                        <% } %>
                                        <button onclick="openChat('<%= b.getCustomerFirstName() %>')" class="w-10 h-10 flex items-center justify-center rounded-xl bg-gray-50 text-purple-600 border border-gray-100 hover:bg-purple-50 transition">
                                            <i class="fas fa-comment-dots"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                            <% } if(todayJobs.isEmpty()) { %>
                                <tr><td colspan="5" class="py-12 text-center text-gray-400 text-[10px] font-bold uppercase tracking-widest">No tasks assigned for today</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </section>

            <section class="glass-card p-8">
                <h2 class="text-lg font-black text-gray-800 mb-6 tracking-tight">Upcoming Appointments</h2>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <% for(Booking b : upcomingJobs) { %>
                    <div class="group flex items-center justify-between p-5 rounded-3xl bg-gray-50 border border-transparent hover:border-purple-100 hover:bg-white transition-all duration-300">
                        <div class="flex items-center gap-5">
                            <div class="text-center bg-white p-2.5 rounded-2xl border border-gray-100 shadow-sm min-w-[65px]">
                                <div class="text-[9px] uppercase font-black text-purple-500 tracking-widest"><%= new SimpleDateFormat("MMM").format(b.getBookingDate()) %></div>
                                <div class="text-xl font-black text-gray-900"><%= new SimpleDateFormat("dd").format(b.getBookingDate()) %></div>
                            </div>
                            <div>
                                <div class="font-bold text-gray-800 text-sm"><%= b.getServiceName() %></div>
                                <div class="text-[10px] text-gray-400 font-bold uppercase tracking-wider mt-1"><%= timeFmt.format(b.getStartHour()) %> • <%= b.getCustomerFirstName() %></div>
                            </div>
                        </div>
                        <button onclick="openChat('<%= b.getCustomerFirstName() %>')" class="w-10 h-10 rounded-full flex items-center justify-center text-gray-300 group-hover:text-purple-600 group-hover:bg-purple-50 transition">
						    <i class="fas fa-chevron-right text-xs"></i>
						</button>
                    </div>
                    <% } if(upcomingJobs.isEmpty()) { %>
                        <p class="text-gray-400 text-[10px] font-bold uppercase tracking-widest italic py-4">No future bookings scheduled</p>
                    <% } %>
                </div>
            </section>
            
            <section class="mt-12 opacity-80">
			    <button onclick="toggleHistory()" class="flex items-center justify-between w-full py-5 border-t border-gray-100">
			        <h2 class="text-xs font-black text-gray-400 uppercase tracking-[0.2em]">Archived / Cancelled Records</h2>
			        <i id="history-chevron" class="fas fa-chevron-down text-gray-300"></i>
			    </button>
			    
			    <div id="history-content" class="hidden mt-4 space-y-3">
			        <% for(Booking b : pastJobs) { %>
			            <div class="flex items-center justify-between p-5 rounded-2xl bg-gray-50 border border-gray-100">
			                <div class="flex flex-col">
			                    <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest"><%= dateDisplayFmt.format(b.getBookingDate()) %></span>
			                    <span class="text-sm font-bold text-gray-600 mt-0.5"><%= b.getServiceName() %></span>
			                    <span class="text-[10px] text-gray-400 mt-1">Customer: <%= b.getCustomerFirstName() %></span>
			                </div>
			                <span class="status-badge <%= "status-" + b.getStatus().toLowerCase() %>">
			                    <%= b.getStatus() %>
			                </span>
			            </div>
			        <% } %>
			    </div>
			</section>
        </div>
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto px-6">
            <a href="workerDashboardServlet?action=dashboard" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-th-large text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Jobs</span>
            </a>
            <a href="workerDashboardServlet?action=viewSchedule" class="flex flex-col items-center flex-1 text-purple-600">
                <i class="fas fa-calendar-check text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Schedule</span>
            </a>
            <a href="workerDashboardServlet?action=performance" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-chart-bar text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Data</span>
            </a>
            <a href="profile_worker.jsp" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-user text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Me</span>
            </a>
        </div>
    </nav>

    <div id="chat-popup">
        <div class="chat-header">
            <div class="flex items-center gap-3">
                <div class="w-8 h-8 rounded-full bg-white/20 flex items-center justify-center"><i class="fas fa-user text-xs"></i></div>
                <span id="chat-customer-name" class="font-bold text-xs uppercase tracking-widest">Direct Message</span>
            </div>
            <button onclick="closeChat()" class="hover:opacity-70"><i class="fas fa-times"></i></button>
        </div>
        <div id="chat-msg-container" class="flex-1 p-6 overflow-y-auto bg-gray-50 flex flex-col gap-4 text-xs">
            <div class="bg-white p-4 rounded-2xl rounded-tl-none shadow-sm self-start max-w-[80%] border border-gray-100">
                Hello! I am your LUMENA specialist. I am on my way!
            </div>
        </div>
        <div class="p-4 bg-white border-t flex gap-2">
            <input type="text" id="chat-input" class="flex-1 bg-gray-50 rounded-2xl px-5 py-3 text-xs outline-none focus:ring-1 ring-purple-100" placeholder="Type a message...">
            <button onclick="sendMessage()" class="w-11 h-11 rounded-2xl deep-purple-bg text-white flex items-center justify-center shadow-lg shadow-purple-100">
                <i class="fas fa-paper-plane text-xs"></i>
            </button>
        </div>
    </div>

    <form id="statusForm" action="workerDashboardServlet" method="POST" style="display:none;">
        <input type="hidden" name="bookingId" id="formBookingId">
        <input type="hidden" name="action" id="formAction">
    </form>
    
    <div id="logoutModal" class="fixed inset-0 z-[100] hidden items-center justify-center p-4">
    	<div class="absolute inset-0 bg-black/40 backdrop-blur-sm transition-opacity" onclick="closeLogoutModal()"></div>
    	<div class="bg-white rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative z-10 transform transition-all border border-gray-100">
	        <div class="text-center">
	            <div class="w-20 h-20 bg-rose-50 text-rose-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
	                <i class="fas fa-sign-out-alt"></i>
	            </div>
	            
	            <h3 class="text-2xl font-bold text-gray-900 mb-2">Wait! Leaving?</h3>
	            <p class="text-gray-500 text-sm mb-8 leading-relaxed">
	                Are you sure you want to log out of Lumena? You will need to sign back in to get updates on your bookings.
	            </p>
	            
	            <div class="flex flex-col space-y-3">
	                <a href="authServlet?action=logout" 
	                   class="w-full bg-rose-500 hover:bg-rose-600 uppercase text-white font-bold py-4 rounded-2xl transition duration-200 shadow-lg shadow-rose-200">
	                    Yes, Log me out
	                </a>
	                
	                <button onclick="closeLogoutModal()" 
	                        class="w-full bg-gray-50 hover:bg-gray-100 uppercase text-gray-600 font-bold py-4 rounded-2xl transition duration-200">
	                    Nevermind, stay
	                </button>
	            </div>
	        </div>
	    </div>
	</div>

    <script>
        // All function logic preserved exactly
        document.getElementById('online-toggle').addEventListener('change', function() {
            const isOnline = this.checked;
            document.getElementById('status-label').innerText = isOnline ? 'ONLINE' : 'OFFLINE';
            document.getElementById('status-label').className = isOnline ? 'text-[10px] font-black text-green-600 uppercase tracking-widest' : 'text-[10px] font-black text-gray-400 uppercase tracking-widest';
            document.getElementById('schedule-content').style.display = isOnline ? 'block' : 'none';
            document.getElementById('offline-message').classList.toggle('hidden', isOnline);
        });

        window.updateStatus = (id, newStatus) => {
		    let iconType = 'question';
		    let confirmBtnColor = '#9d3bad'; 
		
		    if(newStatus === 'Completed') {
		        iconType = 'success';
		        confirmBtnColor = '#10b981';
		    }
		
		    Swal.fire({
		        title: 'Confirm Update',
		        text: `Update booking status?`,
		        icon: iconType,
		        showCancelButton: true,
		        confirmButtonColor: confirmBtnColor,
		        cancelButtonColor: '#f3f4f6',
		        confirmButtonText: 'Confirm',
                cancelButtonText: 'Cancel',
                reverseButtons: true,
                customClass: {
		            popup: 'rounded-[2rem] p-8',
		            confirmButton: 'rounded-xl px-6 py-3 text-xs font-black uppercase tracking-widest',
		            cancelButton: 'rounded-xl px-6 py-3 text-xs font-black uppercase tracking-widest text-gray-400'
		        }
		    }).then((result) => {
		        if (result.isConfirmed) {
		            document.getElementById('formBookingId').value = id;
		            document.getElementById('formAction').value = 'update_' + newStatus; 
		            document.getElementById('statusForm').submit();
		        }
		    });
		}

        window.openChat = (name) => {
            document.getElementById('chat-customer-name').innerText = "Chat: " + name;
            document.getElementById('chat-popup').style.display = 'flex';
        }
        window.closeChat = () => document.getElementById('chat-popup').style.display = 'none';
        window.sendMessage = () => {
            const input = document.getElementById('chat-input');
            const container = document.getElementById('chat-msg-container');
            if(input.value.trim()){
                const div = document.createElement('div');
                div.className = "bg-purple-600 text-white p-4 rounded-2xl rounded-tr-none shadow-md self-end max-w-[80%]";
                div.innerText = input.value;
                container.appendChild(div);
                input.value = "";
                container.scrollTop = container.scrollHeight;
            }
        }
        
        function toggleHistory() {
            const content = document.getElementById('history-content');
            const chevron = document.getElementById('history-chevron');
            content.classList.toggle('hidden');
            chevron.classList.toggle('fa-chevron-up');
        }
        
        function openLogoutModal() {
            const modal = document.getElementById('logoutModal');
            modal.style.display = 'flex';
            // Prevent scrolling background
            document.body.style.overflow = 'hidden';
        }

        function closeLogoutModal() {
            const modal = document.getElementById('logoutModal');
            modal.style.display = 'none';
            // Restore scrolling
            document.body.style.overflow = 'auto';
        }

        // Close on Escape key
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape') closeLogoutModal();
        });
        
        document.addEventListener('DOMContentLoaded', function() {
            <% 
                // Check if there is a message waiting in the session
                String msg = (String) session.getAttribute("message");
                String err = (String) session.getAttribute("error");
                
                // Crucial: Remove them immediately so they don't pop up again on refresh
                session.removeAttribute("message");
                session.removeAttribute("error");
            %>

            const message = "<%= (msg != null) ? msg : "" %>";
            const error = "<%= (err != null) ? err : "" %>";

            if (message) {
                Swal.fire({
                    icon: 'success',
                    title: 'SUCCESS',
                    text: message,
                    timer: 2500,
                    showConfirmButton: false,
                    customClass: {
                        popup: 'rounded-[2rem] p-8',
                        title: 'text-xl font-black text-gray-900',
                        htmlContainer: 'text-[10px] font-bold text-gray-400 uppercase tracking-widest'
                    }
                });
            }

            if (error) {
                Swal.fire({
                    icon: 'error',
                    title: 'FAILED',
                    text: error,
                    confirmButtonColor: '#9d3bad',
                    customClass: {
                        popup: 'rounded-[2rem] p-8',
                        confirmButton: 'rounded-xl px-8 py-3 text-[10px] font-black uppercase tracking-widest'
                    }
                });
            }
        });
    </script>
</body>
</html>