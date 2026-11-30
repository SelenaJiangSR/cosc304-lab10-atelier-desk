<%@ page import="java.util.HashMap,java.util.ArrayList,java.util.Map,java.util.Locale,java.util.List,java.math.BigDecimal,java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
  <title>Shopping Cart · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">YOUR SELECTION</div>
  <h1>Shopping cart</h1>
  <p class="lead">Change a quantity or remove an item before checkout.</p>
<%
    @SuppressWarnings("unchecked")
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");
    NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
    if ("quantity".equals(request.getParameter("error"))) {
%>
  <p class="error">Enter a quantity of zero or more.</p>
<%
    }
    if (productList == null || productList.isEmpty()) {
%>
  <section class="panel">
    <h2>Your cart is empty</h2>
    <p class="muted">Find something you like in the product catalog.</p>
    <a class="button" href="listprod.jsp">Browse products</a>
  </section>
<%
    } else {
        BigDecimal total = BigDecimal.ZERO;
        List<Map.Entry<String, ArrayList<Object>>> items = new ArrayList<>(productList.entrySet());
        items.sort((a, b) -> a.getKey().compareTo(b.getKey()));
%>
  <section class="panel">
    <form method="post" action="updatecart.jsp">
      <div class="table-wrap">
        <table>
          <thead><tr><th>ID</th><th>Product</th><th>Quantity</th><th class="money">Price</th><th class="money">Subtotal</th><th>Remove</th></tr></thead>
          <tbody>
<%
        for (Map.Entry<String, ArrayList<Object>> entry : items) {
            String id = entry.getKey();
            ArrayList<Object> product = entry.getValue();
            String productName = String.valueOf(product.get(1));
            BigDecimal price = new BigDecimal(product.get(2).toString());
            int quantity = Integer.parseInt(product.get(3).toString());
            BigDecimal subtotal = price.multiply(BigDecimal.valueOf(quantity));
            total = total.add(subtotal);
%>
            <tr>
              <td class="number"><%= escapeHtml(id) %></td>
              <td><%= escapeHtml(productName) %></td>
              <td><input class="qty" aria-label="Quantity for <%= escapeHtml(productName) %>" type="number" min="0" name="qty_<%= escapeHtml(id) %>" value="<%= quantity %>"></td>
              <td class="money"><%= currency.format(price) %></td>
              <td class="money"><%= currency.format(subtotal) %></td>
              <td><button class="danger" type="submit" name="removeId" value="<%= escapeHtml(id) %>">Remove</button></td>
            </tr>
<%
        }
%>
            <tr class="total-row"><td colspan="4">Order total</td><td class="money"><%= currency.format(total) %></td><td></td></tr>
          </tbody>
        </table>
      </div>
      <p class="muted">Set a quantity to 0 and update to remove that item.</p>
      <div class="actions">
        <button type="submit">Update quantities</button>
        <a class="button secondary" href="listprod.jsp">Continue shopping</a>
        <a class="button" href="checkout.jsp">Checkout</a>
      </div>
    </form>
  </section>
<%
    }
%>
  </div>
</main>
</body>
</html>
