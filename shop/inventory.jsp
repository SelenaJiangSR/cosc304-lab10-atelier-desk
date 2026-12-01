<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="adminAuth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%!
  private String h(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); }
%>
<%
  String message = null;
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    try {
      int productId = Integer.parseInt(request.getParameter("productId"));
      int warehouseId = Integer.parseInt(request.getParameter("warehouseId"));
      int quantity = Integer.parseInt(request.getParameter("quantity"));
      if (productId <= 0 || warehouseId <= 0 || quantity < 0) throw new NumberFormatException();
      try (Connection con = getConnection(); PreparedStatement update = con.prepareStatement(
          "UPDATE productinventory SET quantity = ? WHERE productId = ? AND warehouseId = ?")) {
        update.setInt(1, quantity); update.setInt(2, productId); update.setInt(3, warehouseId);
        message = update.executeUpdate() == 1 ? "Stock updated." : "Inventory row not found.";
      }
    } catch (NumberFormatException e) { message = "Enter a valid quantity of zero or more."; }
    catch (SQLException e) { message = "Unable to update inventory."; }
  }
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Inventory · Atelier Desk</title><link rel="stylesheet" href="style.css?v=atelier-logo-1"><script src="app.js" defer></script></head>
<body><main class="shell app-shell"><%@ include file="header.jsp" %><div class="workspace">
<div class="eyebrow">ADMIN / INVENTORY</div><h1>Warehouse stock</h1>
<% if (message != null) { %><p class="notice"><%= h(message) %></p><% } %>
<section class="panel"><div class="table-wrap"><table><thead><tr><th>Product</th><th>Warehouse</th><th>Quantity</th><th>Update</th></tr></thead><tbody>
<%
  try (Connection con = getConnection(); PreparedStatement stmt = con.prepareStatement(
      "SELECT p.productId,p.productName,w.warehouseId,w.warehouseName,pi.quantity " +
      "FROM productinventory pi JOIN product p ON p.productId=pi.productId " +
      "JOIN warehouse w ON w.warehouseId=pi.warehouseId ORDER BY p.productName,w.warehouseName");
      ResultSet rs = stmt.executeQuery()) {
    while (rs.next()) {
%>
<tr><td><%= h(rs.getString("productName")) %></td><td><%= h(rs.getString("warehouseName")) %></td>
<td><%= rs.getInt("quantity") %></td><td><form method="post" action="inventory.jsp" class="filters">
<input type="hidden" name="productId" value="<%= rs.getInt("productId") %>"><input type="hidden" name="warehouseId" value="<%= rs.getInt("warehouseId") %>">
<input class="qty" type="number" name="quantity" min="0" value="<%= rs.getInt("quantity") %>" required><button type="submit">Save</button></form></td></tr>
<%  }
  } catch (SQLException e) { %><tr><td colspan="4">Unable to load inventory.</td></tr><% } %>
</tbody></table></div></section></div></main></body></html>
