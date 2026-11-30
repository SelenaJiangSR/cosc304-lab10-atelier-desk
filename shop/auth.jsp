<%
    if (session.getAttribute("authenticatedUser") == null ||
        session.getAttribute("authenticatedCustomerId") == null) {
        session.setAttribute("loginMessage", "Please log in to view that page.");
        response.sendRedirect("login.jsp");
        return;
    }
%>
