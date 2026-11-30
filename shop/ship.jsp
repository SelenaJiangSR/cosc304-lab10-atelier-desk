<%@ page import="java.sql.*,java.util.ArrayList" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="adminAuth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendError(405, "Use POST to ship an order");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Shipment · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">WAREHOUSE 1</div>
  <h1>Shipment processing</h1>
<%
    int orderId = -1;
    try {
        orderId = Integer.parseInt(request.getParameter("orderId"));
    } catch (NumberFormatException e) {
        // Keep invalid marker.
    }
    if (orderId <= 0) {
%>
  <p class="error">Enter a valid order ID.</p>
<%
    } else {
        String description = "Order #" + orderId + " shipped";
        ArrayList<int[]> items = new ArrayList<>();
        int shipmentId = -1;
        String error = null;
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement orderStmt = con.prepareStatement(
                         "SELECT orderId FROM ordersummary WHERE orderId = ?")) {
                    orderStmt.setInt(1, orderId);
                    try (ResultSet rs = orderStmt.executeQuery()) {
                        if (!rs.next()) throw new IllegalArgumentException("Order not found.");
                    }
                }
                try (PreparedStatement alreadyShipped = con.prepareStatement(
                         "SELECT shipmentId FROM shipment WHERE shipmentDesc = ?")) {
                    alreadyShipped.setString(1, description);
                    try (ResultSet rs = alreadyShipped.executeQuery()) {
                        if (rs.next()) throw new IllegalArgumentException("This order has already been shipped.");
                    }
                }
                try (PreparedStatement itemStmt = con.prepareStatement(
                         "SELECT productId, quantity FROM orderproduct WHERE orderId = ? ORDER BY productId")) {
                    itemStmt.setInt(1, orderId);
                    try (ResultSet rs = itemStmt.executeQuery()) {
                        while (rs.next()) items.add(new int[] {rs.getInt("productId"), rs.getInt("quantity")});
                    }
                }
                if (items.isEmpty()) throw new IllegalArgumentException("This order has no items to ship.");

                // Lock each inventory row until commit, then check every item before updating any stock.
                try (PreparedStatement stockStmt = con.prepareStatement(
                         "SELECT quantity FROM productinventory WITH (UPDLOCK, ROWLOCK) " +
                         "WHERE productId = ? AND warehouseId = 1")) {
                    for (int[] item : items) {
                        stockStmt.setInt(1, item[0]);
                        try (ResultSet rs = stockStmt.executeQuery()) {
                            int available = rs.next() ? rs.getInt("quantity") : 0;
                            if (available < item[1])
                                throw new IllegalArgumentException("Not enough inventory for product #" + item[0] +
                                    ": need " + item[1] + ", available " + available + ".");
                        }
                    }
                }
                try (PreparedStatement shipmentStmt = con.prepareStatement(
                         "INSERT INTO shipment (shipmentDate, shipmentDesc, warehouseId) " +
                         "VALUES (GETDATE(), ?, 1)", Statement.RETURN_GENERATED_KEYS)) {
                    shipmentStmt.setString(1, description);
                    shipmentStmt.executeUpdate();
                    try (ResultSet keys = shipmentStmt.getGeneratedKeys()) {
                        if (!keys.next()) throw new SQLException("No shipment ID returned.");
                        shipmentId = keys.getInt(1);
                    }
                }
                try (PreparedStatement updateStmt = con.prepareStatement(
                         "UPDATE productinventory SET quantity = quantity - ? " +
                         "WHERE productId = ? AND warehouseId = 1 AND quantity >= ?")) {
                    for (int[] item : items) {
                        updateStmt.setInt(1, item[1]);
                        updateStmt.setInt(2, item[0]);
                        updateStmt.setInt(3, item[1]);
                        if (updateStmt.executeUpdate() != 1)
                            throw new IllegalArgumentException("Inventory changed while processing. Shipment cancelled.");
                    }
                }
                con.commit();
            } catch (Exception e) {
                con.rollback();
                error = e instanceof IllegalArgumentException ? e.getMessage() :
                    "Unable to process this shipment. Please try again.";
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            error = "Unable to connect to the database. Please try again.";
        }
        if (error != null) {
%>
  <p class="error">Order #<%= orderId %>: <%= error %></p>
<%
        } else {
%>
  <section class="panel">
    <h2>Order #<%= orderId %> shipped</h2>
    <p>Shipment ID: <%= shipmentId %></p>
    <div class="table-wrap"><table>
      <thead><tr><th>Product ID</th><th>Quantity shipped</th></tr></thead><tbody>
      <% for (int[] item : items) { %>
      <tr><td><%= item[0] %></td><td><%= item[1] %></td></tr>
      <% } %>
    </tbody></table></div>
  </section>
<%
        }
    }
%>
  <a class="button secondary" href="index.jsp">Back to home</a>
  </div>
</main>
</body>
</html>
