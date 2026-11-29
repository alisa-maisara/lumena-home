<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="lumenaModel.Service" %>
<%@ page import="lumenaDAO.ServiceDAO" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>LUMENA HOME | Pricing</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background-color: #fcfcfc; }
        
        /* adminDashboard.jsp Styling Constants */
        .deep-purple-text { color: #9d3bad; }
        .deep-purple-bg { background: linear-gradient(90deg, #9d3bad, #702a7c); }
        .accent-bg { background-color: #c1a0e0; }
        .accent-color { color: #c1a0e0; }
        
        .glass-card { background: white; border: 2px solid #eee; }
        .main-content-box {
            background: white;
            border-radius: 24px;
            border: 1px solid #f3f4f6;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .table-row-hover:hover {
            background-color: #fcfcfc;
            border-color: #c1a0e0;
        }
    </style>
</head>
<body class="pb-24">

    <nav class="p-4 shadow-lg bg-white sticky top-0 z-20">
        <div class="container mx-auto flex items-center justify-between">
            <div class="flex items-center space-x-10">
                <a href="<%= request.getContextPath() %>/index" class="flex items-center text-3xl font-extrabold deep-purple-text">
                    <img src="images/lumena5.jpg" alt="LUMENA Logo" class="h-8 md:h-10 w-auto mr-2">
                </a>
                <div class="hidden md:flex items-center space-x-8 text-base font-semibold">
                    <a href="<%= request.getContextPath() %>/services.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">SERVICES</a>
                    <a href="<%= request.getContextPath() %>/pricing.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">PRICING</a>
                    <a href="<%= request.getContextPath() %>/aboutUs.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">ABOUT US</a>
                </div>
            </div>
            <div class="flex items-center space-x-4 text-base font-semibold">
                <a href="<%= request.getContextPath() %>/adminAuth.jsp?tab=register" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em] border-r border-[#9d3bad] pr-4">Register as Partner</a>
                <a href="<%= request.getContextPath() %>/workerAuth.jsp" class="text-[11px] font-black text-[#9d3bad] uppercase tracking-[0.3em]">Partner Login</a>
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=register" class="white-bg text-[#9d3bad] py-1 px-6 rounded-2xl transition duration-300 text-[10px] border-[#9d3bad] font-black uppercase tracking-widest shadow-lg shadow-purple-200">REGISTER</a>
                <a href="<%= request.getContextPath() %>/custAuth.jsp?tab=login" class="deep-purple-bg text-white py-1 px-6 rounded-2xl transition duration-300 text-[10px] font-black uppercase tracking-widest shadow-lg shadow-purple-200">LOGIN</a>
            </div>
        </div>
    </nav>

    <div class="max-w-5xl mx-auto px-6 py-20">
        <div class="text-center mb-16">
            <h1 class="text-5xl font-black text-gray-900 tracking-tight mb-2">Pricing Plans</h1>
            <p class="text-[10px] text-gray-400 font-bold uppercase tracking-[0.3em]">Transparent rates from verified partners</p>
        </div>

        <div class="main-content-box bg-white overflow-hidden">
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="border-b border-gray-100">
                            <th class="px-10 py-6 text-[10px] font-black deep-purple-text uppercase tracking-widest">Service & Partner</th>
                            <th class="px-10 py-6 text-[10px] font-black deep-purple-text uppercase tracking-widest text-center">Standard Rate</th>
                            <th class="px-10 py-6 text-[10px] font-black deep-purple-text uppercase tracking-widest text-right">Unit Type</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-gray-50">
                        <%
                            ServiceDAO dao = new ServiceDAO();
                            List<Service> services = dao.readAllWithCompany(); 
                            
                            if (services != null && !services.isEmpty()) {
                                for (Service s : services) {
                        %>
                        <tr class="table-row-hover transition-all duration-200">
                            <td class="px-10 py-8">
                                <div class="text-lg font-black text-gray-800 tracking-tight"><%= s.getServiceName() %></div>
                                <div class="flex items-center gap-2 mt-1">
                                    <div class="w-6 h-6 rounded-lg bg-purple-50 flex items-center justify-center text-[10px] text-[#9d3bad]">
                                        <i class="fas fa-building"></i>
                                    </div>
                                    <span class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">
                                        <%= (s.getCompany() != null) ? s.getCompany().getCompanyName() : "LUMENA Partner" %>
                                    </span>
                                </div>
                            </td>
                            <td class="px-10 py-8 text-center">
                                <span class="text-3xl font-black text-gray-900 tracking-tighter">
                                    RM <%= String.format("%.2f", s.getFixedRate()) %>
                                </span>
                            </td>
                            <td class="px-10 py-8 text-right">
                                <span class="px-4 py-1.5 rounded-full bg-gray-50 text-[9px] font-black text-gray-400 uppercase tracking-widest border border-gray-100">
                                    Per <%= s.getPriceUnit() %>
                                </span>
                            </td>
                        </tr>
                        <% 
                                }
                            } else { 
                        %>
                        <tr>
                            <td colspan="3" class="px-10 py-24 text-center">
                                <div class="w-16 h-16 bg-gray-50 text-gray-200 rounded-2xl flex items-center justify-center mx-auto mb-4">
                                    <i class="fas fa-database text-2xl"></i>
                                </div>
                                <p class="text-[10px] font-bold text-gray-400 uppercase tracking-widest">No service rates found</p>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
            
            <div class="p-10 bg-gray-50/50 text-center border-t border-gray-100">
                <a href="<%= request.getContextPath() %>/displayServices.jsp"
                   class="deep-purple-bg text-white px-12 py-4 rounded-2xl font-black text-[10px] uppercase tracking-[0.2em] shadow-xl shadow-purple-100 hover:opacity-90 transition-all inline-block">
                   GET STARTED NOW
                </a>
            </div>
        </div>
        
        <div class="mt-8 flex justify-center items-center gap-8 text-gray-400">
             <div class="flex items-center gap-2">
                 <i class="fas fa-shield-halved text-xs"></i>
                 <span class="text-[9px] font-bold uppercase tracking-widest">Secure Payments</span>
             </div>
             <div class="flex items-center gap-2">
                 <i class="fas fa-handshake text-xs"></i>
                 <span class="text-[9px] font-bold uppercase tracking-widest">Verified Partners</span>
             </div>
             <div class="flex items-center gap-2">
                 <i class="fas fa-tags text-xs"></i>
                 <span class="text-[9px] font-bold uppercase tracking-widest">No Hidden Fees</span>
             </div>
        </div>
    </div>
</body>
</html>