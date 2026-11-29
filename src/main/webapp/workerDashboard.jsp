<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.user" %>
<%@ page import="lumenaModel.Booking" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // 1. Session & Role Check (Logic Preserved) [cite: 63, 64]
    lumenaModel.user currentUser = (lumenaModel.user) session.getAttribute("user");
    String userRole = (String) session.getAttribute("role");
    
    if (currentUser == null || !"worker".equalsIgnoreCase(userRole)) {
        response.sendRedirect("workerAuth.jsp");
        return;
    }
    
    String workerID = currentUser.getUserId();
    List<Booking> pendingBookings = (List<Booking>) request.getAttribute("pendingBookings");
    if (pendingBookings == null) {
        pendingBookings = new ArrayList<Booking>();
    }
    
    String fName = "", lName = "";
	fName = (currentUser.getFirstName() != null) ? currentUser.getFirstName() : "";
	lName = (currentUser.getLastName() != null) ? currentUser.getLastName() : "";
    
    SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Worker Jobs | LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        /* Updated to match AdminDashboard styling [cite: 13-25] */
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background-color: #9d3bad; }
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
        
        .job-card { transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); }
        .job-card:hover { transform: translateY(-5px); box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.05); }
    </style>
</head>
<body class="min-h-screen pb-24">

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
        <div class="flex items-end justify-between mb-10">
            <div>
                <h1 class="text-2xl font-extrabold text-gray-900 tracking-tight">Available Jobs</h1>
                <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.2em]">Service Broadcasts</p>
            </div>
            <button onclick="location.reload()" class="w-12 h-12 rounded-2xl bg-white border border-gray-100 shadow-sm flex items-center justify-center text-purple-600 hover:bg-purple-50 transition-all">
                <i class="fas fa-sync-alt"></i>
            </button>
        </div>

        <div id="offline-message" class="hidden glass-card p-16 text-center border-2 border-dashed border-gray-100">
            <div class="w-20 h-20 bg-gray-50 text-gray-300 rounded-3xl flex items-center justify-center mx-auto mb-6">
                <i class="fas fa-moon text-3xl"></i>
            </div>
            <h2 class="text-xl font-black text-gray-900 mb-2">You are currently offline</h2>
            <p class="text-gray-400 text-sm max-w-xs mx-auto">Toggle online to start receiving service requests nearby.</p>
        </div>

        <div id="job-list-container" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            <% 
            if (!pendingBookings.isEmpty()) {
                SimpleDateFormat dateFormat = new SimpleDateFormat("EEE, dd MMM");
                for (Booking b : pendingBookings) {
                    String startStr = (b.getStartHour() != null) ? timeFormat.format(b.getStartHour()) : "--:--";
                    String finishStr = (b.getFinishHour() != null) ? timeFormat.format(b.getFinishHour()) : "--:--";
            %>
            <div class="job-card glass-card p-8 flex flex-col">
                <div class="flex justify-between items-start mb-6">
                    <span class="bg-rose-50 text-rose-500 text-[10px] font-black px-3 py-1 rounded-lg uppercase tracking-widest border border-rose-100">Broadcast</span>
                    <span class="text-2xl font-black text-gray-900">RM<%= String.format("%.2f", b.getPrice()) %></span>
                </div>
                
                <h3 class="text-lg font-bold text-gray-800 mb-1"><%= b.getServiceName() %></h3>
                <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-6">ID: <%= b.getBookingId() %></p>
                
                <div class="space-y-4 mb-8">
                    <div class="flex items-center text-sm font-medium text-gray-600">
                        <div class="w-8 h-8 rounded-lg bg-purple-50 flex items-center justify-center mr-3">
                            <i class="far fa-calendar-alt text-purple-500"></i>
                        </div>
                        <span><%= (b.getBookingDate() != null) ? dateFormat.format(b.getBookingDate()) : "Date TBD" %></span>
                    </div>
                    <div class="flex items-center text-sm font-medium text-gray-600">
                        <div class="w-8 h-8 rounded-lg bg-purple-50 flex items-center justify-center mr-3">
                            <i class="far fa-clock text-purple-500"></i>
                        </div>
                        <span><%= startStr %> - <%= finishStr %></span>
                    </div>
                    <div class="flex items-start text-sm font-medium text-gray-600">
                        <div class="w-8 h-8 rounded-lg bg-rose-50 flex items-center justify-center mr-3 mt-0.5">
                            <i class="fas fa-map-marker-alt text-rose-500"></i>
                        </div>
                        <span class="flex-1"><%= b.getAddress() != null ? b.getAddress() : "Location Shared on Accept" %></span>
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-4 mt-auto pt-4">
                    <button onclick="showConfirmation('<%= b.getBookingId() %>', 'decline', '<%= b.getServiceId() %>')" 
                            class="py-4 rounded-2xl bg-gray-50 text-gray-500 font-bold text-[10px] uppercase tracking-widest hover:bg-gray-100 transition">Decline</button>
                    <button onclick="showConfirmation('<%= b.getBookingId() %>', 'accept', '<%= b.getServiceId() %>')" 
                            class="py-4 rounded-2xl deep-purple-bg text-white font-bold text-[10px] uppercase tracking-widest shadow-lg shadow-purple-100 hover:opacity-90 transition">Accept</button>
                </div>
            </div>
            <% } } else { %>
            <div class="col-span-full py-24 text-center">
                <i class="fas fa-search text-gray-200 text-5xl mb-6"></i>
                <h3 class="text-xs font-bold text-gray-400 uppercase tracking-[0.3em]">No jobs found right now</h3>
            </div>
            <% } %>
        </div>
    </main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
            <a href="workerDashboardServlet" class="flex flex-col items-center flex-1 text-[#9d3bad]">
                <i class="fas fa-th-large text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Jobs</span>
            </a>
            <a href="schedule_worker.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-calendar-check text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Schedule</span>
            </a>
            <a href="workerDashboardServlet?view=performance" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-chart-bar text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Data</span>
            </a>
            <a href="profile_worker.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-user text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Me</span>
            </a>
        </div>
    </nav>

    <div id="confirmation-modal" class="fixed inset-0 bg-black/40 backdrop-blur-sm z-50 hidden items-center justify-center p-4">
        <div class="glass-card p-10 max-w-[360px] w-full shadow-2xl flex flex-col items-center">
            <div id="modal-icon-container" class="w-20 h-20 rounded-full flex items-center justify-center mb-8">
                <i id="modal-icon" class="text-3xl"></i>
            </div>
            <div class="text-center mb-10">
                <h2 id="modal-title" class="text-2xl font-black text-gray-900 mb-2 tracking-tight"></h2>
                <p class="text-gray-400 text-xs font-bold uppercase tracking-widest">Update Schedule Status</p>
            </div>
            <form action="workerDashboardServlet" method="POST" class="flex gap-4 w-full">
                <input type="hidden" name="bookingId" id="modal-bookingId">
                <input type="hidden" name="action" id="modal-action">
                <input type="hidden" name="serviceId" id="modal-serviceId">
                <button type="button" onclick="closeModal()" class="flex-1 py-4 bg-gray-50 text-gray-500 rounded-2xl font-bold text-[10px] uppercase tracking-widest transition">Cancel</button>
                <button type="submit" class="flex-1 py-4 deep-purple-bg text-white rounded-2xl font-bold text-[10px] uppercase tracking-widest shadow-lg shadow-purple-100 transition">Confirm</button>
            </form>
        </div>
    </div>
    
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
        // All function logic preserved [cite: 119-126]
        const modal = document.getElementById('confirmation-modal');
        window.showConfirmation = (id, action, serviceId) => {
            document.getElementById('modal-bookingId').value = id;
            document.getElementById('modal-serviceId').value = serviceId;
            const statusAction = (action === 'accept') ? 'update_Accepted' : 'update_Declined';
            document.getElementById('modal-action').value = statusAction;
            
            const isAccept = (action === 'accept');
            document.getElementById('modal-title').innerText = isAccept ? 'Accept Job?' : 'Decline Job?';
            document.getElementById('modal-icon').className = isAccept ? 'fas fa-check' : 'fas fa-times';
            const iconContainer = document.getElementById('modal-icon-container');
            iconContainer.className = `w-20 h-20 rounded-full flex items-center justify-center mb-8 ${isAccept ? 'bg-green-50 text-green-500' : 'bg-rose-50 text-rose-500'}`;
            modal.style.display = 'flex';
        };
        window.closeModal = () => modal.style.display = 'none';
        
        document.getElementById('online-toggle').addEventListener('change', function() {
            const isOnline = this.checked;
            document.getElementById('status-label').innerText = isOnline ? 'ONLINE' : 'OFFLINE';
            document.getElementById('status-label').className = isOnline ? 'text-[10px] font-black text-green-600 uppercase tracking-widest' : 'text-[10px] font-black text-gray-400 uppercase tracking-widest';
            document.getElementById('job-list-container').style.display = isOnline ? 'grid' : 'none';
            document.getElementById('offline-message').classList.toggle('hidden', isOnline);
        });
        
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