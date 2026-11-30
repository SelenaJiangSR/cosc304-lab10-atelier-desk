<%@ page trimDirectiveWhitespaces="true" import="java.sql.*,java.io.*" %><%@ include file="jdbc.jsp" %><%
    int productId = -1;
    try {
        productId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        response.sendError(400, "Invalid product ID");
        return;
    }
    if (productId <= 0) {
        response.sendError(400, "Invalid product ID");
        return;
    }
    String sql = "SELECT productImage FROM product WHERE productId = ?";
    try (Connection con = getConnection();
         PreparedStatement stmt = con.prepareStatement(sql)) {
        stmt.setInt(1, productId);
        try (ResultSet rs = stmt.executeQuery()) {
            if (!rs.next()) {
                response.sendError(404, "Product not found");
                return;
            }
            try (InputStream image = rs.getBinaryStream(1)) {
                if (image == null) {
                    response.sendError(404, "Product image not found");
                    return;
                }
                response.setContentType("image/jpeg");
                OutputStream output = response.getOutputStream();
                byte[] buffer = new byte[8192];
                int count;
                while ((count = image.read(buffer)) != -1)
                    output.write(buffer, 0, count);
                output.flush();
            }
        }
    } catch (SQLException e) {
        if (!response.isCommitted()) response.sendError(500, "Unable to load product image");
    }
%>
