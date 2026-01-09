<%-- 
    Document   : save-payment
    Created on : 8 Jan 2026, 09.14.27
    Author     : Lenovo
--%>

<%-- save-payment.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Get payment data
    String bookingId = request.getParameter("booking_id");
    String totalPaid = request.getParameter("total_paid");
    String paymentMethod = request.getParameter("payment_method");

    System.out.println("=== SAVE PAYMENT CALLED ===");
    System.out.println("Booking ID: " + bookingId);
    System.out.println("Total Paid: " + totalPaid);
    System.out.println("Method: " + paymentMethod);

    if (bookingId != null && !bookingId.isEmpty()) {
        // Save to session
        session.setAttribute("payment_" + bookingId + "_status", "PAID");
        session.setAttribute("payment_" + bookingId + "_date", new java.util.Date());
        session.setAttribute("payment_" + bookingId + "_method", paymentMethod);
        session.setAttribute("payment_" + bookingId + "_amount", totalPaid);

        // Add to user's paid bookings list
        java.util.List<String> paidBookings = (java.util.List<String>) session.getAttribute("paid_bookings");
        if (paidBookings == null) {
            paidBookings = new java.util.ArrayList<>();
        }
        if (!paidBookings.contains(bookingId)) {
            paidBookings.add(bookingId);
        }
        session.setAttribute("paid_bookings", paidBookings);

        // Redirect to booking-management with success message
        response.sendRedirect("index.jsp?halaman=booking-management&payment=success&booking_id=" + bookingId);
    } else {
        response.sendRedirect("index.jsp?halaman=payment&error=invalid_data");
    }
%>