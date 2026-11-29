<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="lumenaModel.Company" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUMENA HOME | Activate Partnership</title>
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

        .payment-toggle-btn {
            border: 1px solid #f3f4f6;
            transition: all 0.3s ease;
        }
        .payment-toggle-btn.active {
            border-color: #9d3bad;
            background-color: #fdf4ff;
            color: #9d3bad;
        }
    </style>
</head>

<body class="min-h-screen">
    <div class="body-overlay"></div>

    <% 
	    String companyId = (String) session.getAttribute("registeredCompanyID");
	    if (companyId == null) {
	        Company company = (Company) session.getAttribute("pendingCompany");
	        companyId = (company != null) ? company.getCompanyID() : "Pending";
	    }
    %>

    <header class="bg-white/80 backdrop-blur-md border-b sticky top-0 z-50">
        <nav class="container mx-auto px-4 py-5 flex items-center justify-between">
            <div class="flex items-center space-x-3">
                <img src="images/lumena5.jpg" alt="Logo" class="h-10 w-auto">
                <div class="border-l pl-3 border-gray-200">
                    <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest block">Activation Center</span>
                    <span class="text-sm font-bold text-gray-800 uppercase">LUMENA HOME</span>
                </div>
            </div>
            <span class="text-[10px] font-bold text-gray-400 uppercase tracking-widest hidden md:block">Reference ID: <%= companyId %></span>
        </nav>
	</header>

    <div class="flex justify-center items-start pt-12 pb-20 px-4 relative z-10">
        <div class="w-full max-w-4xl grid grid-cols-1 lg:grid-cols-3 gap-8">
            
            <div class="lg:col-span-1 space-y-6">
                <div class="glass-card shadow-xl p-8">
                    <h3 class="text-xs font-bold text-gray-800 uppercase tracking-wider mb-6 border-b pb-4">Order Summary</h3>
                    
                    <div class="space-y-4 mb-8">
                        <div class="flex justify-between items-center">
                            <span class="text-[10px] text-gray-400 font-bold uppercase tracking-tighter">Onboarding Fee</span>
                            <span class="text-xs font-bold text-gray-800">RM 5.00</span>
                        </div>
                        <div class="pt-4 border-t border-gray-50 flex justify-between items-end">
                            <span class="text-[10px] font-bold text-purple-600 uppercase tracking-widest">Total Pay</span>
                            <span class="text-3xl font-black text-gray-900 leading-none">RM 5.00</span>
                        </div>
                    </div>

                    <div class="space-y-3">
                        <div class="flex items-center gap-3">
                            <i class="fas fa-check-circle text-emerald-500 text-xs"></i>
                            <span class="text-[9px] font-bold text-gray-500 uppercase">Immediate Activation</span>
                        </div>
                        <div class="flex items-center gap-3">
                            <i class="fas fa-check-circle text-emerald-500 text-xs"></i>
                            <span class="text-[9px] font-bold text-gray-500 uppercase">Public Profile Live</span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="lg:col-span-2">
                <div class="glass-card shadow-2xl p-8 md:p-10">
                    <div class="mb-10">
                        <h2 class="text-2xl font-black text-gray-900 tracking-tight">Finalize Activation</h2>
                        <p class="text-[11px] font-bold text-gray-400 uppercase tracking-widest mt-1">Choose your preferred payment method</p>
                    </div>

                    <div class="flex gap-4 mb-10">
                        <button type="button" id="btn-card" onclick="switchPayment('card')" 
                            class="payment-toggle-btn active flex-1 py-4 rounded-2xl font-bold text-[10px] uppercase tracking-widest flex items-center justify-center gap-2">
                            <i class="fas fa-credit-card"></i> Card
                        </button>
                        <button type="button" id="btn-fpx" onclick="switchPayment('fpx')" 
                            class="payment-toggle-btn flex-1 py-4 rounded-2xl font-bold text-[10px] uppercase tracking-widest text-gray-400 flex items-center justify-center gap-2">
                            <i class="fas fa-university"></i> FPX Banking
                        </button>
                    </div>

                    <form id="payment-form" action="CompanyServlet" method="POST" class="space-y-6">
                        <input type="hidden" name="action" value="activate">
                        <input type="hidden" name="companyID" value="<%= companyId %>">
                        <input type="hidden" name="paymentMethod" id="paymentMethod" value="card">

                        <div id="card-fields" class="space-y-5">
                            <div>
                                <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Card Number</label>
                                <input type="text" id="cardNumber" name="cardNumber" required maxlength="19" 
                                       class="input-field w-full rounded-2xl p-4 text-sm font-bold tracking-widest" 
                                       placeholder="0000 0000 0000 0000">
                            </div>
                            <div>
                                <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Cardholder Name</label>
                                <input type="text" name="cardHolderName" placeholder="AS APPEARS ON CARD" class="input-field w-full rounded-2xl p-4 text-sm font-bold uppercase">
                            </div>
                            <div class="grid grid-cols-2 gap-4">
							    <div>
							        <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Expiry Date</label>
							        <input type="text" id="expiryDate" name="expiryDate" maxlength="5" 
							               placeholder="MM/YY" class="input-field w-full rounded-2xl p-4 text-sm font-bold text-center">
							    </div>
							    <div>
							        <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">CVV</label>
							        <input type="text" id="cvc" name="cvc" maxlength="3" 
							               placeholder="***" class="input-field w-full rounded-2xl p-4 text-sm font-bold text-center">
							    </div>
							</div>
                        </div>

                        <div id="fpx-fields" class="hidden space-y-5">
                            <div>
                                <label class="block text-[10px] font-bold text-gray-400 uppercase tracking-widest mb-2">Select Your Bank</label>
                                <select id="bankName" name="bankName" class="input-field w-full rounded-2xl p-4 text-sm font-bold appearance-none">
                                    <option value="">-- CHOOSE BANK --</option>
                                    <option value="maybank2u">Maybank2u</option>
                                    <option value="cimb">CIMB Clicks</option>
                                    <option value="pbe">Public Bank</option>
                                    <option value="rhb">RHB Now</option>
                                </select>
                            </div>
                            <p class="text-[9px] font-bold text-gray-300 uppercase italic">Redirecting to bank portal upon confirmation</p>
                        </div>

                        <div class="bg-amber-50/50 p-5 rounded-2xl flex gap-3 border border-amber-100/50">
                            <i class="fas fa-lock text-amber-500 text-xs mt-0.5"></i>
                            <p class="text-[10px] text-amber-800 leading-relaxed font-medium">
                                Secured with 256-bit SSL encryption. We do not store sensitive payment details.
                            </p>
                        </div>

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 pt-4">
                            <button type="button" onclick="window.history.back()" 
                                    class="w-full py-4 rounded-2xl font-bold text-[10px] uppercase tracking-widest text-gray-400 hover:bg-gray-50 transition">
                                Back
                            </button>
                            <button type="submit" class="w-full deep-purple-bg text-white py-4 rounded-2xl font-bold text-[10px] uppercase tracking-widest shadow-xl shadow-purple-100 hover:opacity-90 transition transform active:scale-[0.98]">
                                Pay RM 5.00
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div id="toast" class="fixed bottom-10 left-1/2 -translate-x-1/2 z-[100] hidden">
        <div class="bg-rose-600 text-white px-6 py-4 rounded-full shadow-2xl flex items-center gap-3">
            <i class="fas fa-exclamation-circle text-xs"></i>
            <span id="toast-message" class="text-[10px] font-bold uppercase tracking-widest"></span>
        </div>
    </div>

    <script>
        // Strictly preserving your original logic functions
        function switchPayment(method) {
            const cardBtn = document.getElementById('btn-card');
            const fpxBtn = document.getElementById('btn-fpx');
            const cardSection = document.getElementById('card-fields');
            const fpxSection = document.getElementById('fpx-fields');
            const methodInput = document.getElementById('paymentMethod');

            methodInput.value = method;

            if (method === 'card') {
                cardBtn.classList.add('active');
                cardBtn.classList.remove('text-gray-400');
                fpxBtn.classList.remove('active');
                fpxBtn.classList.add('text-gray-400');
                
                cardSection.classList.remove('hidden');
                fpxSection.classList.add('hidden');

                document.getElementById('cardNumber').required = true;
                document.getElementById('bankName').required = false;
            } else {
                fpxBtn.classList.add('active');
                fpxBtn.classList.remove('text-gray-400');
                cardBtn.classList.remove('active');
                cardBtn.classList.add('text-gray-400');
                
                fpxSection.classList.remove('hidden');
                cardSection.classList.add('hidden');

                document.getElementById('cardNumber').required = false;
                document.getElementById('bankName').required = true;
            }
        }

        document.getElementById('cardNumber').addEventListener('input', function (e) {
            e.target.value = e.target.value.replace(/[^\d]/g, '').replace(/(.{4})/g, '$1 ').trim();
        });
        
     	// Formatting for MM/YY (Expiry Date)
        document.getElementById('expiryDate').addEventListener('input', function (e) {
            let value = e.target.value.replace(/[^\d]/g, ''); // Remove non-digits
            
            if (value.length >= 2) {
                // Formats as MM/YY
                e.target.value = value.substring(0, 2) + '/' + value.substring(2, 4);
            } else {
                e.target.value = value;
            }
        });

        // Character Filtering for CVV (Numeric only)
        document.getElementById('cvc').addEventListener('input', function (e) {
            // Limits to 3 digits and prevents non-numeric characters
            e.target.value = e.target.value.replace(/[^\d]/g, '').substring(0, 3);
        });

        function showToast(message) {
            const toast = document.getElementById('toast');
            const msgSpan = document.getElementById('toast-message');
            msgSpan.innerText = message;
            toast.classList.remove('hidden');
            setTimeout(() => toast.classList.add('hidden'), 3000);
        }

        document.getElementById('payment-form').addEventListener('submit', function(event) {
            const method = document.getElementById('paymentMethod').value;
            if (method === 'card') {
                const cardNum = document.getElementById('cardNumber').value.trim();
                if (cardNum.length < 16) {
                    event.preventDefault();
                    showToast("Valid Card Number Required");
                    return;
                }
            } else if (method === 'fpx') {
                if (!document.getElementById('bankName').value) {
                    event.preventDefault();
                    showToast("Select a bank for FPX");
                    return;
                }
            }
        });
    </script>
</body>
</html>