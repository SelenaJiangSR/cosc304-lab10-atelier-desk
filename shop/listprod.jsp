<%@ page import="java.sql.*,java.net.URLEncoder,java.text.NumberFormat,java.util.Locale,java.util.ArrayList" %>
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
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Products · Atelier Desk</title>
  <link rel="stylesheet" href="style.css?v=lab9-smoke-glass">
  <script src="app.js?v=lab9-shell" defer></script>
</head>
<body>
<main class="shell app-shell">
  <%@ include file="header.jsp" %>
  <div class="workspace">
  <div class="eyebrow">PRODUCT CATALOG</div>
  <h1>Find something good.</h1>
  <p class="lead">Search by product name or browse a category.</p>
<%
    String name = request.getParameter("productName");
    if (name == null) name = "";
    name = name.trim();
    int categoryId = 0;
    try {
        categoryId = Integer.parseInt(request.getParameter("categoryId"));
    } catch (NumberFormatException e) {
        // Missing or invalid category means "All categories".
    }
    NumberFormat currency = NumberFormat.getCurrencyInstance(Locale.US);
    try (Connection con = getConnection()) {
        ArrayList<Object[]> categories = new ArrayList<>();
        try (PreparedStatement catStmt = con.prepareStatement(
                 "SELECT categoryId, categoryName FROM category ORDER BY categoryName");
             ResultSet cats = catStmt.executeQuery()) {
            while (cats.next())
                categories.add(new Object[] {cats.getInt("categoryId"), cats.getString("categoryName")});
        }
%>
  <section class="panel">
    <form class="filters" method="get" action="listprod.jsp">
      <div class="field">
        <label for="productName">Product name</label>
        <input id="productName" type="text" name="productName" value="<%= escapeHtml(name) %>" placeholder="Search products">
      </div>
      <div class="field">
        <label for="categoryId">Category</label>
        <select id="categoryId" name="categoryId">
          <option value="0">All categories</option>
<%
        for (Object[] category : categories) {
            int id = (Integer) category[0];
%>
          <option value="<%= id %>" <%= id == categoryId ? "selected" : "" %>><%= escapeHtml((String) category[1]) %></option>
<%
        }
%>
        </select>
      </div>
      <button type="submit">Search</button>
    </form>
  </section>
<%
        String sql = "SELECT p.productId, p.productName, p.productPrice, p.productImageURL, c.categoryName " +
                     "FROM product p LEFT JOIN category c ON p.categoryId = c.categoryId " +
                     "WHERE (? = '' OR p.productName LIKE ?) AND (? = 0 OR p.categoryId = ?) " +
                     "ORDER BY p.productId ASC";
        try (PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setString(2, "%" + name + "%");
            stmt.setInt(3, categoryId);
            stmt.setInt(4, categoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                boolean found = false;
%>
  <section class="panel">
    <div class="table-wrap">
      <table>
        <thead><tr><th>ID</th><th>Product</th><th>Category</th><th class="money">Price</th><th>Action</th></tr></thead>
        <tbody>
<%
                while (rs.next()) {
                    found = true;
                    int id = rs.getInt("productId");
                    String productName = rs.getString("productName");
                    java.math.BigDecimal price = rs.getBigDecimal("productPrice");
                    String categoryName = rs.getString("categoryName");
                    String link = "addcart.jsp?id=" + id + "&name=" +
                        URLEncoder.encode(productName, java.nio.charset.StandardCharsets.UTF_8) + "&price=" +
                        URLEncoder.encode(price.toPlainString(), java.nio.charset.StandardCharsets.UTF_8);
%>
          <tr>
            <td class="number"><%= id %></td>
            <td><div class="catalog-product"><% if (rs.getString("productImageURL") != null) { %><img src="<%= escapeHtml(rs.getString("productImageURL")) %>" alt="" loading="lazy"><% } %><strong><a href="product.jsp?id=<%= id %>"><%= escapeHtml(productName) %></a></strong></div></td>
            <td><span class="badge"><%= escapeHtml(categoryName) %></span></td>
            <td class="money"><%= currency.format(price) %></td>
            <td><a class="button secondary" href="<%= escapeHtml(link) %>">Add to cart</a></td>
          </tr>
<%
                }
                if (!found) {
%>
          <tr><td colspan="5">No products found. Try another search or category.</td></tr>
<%
                }
%>
        </tbody>
      </table>
    </div>
  </section>
<%
            }
        }
    } catch (SQLException e) {
%>
  <p class="error">Unable to load products. Please try again later.</p>
<%
    }
%>
  </div>
</main>
</body>
</html>
