<%@ page import="java.sql.*,java.math.BigDecimal" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="adminAuth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%!
  private String h(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); }
%>
<%
  String message = null;
  if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");
    try (Connection con = getConnection()) {
      if ("delete".equals(action)) {
        int id = Integer.parseInt(request.getParameter("productId"));
        con.setAutoCommit(false);
        try (PreparedStatement deleteStock = con.prepareStatement("DELETE FROM productinventory WHERE productId = ?");
             PreparedStatement delete = con.prepareStatement("DELETE FROM product WHERE productId = ?")) {
          deleteStock.setInt(1,id); deleteStock.executeUpdate();
          delete.setInt(1,id);
          message = delete.executeUpdate() == 1 ? "Product deleted." : "Product not found.";
          con.commit();
        } catch (SQLException e) {
          con.rollback();
          throw e;
        }
      } else if ("create".equals(action) || "update".equals(action)) {
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        String image = request.getParameter("image");
        BigDecimal price = new BigDecimal(request.getParameter("price"));
        int category = Integer.parseInt(request.getParameter("categoryId"));
        if (name == null || name.isBlank() || name.length() > 40 || description == null || description.length() > 1000 ||
            image == null || image.length() > 100 || (!image.isBlank() && !image.matches("img/[A-Za-z0-9_.-]+")) ||
            price.signum() <= 0 || price.scale() > 2 || category < 1) throw new IllegalArgumentException();
        String sql = "create".equals(action) ?
          "INSERT INTO product(productName,productPrice,productDesc,productImageURL,categoryId) VALUES(?,?,?,?,?)" :
          "UPDATE product SET productName=?,productPrice=?,productDesc=?,productImageURL=?,categoryId=? WHERE productId=?";
        if ("create".equals(action)) con.setAutoCommit(false);
        try (PreparedStatement save = con.prepareStatement(sql, "create".equals(action) ? Statement.RETURN_GENERATED_KEYS : Statement.NO_GENERATED_KEYS)) {
          save.setString(1,name.trim()); save.setBigDecimal(2,price); save.setString(3,description.trim());
          save.setString(4,image.isBlank() ? null : image.trim()); save.setInt(5,category);
          if ("update".equals(action)) save.setInt(6,Integer.parseInt(request.getParameter("productId")));
          int changed = save.executeUpdate();
          if (changed == 1 && "create".equals(action)) {
            try (ResultSet keys = save.getGeneratedKeys()) {
              if (keys.next()) {
                try (PreparedStatement stock = con.prepareStatement(
                    "INSERT INTO productinventory(productId,warehouseId,quantity,price) VALUES(?,1,0,?)")) {
                  stock.setInt(1,keys.getInt(1)); stock.setBigDecimal(2,price); stock.executeUpdate();
                }
              }
            }
          }
          message = changed == 1 ? "Product saved." : "Product not found.";
          if ("create".equals(action)) con.commit();
        } catch (SQLException e) {
          if ("create".equals(action)) con.rollback();
          throw e;
        }
      } else message = "Unknown action.";
    } catch (IllegalArgumentException e) { message = "Check product name, price, category and image path."; }
    catch (SQLException e) { message = "Unable to save product. Products referenced by orders cannot be deleted."; }
  }
%>
<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Manage products · Atelier Desk</title><link rel="stylesheet" href="style.css?v=atelier-logo-1"><script src="app.js" defer></script></head>
<body><main class="shell app-shell"><%@ include file="header.jsp" %><div class="workspace"><div class="eyebrow">ADMIN / CATALOG</div><h1>Manage products</h1>
<% if (message != null) { %><p class="notice"><%= h(message) %></p><% } %>
<section class="panel"><h2>Add product</h2><form method="post" class="stack" action="adminProducts.jsp">
<input type="hidden" name="action" value="create"><div class="grid-two">
<label>Name<input type="text" name="name" maxlength="40" required></label><label>Price<input type="number" name="price" min="0.01" step="0.01" required></label>
<label>Category ID<input type="number" name="categoryId" min="1" required></label><label>Image path (optional)<input type="text" name="image" placeholder="img/new-product.jpg"></label></div>
<label>Description<textarea name="description" maxlength="1000"></textarea></label><div><button type="submit">Add product</button></div></form></section>
<h2>Existing products</h2>
<%
  try (Connection con = getConnection(); PreparedStatement stmt = con.prepareStatement(
      "SELECT productId,productName,productPrice,productDesc,productImageURL,categoryId FROM product ORDER BY productId");
      ResultSet rs = stmt.executeQuery()) {
    while (rs.next()) {
%>
<section class="panel"><h3>#<%= rs.getInt("productId") %> · <%= h(rs.getString("productName")) %></h3>
<form method="post" action="adminProducts.jsp" class="stack"><input type="hidden" name="action" value="update"><input type="hidden" name="productId" value="<%= rs.getInt("productId") %>">
<div class="grid-two"><label>Name<input type="text" name="name" maxlength="40" value="<%= h(rs.getString("productName")) %>" required></label>
<label>Price<input type="number" name="price" min="0.01" step="0.01" value="<%= rs.getBigDecimal("productPrice") %>" required></label>
<label>Category ID<input type="number" name="categoryId" min="1" value="<%= rs.getInt("categoryId") %>" required></label>
<label>Image path<input type="text" name="image" value="<%= h(rs.getString("productImageURL")) %>"></label></div>
<label>Description<textarea name="description" maxlength="1000"><%= h(rs.getString("productDesc")) %></textarea></label><div><button type="submit">Save changes</button></div></form>
<form method="post" action="adminProducts.jsp" onsubmit="return confirm('Delete this product?')"><input type="hidden" name="action" value="delete"><input type="hidden" name="productId" value="<%= rs.getInt("productId") %>"><button class="danger" type="submit">Delete product</button></form>
</section>
<%  }
  } catch (SQLException e) { %><p class="error">Unable to load products.</p><% } %>
</div></main></body></html>
