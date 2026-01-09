<%-- 
    Document   : admin-manage-booking
    Created on : 10 Jan 2026, 01.02.53
    Author     : Lenovo
--%>

<%-- admin-manage-booking.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.sql.*, java.text.SimpleDateFormat" %>

<%
    // Cek admin authentication
    Boolean isAdminLoggedIn = (Boolean) session.getAttribute("adminLoggedIn");
    if (isAdminLoggedIn == null || !isAdminLoggedIn) {
        response.sendRedirect("admin-login.jsp");
        return;
    }

    String adminUsername = (String) session.getAttribute("adminUsername");

    // Database connection
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;

    // List untuk semua bookings
    List<Map<String, String>> allBookings = new ArrayList<>();
    List<Map<String, String>> usersList = new ArrayList<>();

    // Handle form submission untuk tambah booking
    String action = request.getParameter("action");
    String message = "";
    String messageType = "";

    // ==================== CREATE ====================
    if ("add_booking".equals(action)) {
        try {
            // Get form data
            String userId = request.getParameter("user_id");
            String courtNumber = request.getParameter("court_number");
            String bookingDate = request.getParameter("booking_date");
            String startTime = request.getParameter("start_time");
            String duration = request.getParameter("duration");
            String totalPrice = request.getParameter("total_price");
            String paymentMethod = request.getParameter("payment_method");
            String notes = request.getParameter("notes");
            String status = request.getParameter("status");

            // Validasi
            if (userId == null || courtNumber == null || bookingDate == null
                    || startTime == null || duration == null || totalPrice == null) {
                message = "Semua field wajib diisi!";
                messageType = "danger";
            } else {
                // Database config
                String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
                String dbUser = "root";
                String dbPass = "";

                Class.forName("com.mysql.jdbc.Driver");
                conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

                // Generate booking code
                String bookingCode = "ADM" + (System.currentTimeMillis() % 10000);

                // Insert booking
                String sql = "INSERT INTO bookings (booking_code, user_id, court_number, booking_date, "
                        + "start_time, duration_hours, total_price, payment_method, notes, status, created_by) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

                PreparedStatement pstmt = conn.prepareStatement(sql);
                pstmt.setString(1, bookingCode);
                pstmt.setString(2, userId);
                pstmt.setString(3, courtNumber);
                pstmt.setString(4, bookingDate + " " + startTime);
                pstmt.setString(5, startTime);
                pstmt.setString(6, duration);
                pstmt.setString(7, totalPrice);
                pstmt.setString(8, paymentMethod);
                pstmt.setString(9, notes);
                pstmt.setString(10, status);
                pstmt.setString(11, adminUsername);

                int rows = pstmt.executeUpdate();

                if (rows > 0) {
                    message = "✅ Booking berhasil ditambahkan! Kode: " + bookingCode;
                    messageType = "success";
                } else {
                    message = "❌ Gagal menambahkan booking";
                    messageType = "danger";
                }

                pstmt.close();
            }
        } catch (Exception e) {
            e.printStackTrace();
            message = "❌ Error: " + e.getMessage();
            messageType = "danger";
        }
    }

    // ==================== UPDATE STATUS ====================
    if ("update_status".equals(action)) {
        String bookingId = request.getParameter("booking_id");
        String status = request.getParameter("status");

        try {
            String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
            String dbUser = "root";
            String dbPass = "";

            Class.forName("com.mysql.jdbc.Driver");
            conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

            String sql = "UPDATE bookings SET status = ?, updated_at = NOW() WHERE id = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, status);
            pstmt.setString(2, bookingId);

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                message = "✅ Status booking berhasil diupdate!";
                messageType = "success";
            }

            pstmt.close();
        } catch (Exception e) {
            e.printStackTrace();
            message = "❌ Error: " + e.getMessage();
            messageType = "danger";
        }
    }

    // ==================== DELETE ====================
    if ("delete_booking".equals(action)) {
        String bookingId = request.getParameter("booking_id");

        try {
            String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
            String dbUser = "root";
            String dbPass = "";

            Class.forName("com.mysql.jdbc.Driver");
            conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

            String sql = "DELETE FROM bookings WHERE id = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, bookingId);

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                message = "🗑️ Booking berhasil dihapus!";
                messageType = "success";
            } else {
                message = "❌ Booking tidak ditemukan";
                messageType = "warning";
            }

            pstmt.close();
        } catch (Exception e) {
            e.printStackTrace();
            message = "❌ Error: " + e.getMessage();
            messageType = "danger";
        }
    }

    // ==================== EDIT ====================
    if ("edit_booking".equals(action)) {
        String bookingId = request.getParameter("booking_id");
        String courtNumber = request.getParameter("court_number");
        String bookingDate = request.getParameter("booking_date");
        String startTime = request.getParameter("start_time");
        String duration = request.getParameter("duration");
        String totalPrice = request.getParameter("total_price");
        String paymentMethod = request.getParameter("payment_method");
        String notes = request.getParameter("notes");
        String status = request.getParameter("status");

        try {
            String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
            String dbUser = "root";
            String dbPass = "";

            Class.forName("com.mysql.jdbc.Driver");
            conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

            String sql = "UPDATE bookings SET court_number = ?, booking_date = ?, "
                    + "start_time = ?, duration_hours = ?, total_price = ?, "
                    + "payment_method = ?, notes = ?, status = ?, updated_at = NOW() "
                    + "WHERE id = ?";

            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, courtNumber);
            pstmt.setString(2, bookingDate + " " + startTime);
            pstmt.setString(3, startTime);
            pstmt.setString(4, duration);
            pstmt.setString(5, totalPrice);
            pstmt.setString(6, paymentMethod);
            pstmt.setString(7, notes);
            pstmt.setString(8, status);
            pstmt.setString(9, bookingId);

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                message = "✏️ Booking berhasil diedit!";
                messageType = "success";
            } else {
                message = "❌ Gagal mengedit booking";
                messageType = "danger";
            }

            pstmt.close();
        } catch (Exception e) {
            e.printStackTrace();
            message = "❌ Error: " + e.getMessage();
            messageType = "danger";
        }
    }

    // Load data
    try {
        String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
        String dbUser = "root";
        String dbPass = "";

        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

        // Load all bookings
        stmt = conn.createStatement();
        String sql = "SELECT b.*, u.username, u.email, u.phone FROM bookings b "
                + "LEFT JOIN users u ON b.user_id = u.id "
                + "ORDER BY b.booking_date DESC";
        rs = stmt.executeQuery(sql);

        SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy HH:mm");
        SimpleDateFormat dateOnly = new SimpleDateFormat("yyyy-MM-dd");

        while (rs.next()) {
            Map<String, String> booking = new HashMap<>();
            booking.put("id", rs.getString("id"));
            booking.put("booking_code", rs.getString("booking_code"));
            booking.put("court_number", rs.getString("court_number"));
            booking.put("booking_date", sdf.format(rs.getTimestamp("booking_date")));
            booking.put("start_time", rs.getString("start_time"));
            booking.put("duration", rs.getString("duration_hours") + " jam");
            booking.put("total_price", String.format("Rp %,.0f", rs.getDouble("total_price")));
            booking.put("status", rs.getString("status"));
            booking.put("payment_method", rs.getString("payment_method"));
            booking.put("notes", rs.getString("notes") != null ? rs.getString("notes") : "");
            booking.put("username", rs.getString("username"));
            booking.put("email", rs.getString("email"));
            booking.put("phone", rs.getString("phone"));
            booking.put("created_by", rs.getString("created_by"));

            allBookings.add(booking);
        }
        rs.close();
        stmt.close();

        // Load users untuk dropdown
        stmt = conn.createStatement();
        sql = "SELECT id, username, email, phone FROM users WHERE role = 'member' ORDER BY username";
        rs = stmt.executeQuery(sql);

        while (rs.next()) {
            Map<String, String> user = new HashMap<>();
            user.put("id", rs.getString("id"));
            user.put("username", rs.getString("username"));
            user.put("email", rs.getString("email"));
            user.put("phone", rs.getString("phone"));

            usersList.add(user);
        }

    } catch (Exception e) {
        e.printStackTrace();
        // Demo data jika database error
        if (allBookings.isEmpty()) {
            for (int i = 1; i <= 10; i++) {
                Map<String, String> booking = new HashMap<>();
                booking.put("id", String.valueOf(i));
                booking.put("booking_code", "BK" + String.format("%04d", i));
                booking.put("court_number", "Court " + (i % 5 + 1));
                booking.put("booking_date", new SimpleDateFormat("dd-MM-yyyy HH:mm").format(new java.util.Date()));
                booking.put("duration", (i % 3 + 1) + " jam");
                booking.put("total_price", String.format("Rp %,.0f", (i * 150000.0)));
                booking.put("status", i % 3 == 0 ? "pending" : (i % 3 == 1 ? "confirmed" : "cancelled"));
                booking.put("payment_method", i % 2 == 0 ? "Transfer Bank" : "QRIS");
                booking.put("notes", "Catatan untuk booking " + i);
                booking.put("username", "User " + i);
                booking.put("email", "user" + i + "@example.com");
                booking.put("phone", "0812345678" + i);
                booking.put("created_by", "admin");

                allBookings.add(booking);
            }
        }

        if (usersList.isEmpty()) {
            for (int i = 1; i <= 5; i++) {
                Map<String, String> user = new HashMap<>();
                user.put("id", String.valueOf(i));
                user.put("username", "member" + i);
                user.put("email", "member" + i + "@example.com");
                user.put("phone", "0812345678" + i);

                usersList.add(user);
            }
        }
    } finally {
        try {
            if (rs != null) {
                rs.close();
            }
        } catch (Exception e) {
        }
        try {
            if (stmt != null) {
                stmt.close();
            }
        } catch (Exception e) {
        }
        try {
            if (conn != null) {
                conn.close();
            }
        } catch (Exception e) {
        }
    }
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Kelola Booking - Admin PadelCourt</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
        <style>
            .sidebar {
                min-height: 100vh;
                background: linear-gradient(180deg, #2c3e50 0%, #1a1a2e 100%);
            }
            .sidebar .nav-link {
                color: #b3b3cc;
                padding: 12px 20px;
                border-left: 3px solid transparent;
            }
            .sidebar .nav-link:hover, .sidebar .nav-link.active {
                color: white;
                background: rgba(255,255,255,0.1);
                border-left: 3px solid #0d6efd;
            }
            .card-custom {
                border-radius: 12px;
                border: none;
                box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            }
            .badge-status {
                padding: 5px 12px;
                border-radius: 20px;
                font-weight: 500;
            }
            .status-confirmed {
                background: #d4edda;
                color: #155724;
            }
            .status-pending {
                background: #fff3cd;
                color: #856404;
            }
            .status-cancelled {
                background: #f8d7da;
                color: #721c24;
            }
            .action-buttons .btn {
                padding: 4px 8px;
                font-size: 0.875rem;
                margin: 1px;
            }
            .highlight-new {
                animation: highlight 2s ease-in-out;
            }
            @keyframes highlight {
                0% {
                    background-color: rgba(40, 167, 69, 0.3);
                }
                100% {
                    background-color: transparent;
                }
            }
            .modal-xl {
                max-width: 800px;
            }
        </style>
    </head>
    <body>
        <div class="container-fluid">
            <div class="row">
                <!-- Sidebar -->
                <div class="col-md-3 col-lg-2 px-0 sidebar d-none d-md-block">
                    <div class="p-4">
                        <div class="text-center mb-4">
                            <div class="bg-info rounded-circle d-inline-flex align-items-center justify-content-center" 
                                 style="width: 60px; height: 60px;">
                                <i class="bi bi-shield-check text-white" style="font-size: 1.5rem;"></i>
                            </div>
                            <h6 class="text-white mt-2 mb-1"><%= adminUsername%></h6>
                            <span class="badge bg-warning">ADMIN</span>
                        </div>

                        <hr class="bg-light opacity-25">

                        <ul class="nav flex-column">
                            <li class="nav-item">
                                <a class="nav-link" href="admin-dashboard.jsp">
                                    <i class="bi bi-speedometer2 me-2"></i> Dashboard
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link active" href="index.jsp?halaman=admin-manage-booking">
                                    <i class="bi bi-calendar-check me-2"></i> Kelola Booking
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="admin-members.jsp">
                                    <i class="bi bi-people me-2"></i> Kelola Member
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="admin-reports.jsp">
                                    <i class="bi bi-cash-coin me-2"></i> Laporan
                                </a>
                            </li>
                            <li class="nav-item mt-4">
                                <a class="nav-link text-danger" href="admin-logout.jsp">
                                    <i class="bi bi-box-arrow-right me-2"></i> Logout
                                </a>
                            </li>
                        </ul>
                    </div>
                </div>

                <!-- Main Content -->
                <div class="col-md-9 col-lg-10 px-4 py-3">
                    <!-- Header -->
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div>
                            <h2><i class="bi bi-calendar-check me-2"></i> Kelola Booking</h2>
                            <p class="text-muted mb-0">Tambah, edit, dan kelola semua booking</p>
                        </div>
                        <a href="admin-dashboard.jsp" class="btn btn-outline-primary">
                            <i class="bi bi-arrow-left me-1"></i> Kembali ke Dashboard
                        </a>
                    </div>

                    <% if (!message.isEmpty()) {%>
                    <div class="alert alert-<%= messageType%> alert-dismissible fade show" role="alert">
                        <%= message%>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <% }%>

                    <!-- Tab Navigation -->
                    <ul class="nav nav-tabs mb-4" id="bookingTabs" role="tablist">
                        <li class="nav-item" role="presentation">
                            <button class="nav-link active" id="list-tab" data-bs-toggle="tab" 
                                    data-bs-target="#list-tab-pane" type="button">
                                <i class="bi bi-list-ul me-1"></i> Daftar Booking (<%= allBookings.size()%>)
                            </button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" id="add-tab" data-bs-toggle="tab" 
                                    data-bs-target="#add-tab-pane" type="button">
                                <i class="bi bi-plus-circle me-1"></i> Tambah Booking
                            </button>
                        </li>
                    </ul>

                    <!-- Tab Content -->
                    <div class="tab-content" id="bookingTabsContent">
                        <!-- Tab 1: Daftar Booking -->
                        <div class="tab-pane fade show active" id="list-tab-pane" role="tabpanel">
                            <!-- Stats Cards -->
                            <div class="row g-3 mb-4">
                                <div class="col-md-3">
                                    <div class="card bg-primary text-white">
                                        <div class="card-body py-3">
                                            <div class="d-flex justify-content-between">
                                                <div>
                                                    <h6 class="mb-1">Total</h6>
                                                    <h4 class="mb-0"><%= allBookings.size()%></h4>
                                                </div>
                                                <i class="bi bi-calendar-check" style="font-size: 2rem;"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-success text-white">
                                        <div class="card-body py-3">
                                            <div class="d-flex justify-content-between">
                                                <div>
                                                    <h6 class="mb-1">Confirmed</h6>
                                                    <h4 class="mb-0"><%= allBookings.stream().filter(b -> "confirmed".equals(b.get("status"))).count()%></h4>
                                                </div>
                                                <i class="bi bi-check-circle" style="font-size: 2rem;"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-warning text-white">
                                        <div class="card-body py-3">
                                            <div class="d-flex justify-content-between">
                                                <div>
                                                    <h6 class="mb-1">Pending</h6>
                                                    <h4 class="mb-0"><%= allBookings.stream().filter(b -> "pending".equals(b.get("status"))).count()%></h4>
                                                </div>
                                                <i class="bi bi-clock" style="font-size: 2rem;"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-3">
                                    <div class="card bg-danger text-white">
                                        <div class="card-body py-3">
                                            <div class="d-flex justify-content-between">
                                                <div>
                                                    <h6 class="mb-1">Cancelled</h6>
                                                    <h4 class="mb-0"><%= allBookings.stream().filter(b -> "cancelled".equals(b.get("status"))).count()%></h4>
                                                </div>
                                                <i class="bi bi-x-circle" style="font-size: 2rem;"></i>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Booking List Table -->
                            <div class="card card-custom">
                                <div class="card-header d-flex justify-content-between align-items-center">
                                    <h5 class="mb-0">
                                        <i class="bi bi-table me-2"></i> Daftar Semua Booking
                                    </h5>
                                    <div>
                                        <button class="btn btn-sm btn-outline-primary" onclick="refreshTable()">
                                            <i class="bi bi-arrow-clockwise"></i> Refresh
                                        </button>
                                    </div>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover" id="bookingTable">
                                            <thead class="table-light">
                                                <tr>
                                                    <th>Kode</th>
                                                    <th>Court</th>
                                                    <th>Member</th>
                                                    <th>Tanggal & Waktu</th>
                                                    <th>Durasi</th>
                                                    <th>Total</th>
                                                    <th>Status</th>
                                                    <th>Dibuat Oleh</th>
                                                    <th class="text-center">Aksi</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <% for (Map<String, String> booking : allBookings) {
                                                        String statusClass = "";
                                                        String statusText = "";
                                                        switch (booking.get("status")) {
                                                            case "confirmed":
                                                                statusClass = "status-confirmed";
                                                                statusText = "CONFIRMED";
                                                                break;
                                                            case "pending":
                                                                statusClass = "status-pending";
                                                                statusText = "PENDING";
                                                                break;
                                                            case "cancelled":
                                                                statusClass = "status-cancelled";
                                                                statusText = "CANCELLED";
                                                                break;
                                                        }
                                                %>
                                                <tr id="booking-<%= booking.get("id")%>" 
                                                    class="<%= "ADM".equals(booking.get("booking_code").substring(0, 3)) ? "highlight-new" : ""%>">
                                                    <td>
                                                        <strong><%= booking.get("booking_code")%></strong>
                                                        <br>
                                                        <small class="text-muted"><%= booking.get("payment_method")%></small>
                                                    </td>
                                                    <td>
                                                        <span class="badge bg-dark"><%= booking.get("court_number")%></span>
                                                    </td>
                                                    <td>
                                                        <div class="fw-bold"><%= booking.get("username")%></div>
                                                        <small class="text-muted"><%= booking.get("phone")%></small>
                                                    </td>
                                                    <td><%= booking.get("booking_date")%></td>
                                                    <td><%= booking.get("duration")%></td>
                                                    <td class="fw-bold"><%= booking.get("total_price")%></td>
                                                    <td>
                                                        <span class="badge-status <%= statusClass%>">
                                                            <%= statusText%>
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <small><%= booking.get("created_by")%></small>
                                                    </td>
                                                    <td class="text-center">
                                                        <div class="action-buttons">
                                                            <!-- View Button -->
                                                            <button class="btn btn-sm btn-outline-info" 
                                                                    onclick="viewBookingDetails('<%= booking.get("id")%>', '<%= booking.get("booking_code")%>',
                                                                                    '<%= booking.get("username")%>', '<%= booking.get("court_number")%>',
                                                                                    '<%= booking.get("booking_date")%>', '<%= booking.get("duration")%>',
                                                                                    '<%= booking.get("total_price")%>', '<%= booking.get("status")%>',
                                                                                    '<%= booking.get("payment_method")%>', '<%= booking.get("notes")%>')"
                                                                    title="View Details">
                                                                <i class="bi bi-eye"></i>
                                                            </button>

                                                            <!-- Edit Button -->
                                                            <button class="btn btn-sm btn-outline-warning" 
                                                                    onclick="editBookingModal('<%= booking.get("id")%>',
                                                                                    '<%= booking.get("court_number")%>',
                                                                                    '<%= booking.get("booking_date").substring(0, 10)%>',
                                                                                    '<%= booking.get("booking_date").substring(11, 16)%>',
                                                                                    '<%= booking.get("duration").replace(" jam", "")%>',
                                                                                    '<%= booking.get("total_price").replace("Rp ", "").replace(",", "")%>',
                                                                                    '<%= booking.get("payment_method")%>',
                                                                                    '<%= booking.get("notes")%>',
                                                                                    '<%= booking.get("status")%>')"
                                                                    title="Edit">
                                                                <i class="bi bi-pencil"></i>
                                                            </button>

                                                            <!-- Status Buttons -->
                                                            <% if (!"confirmed".equals(booking.get("status")) && !"cancelled".equals(booking.get("status"))) {%>
                                                            <button class="btn btn-sm btn-outline-success" 
                                                                    onclick="changeStatus('<%= booking.get("id")%>', 'confirmed')"
                                                                    title="Confirm">
                                                                <i class="bi bi-check-circle"></i>
                                                            </button>
                                                            <% } %>

                                                            <% if (!"cancelled".equals(booking.get("status"))) {%>
                                                            <button class="btn btn-sm btn-outline-danger" 
                                                                    onclick="changeStatus('<%= booking.get("id")%>', 'cancelled')"
                                                                    title="Cancel">
                                                                <i class="bi bi-x-circle"></i>
                                                            </button>
                                                            <% }%>

                                                            <!-- Delete Button -->
                                                            <button class="btn btn-sm btn-outline-danger" 
                                                                    onclick="deleteBooking('<%= booking.get("id")%>', '<%= booking.get("booking_code")%>')"
                                                                    title="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </button>
                                                        </div>
                                                    </td>
                                                </tr>
                                                <% } %>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Tab 2: Tambah Booking Manual -->
                        <div class="tab-pane fade" id="add-tab-pane" role="tabpanel">
                            <div class="card card-custom">
                                <div class="card-header bg-primary text-white">
                                    <h5 class="mb-0">
                                        <i class="bi bi-plus-circle me-2"></i> Tambah Booking Manual
                                    </h5>
                                </div>
                                <div class="card-body">
                                    <form method="post" action="?action=add_booking&halaman=admin-manage-booking" id="addBookingForm">
                                        <div class="row g-3">
                                            <!-- Pilih Member -->
                                            <div class="col-md-6">
                                                <label class="form-label">Pilih Member *</label>
                                                <select class="form-select" name="user_id" required>
                                                    <option value="">-- Pilih Member --</option>
                                                    <% for (Map<String, String> user : usersList) {%>
                                                    <option value="<%= user.get("id")%>">
                                                        <%= user.get("username")%> - <%= user.get("email")%>
                                                    </option>
                                                    <% }%>
                                                </select>
                                            </div>

                                            <!-- Court Number -->
                                            <div class="col-md-6">
                                                <label class="form-label">Court *</label>
                                                <select class="form-select" name="court_number" required>
                                                    <option value="">-- Pilih Court --</option>
                                                    <option value="Court 1">Court 1</option>
                                                    <option value="Court 2">Court 2</option>
                                                    <option value="Court 3">Court 3</option>
                                                    <option value="Court 4">Court 4</option>
                                                    <option value="Court 5">Court 5</option>
                                                    <option value="Court 6">Court 6</option>
                                                </select>
                                            </div>

                                            <!-- Tanggal Booking -->
                                            <div class="col-md-6">
                                                <label class="form-label">Tanggal Booking *</label>
                                                <input type="date" class="form-control" name="booking_date" 
                                                       value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date())%>"
                                                       min="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date())%>" required>
                                            </div>

                                            <!-- Waktu Mulai -->
                                            <div class="col-md-6">
                                                <label class="form-label">Waktu Mulai *</label>
                                                <select class="form-select" name="start_time" required>
                                                    <option value="">-- Pilih Waktu --</option>
                                                    <% for (int hour = 7; hour <= 22; hour++) {
                                                            for (int minute = 0; minute < 60; minute += 30) {
                                                                String time = String.format("%02d:%02d", hour, minute);
                                                    %>
                                                    <option value="<%= time%>"><%= time%></option>
                                                    <% }
                                                        } %>
                                                </select>
                                            </div>

                                            <!-- Durasi -->
                                            <div class="col-md-4">
                                                <label class="form-label">Durasi (jam) *</label>
                                                <select class="form-select" name="duration" id="durationSelect" required>
                                                    <option value="">-- Pilih Durasi --</option>
                                                    <option value="1">1 jam</option>
                                                    <option value="1.5">1.5 jam</option>
                                                    <option value="2">2 jam</option>
                                                    <option value="2.5">2.5 jam</option>
                                                    <option value="3">3 jam</option>
                                                </select>
                                            </div>

                                            <!-- Harga per Jam -->
                                            <div class="col-md-4">
                                                <label class="form-label">Harga per Jam</label>
                                                <div class="input-group">
                                                    <span class="input-group-text">Rp</span>
                                                    <input type="number" class="form-control" id="price_per_hour" 
                                                           value="150000" min="100000" max="300000" step="50000">
                                                </div>
                                            </div>

                                            <!-- Total Harga -->
                                            <div class="col-md-4">
                                                <label class="form-label">Total Harga *</label>
                                                <div class="input-group">
                                                    <span class="input-group-text">Rp</span>
                                                    <input type="number" class="form-control" name="total_price" id="total_price"
                                                           min="100000" max="1000000" step="50000"
                                                           placeholder="300000" required readonly>
                                                </div>
                                            </div>

                                            <!-- Metode Pembayaran -->
                                            <div class="col-md-6">
                                                <label class="form-label">Metode Pembayaran *</label>
                                                <select class="form-select" name="payment_method" required>
                                                    <option value="">-- Pilih Metode --</option>
                                                    <option value="Cash">Cash</option>
                                                    <option value="Transfer Bank">Transfer Bank</option>
                                                    <option value="QRIS">QRIS</option>
                                                    <option value="Credit Card">Credit Card</option>
                                                    <option value="Debit Card">Debit Card</option>
                                                </select>
                                            </div>

                                            <!-- Status -->
                                            <div class="col-md-6">
                                                <label class="form-label">Status Booking *</label>
                                                <select class="form-select" name="status" required>
                                                    <option value="confirmed" selected>Confirmed</option>
                                                    <option value="pending">Pending</option>
                                                    <option value="cancelled">Cancelled</option>
                                                </select>
                                            </div>

                                            <!-- Catatan -->
                                            <div class="col-12">
                                                <label class="form-label">Catatan (Opsional)</label>
                                                <textarea class="form-control" name="notes" rows="3" 
                                                          placeholder="Catatan tambahan untuk booking ini..."></textarea>
                                            </div>

                                            <!-- Submit Buttons -->
                                            <div class="col-12">
                                                <hr>
                                                <div class="d-flex justify-content-between">
                                                    <button type="reset" class="btn btn-outline-secondary" id="resetBtn">
                                                        <i class="bi bi-arrow-clockwise me-1"></i> Reset Form
                                                    </button>
                                                    <div>
                                                        <button type="button" class="btn btn-warning me-2" onclick="saveAsDraft()">
                                                            <i class="bi bi-save me-1"></i> Simpan Draft
                                                        </button>
                                                        <button type="submit" class="btn btn-primary">
                                                            <i class="bi bi-check-circle me-1"></i> Simpan Booking
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Modal Edit Booking -->
        <div class="modal fade" id="editBookingModal" tabindex="-1">
            <div class="modal-dialog modal-xl">
                <div class="modal-content">
                    <form method="post" action="?action=edit_booking&halaman=admin-manage-booking" id="editBookingForm">
                        <div class="modal-header bg-warning text-white">
                            <h5 class="modal-title"><i class="bi bi-pencil me-2"></i> Edit Booking</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                            <input type="hidden" name="booking_id" id="edit_booking_id">
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <label class="form-label">Court *</label>
                                    <select class="form-select" name="court_number" id="edit_court" required>
                                        <option value="Court 1">Court 1</option>
                                        <option value="Court 2">Court 2</option>
                                        <option value="Court 3">Court 3</option>
                                        <option value="Court 4">Court 4</option>
                                        <option value="Court 5">Court 5</option>
                                        <option value="Court 6">Court 6</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Tanggal Booking *</label>
                                    <input type="date" class="form-control" name="booking_date" id="edit_date" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Waktu Mulai *</label>
                                    <select class="form-select" name="start_time" id="edit_start_time" required>
                                        <% for (int hour = 7; hour <= 22; hour++) {
                                                for (int minute = 0; minute < 60; minute += 30) {
                                                    String time = String.format("%02d:%02d", hour, minute);
                                        %>
                                        <option value="<%= time%>"><%= time%></option>
                                        <% }
                                            } %>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Durasi (jam) *</label>
                                    <select class="form-select" name="duration" id="edit_duration" required>
                                        <option value="1">1 jam</option>
                                        <option value="1.5">1.5 jam</option>
                                        <option value="2">2 jam</option>
                                        <option value="2.5">2.5 jam</option>
                                        <option value="3">3 jam</option>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Total Harga *</label>
                                    <div class="input-group">
                                        <span class="input-group-text">Rp</span>
                                        <input type="number" class="form-control" name="total_price" id="edit_total_price" required>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Metode Pembayaran *</label>
                                    <select class="form-select" name="payment_method" id="edit_payment_method" required>
                                        <option value="Cash">Cash</option>
                                        <option value="Transfer Bank">Transfer Bank</option>
                                        <option value="QRIS">QRIS</option>
                                        <option value="Credit Card">Credit Card</option>
                                        <option value="Debit Card">Debit Card</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label">Status *</label>
                                    <select class="form-select" name="status" id="edit_status" required>
                                        <option value="confirmed">Confirmed</option>
                                        <option value="pending">Pending</option>
                                        <option value="cancelled">Cancelled</option>
                                    </select>
                                </div>
                                <div class="col-12">
                                    <label class="form-label">Catatan</label>
                                    <textarea class="form-control" name="notes" id="edit_notes" rows="3"></textarea>
                                </div>
                            </div>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Batal</button>
                            <button type="submit" class="btn btn-warning">
                                <i class="bi bi-save me-1"></i> Simpan Perubahan
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- Scripts -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
        <script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
        <script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
        <script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
        <script>
                                                            // Initialize DataTable
                                                            $(document).ready(function () {
                                                                $('#bookingTable').DataTable({
                                                                    pageLength: 10,
                                                                    order: [[3, 'desc']],
                                                                    language: {
                                                                        search: "Cari:",
                                                                        lengthMenu: "Tampilkan _MENU_ data",
                                                                        info: "Menampilkan _START_ sampai _END_ dari _TOTAL_ data"
                                                                    }
                                                                });

                                                                // Auto-calculate price for add form
                                                                $('#durationSelect, #price_per_hour').change(function () {
                                                                    var duration = $('#durationSelect').val();
                                                                    var pricePerHour = $('#price_per_hour').val();
                                                                    if (duration && pricePerHour) {
                                                                        var totalPrice = duration * pricePerHour;
                                                                        $('#total_price').val(totalPrice);
                                                                    }
                                                                });

                                                                // Auto-calculate price for edit form
                                                                $('#edit_duration').change(function () {
                                                                    var duration = $(this).val();
                                                                    var pricePerHour = 150000; // Default price
                                                                    if (duration) {
                                                                        var totalPrice = duration * pricePerHour;
                                                                        $('#edit_total_price').val(totalPrice);
                                                                    }
                                                                });

                                                                // Reset form button
                                                                $('#resetBtn').click(function () {
                                                                    $('#addBookingForm')[0].reset();
                                                                    $('#total_price').val('');
                                                                });

                                                                // Highlight new bookings (added by admin)
                                                                $('.highlight-new').delay(1000).queue(function () {
                                                                    $(this).removeClass('highlight-new').dequeue();
                                                                });
                                                            });

                                                            // View booking details
                                                            function viewBookingDetails(id, code, member, court, dateTime, duration, price, status, payment, notes) {
                                                                // Build HTML untuk notes
                                                                var notesHtml = '';
                                                                if (notes && notes.trim() !== '') {
                                                                    notesHtml = '<tr><td><strong>Catatan:</strong></td><td>' + notes + '</td></tr>';
                                                                }

                                                                // Build HTML untuk status badge
                                                                var statusClass = '';
                                                                if (status === 'confirmed') {
                                                                    statusClass = 'bg-success';
                                                                } else if (status === 'pending') {
                                                                    statusClass = 'bg-warning';
                                                                } else {
                                                                    statusClass = 'bg-danger';
                                                                }

                                                                Swal.fire({
                                                                    title: 'Detail Booking: ' + code,
                                                                    html: '<div class="text-start">' +
                                                                            '<table class="table table-sm">' +
                                                                            '<tr><td><strong>Kode Booking:</strong></td><td>' + code + '</td></tr>' +
                                                                            '<tr><td><strong>Member:</strong></td><td>' + member + '</td></tr>' +
                                                                            '<tr><td><strong>Court:</strong></td><td>' + court + '</td></tr>' +
                                                                            '<tr><td><strong>Tanggal & Waktu:</strong></td><td>' + dateTime + '</td></tr>' +
                                                                            '<tr><td><strong>Durasi:</strong></td><td>' + duration + '</td></tr>' +
                                                                            '<tr><td><strong>Total Harga:</strong></td><td>' + price + '</td></tr>' +
                                                                            '<tr><td><strong>Status:</strong></td><td><span class="badge ' + statusClass + '">' + status.toUpperCase() + '</span></td></tr>' +
                                                                            '<tr><td><strong>Pembayaran:</strong></td><td>' + payment + '</td></tr>' +
                                                                            notesHtml +
                                                                            '</table>' +
                                                                            '</div>',
                                                                    width: 600,
                                                                    confirmButtonText: 'Tutup',
                                                                    showCloseButton: true
                                                                });
                                                            }

                                                            // Edit booking modal
                                                            function editBookingModal(id, court, date, time, duration, price, payment, notes, status) {
                                                                $('#edit_booking_id').val(id);
                                                                $('#edit_court').val(court);
                                                                $('#edit_date').val(date);
                                                                $('#edit_start_time').val(time);
                                                                $('#edit_duration').val(duration);
                                                                $('#edit_total_price').val(price);
                                                                $('#edit_payment_method').val(payment);
                                                                $('#edit_notes').val(notes);
                                                                $('#edit_status').val(status);

                                                                var editModal = new bootstrap.Modal(document.getElementById('editBookingModal'));
                                                                editModal.show();
                                                            }

                                                            // Change booking status
                                                            function changeStatus(bookingId, newStatus) {
                                                                const statusText = newStatus === 'confirmed' ? 'konfirmasi' :
                                                                        newStatus === 'cancelled' ? 'batalkan' : 'ubah status';

                                                                Swal.fire({
                                                                    title: `Apakah Anda yakin?`,
                                                                    text: `Anda akan ${statusText} booking ini`,
                                                                    icon: 'question',
                                                                    showCancelButton: true,
                                                                    confirmButtonText: `Ya, ${statusText}`,
                                                                    cancelButtonText: 'Batal',
                                                                    confirmButtonColor: newStatus === 'cancelled' ? '#dc3545' : '#198754'
                                                                }).then((result) => {
                                                                    if (result.isConfirmed) {
                                                                        // Submit form to update status
                                                                        const form = document.createElement('form');
                                                                        form.method = 'post';
                                                                        form.action = '?action=update_status&halaman=admin-manage-booking';

                                                                        const inputId = document.createElement('input');
                                                                        inputId.type = 'hidden';
                                                                        inputId.name = 'booking_id';
                                                                        inputId.value = bookingId;

                                                                        const inputStatus = document.createElement('input');
                                                                        inputStatus.type = 'hidden';
                                                                        inputStatus.name = 'status';
                                                                        inputStatus.value = newStatus;

                                                                        form.appendChild(inputId);
                                                                        form.appendChild(inputStatus);
                                                                        document.body.appendChild(form);
                                                                        form.submit();
                                                                    }
                                                                });
                                                            }

                                                            // Delete booking
                                                            function deleteBooking(bookingId, bookingCode) {
                                                                Swal.fire({
                                                                    title: 'Hapus Booking?',
                                                                    html: `Anda akan menghapus booking <strong>${bookingCode}</strong><br>
                          <small class="text-danger">Aksi ini tidak dapat dibatalkan!</small>`,
                                                                    icon: 'warning',
                                                                    showCancelButton: true,
                                                                    confirmButtonText: 'Ya, Hapus!',
                                                                    cancelButtonText: 'Batal',
                                                                    confirmButtonColor: '#dc3545',
                                                                    reverseButtons: true
                                                                }).then((result) => {
                                                                    if (result.isConfirmed) {
                                                                        // Submit form to delete
                                                                        const form = document.createElement('form');
                                                                        form.method = 'post';
                                                                        form.action = '?action=delete_booking&halaman=admin-manage-booking';

                                                                        const inputId = document.createElement('input');
                                                                        inputId.type = 'hidden';
                                                                        inputId.name = 'booking_id';
                                                                        inputId.value = bookingId;

                                                                        form.appendChild(inputId);
                                                                        document.body.appendChild(form);
                                                                        form.submit();
                                                                    }
                                                                });
                                                            }

                                                            // Save as draft
                                                            function saveAsDraft() {
                                                                const form = document.getElementById('addBookingForm');
                                                                const statusField = form.querySelector('[name="status"]');

                                                                statusField.value = 'pending'; // Set status to pending for draft

                                                                Swal.fire({
                                                                    title: 'Simpan sebagai Draft?',
                                                                    text: 'Booking akan disimpan sebagai pending dan dapat diedit nanti',
                                                                    icon: 'question',
                                                                    showCancelButton: true,
                                                                    confirmButtonText: 'Ya, Simpan Draft',
                                                                    cancelButtonText: 'Batal'
                                                                }).then((result) => {
                                                                    if (result.isConfirmed) {
                                                                        form.submit();
                                                                    } else {
                                                                        statusField.value = 'confirmed'; // Reset to default
                                                                    }
                                                                });
                                                            }

                                                            // Refresh table
                                                            function refreshTable() {
                                                                Swal.fire({
                                                                    title: 'Menyegarkan data...',
                                                                    timer: 1000,
                                                                    timerProgressBar: true,
                                                                    didOpen: () => {
                                                                        Swal.showLoading();
                                                                    }
                                                                }).then(() => {
                                                                    window.location.reload();
                                                                });
                                                            }

                                                            // Auto-switch to list tab after successful add
            <% if ("add_booking".equals(action) && "success".equals(messageType)) { %>
                                                            $(document).ready(function () {
                                                                // Switch to list tab
                                                                $('#list-tab').tab('show');

                                                                // Scroll to new booking (if exists)
                                                                setTimeout(function () {
                                                                    var newRow = $('tr:contains("ADM")').first();
                                                                    if (newRow.length) {
                                                                        $('html, body').animate({
                                                                            scrollTop: newRow.offset().top - 100
                                                                        }, 1000);

                                                                        // Highlight
                                                                        newRow.addClass('highlight-new');
                                                                        setTimeout(function () {
                                                                            newRow.removeClass('highlight-new');
                                                                        }, 3000);
                                                                    }
                                                                }, 500);
                                                            });
            <% }%>
        </script>
    </body>
</html>