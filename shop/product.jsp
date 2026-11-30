<%@ page import="java.sql.*,java.net.URLEncoder,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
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
  <title>Product · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">PRODUCT DETAIL</div>
<%
    int productId = -1;
    try {
        productId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        // Keep the invalid marker so the page displays a message.
    }
    if (productId <= 0) {
%>
  <p class="error">Enter a valid product ID.</p>
<%
    } else {
        String sql = "SELECT productId, productName, productPrice, productDesc, productImageURL, " +
                     "CASE WHEN productImage IS NULL THEN 0 ELSE 1 END AS hasImage " +
                     "FROM product WHERE productId = ?";
        try (Connection con = getConnection();
             PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    String name = rs.getString("productName");
                    java.math.BigDecimal price = rs.getBigDecimal("productPrice");
                    String imageUrl = rs.getString("productImageURL");
                    boolean hasImage = rs.getInt("hasImage") == 1;
                    NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
                    String addLink = "addcart.jsp?id=" + productId + "&name=" +
                        URLEncoder.encode(name, java.nio.charset.StandardCharsets.UTF_8) + "&price=" +
                        URLEncoder.encode(price.toPlainString(), java.nio.charset.StandardCharsets.UTF_8);
%>
  <h1><%= escapeHtml(name) %></h1>
  <section class="panel product-detail">
    <div>
      <p class="product-price"><%= currency.format(price) %></p>
      <p class="lead"><%= escapeHtml(rs.getString("productDesc")) %></p>
      <div class="actions">
        <a class="button" href="<%= escapeHtml(addLink) %>">Add to cart</a>
        <a class="button secondary" href="listprod.jsp">Continue shopping</a>
      </div>
    </div>
    <div class="product-images">
      <% if (!hasImage && imageUrl != null && !imageUrl.isEmpty()) { %>
      <img src="<%= escapeHtml(imageUrl) %>" alt="<%= escapeHtml(name) %>">
      <% } %>
      <% if (hasImage) { %>
      <img src="displayImage.jsp?id=<%= productId %>" alt="Database image of <%= escapeHtml(name) %>">
      <% } %>
      <% if ((imageUrl == null || imageUrl.isEmpty()) && !hasImage) { %>
      <p class="muted">No image is available for this product.</p>
      <% } %>
    </div>
  </section>
  <section class="panel"><h2>Available inventory</h2>
  <%
    try (PreparedStatement inventory = con.prepareStatement(
        "SELECT w.warehouseName, pi.quantity FROM productinventory pi " +
        "JOIN warehouse w ON w.warehouseId = pi.warehouseId WHERE pi.productId = ?")) {
      inventory.setInt(1, productId);
      try (ResultSet stocks = inventory.executeQuery()) {
        boolean foundStock = false;
        while (stocks.next()) { foundStock = true;
  %><p><%= escapeHtml(stocks.getString("warehouseName")) %>: <strong><%= stocks.getInt("quantity") %> in stock</strong></p><% }
        if (!foundStock) { %><p class="muted">Stock information unavailable.</p><% }
      }
    }
  %></section>
  <section class="panel">
    <h2>Customer reviews</h2>
    <% if ("saved".equals(request.getParameter("review"))) { %><p class="notice">Review saved.</p><% } %>
    <% if ("duplicate".equals(request.getParameter("review"))) { %><p class="error">You may review each purchased product once.</p><% } %>
    <%
      try (PreparedStatement reviews = con.prepareStatement(
               "SELECT r.reviewRating, r.reviewComment, r.reviewDate, c.userid " +
               "FROM review r JOIN customer c ON r.customerId = c.customerId " +
               "WHERE r.productId = ? ORDER BY r.reviewDate DESC")) {
        reviews.setInt(1, productId);
        try (ResultSet reviewRows = reviews.executeQuery()) {
          boolean anyReview = false;
          while (reviewRows.next()) {
            anyReview = true;
    %>
      <article class="review"><strong><%= escapeHtml(reviewRows.getString("userid")) %> · <%= reviewRows.getInt("reviewRating") %>/5</strong>
        <p><%= escapeHtml(reviewRows.getString("reviewComment")) %></p></article>
    <%    }
          if (!anyReview) { %><p class="muted">No reviews yet.</p><% }
        }
      }
      Integer viewerId = (Integer) session.getAttribute("authenticatedCustomerId");
      if (viewerId != null) {
        boolean canReview = false;
        try (PreparedStatement eligible = con.prepareStatement(
                 "SELECT 1 FROM ordersummary o JOIN orderproduct op ON o.orderId = op.orderId " +
                 "WHERE o.customerId = ? AND op.productId = ? AND NOT EXISTS " +
                 "(SELECT 1 FROM review r WHERE r.customerId = ? AND r.productId = ?)")) {
          eligible.setInt(1, viewerId); eligible.setInt(2, productId);
          eligible.setInt(3, viewerId); eligible.setInt(4, productId);
          try (ResultSet eligibleRow = eligible.executeQuery()) { canReview = eligibleRow.next(); }
        }
        if (canReview) {
    %>
    <h3>Write a review</h3>
    <form class="stack" method="post" action="saveReview.jsp">
      <input type="hidden" name="productId" value="<%= productId %>">
      <label>Rating <select name="rating" required><option value="5">5 — Excellent</option><option value="4">4 — Good</option><option value="3">3 — Okay</option><option value="2">2 — Poor</option><option value="1">1 — Bad</option></select></label>
      <label>Review <textarea name="comment" maxlength="1000" required></textarea></label>
      <div><button type="submit">Post review</button></div>
    </form>
    <%  }
      } %>
  </section>
<%
                } else {
%>
  <p class="error">Product not found.</p>
<%
                }
            }
        } catch (SQLException e) {
%>
  <p class="error">Unable to load this product.</p>
<%
        }
    }
%>
  </div>
</main>
</body>
</html>
