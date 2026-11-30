<%@ page import="java.sql.*" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendError(405);
        return;
    }
    int productId, rating;
    try {
        productId = Integer.parseInt(request.getParameter("productId"));
        rating = Integer.parseInt(request.getParameter("rating"));
    } catch (Exception e) {
        response.sendError(400, "Invalid review");
        return;
    }
    String comment = request.getParameter("comment");
    if (productId < 1 || rating < 1 || rating > 5 || comment == null || comment.isBlank() || comment.length() > 1000) {
        response.sendError(400, "Invalid review");
        return;
    }
    int customerId = (Integer) session.getAttribute("authenticatedCustomerId");
    try (Connection con = getConnection()) {
        try (PreparedStatement eligible = con.prepareStatement(
                 "SELECT 1 FROM ordersummary o JOIN orderproduct op ON o.orderId = op.orderId " +
                 "WHERE o.customerId = ? AND op.productId = ?")) {
            eligible.setInt(1, customerId);
            eligible.setInt(2, productId);
            try (ResultSet rs = eligible.executeQuery()) {
                if (!rs.next()) {
                    response.sendError(403, "Purchase this item before reviewing it");
                    return;
                }
            }
        }
        try (PreparedStatement insert = con.prepareStatement(
                 "INSERT INTO review(reviewRating, reviewDate, customerId, productId, reviewComment) " +
                 "VALUES (?, GETDATE(), ?, ?, ?)")) {
            insert.setInt(1, rating);
            insert.setInt(2, customerId);
            insert.setInt(3, productId);
            insert.setString(4, comment.trim());
            insert.executeUpdate();
        }
        response.sendRedirect(request.getContextPath() + "/product.jsp?id=" + productId + "&review=saved");
    } catch (SQLException e) {
        response.sendRedirect(request.getContextPath() + "/product.jsp?id=" + productId + "&review=duplicate");
    }
%>
