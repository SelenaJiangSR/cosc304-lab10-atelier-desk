<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="passwordUtil.jsp" %>
<%
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    boolean valid = false;
    if (username != null && password != null && !username.isEmpty() && !password.isEmpty()) {
        String sql = "SELECT customerId, isAdmin, password FROM customer WHERE userid = ?";
        try (Connection con = getConnection();
             PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setString(1, username);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    boolean admin = rs.getBoolean("isAdmin");
                    // The sample DDL includes a public administrator password.
                    // Require the local deployment secret for administrator access.
                    String storedPassword = admin
                        ? System.getenv("COSC304_ADMIN_PASSWORD")
                        : rs.getString("password");
                    if (storedPassword != null && !storedPassword.isBlank()
                            && verifyPassword(password, storedPassword)) {
                        session.setAttribute("authenticatedUser", username);
                        session.setAttribute("authenticatedCustomerId", rs.getInt("customerId"));
                        session.setAttribute("isAdmin", admin);
                        session.removeAttribute("loginMessage");
                        valid = true;
                    }
                }
            }
        } catch (Exception e) {
            session.setAttribute("loginMessage", "Unable to connect to the database. Please try again.");
        }
    }
    if (!valid) {
        session.removeAttribute("authenticatedUser");
        session.removeAttribute("authenticatedCustomerId");
        session.removeAttribute("isAdmin");
        if (session.getAttribute("loginMessage") == null)
            session.setAttribute("loginMessage", "Incorrect username or password.");
    }
    response.sendRedirect(request.getContextPath() + (valid ? "/index.jsp" : "/login.jsp"));
%>
