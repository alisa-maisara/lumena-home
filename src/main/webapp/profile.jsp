<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.*, lumenaEJB.profileEJB" %>
<%
    lumenaModel.user pUser = (lumenaModel.user) session.getAttribute("user");
    if (pUser == null) {
        response.sendRedirect("custAuth.jsp");
        return;
    }

    profileEJB profileEJB = new profileEJB();
    String userId = pUser.getUserId();
    String firstName = "", lastName = "", phone = "", address = "";
    
    // Sync logic: Fetch current details
    if (pUser instanceof customer) {
        String[] details = profileEJB.getCustomerDetails(userId);
        if (details != null) {
            firstName = (details.length >= 1) ? details[0] : "";
            lastName = (details.length >= 2) ? details[1] : "";
            phone = (details.length >= 3) ? details[2] : "";
            address = (details.length >= 4) ? details[3] : "";
        }
    } else if (pUser instanceof worker) {
        worker w = (worker) pUser;
        firstName = (w.getFirstName() != null) ? w.getFirstName() : "";
        lastName = (w.getLastName() != null) ? w.getLastName() : "";
    }

    String headerName = !firstName.isEmpty() ? firstName : pUser.getEmail().split("@")[0];
    String fullProfileName = (firstName + " " + lastName).trim();
    if (fullProfileName.isEmpty()) fullProfileName = headerName;
    
 	// Use the session object directly to ensure it matches the updated Servlet state
    String profilePictureFilename = pUser.getProfilePicture();
    Integer chatUnreadObj = (Integer) request.getAttribute("totalUnreadCount");
    int totalCombinedUnread = (chatUnreadObj != null ? chatUnreadObj : 3) + 3;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | My Profile</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { 
            font-family: 'Poppins', sans-serif; 
            background-color: #fcfcfc;
            padding-bottom: 7rem; 
        }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: #9d3bad; }
        
        /* Glassmorphism Cards from profile_worker */
        .glass-card {
            background: white;
            border-radius: 2.5rem;
            border: 1px solid #f3f4f6;
            box-shadow: 0 10px 30px -10px rgba(0,0,0,0.02);
        }

        /* Standardized Input Group from profile_worker */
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

        .tab-btn { 
            font-weight: 800; color: #94a3b8; border-radius: 1rem; transition: 0.3s; 
            font-size: 10px; text-transform: uppercase; letter-spacing: 0.15em; 
        }
        .tab-btn.active { 
            background: #9d3bad; color: white; 
            box-shadow: 0 10px 20px -5px rgba(157, 59, 173, 0.3); 
        }
        
        .profile-img-container {
            width: 140px; height: 140px; padding: 8px; background: white;
            box-shadow: 0 20px 40px -10px rgba(0,0,0,0.1);
        }
    </style>
</head>
<body class="min-h-screen">

<%
    String successMsg = (String) session.getAttribute("message");
    String errorMsg = (String) session.getAttribute("error");
