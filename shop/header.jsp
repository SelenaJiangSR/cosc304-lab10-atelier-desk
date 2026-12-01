<%
    String currentPage = request.getRequestURI();
    String section = currentPage.endsWith("listprod.jsp") || currentPage.endsWith("product.jsp") ? "shop" :
                     currentPage.endsWith("myorders.jsp") ? "orders" :
                     currentPage.endsWith("showcart.jsp") || currentPage.endsWith("checkout.jsp") ? "cart" :
                     currentPage.endsWith("customer.jsp") || currentPage.endsWith("login.jsp") ? "account" : "";
%>
<aside class="sidebar" aria-label="Store sidebar">
  <div class="sidebar-head">
    <a class="sidebar-brand" href="index.jsp" data-app-link aria-label="Atelier Desk home">
      <img src="img/atelier-desk-logo.png" alt="Atelier Desk" width="188" height="63">
      <small>Selena Jiang</small>
    </a>
  </div>
  <nav class="side-nav" aria-label="Main navigation">
    <span class="side-label">SHOPPING</span>
    <a href="listprod.jsp" data-app-link data-section="shop" class="<%= "shop".equals(section) ? "active" : "" %>" <%= "shop".equals(section) ? "aria-current=\"page\"" : "" %>>
      <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M4 8h16l-1 12H5L4 8Z"/><path d="M8 9V6a4 4 0 0 1 8 0v3"/></svg><span>Shop</span>
    </a>
    <% if (session.getAttribute("authenticatedCustomerId") != null) { %>
    <a href="myorders.jsp" data-app-link data-section="orders" class="<%= "orders".equals(section) ? "active" : "" %>" <%= "orders".equals(section) ? "aria-current=\"page\"" : "" %>>
      <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M5 3h14v18l-3-2-4 2-4-2-3 2V3Z"/><path d="M8 8h8M8 12h8"/></svg><span>My orders</span>
    </a>
    <% } %>
    <a href="showcart.jsp" data-app-link data-section="cart" class="<%= "cart".equals(section) ? "active" : "" %>" <%= "cart".equals(section) ? "aria-current=\"page\"" : "" %>>
      <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M3 4h2l2 11h12l2-8H6"/><circle cx="9" cy="20" r="1"/><circle cx="18" cy="20" r="1"/></svg><span>Cart</span>
    </a>
    <a href="customer.jsp" data-app-link data-section="account" class="<%= "account".equals(section) ? "active" : "" %>" <%= "account".equals(section) ? "aria-current=\"page\"" : "" %>>
      <svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg><span>My account</span>
    </a>
  </nav>
  <div class="sidebar-bottom">
    <span class="side-label">MORE</span>
    <% if (Boolean.TRUE.equals(session.getAttribute("isAdmin"))) { %>
    <a href="admin.jsp" data-app-link>Admin dashboard</a>
    <a href="listorder.jsp" data-app-link>All orders</a>
    <a href="inventory.jsp" data-app-link>Inventory</a>
    <a href="adminProducts.jsp" data-app-link>Products</a>
    <% } %>
    <% if (session.getAttribute("authenticatedUser") == null) { %>
    <a class="sidebar-session" href="login.jsp" data-app-link>Log in <span aria-hidden="true">&#8599;</span></a>
    <% } else { %>
    <span class="sidebar-session">Signed in: <%= session.getAttribute("authenticatedUser") %></span>
    <a href="logout.jsp">Log out <span aria-hidden="true">&#8599;</span></a>
    <% } %>
  </div>
</aside>
