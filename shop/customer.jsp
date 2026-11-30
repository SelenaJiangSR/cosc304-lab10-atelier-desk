<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                    .replace(">", "&gt;").replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Customer · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">MY ACCOUNT</div>
  <h1>Customer information</h1>
<%
    int customerId = (Integer) session.getAttribute("authenticatedCustomerId");
    String sql = "SELECT customerId, userid, firstName, lastName, email, phonenum, " +
                 "address, city, state, postalCode, country FROM customer WHERE customerId = ?";
    try (Connection con = getConnection();
         PreparedStatement stmt = con.prepareStatement(sql)) {
        stmt.setInt(1, customerId);
        try (ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
%>
  <section class="panel">
    <h2><%= escapeHtml(rs.getString("firstName")) %> <%= escapeHtml(rs.getString("lastName")) %></h2>
    <div class="grid-two">
      <p><strong>Customer ID</strong><br><%= rs.getInt("customerId") %></p>
      <p><strong>Username</strong><br><%= escapeHtml(rs.getString("userid")) %></p>
      <p><strong>Email</strong><br><%= escapeHtml(rs.getString("email")) %></p>
      <p><strong>Phone</strong><br><%= escapeHtml(rs.getString("phonenum")) %></p>
      <p><strong>Address</strong><br><%= escapeHtml(rs.getString("address")) %></p>
      <p><strong>Location</strong><br><%= escapeHtml(rs.getString("city")) %>, <%= escapeHtml(rs.getString("state")) %> <%= escapeHtml(rs.getString("postalCode")) %>, <%= escapeHtml(rs.getString("country")) %></p>
    </div>
  </section>
  <p><a class="button secondary" href="editAccount.jsp">Edit address or password</a></p>
<%
            } else {
%>
  <p class="error">Customer account not found.</p>
<%
            }
        }
    } catch (SQLException e) {
%>
  <p class="error">Unable to load customer information.</p>
<%
    }
%>
  </div>
</main>
</body>
</html>
