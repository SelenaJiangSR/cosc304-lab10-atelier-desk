<%
    if (session.getAttribute("authenticatedUser") == null ||
        session.getAttribute("authenticatedCustomerId") == null) {
        session.setAttribute("loginMessage", "Please log in to view that page.");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
