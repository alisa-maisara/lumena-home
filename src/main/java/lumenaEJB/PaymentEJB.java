package lumenaEJB;

import lumenaModel.payment;
import lumenaDAO.PaymentDAO;
import java.util.List;

public class PaymentEJB {
    private final PaymentDAO paymentDAO = new PaymentDAO();

    private String generateNextPaymentId() {
        List<payment> all = paymentDAO.getAllPayments();
        int maxId = 20; // Logic: starts at 10, so first generated is 11
        
        for (payment p : all) {
            try {
                // Extracts numeric part of "P011"
                int currentIdNum = Integer.parseInt(p.getPaymentId().substring(1));
                if (currentIdNum > maxId) {
                    maxId = currentIdNum;
                }
            } catch (Exception e) {}
        }
        return String.format("P%03d", maxId + 1);
    }

    public boolean createPayment(payment p) {
        if (p.getPaymentId() == null || p.getPaymentId().isEmpty()) {
            p.setPaymentId(generateNextPaymentId());
        }
        
        // CHANGE THIS: Match your flow (Pending -> Paid)
        if (p.getTransactionStatus() == null) {
            p.setTransactionStatus("Pending"); 
        }
        
        return paymentDAO.savePayment(p);
    }
}