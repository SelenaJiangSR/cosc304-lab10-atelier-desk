<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="passwordUtil.jsp" %>
<%!
  private String h(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); }
%>
<%
  int customerId = (Integer) session.getAttribute("authenticatedCustomerId");
  String message = null;
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    String address = request.getParameter("address"), city = request.getParameter("city"), state = request.getParameter("state");
    String postal = request.getParameter("postalCode"), country = request.getParameter("country"), password = request.getParameter("password");
    if (address == null || address.length() > 50 || city == null || city.length() > 40 || state == null || state.length() > 20 ||
        postal == null || postal.length() > 20 || country == null || country.length() > 40 ||
        (password != null && !password.isBlank() && (password.length() < 8 || password.length() > 100))) {
      message = "Check the address and password lengths.";
    } else {
      try (Connection con = getConnection(); PreparedStatement update = con.prepareStatement(
          "UPDATE customer SET address=?,city=?,state=?,postalCode=?,country=?,password=COALESCE(?,password) WHERE customerId=?")) {
        update.setString(1,address.trim()); update.setString(2,city.trim()); update.setString(3,state.trim());
        update.setString(4,postal.trim()); update.setString(5,country.trim());
        update.setString(6,password == null || password.isBlank() ? null : hashPassword(password));
        update.setInt(7,customerId);
        update.executeUpdate(); message = "Account updated.";
      } catch (Exception e) { message = "Unable to update account."; }
    }
  }
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Edit account · Atelier Desk</title><link rel="stylesheet" href="style.css?v=atelier-logo-1"><script src="app.js" defer></script></head>
<body><main class="shell app-shell"><%@ include file="header.jsp" %><div class="workspace"><div class="eyebrow">CUSTOMER ACCOUNT</div><h1>Edit your details</h1>
<% if (message != null) { %><p class="notice"><%= h(message) %></p><% } %>
<%
  try (Connection con = getConnection(); PreparedStatement stmt = con.prepareStatement(
      "SELECT address,city,state,postalCode,country FROM customer WHERE customerId=?")) {
    stmt.setInt(1,customerId);
    try (ResultSet rs = stmt.executeQuery()) {
      if (rs.next()) {
%>
<section class="panel"><form method="post" action="editAccount.jsp" class="stack"><div class="grid-two">
<label>Address<input type="text" name="address" maxlength="50" value="<%= h(rs.getString("address")) %>"></label>
<label>City<input type="text" name="city" maxlength="40" value="<%= h(rs.getString("city")) %>"></label>
<label>State or province<input type="text" name="state" maxlength="20" value="<%= h(rs.getString("state")) %>"></label>
<label>Postal code<input type="text" name="postalCode" maxlength="20" value="<%= h(rs.getString("postalCode")) %>"></label>
<label>Country<input type="text" name="country" maxlength="40" value="<%= h(rs.getString("country")) %>"></label>
</div><label>New password (leave blank to keep the current one)<input type="password" name="password" minlength="8"></label>
<div class="actions"><button type="submit">Save account</button><a class="button secondary" href="customer.jsp">Back</a></div></form></section>
<%    }
    }
  } catch (SQLException e) { %><p class="error">Unable to load account.</p><% } %>
</div></main></body></html>
