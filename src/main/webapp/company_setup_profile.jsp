<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Map, java.util.HashMap" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Company Profile Setup</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    
    <style>
        body { 
            font-family: 'Poppins', sans-serif;
            background-image: url('images/cleaning.jpg'); 
            background-repeat: no-repeat;
            background-size: cover;      
            background-attachment: fixed;
            background-position: center;
        }
        .body-overlay {
            position: fixed; top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(255, 255, 255, 0.75);
            z-index: 0; 
        }
        .glass-card {
            background: white;
            border: 1px solid #f1f1f1;
            border-radius: 2.5rem;
        }
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background-color: #9d3bad; }
        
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
        
        /* Step Indicator Styling */
        .step-circle {
            width: 36px; height: 36px; display: flex; align-items: center; justify-content: center;
            border-radius: 12px; border: 2px solid #f3f4f6; font-weight: 800; transition: all 0.4s;
            font-size: 0.8rem; color: #9ca3af; background: white;
        }
        .step-active { 
            background-color: #9d3bad; 
            border-color: #9d3bad; 
            color: white; 
            box-shadow: 0 10px 15px -3px rgba(157, 59, 173, 0.3);
        }
        .step-complete { background-color: #f3f4f6; border-color: #f3f4f6; color: #9d3bad; }
    </style>
</head>

<body class="min-h-screen">
    <div class="body-overlay"></div>

    <header class="bg-white/80 backdrop-blur-md border-b sticky top-0 z-50">
        <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Partner Onboarding</span>
                    <span class="text-sm font-bold text-gray-800 uppercase">LUMENA HOME</span>
                </div>
            </div>
            <span class="text-[10px] font-bold text-gray-400 uppercase tracking-widest hidden md:block">Profile Configuration</span>
        </nav>
	</header>

    <div class="flex justify-center items-start pt-10 pb-20 px-4 relative z-10">
        <div class="w-full max-w-3xl glass-card shadow-2xl overflow-hidden p-8 md:p-12">
            
            <div class="text-center mb-10">
                <h2 class="text-2xl font-black text-gray-900 tracking-tight">Company Profile Setup</h2>
                <p class="text-[11px] font-bold text-gray-400 uppercase tracking-widest mt-2">Complete these steps to start receiving jobs</p>
            </div>
            
            <div class="flex justify-between items-center mb-12 max-w-md mx-auto relative">
                <div class="absolute top-1/2 left-0 w-full h-0.5 bg-gray-100 -translate-y-1/2 -z-10"></div>
                <div id="step-1-indicator" class="flex flex-col items-center bg-white px-2 relative z-10">
                    <div class="step-circle step-active">1</div>
                    <p class="text-[9px] font-bold uppercase mt-2 text-gray-400 tracking-tighter">Identity</p>
                </div>
                <div id="step-2-indicator" class="flex flex-col items-center bg-white px-2 relative z-10">
                    <div class="step-circle">2</div>
                    <p class="text-[9px] font-bold uppercase mt-2 text-gray-400 tracking-tighter">Services</p>
                </div>
                <div id="step-3-indicator" class="flex flex-col items-center bg-white px-2 relative z-10">
                    <div class="step-circle">3</div>
                    <p class="text-[9px] font-bold uppercase mt-2 text-gray-400 tracking-tighter">Verification</p>
                </div>
            </div>

            <form id="multiStepForm" action="CompanyServlet" method="POST" enctype="multipart/form-data" novalidate>
                <input type="hidden" name="action" value="storeProfile">
                
                <div id="step-1-content" class="space-y-6">
                    <div class="border-b border-gray-100 pb-4 mb-6">
                        <h3 class="text-sm font-bold text-gray-800 uppercase tracking-wide">Step 1: Public Profile</h3>
                    </div>
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                        <div class="md:col-span-2">
                            <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Display Name</label>
                            <input type="text" name="companyName" required placeholder="e.g., Lumena Cleaning Services" class="input-field w-full rounded-2xl p-4 text-sm">
                        </div>
                        <div>
                            <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Company Logo</label>
                            <input type="file" name="companyLogo" accept="image/*" required class="input-field w-full rounded-2xl p-3 text-xs file:mr-4 file:py-1 file:px-3 file:rounded-full file:border-0 file:text-[10px] file:font-bold file:bg-purple-50 file:text-purple-700">
                        </div>
                        <div>
                            <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Company Phone Number</label>
                            <input type="tel" name="companyPhoneNum" required class="input-field w-full rounded-2xl p-4 text-sm" placeholder="+60...">
                        </div>
                    </div>
                </div>

                <div id="step-2-content" class="hidden space-y-6">
                    <div class="border-b border-gray-100 pb-4 mb-6">
                        <h3 class="text-sm font-bold text-gray-800 uppercase tracking-wide">Step 2: Services & Pricing</h3>
                    </div>
                    <div class="space-y-4">
                        <% 
                            Map<String, String> commRates = new HashMap<>();
                            commRates.put("Cleaning", "10"); commRates.put("Plumbing", "5");
                            commRates.put("Maintenance", "10"); commRates.put("Electrical", "15");

                            for(String type : new String[]{"Cleaning", "Plumbing", "Maintenance", "Electrical"}) { 
                                String tLower = type.toLowerCase();
                        %>
                        <div class="p-5 border border-gray-100 rounded-[1.5rem] bg-gray-50/30 hover:bg-white transition-colors">
                            <div class="flex items-center justify-between">
                                <div class="flex items-center">
                                    <input type="checkbox" name="services" value="<%= type %>" id="check_<%= tLower %>" onchange="toggleServiceInputs('<%= tLower %>')" class="w-5 h-5 rounded text-purple-600 border-gray-200">
                                    <label for="check_<%= tLower %>" class="font-bold text-gray-700 uppercase text-xs ml-3 tracking-wide"><%= type %></label>
                                </div>
                                <span class="text-[9px] font-black px-3 py-1 bg-purple-50 text-purple-600 rounded-full uppercase tracking-tighter">
                                    Fee: <%= commRates.get(type) %>%
                                    <input type="hidden" name="comm_<%= tLower %>" value="<%= commRates.get(type) %>">
                                </span>
                            </div>
                            <div id="input_container_<%= tLower %>" class="hidden mt-4 pt-4 border-t border-gray-100 space-y-4">
                                <div id="services_list_<%= tLower %>" class="space-y-4">
                                    <div class="space-y-3 p-4 bg-white border border-gray-100 rounded-2xl shadow-sm">
                                        <div class="flex gap-2">
                                            <input type="text" name="names_<%= tLower %>" placeholder="e.g. Basic Home Cleaning" class="flex-1 p-3 border rounded-xl text-xs input-field" required>
                                            <button type="button" onclick="addServiceRow('<%= tLower %>')" class="bg-purple-600 text-white w-10 h-10 rounded-xl hover:bg-purple-700 transition shadow-lg shadow-purple-100">
                                                <i class="fas fa-plus text-xs"></i>
                                            </button>
                                        </div>
                                        <div class="grid grid-cols-2 gap-3">
                                            <input type="number" step="0.01" name="price_<%= tLower %>" placeholder="Price (RM)" class="p-3 border rounded-xl text-xs input-field" required>
                                            <select name="unit_<%= tLower %>" class="p-3 border rounded-xl text-xs input-field">
                                                <option value="per job">per job</option>
                                                <option value="per hour">per hour</option>
                                                <option value="per session">per session</option>
                                                <option value="per house">per house</option>
                                            </select>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>

                <div id="step-3-content" class="hidden space-y-6">
                    <div class="border-b border-gray-100 pb-4 mb-6">
                        <h3 class="text-sm font-bold text-gray-800 uppercase tracking-wide">Step 3: Verification</h3>
                    </div>
                    <div class="space-y-5">
                        <div>
                            <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">SSM Number</label>
                            <input type="text" name="companyRegistrationID" required placeholder="e.g., 2023010XXXXX" class="input-field w-full rounded-2xl p-4 text-sm">
                        </div>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div>
							    <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">SSM Certificate (PDF)</label>
							    <input type="file" name="reg_proof" accept=".pdf" required class="input-field w-full rounded-2xl p-3 text-xs file:mr-4 file:py-1 file:px-3 file:rounded-full file:border-0 file:text-[10px] file:font-bold file:bg-purple-50 file:text-purple-700">
							</div>
							<div>
							    <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Liability Insurance (PDF)</label>
							    <input type="file" name="insurance_proof" accept=".pdf" required class="input-field w-full rounded-2xl p-3 text-xs file:mr-4 file:py-1 file:px-3 file:rounded-full file:border-0 file:text-[10px] file:font-bold file:bg-purple-50 file:text-purple-700">
							</div>
                        </div>
                        <div class="bg-purple-50/50 p-6 rounded-[1.5rem] mt-6 border border-purple-100/50">
                            <label class="flex items-start space-x-3 cursor-pointer">
                                <input type="checkbox" name="agree_terms" required class="mt-1 w-4 h-4 text-purple-600 rounded border-gray-300">
                                <span class="text-[11px] text-gray-600 font-medium leading-relaxed">
                                    I confirm that the provided documentation is valid and agree to the 
                                    <a href="javascript:void(0)" onclick="openTermsModal()" class="text-purple-600 font-bold underline">Partner Terms and Conditions</a>.
                                </span>
                            </label>
                        </div>
                    </div>
                </div>

                <div class="flex justify-between items-center mt-12 pt-8 border-t border-gray-100">
                    <button type="button" id="back-button" onclick="prevStep()" class="text-[10px] font-bold text-gray-400 uppercase tracking-widest hover:text-gray-600 px-6 py-3 transition">Back</button>
                    <button type="button" id="next-button" onclick="nextStep()" class="deep-purple-bg text-white px-10 py-4 rounded-2xl font-bold shadow-xl shadow-purple-100 text-xs uppercase tracking-widest hover:opacity-90 transition">Next Step</button>
					<button type="submit" id="submit-button" onclick="validateAndSubmit(event)" class="deep-purple-bg text-white px-10 py-4 rounded-2xl font-bold shadow-xl shadow-purple-100 text-xs uppercase tracking-widest hidden hover:opacity-90 transition">
					    Finish & Submit
					</button>
                </div>
            </form>
        </div>
    </div>

    <div id="termsModal" class="fixed inset-0 bg-black/60 backdrop-blur-sm hidden z-[100] flex items-center justify-center p-4">
        <div class="bg-white rounded-[2.5rem] shadow-2xl w-full max-w-xl max-h-[80vh] overflow-hidden flex flex-col border border-gray-100">
            <div class="p-8 border-b border-gray-50 flex justify-between items-center">
                <h3 class="text-xl font-bold text-gray-900">Partner Agreement</h3>
                <button onclick="closeTermsModal()" class="text-gray-300 hover:text-gray-500 transition"><i class="fas fa-times text-xl"></i></button>
            </div>
            <div class="p-8 overflow-y-auto text-xs text-gray-500 leading-relaxed space-y-6">
                <section>
                    <h4 class="font-bold text-gray-800 uppercase tracking-wider mb-2">1. Service Quality</h4>
                    <p>Partners must maintain high professional standards. Specialists must be vetted by your company.</p>
                </section>
                <section>
                    <h4 class="font-bold text-gray-800 uppercase tracking-wider mb-2">2. Documentation</h4>
                    <p>All uploaded SSM and insurance proofs must be kept valid. LUMENA may suspend accounts with expired records.</p>
                </section>
                <section>
                    <h4 class="font-bold text-gray-800 uppercase tracking-wider mb-2">3. Platform Fees</h4>
                    <p>A commission fee is applied on every successful booking as per the rates shown in Step 2.</p>
                </section>
            </div>
            <div class="p-8 border-t border-gray-50">
                <button onclick="closeTermsModal()" class="w-full deep-purple-bg text-white py-4 rounded-2xl font-bold text-xs uppercase tracking-widest">I Understand</button>
            </div>
        </div>
    </div>

    <script>
        let currentStep = 1;
        const totalSteps = 3;

        function updateFormVisibility() {
            for (let i = 1; i <= totalSteps; i++) {
                const content = document.getElementById('step-' + i + '-content');
                const indicator = document.getElementById('step-' + i + '-indicator').querySelector('.step-circle');
                
                if (i === currentStep) {
                    content.classList.remove('hidden');
                    indicator.classList.add('step-active');
                    indicator.classList.remove('step-complete');
                } else {
                    content.classList.add('hidden');
                    indicator.classList.remove('step-active');
                    if (i < currentStep) indicator.classList.add('step-complete');
                }
            }
            document.getElementById('back-button').style.visibility = (currentStep === 1) ? 'hidden' : 'visible';
            document.getElementById('next-button').style.display = (currentStep === totalSteps) ? 'none' : 'block';
            document.getElementById('submit-button').classList.toggle('hidden', currentStep !== totalSteps);
        }

        function nextStep() {
            const currentStepContent = document.getElementById('step-' + currentStep + '-content');
            const allRequired = document.querySelectorAll('#multiStepForm [required]');
            allRequired.forEach(input => {
                if (input.offsetParent === null) input.removeAttribute('required');
            });

            const visibleInputs = Array.from(currentStepContent.querySelectorAll('input, select'))
                                       .filter(input => input.offsetParent !== null && (input.hasAttribute('required') || input.required));

            for (let input of visibleInputs) {
                if (!input.value.trim()) {
                    input.reportValidity();
                    return;
                }
            }

            if (currentStep < totalSteps) {
                currentStep++;
                updateFormVisibility();
                window.scrollTo(0, 0);
            }
        }

        function prevStep() { if (currentStep > 1) { currentStep--; updateFormVisibility(); } }
        function openTermsModal() { document.getElementById('termsModal').classList.remove('hidden'); }
        function closeTermsModal() { document.getElementById('termsModal').classList.add('hidden'); }
        
        function addServiceRow(type) {
            const list = document.getElementById('services_list_' + type);
            const newRow = document.createElement('div');
            newRow.className = 'space-y-3 p-4 bg-white border border-gray-100 rounded-2xl shadow-sm relative mt-3';
            newRow.innerHTML = `
                <div class="flex gap-2">
                    <input type="text" name="names_` + type + `" placeholder="e.g. Deep Cleaning" class="flex-1 p-3 border rounded-xl text-xs input-field" required>
                    <button type="button" onclick="this.parentElement.parentElement.remove()" class="bg-rose-50 text-rose-500 w-10 h-10 rounded-xl hover:bg-rose-100 transition">
                        <i class="fas fa-times text-xs"></i>
                    </button>
                </div>
                <div class="grid grid-cols-2 gap-3">
                    <div class="relative">
                        <span class="absolute left-3 top-1/2 -translate-y-1/2 text-[10px] font-black text-gray-400">RM</span>
                        <input type="number" step="0.01" name="price_` + type + `" placeholder="0.00" class="w-full pl-10 p-3 border rounded-xl text-xs input-field" required>
                    </div>
                    <select name="unit_` + type + `" class="p-3 border rounded-xl text-xs input-field">
                        <option value="per job">per job</option>
                        <option value="per hour">per hour</option>
                        <option value="per session">per session</option>
                        <option value="per house">per house</option>
                    </select>
                </div>`;
            list.appendChild(newRow);
        }
        
        function toggleServiceInputs(type) {
            const container = document.getElementById('input_container_' + type);
            const checkbox = document.getElementById('check_' + type);
            const isChecked = checkbox.checked;
            container.classList.toggle('hidden', !isChecked);
            const inputs = container.querySelectorAll('input, select, textarea');
            inputs.forEach(input => {
                if (isChecked) input.setAttribute('required', 'required');
                else { input.removeAttribute('required'); input.value = ''; }
            });
        }
        
        function validateAndSubmit(event) {
            const agreeTerms = document.querySelector('input[name="agree_terms"]');
            if (!agreeTerms.checked) {
                alert("Please agree to the Terms and Conditions.");
                event.preventDefault();
                return;
            }
            if (!document.getElementById('multiStepForm').checkValidity()) {
                document.getElementById('multiStepForm').reportValidity();
                event.preventDefault();
            }
        }

        window.onload = updateFormVisibility;
        document.getElementById('multiStepForm').onsubmit = function() {
            const allInputs = this.querySelectorAll('input, select, textarea');
            allInputs.forEach(el => el.disabled = false);
            return true; 
        };
    </script>
</body>
</html>