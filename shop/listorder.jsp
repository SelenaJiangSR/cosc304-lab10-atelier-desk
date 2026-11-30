<%@ page import="java.sql.*,java.text.NumberFormat,java.util.Locale,java.util.ArrayList" %>
<%@ include file="adminAuth.jsp" %>
<%@ include file="jdbc.jsp" %>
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
  <title>Orders · Atelier Desk</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">ORDER HISTORY</div>
  <h1>Order list</h1>
  <p class="lead">Review each order and its products.</p>
<%
    NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
    String ordersSql = "SELECT orderId, orderDate, customerId, totalAmount " +
                       "FROM ordersummary ORDER BY orderId";
    String itemsSql = "SELECT op.productId, p.productName, op.quantity, op.price " +
                      "FROM orderproduct op JOIN product p ON op.productId = p.productId " +
                      "WHERE op.orderId = ? ORDER BY op.productId";
    try (Connection con = getConnection();
         PreparedStatement ordersStmt = con.prepareStatement(ordersSql);
         PreparedStatement itemsStmt = con.prepareStatement(itemsSql)) {
        // Read order summaries first, so no ResultSet remains open during item queries.
        ArrayList<Object[]> summaries = new ArrayList<>();
        try (ResultSet orders = ordersStmt.executeQuery()) {
            while (orders.next()) {
                summaries.add(new Object[] {
                    orders.getInt("orderId"), orders.getTimestamp("orderDate"),
                    orders.getInt("customerId"), orders.getBigDecimal("totalAmount")
                });
            }
        }
        for (Object[] summary : summaries) {
            int orderId = (Integer) summary[0];
            out.println("<section class=\"panel order-card\"><h2>Order #" + orderId + "</h2>");
            out.println("<form method=\"post\" action=\"ship.jsp\"><input type=\"hidden\" name=\"orderId\" value=\"" + orderId + "\"><button type=\"submit\">Ship from main warehouse</button></form>");
            out.println("<div class=\"table-wrap\"><table><tr><th>Order ID</th><th>Date</th>" +
                "<th>Customer ID</th><th>Total</th></tr>");
            out.println("<tr><td>" + orderId + "</td><td>" +
                escapeHtml(String.valueOf(summary[1])) +
                "</td><td>" + summary[2] + "</td><td>" +
                currency.format(summary[3]) + "</td></tr></table></div>");

            itemsStmt.setInt(1, orderId);
            try (ResultSet items = itemsStmt.executeQuery()) {
                out.println("<div class=\"table-wrap\"><table><tr><th>Product ID</th><th>Product</th>" +
                    "<th>Quantity</th><th>Price</th><th>Subtotal</th></tr>");
                while (items.next()) {
                    int quantity = items.getInt("quantity");
                    java.math.BigDecimal price = items.getBigDecimal("price");
                    out.println("<tr><td>" + items.getInt("productId") + "</td><td>" +
                        escapeHtml(items.getString("productName")) + "</td><td>" +
                        quantity + "</td><td>" + currency.format(price) + "</td><td>" +
                        currency.format(price.multiply(java.math.BigDecimal.valueOf(quantity))) +
                        "</td></tr>");
                }
                out.println("</table></div>");
            }
            out.println("</section>");
        }
        if (summaries.isEmpty()) out.println("<p class=\"notice\">No orders found.</p>");
    } catch (SQLException e) {
        out.println("<p class=\"error\">Unable to load orders. Please try again later.</p>");
    }
%>
  </div>
</main>
</body>
</html>
