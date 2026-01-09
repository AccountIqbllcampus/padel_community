<%-- 
    Document   : payment-success
    Created on : 7 Jan 2026, 01.43.02
    Author     : Lenovo
--%>

<%@ page import="java.sql.*" %>
<%
    String bookingId = request.getParameter("order_id");
    // Query database untuk ambil data booking berdasarkan bookingId
    // Tampilkan detail booking
%>
<h2>? Pembayaran Berhasil!</h2>
<p>Booking ID: <strong><%= bookingId%></strong></p>
<p>Status: LUNAS</p>
<a href="index.jsp">Kembali ke Beranda</a>