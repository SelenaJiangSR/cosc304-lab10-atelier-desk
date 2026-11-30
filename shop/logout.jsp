<%
    session.removeAttribute("authenticatedUser");
    session.removeAttribute("authenticatedCustomerId");
    response.sendRedirect(request.getContextPath() + "/index.jsp");
%>