%>

    <div class="sticky top-0 z-40 bg-white border-b">
        <%@ include file="navbar.jsp" %>
    </div>

    <main class="max-w-2xl mx-auto p-6 md:p-10">
	    <div class="mb-10 text-center">
	        <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.4em] mb-8">Account Settings</p>
	        
            <div class="relative inline-block mb-6 group cursor-pointer" onclick="document.getElementById('profilePicInput').click()">
                <div class="profile-img-container rounded-full mx-auto">
                    <% if (profilePictureFilename != null && !profilePictureFilename.trim().isEmpty()) { %>
                        <img src="<%= request.getContextPath() %>/profile_picture/<%= profilePictureFilename %>?v=<%= System.currentTimeMillis() %>" 
                             class="w-full h-full rounded-full object-cover">
                    <% } else { %>
                        <div class="w-full h-full rounded-full bg-[#9d3bad] flex items-center justify-center text-white text-5xl font-black">
                            <%= headerName.substring(0, 1).toUpperCase() %>
                        </div>
                    <% } %>
                </div>
	            <div class="absolute bottom-2 right-2 w-10 h-10 rounded-full deep-purple-bg text-white flex items-center justify-center border-4 border-white shadow-lg transition-transform group-hover:scale-110">
	                <i class="fas fa-camera text-xs"></i>
	            </div>
	        </div>
            
	        <h2 class="text-2xl font-black text-gray-900 tracking-tight"><%= fullProfileName %></h2>
	        <div class="flex justify-center gap-2 mt-4">
	            <span class="px-4 py-1.5 bg-gray-50 text-gray-400 text-[9px] font-black rounded-full border border-gray-100 tracking-widest uppercase">ID: #<%= userId %></span>
	        </div>
	    </div>
	
	    <div class="flex p-1.5 bg-gray-100 rounded-2xl mb-10">
	        <button onclick="switchTab('info')" id="btn-info" class="tab-btn active flex-1 py-3">Personal</button>
	        <button onclick="switchTab('security')" id="btn-security" class="tab-btn flex-1 py-3">Security</button>
	        <button onclick="switchTab('notif')" id="btn-notif" class="tab-btn flex-1 py-3">Preferences</button>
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
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Mobile Number</label>
	                    <input type="text" name="phone" value="<%= phone %>" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none">
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Full Address</label>
	                    <textarea name="address" rows="3" class="w-full bg-transparent text-sm font-bold text-gray-800 outline-none resize-none"><%= address %></textarea>
	                </div>
	                <button type="submit" class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black uppercase text-[11px] tracking-widest shadow-lg shadow-purple-100 active:scale-[0.98] transition-all">
	                    Update Profile Details
	                </button>
	            </form>
	        </section>
	
	        <section id="tab-security" class="tab-content hidden space-y-8">
                <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-4">Reset Password</p>
	            <form action="ProfileServlet" method="POST" class="space-y-6">
	                <input type="hidden" name="action" value="changePassword">
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Current Password</label>
	                    <input type="password" name="currentPassword" placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">New Password</label>
	                    <input type="password" name="newPassword"  placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
	                </div>
	                <div class="input-group">
	                    <label class="text-[9px] font-black text-gray-400 uppercase block mb-1 tracking-widest">Confirm New Password</label>
	                    <input type="password" name="confirmPassword"  placeholder="*******" required class="w-full bg-transparent text-sm font-bold outline-none">
	                </div>
	                <button type="submit" class="w-full deep-purple-bg text-white py-5 rounded-2xl font-black uppercase text-[11px] tracking-widest shadow-lg shadow-purple-100 active:scale-[0.98] transition-all">
	                    Secure Account
	                </button>
	            </form>
	        </section>
	
	        <section id="tab-notif" class="tab-content hidden space-y-6">
	            <p class="text-[10px] font-black text-gray-400 uppercase tracking-widest mb-6">App Preferences</p>
	            
	            <div class="flex items-center justify-between p-6 bg-gray-50 rounded-3xl border border-gray-100">
	                <div class="flex items-center">
	                    <div class="w-12 h-12 rounded-2xl bg-purple-100 flex items-center justify-center text-[#9d3bad] text-lg mr-4"><i class="fas fa-bell"></i></div>
	                    <div>
	                        <span class="text-sm font-bold text-gray-900 block tracking-tight">Push Notifications</span>
	                        <span class="text-[10px] text-gray-400 font-bold uppercase tracking-tight">Alerts & Updates</span>
	                    </div>
	                </div>
	                <label class="relative inline-flex items-center cursor-pointer scale-110">
	                    <input type="checkbox" checked class="sr-only peer">
	                    <div class="w-10 h-5 bg-gray-200 rounded-full peer peer-checked:bg-emerald-500 after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:after:translate-x-5"></div>
	                </label>
	            </div>

	            <div class="flex items-center justify-between p-6 bg-gray-50 rounded-3xl border border-gray-100">
	                <div class="flex items-center">
	                    <div class="w-12 h-12 rounded-2xl bg-blue-100 flex items-center justify-center text-blue-500 text-lg mr-4"><i class="fas fa-globe"></i></div>
	                    <div>
	                        <span class="text-sm font-bold text-gray-900 block tracking-tight">Language</span>
	                        <span class="text-[10px] text-gray-400 font-bold uppercase tracking-tight">English (US)</span>
	                    </div>
	                </div>
	                <i class="fas fa-chevron-right text-gray-300 text-xs"></i>
	            </div>
	        </section>
	    </div>
	</main>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-100 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto px-6">
            <a href="authServlet?action=search" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-home text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Home</span>
            </a>
            <a href="ActivityServlet?action=current" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <i class="fas fa-calendar-alt text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Activity</span>
            </a>
            <a href="MessagesController?view=chats" class="flex flex-col items-center flex-1 text-gray-300 hover:text-purple-600 transition">
                <div class="relative">
                    <i class="fas fa-comments text-xl mb-1.5"></i>
                    <% if(totalCombinedUnread > 0) { %>
                        <span class="absolute -top-1 -right-2 bg-rose-500 text-white text-[8px] font-black w-4 h-4 rounded-full flex items-center justify-center border-2 border-white">
                            <%= totalCombinedUnread %>
                        </span>
                    <% } %>
                </div>
                <span class="text-[9px] font-bold uppercase tracking-widest">Messages</span>
            </a>
            <a href="profile.jsp" class="flex flex-col items-center flex-1 text-purple-600">
                <i class="fas fa-user-circle text-xl mb-1.5"></i>
                <span class="text-[9px] font-bold uppercase tracking-widest">Profile</span>
            </a>
        </div>
    </nav>

    <form id="profilePicForm" action="ProfileServlet" method="POST" enctype="multipart/form-data" class="hidden">
        <input type="file" id="profilePicInput" name="profilePicture" onchange="this.form.submit()">
        <input type="hidden" name="action" value="uploadProfilePicture">
    </form>

    <script>
        function switchTab(tab) {
            document.querySelectorAll('.tab-content').forEach(c => c.classList.add('hidden'));
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            document.getElementById('tab-' + tab).classList.remove('hidden');
            document.getElementById('btn-' + tab).classList.add('active');
        }

        document.addEventListener('DOMContentLoaded', function() {
            <% 
                session.removeAttribute("message");
                session.removeAttribute("error");
            %>

            const message = "<%= (successMsg != null) ? successMsg : "" %>";
            const error = "<%= (errorMsg != null) ? errorMsg : "" %>";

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
    </script>
</body>
</html>