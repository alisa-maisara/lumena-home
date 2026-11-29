package lumenaDAO;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import lumenaModel.payment;
import lumenaDB.DBConnection; 

public class PaymentDAO {
    
    public boolean savePayment(payment p) {
        String sql = "INSERT INTO PAYMENT (payment_ID, total_amount, payment_method, transaction_status, booking_id) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, p.getPaymentId());
            ps.setDouble(2, p.getAmount());
            ps.setString(3, p.getPaymentMethod());
            ps.setString(4, p.getTransactionStatus());
            ps.setString(5, p.getBookingId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<payment> getAllPayments() {
        List<payment> list = new ArrayList<>();
        String sql = "SELECT * FROM PAYMENT";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            
            while (rs.next()) {
                payment p = new payment(
                    rs.getString("payment_ID"),
                    rs.getDouble("total_amount"),
                    rs.getString("payment_method"),
                    rs.getString("transaction_status"),
                    rs.getString("booking_id")
                );
                list.add(p);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}