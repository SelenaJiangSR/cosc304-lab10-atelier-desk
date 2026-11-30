<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="adminAuth.jsp" %>
<%@ include file="jdbc.jsp" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Admin · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">SALES REPORT</div>
  <h1>Administrator page</h1>
  <p class="lead">Total sales for each order date.</p>
  <div class="actions"><a class="button secondary" href="listorder.jsp">Orders and shipping</a><a class="button secondary" href="inventory.jsp">Inventory</a><a class="button secondary" href="adminProducts.jsp">Manage products</a><a class="button secondary" href="loaddata.jsp">Reset demo database</a></div>
  <section class="panel"><div class="table-wrap"><table>
    <thead><tr><th>Date</th><th class="money">Total sales</th><th>Sales trend</th></tr></thead><tbody>
<%
    String sql = "SELECT CAST(orderDate AS DATE) AS orderDay, SUM(totalAmount) AS dailyTotal, " +
                 "MAX(SUM(totalAmount)) OVER() AS maxTotal " +
                 "FROM ordersummary GROUP BY CAST(orderDate AS DATE) ORDER BY orderDay";
    NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
    try (Connection con = getConnection();
         PreparedStatement stmt = con.prepareStatement(sql);
         ResultSet rs = stmt.executeQuery()) {
        boolean found = false;
        while (rs.next()) {
            found = true;
            BigDecimal total = rs.getBigDecimal("dailyTotal");
%>
      <tr><td><%= rs.getDate("orderDay") %></td><td class="money"><%= currency.format(total) %></td>
      <td><div class="sales-track"><div class="sales-bar" style="width:<%= total.multiply(BigDecimal.valueOf(100)).divide(rs.getBigDecimal("maxTotal"), 0, java.math.RoundingMode.HALF_UP) %>%"></div></div></td></tr>
<%
        }
        if (!found) {
%>
      <tr><td colspan="3">No sales found.</td></tr>
<%
        }
    } catch (SQLException e) {
%>
      <tr><td colspan="3">Unable to load the sales report.</td></tr>
<%
    }
%>
    </tbody></table></div></section>
  </div>
</main>
</body>
</html>
