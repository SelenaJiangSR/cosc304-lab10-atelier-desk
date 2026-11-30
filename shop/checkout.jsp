<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Checkout · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">FINAL STEP</div>
  <h1>Checkout</h1>
  <p class="lead">Confirm your account, delivery address and payment method.</p>
  <section class="panel" style="max-width: 520px">
    <form method="post" action="order.jsp">
      <div class="field" style="margin-bottom: 18px">
        <label for="customerId">Customer ID</label>
        <input type="number" min="1" id="customerId" name="customerId" required>
      </div>
      <div class="field" style="margin-bottom: 22px">
        <label for="customerPassword">Password</label>
        <input type="password" id="customerPassword" name="customerPassword" required>
      </div>
      <div class="field"><label for="shipAddress">Street address</label><input id="shipAddress" name="shipAddress" type="text" maxlength="50" required></div>
      <div class="grid-two">
        <div class="field"><label for="shipCity">City</label><input id="shipCity" name="shipCity" type="text" maxlength="40" required></div>
        <div class="field"><label for="shipState">State / province</label><input id="shipState" name="shipState" type="text" maxlength="20" required></div>
        <div class="field"><label for="shipPostal">Postal code</label><input id="shipPostal" name="shipPostal" type="text" maxlength="20" required></div>
        <div class="field"><label for="shipCountry">Country</label><input id="shipCountry" name="shipCountry" type="text" maxlength="40" required></div>
        <div class="field"><label for="paymentType">Payment method</label><select id="paymentType" name="paymentType"><option value="Visa">Visa</option><option value="Mastercard">Mastercard</option><option value="Debit">Debit</option></select></div>
        <div class="field"><label for="paymentLast4">Card last 4 digits (demo only)</label><input id="paymentLast4" name="paymentLast4" type="text" inputmode="numeric" pattern="[0-9]{4}" maxlength="4" required></div>
      </div>
      <p class="muted">This course demo stores only the last four digits. Do not enter a full card number.</p>
      <div class="actions">
        <button type="submit">Place order</button>
        <a class="button secondary" href="showcart.jsp">Back to cart</a>
      </div>
    </form>
  </section>
  </div>
</main>
</body>
</html>
