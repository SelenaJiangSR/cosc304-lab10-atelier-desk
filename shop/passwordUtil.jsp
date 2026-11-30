<%@ page import="java.security.SecureRandom,java.util.Base64,javax.crypto.SecretKeyFactory,javax.crypto.spec.PBEKeySpec,java.security.MessageDigest,java.nio.charset.StandardCharsets" %>
<%!
  private String hashPassword(String password) throws Exception {
    byte[] salt = new byte[16];
    new SecureRandom().nextBytes(salt);
    byte[] hash = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
        .generateSecret(new PBEKeySpec(password.toCharArray(), salt, 120000, 256)).getEncoded();
    return "pbkdf2$" + Base64.getEncoder().encodeToString(salt) + "$" + Base64.getEncoder().encodeToString(hash);
  }
  private boolean verifyPassword(String password, String stored) throws Exception {
    if (stored == null) return false;
    if (!stored.startsWith("pbkdf2$")) return MessageDigest.isEqual(password.getBytes(StandardCharsets.UTF_8), stored.getBytes(StandardCharsets.UTF_8));
    String[] parts = stored.split("\\$");
    if (parts.length != 3) return false;
    byte[] salt = Base64.getDecoder().decode(parts[1]);
    byte[] expected = Base64.getDecoder().decode(parts[2]);
    byte[] actual = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
        .generateSecret(new PBEKeySpec(password.toCharArray(), salt, 120000, 256)).getEncoded();
    return MessageDigest.isEqual(actual, expected);
  }
%>
