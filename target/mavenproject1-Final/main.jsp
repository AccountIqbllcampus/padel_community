<%-- main.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String hal = request.getParameter("halaman");

    // Default page
    if (hal == null || hal.isEmpty()) {
        hal = "home";
    }

    // Security: remove any dangerous characters
    hal = hal.replaceAll("[^a-zA-Z0-9\\-]", "");

    // List of available pages
    java.util.Map<String, String> pageMap = new java.util.HashMap<>();
    pageMap.put("home", "home.jsp");
    pageMap.put("about", "about.jsp");
    pageMap.put("contact", "contact.jsp");
    pageMap.put("jenis", "jenis.jsp");
    pageMap.put("produk", "produk.jsp");
    pageMap.put("community", "community.jsp");
    pageMap.put("how-to-booking", "how-to-booking.jsp");
    pageMap.put("booking-process", "booking-process.jsp");
    pageMap.put("booking-management", "booking-management.jsp");
    pageMap.put("payment", "payment.jsp");
    pageMap.put("dashboard", "dashboard.jsp");
    pageMap.put("user-profile", "user-profile.jsp");

    String pageFile = pageMap.get(hal.toLowerCase());

    // If page not found, show home
    if (pageFile == null) {
        pageFile = "home.jsp";
    }
%>
<jsp:include page="<%= pageFile%>" />