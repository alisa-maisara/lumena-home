package lumenaModel;

import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;

public class PasswordUtils {

    // Converts plain text to a 64-character SHA-256 Hex string
    public static String hashPassword(String password) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] encodedhash = digest.digest(password.getBytes(StandardCharsets.UTF_8));
            StringBuilder hexString = new StringBuilder();
            for (byte b : encodedhash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    // Compares input with stored value (supports legacy plain-text)
    public static boolean verify(String input, String stored) {
        if (stored == null || input == null) return false;
        
        // SHA-256 hashes are exactly 64 characters
        if (stored.length() == 64) {
            return hashPassword(input).equals(stored);
        }
        
        // If not 64 chars, it's an old plain-text password
        return input.equals(stored);
    }
}