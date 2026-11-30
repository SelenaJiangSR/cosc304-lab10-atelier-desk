<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%!
  private String h(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); }
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Welcome · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace welcome-workspace">
    <div class="workspace-top"><span>HOME <span aria-hidden="true">/</span> WELCOME</span></div>
    <section class="welcome-stage" aria-labelledby="welcome-title">
      <div class="welcome-main">
        <div class="welcome-copy">
          <div class="eyebrow">A SPACE TO SHOP</div>
          <h1 id="welcome-title">Welcome to<br><span>the store</span></h1>
          <p>Browse products, manage your cart, and revisit your orders in one place.</p>
        </div>
        <div class="welcome-search">
          <div class="search-heading">QUICK SEARCH <span aria-hidden="true">✦</span></div>
          <h2>Looking for something?</h2>
          <p>Search the catalog by product name.</p>
          <form action="listprod.jsp" method="get" class="welcome-search-form">
            <label for="homeProductName">Product name</label>
            <div class="welcome-search-control">
              <input id="homeProductName" type="text" name="productName" placeholder="Try Oak Desk Tray">
              <button type="submit">Search <span aria-hidden="true">→</span></button>
            </div>
          </form>
          <div class="search-foot">Explore the full catalog at any time.</div>
        </div>
      </div>
      <div class="welcome-categories">
        <div class="category-heading"><div><div class="eyebrow">EXPLORE</div><h2>Browse by category</h2></div><span>A few places to start</span></div>
        <div class="category-grid">
          <a href="listprod.jsp?categoryId=1" data-app-link><span>01</span><strong>Desk Accessories</strong><span aria-hidden="true">↗</span></a>
          <a href="listprod.jsp?categoryId=3" data-app-link><span>02</span><strong>Paper Goods</strong><span aria-hidden="true">↗</span></a>
          <a href="listprod.jsp?categoryId=4" data-app-link><span>03</span><strong>Storage</strong><span aria-hidden="true">↗</span></a>
          <a href="listprod.jsp?categoryId=7" data-app-link><span>04</span><strong>Art Supplies</strong><span aria-hidden="true">↗</span></a>
        </div>
      </div>
      <div class="welcome-bottom">
        <span>READY WHEN YOU ARE</span>
        <a class="button start-button" href="listprod.jsp" data-app-link>Start browsing <span aria-hidden="true">→</span></a>
      </div>
      <section class="home-section"><div class="home-section-head"><div><div class="eyebrow">POPULAR NOW</div><h2>Most purchased</h2></div></div>
      <div class="home-grid">
      <%
        try (Connection con = getConnection(); PreparedStatement popular = con.prepareStatement(
            "SELECT TOP 3 p.productId,p.productName,p.productImageURL,COALESCE(SUM(op.quantity),0) AS sold " +
            "FROM product p LEFT JOIN orderproduct op ON p.productId=op.productId " +
            "GROUP BY p.productId,p.productName,p.productImageURL ORDER BY sold DESC,p.productId")) {
          try (ResultSet rs = popular.executeQuery()) {
            while (rs.next()) {
      %>
        <a class="home-tile" href="product.jsp?id=<%= rs.getInt("productId") %>"><img class="home-product-image" src="<%= h(rs.getString("productImageURL")) %>" alt=""><h3><%= h(rs.getString("productName")) %></h3><p><%= rs.getInt("sold") %> purchased</p></a>
      <%    }
          }
        } catch (SQLException e) { %><p class="muted">Popular products are temporarily unavailable.</p><% } %>
      </div></section>
      <%
        Integer viewer = (Integer) session.getAttribute("authenticatedCustomerId");
        if (viewer != null) {
          try (Connection con = getConnection(); PreparedStatement recommendation = con.prepareStatement(
              "SELECT TOP 1 p.productId,p.productName,p.productImageURL FROM product p WHERE p.categoryId = " +
              "(SELECT TOP 1 p2.categoryId FROM ordersummary o JOIN orderproduct op ON o.orderId=op.orderId " +
              "JOIN product p2 ON op.productId=p2.productId WHERE o.customerId=? " +
              "GROUP BY p2.categoryId ORDER BY SUM(op.quantity) DESC) " +
              "AND NOT EXISTS (SELECT 1 FROM ordersummary o2 JOIN orderproduct op2 ON o2.orderId=op2.orderId " +
              "WHERE o2.customerId=? AND op2.productId=p.productId) ORDER BY p.productId")) {
            recommendation.setInt(1,viewer); recommendation.setInt(2,viewer);
            try (ResultSet rec = recommendation.executeQuery()) {
              if (rec.next()) {
      %>
      <section class="home-section"><div class="eyebrow">PICKED FOR YOU</div><h2>Based on your orders</h2>
        <a class="home-tile" href="product.jsp?id=<%= rec.getInt("productId") %>"><img class="home-product-image" src="<%= h(rec.getString("productImageURL")) %>" alt=""><h3><%= h(rec.getString("productName")) %></h3></a></section>
      <%      }
            }
          } catch (SQLException e) { /* Homepage remains usable when recommendations fail. */ }
        }
      %>
    </section>
    <footer class="page-footer">Atelier Desk</footer>
  </div>
</main>
</body>
</html>
