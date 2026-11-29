<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, lumenaModel.Booking, lumenaDB.DBConnection" %>
<%
    // 1. Match the class used in ActivityServlet to avoid ClassCastException
    Object userObj = session.getAttribute("user");
    if (userObj == null) {
        response.sendRedirect("custAuth.jsp?tab=login");
        return;
    }

    List<Booking> receiptList = new ArrayList<>();
    Booking singleB = (Booking) request.getAttribute("receiptBooking");
    List<Booking> groupB = (List<Booking>) request.getAttribute("receiptGroup");

    if (singleB != null) {
        // If a single booking was sent, ONLY show that one.
        receiptList.add(singleB);
    } else if (groupB != null) {
        // If a group was sent, show the group.
        receiptList.addAll(groupB);
    }

    // If both are null, we have nothing to show
    if (receiptList.isEmpty()) {
        response.sendRedirect("ActivityServlet?action=history&error=no_receipt");
        return;
    }

    java.text.DecimalFormat df = new java.text.DecimalFormat("0.00");
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a");
    
    String paymentStatus = "PENDING";
    String displayDate = "TBD";
    double transactionGrandTotal = 0.0;

    // Data retrieval
    try (java.sql.Connection conn = lumenaDB.DBConnection.getConnection()) {
        for (Booking item : receiptList) {
            try (java.sql.PreparedStatement ps = conn.prepareStatement(
                 "SELECT total_amount, transaction_status, payment_date FROM PAYMENT WHERE booking_id = ?")) {
                ps.setString(1, item.getBookingId());
                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        transactionGrandTotal += rs.getDouble("total_amount");
                        paymentStatus = rs.getString("transaction_status").trim().toUpperCase();
                        java.sql.Timestamp ts = rs.getTimestamp("payment_date");
                        if (ts != null) displayDate = sdf.format(ts);
                    } else {
                        // Fallback to booking price if no payment record found yet
                        transactionGrandTotal += (item.getPrice() * 1.06);
                    }
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace(); // Log the error to console
    }

    double totalSubtotal = transactionGrandTotal / 1.06;
    double totalSst = transactionGrandTotal - totalSubtotal;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>LUMENA HOME | Payment Receipt</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        :root { --primary-color: #c1a0e0; --secondary-color: #9d3bad; }
        body { background-color: #fcfcfc; font-family: 'Poppins', sans-serif; }
        .deep-purple-bg { background-color: var(--secondary-color); }
        .deep-purple-text { color: var(--secondary-color); }
        .receipt-card { background: white; border-radius: 2.5rem 2.5rem 0 0; position: relative; }
        .receipt-bottom-zig {
            clip-path: polygon(0% 0%, 100% 0%, 100% 95%, 97% 100%, 94% 95%, 91% 100%, 88% 95%, 85% 100%, 82% 95%, 79% 100%, 76% 95%, 73% 100%, 70% 95%, 67% 100%, 64% 95%, 61% 100%, 58% 95%, 55% 100%, 52% 95%, 49% 100%, 46% 95%, 43% 100%, 40% 95%, 37% 100%, 34% 95%, 31% 100%, 28% 95%, 25% 100%, 22% 95%, 19% 100%, 16% 95%, 13% 100%, 10% 95%, 7% 100%, 4% 95%, 1% 100%, 0% 95%);
        }
    </style>
</head>
<body class="flex flex-col min-h-screen">
    <%@ include file="navbar.jsp" %>
    <main class="flex-grow flex items-center justify-center p-6 py-12">
        <div class="max-w-md w-full receipt-card shadow-2xl border border-gray-100 receipt-bottom-zig">
            
            <div class="<%= "REFUNDED".equals(paymentStatus) ? "bg-rose-500" : "deep-purple-bg" %> p-12 text-center text-white">
                <div class="w-20 h-20 bg-white/20 rounded-3xl flex items-center justify-center mx-auto mb-6 backdrop-blur-md shadow-inner">
                    <i class="fas <%= "REFUNDED".equals(paymentStatus) ? "fa-undo-alt" : "fa-receipt" %> text-3xl"></i>
                </div>
                <h2 class="text-2xl font-black uppercase tracking-[0.2em]">
                    <%= "REFUNDED".equals(paymentStatus) ? "Refund Info" : "Tax Invoice" %>
                </h2>
                <p class="text-[10px] font-bold uppercase tracking-widest opacity-80 mt-2">Transaction completed via LUMENA Secure</p>
            </div>

            <div class="p-10">
                <% if ("REFUNDED".equals(paymentStatus)) { %>
                    <div class="mb-10 bg-rose-50 border border-rose-100 p-6 rounded-[1.5rem] flex items-start gap-4">
                        <i class="fas fa-info-circle text-rose-500 mt-0.5"></i>
                        <p class="text-rose-700 text-[10px] font-black uppercase tracking-widest leading-relaxed">
                            Booking cancelled. Funds returned to original payment source.
                        </p>
                    </div>
                <% } %>

                <div class="space-y-8">
                    <% for (Booking bItem : receiptList) { 
                        long diff = bItem.getFinishHour().getTime() - bItem.getStartHour().getTime();
                        double h = diff / (1000.0 * 60 * 60.0);
                        if (h <= 0) h = 1.0;
                        double itemSubtotal = bItem.getPrice();
                    %>
                    <div class="flex justify-between items-start border-b border-gray-50 pb-4 mb-4 last:border-0 last:pb-0">
					    <div class="flex-1 pr-6">
					        <span class="text-[10px] font-black text-purple-600 uppercase tracking-widest block mb-1">Service Item</span>
					        <h3 class="font-black text-gray-900 text-sm uppercase tracking-tight leading-none mb-2">
					            <%= bItem.getServiceName() %>
					        </h3>
					        <div class="flex flex-col gap-1">
					            <span class="text-[9px] font-bold text-gray-500 uppercase">
					                <i class="fas fa-clock mr-1"></i> 
					                <%= String.format("%.1f", h) %> Hours @ RM <%= df.format(bItem.getService().getFixedRate()) %>
					            </span>
                                <span class="text-[8px] text-gray-400 font-bold uppercase tracking-widest">REF: <%= bItem.getBookingId() %></span>
					        </div>
					    </div>

					</div>
                    <% } %>
                    <div class="my-10 h-px border-t border-dashed border-gray-200 relative">
                        <div class="absolute -left-12 -top-2 w-4 h-4 rounded-full bg-[#fcfcfc]"></div>
                        <div class="absolute -right-12 -top-2 w-4 h-4 rounded-full bg-[#fcfcfc]"></div>
                    </div>

                    <div class="space-y-4">
                        <div class="flex justify-between items-center">
                            <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest">Net Subtotal</span>
                            <span class="text-xs font-black text-gray-800 uppercase tracking-widest">RM <%= df.format(totalSubtotal) %></span>
                        </div>
                        <div class="flex justify-between items-center">
                            <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest">SST (6%)</span>
                            <span class="text-xs font-black text-gray-800 uppercase tracking-widest">RM <%= df.format(totalSst) %></span>
                        </div>
                        
                        <div class="pt-8 border-t border-gray-50 mt-6">
                            <div class="flex justify-between items-end">
                                <div>
                                    <span class="text-[10px] font-black text-gray-400 uppercase tracking-widest block mb-1">
                                        <%= "REFUNDED".equals(paymentStatus) ? "Total Refunded" : "Amount Paid" %>
                                    </span>
                                    <div class="flex items-center gap-2">
                                        <div class="w-2 h-2 rounded-full <%= "REFUNDED".equals(paymentStatus) ? "bg-rose-500" : "bg-emerald-500" %>"></div>
                                        <span class="text-[10px] font-black <%= "REFUNDED".equals(paymentStatus) ? "text-rose-500" : "text-emerald-500" %> uppercase tracking-[0.15em]">
                                            <%= displayDate %>
                                        </span>
                                    </div>
                                </div>
                                <span class="text-4xl font-black <%= "REFUNDED".equals(paymentStatus) ? "text-gray-300 line-through" : "deep-purple-text" %> tracking-tighter">
    								RM <%= df.format(transactionGrandTotal) %>
                                </span>
                            </div>
                        </div>
                    </div>

                    <div class="mt-12">
                        <a href="ActivityServlet?action=current" 
                           class="block w-full bg-gray-900 text-white py-5 rounded-[1.5rem] text-[10px] font-black uppercase tracking-[0.2em] shadow-xl shadow-gray-200 transition-all hover:bg-black active:scale-[0.98] text-center">
                            Return to Activity
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </main>
    <footer class="pb-10 pt-4 text-center">
        <p class="text-[10px] text-gray-300 font-black uppercase tracking-[0.3em]">
            LUMENA Household Services &bull; Official Document
        </p>
    </footer>
</body>
</html>