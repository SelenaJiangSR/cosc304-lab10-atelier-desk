<%@ page import="java.util.HashMap,java.util.ArrayList" %>
<%
    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect(request.getContextPath() + "/showcart.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");
    if (productList != null) {
        String removeId = request.getParameter("removeId");
        boolean invalidQuantity = false;
        for (String id : new ArrayList<String>(productList.keySet())) {
            if (id.equals(removeId)) {
                productList.remove(id);
                continue;
            }
            String value = request.getParameter("qty_" + id);
            if (value == null) continue;
            try {
                int quantity = Integer.parseInt(value.trim());
                if (quantity == 0) productList.remove(id);
                else if (quantity > 0) productList.get(id).set(3, quantity);
                else invalidQuantity = true;
            } catch (NumberFormatException e) {
                invalidQuantity = true;
            }
        }
        if (productList.isEmpty()) session.removeAttribute("productList");
        else session.setAttribute("productList", productList);
        response.sendRedirect(request.getContextPath() + (invalidQuantity ? "/showcart.jsp?error=quantity" : "/showcart.jsp"));
    } else {
        response.sendRedirect(request.getContextPath() + "/showcart.jsp");
    }
%>
