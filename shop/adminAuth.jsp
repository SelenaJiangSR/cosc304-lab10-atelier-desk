<%@ include file="auth.jsp" %>
<%
    if (!Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
        response.sendError(403, "Administrator access required");
        return;
    }
%>
