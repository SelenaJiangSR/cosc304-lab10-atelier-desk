<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="passwordUtil.jsp" %>
<%
  String error = null;
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    String first = request.getParameter("firstName"), last = request.getParameter("lastName");
    String email = request.getParameter("email"), user = request.getParameter("username"), pass = request.getParameter("password");
    if (first == null || first.isBlank() || first.length() > 40 || last == null || last.isBlank() || last.length() > 40 ||
        email == null || email.length() > 50 || !email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$") ||
        user == null || !user.matches("[A-Za-z0-9_]{3,20}") || pass == null || pass.length() < 8 || pass.length() > 100) {
      error = "Check your name, email, username and password. Passwords need at least 8 characters.";
    } else {
      try (Connection con = getConnection(); PreparedStatement insert = con.prepareStatement(
          "INSERT INTO customer(firstName,lastName,email,userid,password) VALUES(?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
        insert.setString(1,first.trim()); insert.setString(2,last.trim()); insert.setString(3,email.trim());
        insert.setString(4,user.trim()); insert.setString(5,hashPassword(pass));
        insert.executeUpdate();
        try (ResultSet keys = insert.getGeneratedKeys()) {
          if (!keys.next()) throw new SQLException("Missing customer ID");
          session.setAttribute("authenticatedUser", user.trim());
          session.setAttribute("authenticatedCustomerId", keys.getInt(1));
          session.setAttribute("isAdmin", false);
        }
        response.sendRedirect(request.getContextPath() + "/customer.jsp"); return;
      } catch (SQLException e) { error = "Username already exists or account could not be created."; }
      catch (Exception e) { error = "Account could not be created."; }
    }
  }
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Create account · Atelier Desk</title><link rel="stylesheet" href="style.css?v=atelier-logo-1"><script src="app.js" defer></script></head>
<body><main class="shell app-shell"><%@ include file="header.jsp" %><div class="workspace"><div class="eyebrow">CUSTOMER ACCOUNT</div><h1>Create account</h1>
<% if (error != null) { %><p class="error"><%= error %></p><% } %>
<section class="panel"><form method="post" action="register.jsp" class="stack"><div class="grid-two">
<label>First name<input type="text" name="firstName" maxlength="40" required></label><label>Last name<input type="text" name="lastName" maxlength="40" required></label>
<label>Email<input type="email" name="email" maxlength="50" required></label><label>Username<input type="text" name="username" pattern="[A-Za-z0-9_]{3,20}" maxlength="20" required></label>
</div><label>Password<input type="password" name="password" minlength="8" required></label><div><button type="submit">Create account</button></div></form></section>
</div></main></body></html>
