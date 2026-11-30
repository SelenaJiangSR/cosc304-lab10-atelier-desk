<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.ArrayList,java.util.HashMap,java.util.Locale,java.util.Map" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="passwordUtil.jsp" %>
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
  <title>Order · Atelier Desk</title>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">CHECKOUT</div>
  <h1>Order processing</h1>
<%
    String custIdText = request.getParameter("customerId");
    String customerPassword = request.getParameter("customerPassword");
    String shipAddress = request.getParameter("shipAddress"), shipCity = request.getParameter("shipCity");
    String shipState = request.getParameter("shipState"), shipPostal = request.getParameter("shipPostal");
    String shipCountry = request.getParameter("shipCountry"), paymentType = request.getParameter("paymentType");
    String paymentLast4 = request.getParameter("paymentLast4");
    @SuppressWarnings("unchecked")
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");
    int customerId = -1;
    try {
        customerId = Integer.parseInt(custIdText == null ? "" : custIdText.trim());
    } catch (NumberFormatException e) {
        // Keep -1 so the page displays a useful validation message.
    }

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendError(405);
        return;
    } else if (customerId <= 0) {
        out.println("<p class=\"error\">Enter a valid numeric customer ID.</p>");
    } else if (customerPassword == null || customerPassword.isEmpty()) {
        out.println("<p class=\"error\">Enter your customer password.</p>");
    } else if (productList == null || productList.isEmpty()) {
        out.println("<p class=\"notice\">Your shopping cart is empty.</p>");
    } else if (shipAddress == null || shipAddress.isBlank() || shipAddress.length() > 50 ||
               shipCity == null || shipCity.isBlank() || shipCity.length() > 40 ||
               shipState == null || shipState.isBlank() || shipState.length() > 20 ||
               shipPostal == null || shipPostal.isBlank() || shipPostal.length() > 20 ||
               shipCountry == null || shipCountry.isBlank() || shipCountry.length() > 40 ||
               paymentLast4 == null || !paymentLast4.matches("[0-9]{4}") ||
               !("Visa".equals(paymentType) || "Mastercard".equals(paymentType) || "Debit".equals(paymentType))) {
        out.println("<p class=\"error\">Enter a complete address and valid payment details.</p>");
    } else {
        NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
        String customerSql = "SELECT password FROM customer WHERE customerId = ?";
        String orderSql = "INSERT INTO ordersummary (customerId, orderDate, totalAmount, shiptoAddress, shiptoCity, shiptoState, shiptoPostalCode, shiptoCountry) " +
                          "VALUES (?, GETDATE(), ?, ?, ?, ?, ?, ?)";
        String paymentSql = "INSERT INTO paymentmethod(paymentType,paymentNumber,customerId) VALUES(?,?,?)";
        String productSql = "SELECT productName, productPrice FROM product WHERE productId = ?";
        String itemSql = "INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
        String totalSql = "UPDATE ordersummary SET totalAmount = ? WHERE orderId = ?";

        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement checkCustomer = con.prepareStatement(customerSql)) {
                    checkCustomer.setInt(1, customerId);
                    try (ResultSet customer = checkCustomer.executeQuery()) {
                        if (!customer.next() || !verifyPassword(customerPassword, customer.getString("password")))
                            throw new IllegalArgumentException("Customer ID or password is incorrect.");
                    }
                }

                try (PreparedStatement payment = con.prepareStatement(paymentSql)) {
                    payment.setString(1, paymentType);
                    payment.setString(2, "****" + paymentLast4);
                    payment.setInt(3, customerId);
                    payment.executeUpdate();
                }

                int orderId;
                try (PreparedStatement insertOrder =
                         con.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                    insertOrder.setInt(1, customerId);
                    insertOrder.setBigDecimal(2, BigDecimal.ZERO);
                    insertOrder.setString(3, shipAddress.trim());
                    insertOrder.setString(4, shipCity.trim());
                    insertOrder.setString(5, shipState.trim());
                    insertOrder.setString(6, shipPostal.trim());
                    insertOrder.setString(7, shipCountry.trim());
                    insertOrder.executeUpdate();
                    try (ResultSet keys = insertOrder.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("No generated order ID.");
                        orderId = keys.getInt(1);
                    }
                }

                BigDecimal total = BigDecimal.ZERO;
                ArrayList<Object[]> orderedItems = new ArrayList<>();
                try (PreparedStatement findProduct = con.prepareStatement(productSql);
                     PreparedStatement insertItem = con.prepareStatement(itemSql)) {
                    for (Map.Entry<String, ArrayList<Object>> entry : productList.entrySet()) {
                        ArrayList<Object> cartItem = entry.getValue();
                        if (cartItem == null || cartItem.size() < 4)
                            throw new IllegalArgumentException("Shopping cart contains an invalid item.");

                        int productId;
                        int quantity;
                        try {
                            productId = Integer.parseInt(entry.getKey());
                            quantity = Integer.parseInt(cartItem.get(3).toString());
                        } catch (NumberFormatException e) {
                            throw new IllegalArgumentException("Shopping cart contains an invalid item.");
                        }
                        if (productId <= 0 || quantity <= 0)
                            throw new IllegalArgumentException("Shopping cart contains an invalid item.");

                        findProduct.setInt(1, productId);
                        String productName;
                        BigDecimal price;
                        try (ResultSet product = findProduct.executeQuery()) {
                            if (!product.next())
                                throw new IllegalArgumentException("A product in your cart no longer exists.");
                            productName = product.getString("productName");
                            price = product.getBigDecimal("productPrice");
                        }

                        insertItem.setInt(1, orderId);
                        insertItem.setInt(2, productId);
                        insertItem.setInt(3, quantity);
                        insertItem.setBigDecimal(4, price);
                        insertItem.executeUpdate();
                        BigDecimal subtotal = price.multiply(BigDecimal.valueOf(quantity));
                        total = total.add(subtotal);
                        orderedItems.add(new Object[] {productId, productName, quantity, price, subtotal});
                    }
                }

                try (PreparedStatement updateTotal = con.prepareStatement(totalSql)) {
                    updateTotal.setBigDecimal(1, total);
                    updateTotal.setInt(2, orderId);
                    updateTotal.executeUpdate();
                }
                con.commit();
                session.removeAttribute("productList");

                out.println("<section class=\"panel\"><h2>Order #" + orderId + " placed successfully</h2>");
                out.println("<p>Customer ID: " + customerId + "</p>");
                out.println("<div class=\"table-wrap\"><table><tr><th>ID</th><th>Product</th><th>Quantity</th>" +
                    "<th>Price</th><th>Subtotal</th></tr>");
                for (Object[] item : orderedItems) {
                    out.println("<tr><td>" + item[0] + "</td><td>" +
                        escapeHtml((String) item[1]) + "</td><td>" + item[2] +
                        "</td><td>" + currency.format(item[3]) + "</td><td>" +
                        currency.format(item[4]) + "</td></tr>");
                }
                out.println("</table></div><p><strong>Total: " + currency.format(total) + "</strong></p></section>");
            } catch (Exception e) {
                con.rollback();
                if (e instanceof IllegalArgumentException)
                    out.println("<p class=\"error\">" + escapeHtml(e.getMessage()) + "</p>");
                else
                    out.println("<p class=\"error\">Unable to place order. Please try again later.</p>");
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            out.println("<p class=\"error\">Unable to connect to the database. Please try again later.</p>");
        }
    }
%>
  </div>
</main>
</body>
</html>
