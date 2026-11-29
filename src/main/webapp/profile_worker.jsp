<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.*, lumenaDAO.workerDAO, java.util.*" %>
<%
    // 1. Authentication & Role Check (Logic Preserved)
    user currentUser = (user) session.getAttribute("user");
    String userRole = (String) session.getAttribute("role");
    
    if (currentUser == null || !"worker".equalsIgnoreCase(userRole)) {
        response.sendRedirect("workerAuth.jsp");
        return;
    }
    
	String workerID = currentUser.getUserId();
    
    String fName = "", lName = "";
	fName = (currentUser.getFirstName() != null) ? currentUser.getFirstName() : "";
	lName = (currentUser.getLastName() != null) ? currentUser.getLastName() : "";
    
    workerDAO wDao = new workerDAO();
    String userId = currentUser.getUserId();
    
    // 2. Fetch Data (Logic Preserved)
    String firstName = (currentUser.getFirstName() != null) ? currentUser.getFirstName() : "";
    String lastName = (currentUser.getLastName() != null) ? currentUser.getLastName() : "";
    String phone = (currentUser.getPhoneNum() != null) ? currentUser.getPhoneNum() : "";
    String address = (currentUser.getAddress() != null) ? currentUser.getAddress() : "";
    String serviceArea = wDao.getWorkerServiceArea(userId);
    List<Map<String, String>> serviceList = wDao.getServicesByWorker(userId);

    String fullName = (firstName + " " + lastName).trim();
    String profilePic = (currentUser.getProfilePicture() != null && !currentUser.getProfilePicture().isEmpty()) 
                        ? currentUser.getProfilePicture() : "default.png";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Partner Profile | LUMENA HOME</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { 
            font-family: 'Poppins', sans-serif; 
            background-color: #fcfcfc;
            padding-bottom: 7rem; 
        }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: #9d3bad; }
        
        /* Glassmorphism Cards */
        .glass-card {
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            box-shadow: 0 10px 30px -10px rgba(0,0,0,0.02);
        }

        /* Standardized Input Group */
        .input-group {
            background: #f9fafb;
            border-radius: 1.25rem;
            padding: 0.75rem 1.25rem;
            border: 1px solid #f3f4f6;
            transition: all 0.3s ease;
        }
        .input-group:focus-within { 
            background: white;
            border-color: #9d3bad; 
            box-shadow: 0 4px 15px rgba(157, 59, 173, 0.05); 
        }

        /* Toggle switch match */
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

        .tab-btn { font-weight: 800; color: #94a3b8; border-radius: 1rem; transition: 0.3s; font-size: 10px; text-transform: uppercase; letter-spacing: 0.15em; }
        .tab-btn.active { background: #9d3bad; color: white; box-shadow: 0 10px 20px -5px rgba(157, 59, 173, 0.3); }
        
        .profile-img-container {
            width: 140px; height: 140px;
            padding: 8px;
            background: white;
            box-shadow: 0 20px 40px -10px rgba(0,0,0,0.1);
        }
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

    <main class="max-w-2xl mx-auto p-6 md:p-10">
	    <div class="mb-10 text-center">
	        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.4em] mb-8">Partner Profile</p>
	        
            <div class="relative inline-block mb-6 group cursor-pointer" onclick="document.getElementById('profilePicInput').click()">
	            <div class="profile-img-container rounded-full mx-auto">
                    <img src="profile_picture/<%= profilePic %>" class="w-full h-full rounded-full object-cover">
                </div>
	            <div class="absolute bottom-2 right-2 w-10 h-10 rounded-full deep-purple-bg text-white flex items-center justify-center border-4 border-white shadow-lg transition-transform group-hover:scale-110">
	                <i class="fas fa-camera text-xs"></i>
	            </div>
	        </div>
            
	        <h2 class="text-2xl font-black text-gray-900 tracking-tight"><%= fullName %></h2>
	        <div class="flex justify-center gap-2 mt-4">
	            <span class="px-4 py-1.5 bg-gray-50 text-gray-400 text-[9px] font-black rounded-full border border-gray-100 tracking-widest uppercase">ID: #<%= userId %></span>
	            <span class="px-4 py-1.5 bg-emerald-50 text-emerald-600 text-[9px] font-black rounded-full border border-emerald-100 tracking-widest uppercase">Verified Partner</span>
	        </div>
	    </div>
	
	    <div class="flex p-1.5 bg-gray-100 rounded-2xl mb-10">
	        <button onclick="switchTab('info')" id="btn-info" class="tab-btn active flex-1 py-3 text-[10px]">Information</button>
	        <button onclick="switchTab('services')" id="btn-services" class="tab-btn flex-1 py-3 text-[10px]">Expertise</button>
	        <button onclick="switchTab('security')" id="btn-security" class="tab-btn flex-1 py-3 text-[10px]">Account</button>
	    </div>
	
	    <div class="glass-card p-8 md:p-10">
	        <section id="tab-info" class="tab-content space-y-8">
	        <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4">Personal Information</p>
	            <form action="ProfileServlet" method="POST" class="space-y-6">
	                <input type="hidden" name="action" value="updateProfile">
	                <div class="grid grid-cols-2 gap-4">
	                    <div class="input-group">
	                        <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">First Name</label>
	                        <input type="text" name="firstName" value="<%= firstName %>" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none">
	                    </div>
	                    <div class="input-group">
	                        <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Last Name</label>
	                        <input type="text" name="lastName" value="<%= lastName %>" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none">
	                    </div>
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Mobile Contact</label>
	                    <input type="text" name="phone" value="<%= phone %>" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none">
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Operation Zone</label>
	                    <input type="text" name="serviceArea" value="<%= serviceArea %>" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none">
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Home Address</label>
	                    <textarea name="address" rows="3" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none resize-none"><%= address %></textarea>
	                </div>
	                <button type="submit" class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black uppercase text-[11px] tracking-widest shadow-lg shadow-purple-100 active:scale-[0.98] transition-all">
	                    Update My Details
	                </button>
	            </form>
	        </section>
	
	        <section id="tab-services" class="tab-content hidden space-y-6">
	            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4">Assigned Service Roles</p>
	            <% if (serviceList != null && !serviceList.isEmpty()) { 
	                for (Map<String, String> s : serviceList) { %>
	                <div class="flex items-center justify-between p-6 bg-gray-50 rounded-3xl border border-gray-100">
	                    <div>
	                        <h4 class="font-bold text-gray-900 text-sm tracking-tight"><%= s.get("name") %></h4>
	                        <span class="text-[9px] text-purple-600 font-black uppercase tracking-widest"><%= s.get("type") %></span>
	                    </div>
	                    <div class="text-right">
	                        <p class="font-black text-gray-900 text-lg tracking-tighter">RM <%= s.get("rate") %></p>
	                        <p class="text-[8px] text-gray-400 font-bold uppercase">per <%= s.get("unit") %></p>
	                    </div>
	                </div>
	            <% } } else { %>
	                <div class="py-16 text-center">
                        <i class="fas fa-tools text-gray-100 text-3xl mb-4"></i>
                        <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">No assigned services</p>
                    </div>
	            <% } %>
	        </section>
	
	        <section id="tab-security" class="tab-content hidden">
	        <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4">Reset Password</p>
			    <form action="ProfileServlet" method="POST" class="space-y-6">
			        <input type="hidden" name="action" value="changePassword">
			        <div class="input-group">
			            <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Current Password</label>
			            <input type="password" name="currentPassword" placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
			        </div>
			        <div class="input-group">
			            <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">New Password</label>
			            <input type="password" name="newPassword" id="newPassword" placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
			        </div>
			        <div class="input-group">
			            <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Confirm New Password</label>
			            <input type="password" name="confirmPassword" id="confirmPassword" placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
			        </div>
			        <button type="submit" class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black uppercase text-[11px] tracking-widest shadow-lg shadow-purple-100 active:scale-[0.98] transition-all">
			            Update Security Keys
			        </button>
			    </form>
			</section>
	    </div>
	</main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto px-6">
            <a href="workerDashboardServlet?action=dashboard" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-th-large text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Jobs</span>
            </a>
            <a href="workerDashboardServlet?action=viewSchedule" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-calendar-check text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Schedule</span>
            </a>
            <a href="workerDashboardServlet?action=performance" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-chart-bar text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Data</span>
            </a>
            <a href="profile_worker.jsp" class="flex flex-col items-center flex-1 text-purple-600">
                <i class="fas fa-user-circle text-xl mb-1.5"></i><span class="text-[9px] font-bold uppercase tracking-widest">Me</span>
            </a>
        </div>
    </nav>

    <form id="profilePicForm" action="ProfileServlet" method="POST" enctype="multipart/form-data" class="hidden">
        <input type="file" id="profilePicInput" name="profilePicture" onchange="this.form.submit()">
        <input type="hidden" name="action" value="uploadProfilePicture">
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
        // Logic Preserved
        function switchTab(tab) {
            document.querySelectorAll('.tab-content').forEach(c => c.classList.add('hidden'));
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            document.getElementById('tab-' + tab).classList.remove('hidden');
            document.getElementById('btn-' + tab).classList.add('active');
        }

        document.getElementById('online-toggle').addEventListener('change', function() {
            const label = document.getElementById('status-label');
            label.innerText = this.checked ? 'ONLINE' : 'OFFLINE';
            label.className = this.checked ? 'text-[10px] font-black text-green-600 uppercase tracking-widest' : 'text-[10px] font-black text-gray-400 uppercase tracking-widest';
        });
        
        function confirmLogout() {
            document.getElementById('logoutModal').classList.remove('hidden');
        }

        function closeLogoutModal() {
            document.getElementById('logoutModal').classList.add('hidden');
        }

        document.addEventListener('DOMContentLoaded', function() {
            <% 
                String msg = (String) session.getAttribute("message");
                String err = (String) session.getAttribute("error");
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
                    timer: 2000,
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
    </script>
</body>
</html>