<%-- 
    Document   : admin-logout
    Created on : 9 Jan 2026, 22.56.21
    Author     : Lenovo
--%>

<%-- 
    Document   : admin-logout
    Created on : Jan 2026
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Clear all admin-related sessions
    session.removeAttribute("adminLoggedIn");
    session.removeAttribute("adminUsername");
    session.removeAttribute("adminRole");
    session.removeAttribute("loginTime");

    // Also clear old system admin sessions if they exist
    if ("admin".equals(session.getAttribute("userRole"))) {
        session.removeAttribute("userId");
        session.removeAttribute("userName");
        session.removeAttribute("userRole");
    }

    // Redirect to login page
    response.sendRedirect("admin-login.jsp?logout=success");
%>