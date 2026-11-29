<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, lumenaModel.admin, lumenaModel.worker, lumenaDAO.adminDAO" %>
<%
    // 1. Get the raw object and the role from session
    Object userObj = session.getAttribute("user");
    String role = (String) session.getAttribute("role");

    // 2. Security Check: Only allow 'admin' role to view this page
    if (userObj == null || !"admin".equalsIgnoreCase(role) || !(userObj instanceof admin)) {
        response.sendRedirect("adminAuth.jsp");
        return;
    }

    // 3. Safe Cast: Now we know for sure it's an admin object
    admin user = (admin) userObj;
    
    // 4. Retrieve session data stored by authServlet
    String companyId = (String) session.getAttribute("companyId");
    
    // If companyName isn't in session, you might need to get it from the admin object
    String companyName = (String) session.getAttribute("companyName"); 
    if (companyName == null) {
        // Fallback if your servlet didn't set companyName specifically
        companyName = "My Company"; 
    }

    adminDAO dao = new adminDAO();
    List<Map<String, Object>> workerList = dao.getWorkerListByCompany(companyId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | <%= companyName %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>body { font-family: 'Poppins', sans-serif; }</style>
</head>
<body class="bg-gray-50 pb-24">
    <header class="bg-white border-b sticky top-0 z-30">
	    <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
	        <div class="flex items-center space-x-3">
	            <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
	            <div class="border-l pl-3 border-gray-200">
	                <span class="text-xs font-bold text-gray-400 uppercase block">Team Management</span>
	                <span class="text-sm font-bold text-gray-800 uppercase"><%= companyName %></span>
	            </div>
		     </div>
		     <a href="javascript:void(0);" onclick="openLogoutModal()" class="text-[10px] font-bold text-red-500 hover:bg-red-50 px-4 py-2 rounded-full border border-red-100 transition">
	            LOGOUT
	        </a>
	    </nav>
	</header>

    <main class="p-8">
    <div class="flex justify-between items-end mb-6">
        <div>
            <h1 class="text-2xl font-bold text-gray-800">Worker Management</h1>
            <p class="text-[10px] text-gray-400 uppercase tracking-widest font-bold">Team Directory for <%= companyName %></p>
        </div>
        <button onclick="toggleModal(true)" class="bg-[#9d3bad] text-white px-6 py-3 rounded-xl font-bold text-xs uppercase tracking-widest hover:bg-[#863294] transition shadow-lg shadow-purple-100 flex items-center">
            <i class="fas fa-plus-circle mr-2"></i> Add New Worker
        </button>
    </div>

    <div class="bg-white rounded-2xl shadow-sm border overflow-hidden">
        <table class="w-full text-left border-collapse">
            <thead class="bg-gray-50 text-[10px] uppercase text-gray-400 font-bold">
                <tr>
                    <th class="px-6 py-4">ID</th>
                    <th class="px-6 py-4">Name</th>
                    <th class="px-6 py-4">Area</th>
                    <th class="px-6 py-4 text-right">Actions</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-gray-100">
			    <% if (workerList != null && !workerList.isEmpty()) {
			        for (Map<String, Object> worker : workerList) {
			            String workerId = (String) worker.get("worker_ID");
			    %>
			    <tr class="hover:bg-gray-50 transition-colors cursor-pointer group" 
			        onclick="toggleDrawer(true, '<%= workerId %>', '<%= worker.get("name") %>')">
			        <td class="px-6 py-4 text-xs font-bold text-black"><%= workerId %></td>
			        <td class="px-6 py-4 text-xs font-bold text-[#2d0a31]">
			            <%= worker.get("name") %>
			        </td>
			        <td class="px-6 py-4 text-xs font-medium text-blue-700">
			            <%= worker.get("serviceArea") %>
			        </td>
			        <td class="px-6 py-4 text-right">
			            <span class="text-[#9d3bad] font-bold text-[10px] uppercase opacity-0 group-hover:opacity-100 transition">
			                View Profile <i class="fas fa-arrow-right ml-1"></i>
			            </span>
			        </td>
			    </tr>
			    <%      } 
			       } else { %>
			    <tr>
			        <td colspan="4" class="px-6 py-12 text-center">
			            <div class="flex flex-col items-center justify-center">
			                <div class="bg-gray-50 p-4 rounded-full mb-3">
			                    <i class="fas fa-users-slash text-gray-300 text-xl"></i>
			                </div>
			                <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">
			                    No workers found
			                </p>
			                <p class="text-[10px] text-gray-300 mt-1">
			                    Your team list is currently empty.
			                </p>
			            </div>
			        </td>
			    </tr>
			    <% } %>
			</tbody>
        </table>
    </div>
</main>

<div id="drawerOverlay" onclick="toggleDrawer(false)" class="fixed inset-0 bg-black/40 backdrop-blur-sm z-50 hidden opacity-0 transition-opacity duration-300"></div>
	<div id="workerDrawer" class="fixed top-0 right-0 h-full w-full max-w-md bg-white shadow-2xl z-[60] transform translate-x-full transition-transform duration-300 ease-in-out">
	    <div class="h-full flex flex-col">
	        <div class="p-8 border-b flex justify-between items-center bg-gray-50">
	            <div>
	                <h2 id="drName" class="text-xl font-bold text-gray-800">Worker Profile</h2>
	                <p id="drId" class="text-[10px] font-bold text-[#9d3bad] uppercase tracking-widest"></p>
	            </div>
	            <button onclick="toggleDrawer(false)" class="text-gray-400 hover:text-red-500 transition">
	                <i class="fas fa-times text-xl"></i>
	            </button>
	        </div>
	        
	        <div class="p-8 space-y-8 overflow-y-auto flex-1">
	            <section class="p-4 bg-gray-50 rounded-2xl border border-dashed flex justify-between items-center">
	                <div>
	                    <h4 class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">Account Status</h4>
	                    <span id="statusLabel" class="text-xs font-bold uppercase">Loading...</span>
	                </div>
	                <button id="statusBtn" onclick="toggleWorkerStatus()" class="px-4 py-2 rounded-lg text-[10px] font-bold uppercase transition-all shadow-sm">
	                    Toggle Status
	                </button>
	            </section>
	
	            <section>
	                <h4 class="text-[10px] font-bold text-gray-400 uppercase mb-4 tracking-widest">Personal Information</h4>
	                <form id="editWorkerForm" onsubmit="saveWorkerDetails(event)" class="space-y-4">
	                    <input type="hidden" id="editWorkerId" name="workerId">
	                    
	                    <div>
	                        <label class="text-[10px] font-bold text-gray-400 uppercase">NRIC / Passport</label>
	                        <input type="text" id="editNric" name="NRIC" class="w-full mt-1 p-2 border-b bg-transparent focus:border-[#9d3bad] outline-none text-sm font-semibold text-gray-700">
	                    </div>
	                    <div>
	                        <label class="text-[10px] font-bold text-gray-400 uppercase">Phone Number</label>
	                        <input type="text" id="editPhone" name="phone_num" class="w-full mt-1 p-2 border-b bg-transparent focus:border-[#9d3bad] outline-none text-sm font-semibold text-gray-700">
	                    </div>
	                    <div>
	                        <label class="text-[10px] font-bold text-gray-400 uppercase">Service Area</label>
	                        <input type="text" id="editArea" name="service_area" class="w-full mt-1 p-2 border-b bg-transparent focus:border-[#9d3bad] outline-none text-sm font-semibold text-gray-700">
	                    </div>
	                    
	                    <button type="submit" class="w-full py-3 bg-[#9d3bad] text-white rounded-xl font-bold text-[10px] uppercase tracking-widest hover:bg-[#863294] transition shadow-lg mt-4">
	                        Update Details
	                    </button>
	                </form>
	            </section>
	            
	            <section>
	                <h4 class="text-[10px] font-bold text-gray-400 uppercase mb-4 tracking-widest">Specializations</h4>
	                <div id="drSpecs" class="flex flex-wrap gap-2"></div>
	            </section>
	            
	            <section>
	                <h4 class="text-[10px] font-bold text-gray-400 uppercase mb-4 tracking-widest">Documents</h4>
	                <div id="drCerts" class="space-y-3"></div>
	            </section>
	        </div>
	    </div>
	</div>
    
    <div id="addWorkerModal" class="hidden fixed inset-0 bg-black bg-opacity-50 z-50 flex items-start justify-center p-4 overflow-y-auto">
    	<div class="bg-white rounded-2xl shadow-2xl w-full max-w-2xl overflow-hidden transform transition-all my-auto">		
            <div class="sticky top-0 px-8 py-4 border-b flex justify-between items-center bg-gray-50 z-10">
	            <h3 class="text-lg font-bold text-gray-800 uppercase tracking-tight">Register New Team Member</h3>
	            <button onclick="toggleModal(false)" class="text-gray-400 hover:text-gray-600">
	                <i class="fas fa-times text-xl"></i>
	            </button>
	        </div>

            <form action="adminServlet" method="POST" enctype="multipart/form-data" class="p-8 space-y-4">
                <input type="hidden" name="action" value="addWorker">
                
                <div class="grid grid-cols-2 gap-4">
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">First Name</label>
                        <input type="text" name="first_name" placeholder="e.g. Alisa" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">Last Name</label>
                        <input type="text" name="last_name" placeholder="e.g. Maisara" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">Email Address</label>
                        <input type="email" name="email" placeholder="worker@company.com" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">NRIC / Passport</label>
                        <input type="text" name="NRIC" placeholder="990101-14-5555" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">Phone Number</label>
                        <input type="text" name="phone_num" placeholder="012-3456789" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                    <div class="space-y-1">
                        <label class="text-[10px] font-bold text-gray-400 uppercase">Date of Birth</label>
                        <input type="date" name="user_DOB" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                    </div>
                </div>

                <div class="grid grid-cols-2 gap-4">
				    <div class="space-y-1">
					    <label class="text-[10px] font-bold text-gray-400 uppercase">Service Category</label>
					    <select name="service_type" id="categorySelect" onchange="fetchServices(this.value)" required class="w-full p-2 border rounded-lg text-sm bg-white outline-none">
					        <option value="">Select Category</option>
					        <% 
					            // This part is already in your DAO!
					            List<String> categories = dao.getCompanyServiceCategories(companyId); 
					            for(String cat : categories) { 
					        %>
					            <option value="<%= cat %>"><%= cat %></option>
					        <% } %>
					    </select>
					</div>
				    <div class="space-y-1">
				        <label class="text-[10px] font-bold text-gray-400 uppercase">Service Name</label>
				        <select name="job_title" id="serviceSelect" required class="w-full p-2 border rounded-lg text-sm bg-white outline-none">
				            <option value="">Select Service Name</option>
				        </select>
				    </div>
				</div>

                <div class="space-y-1">
                    <label class="text-[10px] font-bold text-gray-400 uppercase">Service Area / City</label>
                    <input type="text" name="service_area" placeholder="e.g. Ipoh, Perak" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                </div>

                <div class="space-y-1">
                    <label class="text-[10px] font-bold text-gray-400 uppercase">System Password</label>
                    <input type="password" name="password" placeholder="Create a strong password" required class="w-full p-2 border rounded-lg text-sm focus:border-[#9d3bad] outline-none">
                </div>

                <div class="space-y-1">
				    <label class="text-[10px] font-bold text-gray-400 uppercase">Certificates (Upload Multiple)</label>
				    <div class="border-2 border-dashed border-gray-100 p-4 rounded-xl text-center">
				        <input type="file" name="certificates" multiple 
				               accept=".pdf,.jpg,.jpeg,.png"
				               class="text-xs text-gray-400 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-[10px] file:font-bold file:bg-purple-50 file:text-[#9d3bad]">
				    </div>
				    <p class="text-[9px] text-gray-400 mt-1">Upload Certificates</p>
				</div>

                <div class="max-h-[75vh] overflow-y-auto">
                	<div class="flex space-x-3 pt-6">
                		<button type="button" onclick="toggleModal(false)" class="flex-1 py-3 border rounded-xl font-bold text-[10px] uppercase tracking-widest text-gray-400 hover:bg-gray-50 transition">Cancel</button>
		                 <button type="submit" class="flex-1 py-3 bg-[#9d3bad] text-white rounded-xl font-bold text-[10px] uppercase tracking-widest hover:bg-[#863294] transition shadow-lg shadow-purple-50">Register Worker</button>
		            </div>
		        </div>
            </form>
        </div>
    </div>

    <nav class="fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 z-40 h-20">
        <div class="flex items-center justify-around h-full max-w-2xl mx-auto">
            <a href="adminDashboard.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-chart-bar text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Performance</span>
            </a>
            <a href="workerAdmin.jsp" class="flex flex-col items-center flex-1 text-[#9d3bad]">
                <i class="fas fa-th-large text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Worker</span>
            </a>
            <a href="bookingAdmin.jsp" class="flex flex-col items-center flex-1 text-gray-300">
                <i class="fas fa-calendar-check text-xl mb-1"></i>
                <span class="text-[10px] font-bold uppercase tracking-widest">Booking</span>
            </a>
        </div>
    </nav>
    
    <div id="logoutModal" class="fixed inset-0 z-[100] hidden items-center justify-center p-4">
	    <div class="absolute inset-0 bg-black/40 backdrop-blur-sm transition-opacity" onclick="closeLogoutModal()"></div>
	    
	    <div class="bg-white rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative z-10 transform transition-all border border-gray-100">
	        <div class="text-center">
	            <div class="w-20 h-20 bg-rose-50 text-rose-500 rounded-full flex items-center justify-center mx-auto mb-6 text-3xl">
	                <i class="fas fa-sign-out-alt"></i>
	            </div>
	            
	            <h3 class="text-2xl font-bold text-gray-900 mb-2">Wait! Leaving?</h3>
	            <p class="text-gray-500 text-sm mb-8 leading-relaxed">
	                Are you sure you want to log out of LUMENA? You will need to sign back in to get updates on your worker's performances.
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
    // 0. Add New Worker Modal Toggle
    function toggleModal(show) {
        const modal = document.getElementById('addWorkerModal');
        if (show) {
            modal.classList.remove('hidden');
            modal.querySelector('form').reset(); 
        } else {
            modal.classList.add('hidden');
        }
    }

    // 1. Drawer Toggle
    function toggleDrawer(show, workerId = '', name = '') {
        const drawer = document.getElementById('workerDrawer');
        const overlay = document.getElementById('drawerOverlay');
        
        if (show) {
            document.getElementById('drName').innerText = name;
            document.getElementById('drId').innerText = 'Employee ID: ' + workerId;
            document.getElementById('drSpecs').innerHTML = '<div class="animate-pulse flex space-x-2"><div class="h-6 w-20 bg-gray-200 rounded-full"></div></div>';
            document.getElementById('drCerts').innerHTML = '';
            
            overlay.classList.remove('hidden');
            setTimeout(() => overlay.classList.add('opacity-100'), 10);
            drawer.classList.remove('translate-x-full');
            
            fetchWorkerData(workerId);
        } else {
            drawer.classList.add('translate-x-full');
            overlay.classList.remove('opacity-100');
            setTimeout(() => overlay.classList.add('hidden'), 300);
        }
    }

    // 2. Fetch Worker Data (Fills the drawer)
    function fetchWorkerData(workerId) {
        fetch('<%= request.getContextPath() %>/adminServlet?action=getWorkerFullDetails&workerId=' + workerId)
            .then(res => res.json())
            .then(data => {
                document.getElementById('editWorkerId').value = workerId;
                document.getElementById('editNric').value = data.NRIC || '';
                document.getElementById('editPhone').value = data.phone_num || '';
                document.getElementById('editArea').value = data.service_area || '';
                
                const statusLabel = document.getElementById('statusLabel');
                const statusBtn = document.getElementById('statusBtn');
                const isActive = data.is_active === 'Active';

                statusLabel.innerText = data.is_active;
                statusLabel.className = isActive ? "text-xs font-bold text-green-500" : "text-xs font-bold text-red-500";
                
                statusBtn.innerText = isActive ? "Deactivate" : "Activate";
                statusBtn.className = isActive 
                    ? "bg-red-50 text-red-500 px-4 py-2 rounded-lg text-[10px] font-bold uppercase" 
                    : "bg-green-50 text-green-500 px-4 py-2 rounded-lg text-[10px] font-bold uppercase";

                // Specializations
                document.getElementById('drSpecs').innerHTML = data.specializations.map(s => 
                    `<span class="bg-purple-100 text-[#9d3bad] px-3 py-1 rounded-full text-[10px] font-bold uppercase">\${s}</span>`
                ).join(' ') || '<span class="text-xs text-gray-400">None</span>';

                // Certificates (Documents)
                document.getElementById('drCerts').innerHTML = data.certificates.map(c => `
                <div class="flex items-center justify-between p-3 border rounded-xl hover:bg-gray-50 transition-colors" id="cert-row-\${c.id}">
                    <a href="\${c.path}" target="_blank" class="flex items-center space-x-3 flex-1 group">
                        <div class="w-8 h-8 bg-purple-50 text-[#9d3bad] rounded flex items-center justify-center group-hover:bg-[#9d3bad] group-hover:text-white transition">
                            <i class="fas fa-file-alt text-xs"></i>
                        </div>
                        <span class="text-xs font-semibold text-gray-700 group-hover:text-[#9d3bad] transition">\${c.name}</span>
                    </a>
                    
                    <button onclick="deleteCertificate(event, '\${c.id}')" class="ml-4 text-gray-300 hover:text-red-500 transition-colors p-2">
                        <i class="fas fa-trash-alt"></i>
                    </button>
                </div>
            `).join('');
            })
            .catch(err => console.error("Error fetching worker data:", err));
    }
    
    function deleteCertificate(event, certId) {
        event.stopPropagation(); // Stop drawer from closing

        Swal.fire({
            title: 'Delete Document?',
            text: "This will permanently remove it from the database.",
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#ef4444',
            cancelButtonColor: '#6b7280',
            confirmButtonText: 'Yes, delete it!'
        }).then((result) => {
            if (result.isConfirmed) {
                const params = new URLSearchParams();
                params.append('action', 'deleteCertificate');
                params.append('certId', certId);

                fetch('<%= request.getContextPath() %>/adminServlet', {
                    method: 'POST',
                    body: params
                }).then(res => {
                    if (res.ok) {
                        // 1. Remove from UI
                        const element = document.getElementById(`cert-row-\${certId}`);
                        if(element) element.remove();

                        // 2. Trigger Toaster Notification
                        const Toast = Swal.mixin({
                            toast: true,
                            position: 'top-end',
                            showConfirmButton: false,
                            timer: 3000,
                            timerProgressBar: true,
                            didOpen: (toast) => {
                                toast.addEventListener('mouseenter', Swal.stopTimer)
                                toast.addEventListener('mouseleave', Swal.resumeTimer)
                            }
                        });

                        Toast.fire({
                            icon: 'success',
                            title: 'Certificate deleted successfully'
                        });
                    } else {
                        Swal.fire('Error', 'Could not delete from database.', 'error');
                    }
                });
            }
        });
    }
    // 3. Status Toggle (ONLY ONE VERSION)
    function toggleWorkerStatus() {
        const workerId = document.getElementById('editWorkerId').value;
        const currentStatus = document.getElementById('statusLabel').innerText.trim();
        const isActivating = (currentStatus !== 'Active');
        const targetStatus = isActivating ? 'Active' : 'Inactive';

        Swal.fire({
            title: 'Update Status?',
            text: 'Are you sure you want to update this worker status?',
            icon: 'question',
            showCancelButton: true,
            confirmButtonColor: isActivating ? '#10b981' : '#ef4444',
            confirmButtonText: 'Yes, update it!',
            reverseButtons: true
        }).then((result) => {
            if (result.isConfirmed) {
                const params = new URLSearchParams();
                params.append('action', 'updateWorkerStatus');
                params.append('workerId', workerId);
                params.append('status', targetStatus);

                fetch('<%= request.getContextPath() %>/adminServlet', {
                    method: 'POST',
                    body: params
                }).then(res => {
                    if(res.ok) location.reload();
                });
            }
        });
    }

    // 4. Save Details
    function saveWorkerDetails(e) {
        e.preventDefault();
        const formData = new URLSearchParams(new FormData(e.target));
        formData.append('action', 'updateWorkerDetails');

        fetch('<%= request.getContextPath() %>/adminServlet', {
            method: 'POST',
            body: formData
        }).then(res => {
            if(res.ok) {
                Swal.fire({ toast: true, position: 'top-end', icon: 'success', title: 'Profile Updated', showConfirmButton: false, timer: 1500 })
                .then(() => location.reload());
            }
        });
    }

    // 5. Category/Service Dropdowns
	function fetchServices(category) {
	    const serviceSelect = document.getElementById('serviceSelect');
	    if (!category) {
	        serviceSelect.innerHTML = '<option value="">Select Service</option>';
	        return;
	    }
	    fetch('<%= request.getContextPath() %>/adminServlet?action=getServicesByCategory&category=' + encodeURIComponent(category))
	    .then(res => res.json())
	    .then(data => {
	        serviceSelect.innerHTML = '<option value="">Select Service</option>';
	        if (data.length === 0) {
	            console.warn("No services found for category:", category);
	        }
	        data.forEach(s => {
	            const opt = document.createElement('option');
	            opt.value = s.service_ID; // Matches the JSON key in Servlet
	            opt.textContent = s.service_name; // Matches the JSON key in Servlet
	            serviceSelect.appendChild(opt);
	        });
	    })
	    .catch(err => console.error("Error fetching services:", err));
	}

    window.onclick = function(event) {
        if (event.target.id === 'addWorkerModal') toggleModal(false);
    }
    
    function openLogoutModal() {
        const modal = document.getElementById('logoutModal');
        modal.classList.remove('hidden');
        modal.classList.add('flex'); // Tailwind uses flex for centering
    }

    // Function to hide the logout modal
    function closeLogoutModal() {
        const modal = document.getElementById('logoutModal');
        modal.classList.add('hidden');
        modal.classList.remove('flex');
    }
</script>
</body>
</html>