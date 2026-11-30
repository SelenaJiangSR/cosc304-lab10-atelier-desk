<%
    session.removeAttribute("authenticatedUser");
    session.removeAttribute("authenticatedCustomerId");
    response.sendRedirect("index.jsp");
%>
