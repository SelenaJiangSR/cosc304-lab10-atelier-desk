<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Log in · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">CUSTOMER ACCOUNT</div>
  <h1>Log in</h1>
  <p class="lead">Use your customer username and password.</p>
  <% String message = (String) session.getAttribute("loginMessage");
     if (message != null) { %>
  <p class="error"><%= message %></p>
  <% session.removeAttribute("loginMessage"); } %>
  <section class="panel" style="max-width: 520px">
    <form class="stack" method="post" action="validateLogin.jsp">
      <div class="field">
        <label for="username">Username</label>
        <input id="username" name="username" type="text" maxlength="20" required>
      </div>
      <div class="field">
        <label for="password">Password</label>
        <input id="password" name="password" type="password" maxlength="30" required>
      </div>
      <div><button type="submit">Log in</button></div>
    </form>
  </section>
  <p>New customer? <a href="register.jsp">Create an account</a>.</p>
  </div>
</main>
</body>
</html>
