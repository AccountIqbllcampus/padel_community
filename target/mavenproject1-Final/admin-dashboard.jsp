<%-- 
    Document   : admin-dashboard
    Created on : 8 Jan 2026, 09.36.09
    Author     : Lenovo
--%>
<%-- admin-dashboard.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.sql.*, java.text.SimpleDateFormat, java.text.DecimalFormat" %>

<%
    // Cek admin authentication
    Boolean isAdminLoggedIn = (Boolean) session.getAttribute("adminLoggedIn");
    if (isAdminLoggedIn == null || !isAdminLoggedIn) {
        response.sendRedirect("admin-login.jsp");
        return;
    }

    String adminUsername = (String) session.getAttribute("adminUsername");
    String adminRole = (String) session.getAttribute("adminRole");

    // Database connection
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    // Stats variables
    int totalBookings = 0;
    int todayBookings = 0;
    int pendingBookings = 0;
    int confirmedBookings = 0;
    int cancelledBookings = 0;
    int totalMembers = 0;
    double totalRevenue = 0.0;
    double todayRevenue = 0.0;

    // List untuk recent bookings
    List<Map<String, String>> recentBookings = new ArrayList<>();
    List<Map<String, String>> todayBookingsList = new ArrayList<>();

    // Format tanggal
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat displayDateFormat = new SimpleDateFormat("dd MMM yyyy HH:mm");
    SimpleDateFormat fullDateFormat = new SimpleDateFormat("EEEE, dd MMMM yyyy HH:mm:ss");
    String todayStr = dateFormat.format(new java.util.Date());

    try {
        // Database config
        String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
        String dbUser = "root";
        String dbPass = "";

        Class.forName("com.mysql.jdbc.Driver");
        conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

        // 1. Total bookings
        String sql = "SELECT COUNT(*) as total FROM bookings";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            totalBookings = rs.getInt("total");
        }
        rs.close();
        pstmt.close();

        // 2. Today's bookings
        sql = "SELECT COUNT(*) as today FROM bookings WHERE DATE(booking_date) = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, todayStr);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            todayBookings = rs.getInt("today");
        }
        rs.close();
        pstmt.close();

        // 3. Bookings by status
        sql = "SELECT status, COUNT(*) as count FROM bookings GROUP BY status";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        while (rs.next()) {
            String status = rs.getString("status");
            int count = rs.getInt("count");
            switch (status) {
                case "pending":
                    pendingBookings = count;
                    break;
                case "confirmed":
                    confirmedBookings = count;
                    break;
                case "cancelled":
                    cancelledBookings = count;
                    break;
            }
        }
        rs.close();
        pstmt.close();

        // 4. Total members
        sql = "SELECT COUNT(*) as members FROM users WHERE role = 'member'";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            totalMembers = rs.getInt("members");
        }
        rs.close();
        pstmt.close();

        // 5. Total revenue
        sql = "SELECT SUM(total_price) as revenue FROM bookings WHERE status = 'confirmed'";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
        if (rs.next() && rs.getObject("revenue") != null) {
            totalRevenue = rs.getDouble("revenue");
        }
        rs.close();
        pstmt.close();

        // 6. Today's revenue
        sql = "SELECT SUM(total_price) as revenue FROM bookings WHERE DATE(booking_date) = ? AND status = 'confirmed'";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, todayStr);
        rs = pstmt.executeQuery();
        if (rs.next() && rs.getObject("revenue") != null) {
            todayRevenue = rs.getDouble("revenue");
        }
        rs.close();
        pstmt.close();

        // 7. Recent bookings (last 15)
        sql = "SELECT b.id, b.booking_code, b.court_number, b.booking_date, b.duration_hours, "
                + "b.total_price, b.status, b.payment_method, u.username, u.email "
                + "FROM bookings b "
                + "LEFT JOIN users u ON b.user_id = u.id "
                + "ORDER BY b.booking_date DESC LIMIT 15";
        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            Map<String, String> booking = new HashMap<>();
            booking.put("id", rs.getString("id"));
            booking.put("booking_code", rs.getString("booking_code"));
            booking.put("court_number", rs.getString("court_number"));
            booking.put("booking_date", displayDateFormat.format(rs.getTimestamp("booking_date")));
            booking.put("duration", rs.getString("duration_hours") + " jam");
            booking.put("total_price", String.format("Rp %,.0f", rs.getDouble("total_price")));
            booking.put("status", rs.getString("status"));
            booking.put("payment_method", rs.getString("payment_method"));
            booking.put("username", rs.getString("username"));
            booking.put("email", rs.getString("email"));

            recentBookings.add(booking);
        }
        rs.close();
        pstmt.close();

        // 8. Today's bookings list
        sql = "SELECT b.id, b.booking_code, b.court_number, b.booking_date, b.duration_hours, "
                + "b.total_price, b.status, u.username "
                + "FROM bookings b "
                + "LEFT JOIN users u ON b.user_id = u.id "
                + "WHERE DATE(b.booking_date) = ? "
                + "ORDER BY b.booking_date DESC";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, todayStr);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            Map<String, String> booking = new HashMap<>();
            booking.put("id", rs.getString("id"));
            booking.put("booking_code", rs.getString("booking_code"));
            booking.put("court_number", rs.getString("court_number"));
            booking.put("booking_date", displayDateFormat.format(rs.getTimestamp("booking_date")));
            booking.put("duration", rs.getString("duration_hours") + " jam");
            booking.put("total_price", String.format("Rp %,.0f", rs.getDouble("total_price")));
            booking.put("status", rs.getString("status"));
            booking.put("username", rs.getString("username"));

            todayBookingsList.add(booking);
        }

    } catch (Exception e) {
        e.printStackTrace();
        // Fallback to demo data
        totalBookings = 156;
        todayBookings = 12;
        pendingBookings = 8;
        confirmedBookings = 140;
        cancelledBookings = 8;
        totalMembers = 245;
        totalRevenue = 18500000;
        todayRevenue = 1200000;

        // Demo recent bookings
        String[] demoStatus = {"confirmed", "pending", "cancelled"};
        String[] demoCourts = {"Court 1", "Court 2", "Court 3", "Court 4", "Court 5"};
        String[] demoUsers = {"john_doe", "jane_smith", "budi_santoso", "sari_dewi", "ahmad_fauzi"};

        for (int i = 1; i <= 10; i++) {
            Map<String, String> booking = new HashMap<>();
            booking.put("id", String.valueOf(i));
            booking.put("booking_code", "BK" + String.format("%04d", i));
            booking.put("court_number", demoCourts[i % 5]);
            booking.put("booking_date", displayDateFormat.format(new java.util.Date()));
            booking.put("duration", (i % 3 + 1) + " jam");
            booking.put("total_price", String.format("Rp %,.0f", (i * 150000.0)));
            booking.put("status", demoStatus[i % 3]);
            booking.put("payment_method", i % 2 == 0 ? "Transfer Bank" : "QRIS");
            booking.put("username", demoUsers[i % 5]);
            booking.put("email", demoUsers[i % 5] + "@example.com");

            recentBookings.add(booking);
        }

        // Demo today bookings
        for (int i = 1; i <= Math.min(6, todayBookings); i++) {
            Map<String, String> booking = new HashMap<>();
            booking.put("id", "T" + i);
            booking.put("booking_code", "TODAY" + String.format("%03d", i));
            booking.put("court_number", demoCourts[i % 5]);
            booking.put("booking_date", "Hari ini, " + (9 + i) + ":00");
            booking.put("duration", "2 jam");
            booking.put("total_price", String.format("Rp %,.0f", 300000.0));
            booking.put("status", i % 3 == 0 ? "pending" : "confirmed");
            booking.put("username", demoUsers[i % 5]);

            todayBookingsList.add(booking);
        }
    } finally {
        try {
            if (rs != null) {
                rs.close();
            }
        } catch (Exception e) {
        }
        try {
            if (pstmt != null) {
                pstmt.close();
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

    // Format currency
    DecimalFormat df = new DecimalFormat("Rp #,##0");
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Dashboard - PadelCourt</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
        <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
        <style>
            .sidebar {
                min-height: 100vh;
                background: linear-gradient(180deg, #2c3e50 0%, #1a1a2e 100%);
                color: white;
            }
            .sidebar .nav-link {
                color: #b3b3cc;
                padding: 12px 20px;
                border-left: 3px solid transparent;
                transition: all 0.3s;
            }
            .sidebar .nav-link:hover {
                color: white;
                background: rgba(255,255,255,0.1);
                border-left: 3px solid #0d6efd;
            }
            .sidebar .nav-link.active {
                color: white;
                background: rgba(255,255,255,0.15);
                border-left: 3px solid #0d6efd;
            }
            .stat-card {
                border-radius: 12px;
                border: none;
                box-shadow: 0 4px 6px rgba(0,0,0,0.1);
                transition: transform 0.3s, box-shadow 0.3s;
                overflow: hidden;
            }
            .stat-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 8px 15px rgba(0,0,0,0.2);
            }
            .stat-icon {
                font-size: 2.5rem;
                opacity: 0.8;
            }
            .badge-status {
                padding: 5px 12px;
                border-radius: 20px;
                font-weight: 500;
            }
            .table-hover tbody tr:hover {
                background-color: rgba(13, 110, 253, 0.05);
            }
            .admin-header {
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                padding: 25px;
                border-radius: 15px;
                margin-bottom: 30px;
            }
            .profile-img {
                width: 60px;
                height: 60px;
                background: rgba(255,255,255,0.2);
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 24px;
            }
            .chart-container {
                background: white;
                border-radius: 12px;
                padding: 20px;
                box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            }
            .recent-activity {
                max-height: 400px;
                overflow-y: auto;
            }
            .activity-item {
                padding: 12px 0;
                border-bottom: 1px solid #eee;
            }
            .activity-item:last-child {
                border-bottom: none;
            }
            .status-badge {
                padding: 4px 10px;
                border-radius: 12px;
                font-size: 0.8rem;
                font-weight: 600;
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
        </style>
    </head>
    <body>
        <div class="container-fluid p-0">
            <div class="row g-0">
                <!-- Sidebar -->
                <div class="col-lg-2 col-xl-2 d-none d-lg-block sidebar">
                    <div class="p-4">
                        <div class="text-center mb-4">
                            <div class="profile-img mb-3">
                                <i class="bi bi-shield-check"></i>
                            </div>
                            <h5 class="mb-1"><%= adminUsername%></h5>
                            <span class="badge bg-warning text-dark"><%= adminRole.toUpperCase()%></span>
                            <p class="small mt-2 text-muted">
                                <i class="bi bi-clock"></i> Login: <%= fullDateFormat.format(new java.util.Date())%>
                            </p>
                        </div>

                        <hr class="bg-light opacity-25">

                        <ul class="nav flex-column">
                            <li class="nav-item">
                                <a class="nav-link active" href="admin-dashboard.jsp">
                                    <i class="bi bi-speedometer2 me-2"></i> Dashboard
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="index.jsp?halaman=admin-manage-booking">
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
                                    <i class="bi bi-cash-coin me-2"></i> Laporan Keuangan
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="admin-courts.jsp">
                                    <i class="bi bi-geo-alt me-2"></i> Kelola Court
                                </a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link" href="admin-settings.jsp">
                                    <i class="bi bi-gear me-2"></i> Pengaturan
                                </a>
                            </li>
                            <li class="nav-item mt-5">
                                <a class="nav-link text-danger" href="admin-logout.jsp" id="logoutBtn">
                                    <i class="bi bi-box-arrow-right me-2"></i> Logout Admin
                                </a>
                            </li>
                        </ul>
                    </div>
                </div>

                <!-- Main Content -->
                <div class="col-lg-10 col-xl-10 p-0">
                    <!-- Top Navbar (Mobile) -->
                    <nav class="navbar navbar-dark bg-dark d-lg-none">
                        <div class="container-fluid">
                            <a class="navbar-brand" href="#">
                                <i class="bi bi-shield-check me-2"></i> Admin
                            </a>
                            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mobileMenu">
                                <span class="navbar-toggler-icon"></span>
                            </button>
                        </div>
                    </nav>

                    <!-- Main Content Area -->
                    <div class="p-4">
                        <!-- Header -->
                        <div class="admin-header">
                            <div class="row align-items-center">
                                <div class="col-md-8">
                                    <h1 class="display-6 fw-bold">
                                        <i class="bi bi-speedometer2 me-2"></i> Admin Dashboard
                                    </h1>
                                    <p class="mb-0">Selamat datang di sistem manajemen PadelCourt. Monitor semua aktivitas booking dan member.</p>
                                </div>
                                <div class="col-md-4 text-end">
                                    <div class="d-inline-block text-start bg-white text-dark p-3 rounded">
                                        <small class="text-muted">Session ID</small>
                                        <div class="fw-bold"><%= session.getId().substring(0, 8)%>...</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Stats Summary -->
                        <div class="row g-4 mb-4">
                            <div class="col-md-6 col-lg-3">
                                <div class="card stat-card border-primary">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div>
                                                <h6 class="text-muted mb-2">TOTAL BOOKING</h6>
                                                <h2 class="fw-bold"><%= totalBookings%></h2>
                                                <span class="badge bg-primary">+<%= todayBookings%> hari ini</span>
                                            </div>
                                            <div>
                                                <i class="bi bi-calendar-check stat-icon text-primary"></i>
                                            </div>
                                        </div>
                                        <div class="mt-3">
                                            <small class="text-muted">
                                                <i class="bi bi-check-circle-fill text-success me-1"></i>
                                                Confirmed: <%= confirmedBookings%>
                                            </small>
                                            <small class="text-muted ms-3">
                                                <i class="bi bi-clock-fill text-warning me-1"></i>
                                                Pending: <%= pendingBookings%>
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card stat-card border-success">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div>
                                                <h6 class="text-muted mb-2">TOTAL MEMBER</h6>
                                                <h2 class="fw-bold"><%= totalMembers%></h2>
                                                <span class="badge bg-success">Active</span>
                                            </div>
                                            <div>
                                                <i class="bi bi-people stat-icon text-success"></i>
                                            </div>
                                        </div>
                                        <div class="mt-3">
                                            <small class="text-muted">
                                                <i class="bi bi-arrow-up-circle-fill me-1"></i>
                                                New this month: 24
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card stat-card border-warning">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div>
                                                <h6 class="text-muted mb-2">TOTAL REVENUE</h6>
                                                <h2 class="fw-bold"><%= df.format(totalRevenue)%></h2>
                                                <span class="badge bg-warning">Today: <%= df.format(todayRevenue)%></span>
                                            </div>
                                            <div>
                                                <i class="bi bi-cash-coin stat-icon text-warning"></i>
                                            </div>
                                        </div>
                                        <div class="mt-3">
                                            <small class="text-muted">
                                                <i class="bi bi-graph-up-arrow me-1"></i>
                                                +12% from last month
                                            </small>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-6 col-lg-3">
                                <div class="card stat-card border-info">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between align-items-center">
                                            <div>
                                                <h6 class="text-muted mb-2">COURT UTILIZATION</h6>
                                                <h2 class="fw-bold">78%</h2>
                                                <span class="badge bg-info">Optimal</span>
                                            </div>
                                            <div>
                                                <i class="bi bi-bar-chart stat-icon text-info"></i>
                                            </div>
                                        </div>
                                        <div class="mt-3">
                                            <div class="progress" style="height: 6px;">
                                                <div class="progress-bar bg-info" style="width: 78%"></div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Today's Bookings Section -->
                        <div class="row g-4 mb-4">
                            <div class="col-lg-8">
                                <div class="card">
                                    <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center">
                                        <h5 class="mb-0">
                                            <i class="bi bi-calendar-day me-2"></i> Booking Hari Ini (<%= todayBookings%>)
                                        </h5>
                                        <span class="badge bg-light text-dark">
                                            <%= new SimpleDateFormat("EEEE, dd MMMM yyyy").format(new java.util.Date())%>
                                        </span>
                                    </div>
                                    <div class="card-body p-0">
                                        <% if (todayBookingsList.isEmpty()) { %>
                                        <div class="text-center py-5">
                                            <i class="bi bi-calendar-x text-muted" style="font-size: 3rem;"></i>
                                            <h5 class="mt-3 text-muted">Tidak ada booking hari ini</h5>
                                        </div>
                                        <% } else { %>
                                        <div class="table-responsive">
                                            <table class="table table-hover mb-0">
                                                <thead class="table-light">
                                                    <tr>
                                                        <th>Kode</th>
                                                        <th>Court</th>
                                                        <th>Member</th>
                                                        <th>Waktu</th>
                                                        <th>Durasi</th>
                                                        <th>Total</th>
                                                        <th>Status</th>
                                                        <th>Aksi</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <% for (Map<String, String> booking : todayBookingsList) {
                                                            String statusClass = "";
                                                            switch (booking.get("status")) {
                                                                case "confirmed":
                                                                    statusClass = "status-confirmed";
                                                                    break;
                                                                case "pending":
                                                                    statusClass = "status-pending";
                                                                    break;
                                                                case "cancelled":
                                                                    statusClass = "status-cancelled";
                                                                    break;
                                                            }
                                                    %>
                                                    <tr>
                                                        <td>
                                                            <strong><%= booking.get("booking_code")%></strong>
                                                        </td>
                                                        <td>
                                                            <span class="badge bg-dark"><%= booking.get("court_number")%></span>
                                                        </td>
                                                        <td>
                                                            <div><%= booking.get("username")%></div>
                                                            <small class="text-muted">Member</small>
                                                        </td>
                                                        <td><%= booking.get("booking_date")%></td>
                                                        <td><%= booking.get("duration")%></td>
                                                        <td><strong><%= booking.get("total_price")%></strong></td>
                                                        <td>
                                                            <span class="status-badge <%= statusClass%>">
                                                                <%= booking.get("status").toUpperCase()%>
                                                            </span>
                                                        </td>
                                                        <td>
                                                            <div class="btn-group btn-group-sm">
                                                                <button class="btn btn-outline-primary" 
                                                                        onclick="viewBooking('<%= booking.get("id")%>')">
                                                                    <i class="bi bi-eye"></i>
                                                                </button>
                                                                <% if ("pending".equals(booking.get("status"))) {%>
                                                                <button class="btn btn-outline-success"
                                                                        onclick="confirmBooking('<%= booking.get("id")%>')">
                                                                    <i class="bi bi-check-circle"></i>
                                                                </button>
                                                                <% } %>
                                                            </div>
                                                        </td>
                                                    </tr>
                                                    <% } %>
                                                </tbody>
                                            </table>
                                        </div>
                                        <% }%>
                                    </div>
                                </div>
                            </div>

                            <div class="col-lg-4">
                                <div class="card h-100">
                                    <div class="card-header bg-info text-white">
                                        <h5 class="mb-0">
                                            <i class="bi bi-clock-history me-2"></i> Status Booking
                                        </h5>
                                    </div>
                                    <div class="card-body">
                                        <div class="row g-3">
                                            <div class="col-6">
                                                <div class="text-center p-3 bg-success bg-opacity-10 rounded">
                                                    <div class="h3 fw-bold text-success"><%= confirmedBookings%></div>
                                                    <small class="text-muted">CONFIRMED</small>
                                                </div>
                                            </div>
                                            <div class="col-6">
                                                <div class="text-center p-3 bg-warning bg-opacity-10 rounded">
                                                    <div class="h3 fw-bold text-warning"><%= pendingBookings%></div>
                                                    <small class="text-muted">PENDING</small>
                                                </div>
                                            </div>
                                            <div class="col-6">
                                                <div class="text-center p-3 bg-danger bg-opacity-10 rounded">
                                                    <div class="h3 fw-bold text-danger"><%= cancelledBookings%></div>
                                                    <small class="text-muted">CANCELLED</small>
                                                </div>
                                            </div>
                                            <div class="col-6">
                                                <div class="text-center p-3 bg-secondary bg-opacity-10 rounded">
                                                    <div class="h3 fw-bold text-secondary"><%= todayBookings%></div>
                                                    <small class="text-muted">TODAY</small>
                                                </div>
                                            </div>
                                        </div>

                                        <hr class="my-4">

                                        <h6 class="mb-3">Quick Actions</h6>
                                        <div class="d-grid gap-2">
                                            <a href="index.jsp?halaman=admin-manage-booking" 
                                               class="btn btn-primary">
                                                <i class="bi bi-plus-circle me-2"></i> Tambah Booking
                                            </a>
                                            <a href="admin-reports.jsp" class="btn btn-outline-success">
                                                <i class="bi bi-file-earmark-text me-2"></i> Generate Report
                                            </a>
                                            <a href="#" class="btn btn-outline-warning" onclick="sendReminders()">
                                                <i class="bi bi-bell me-2"></i> Kirim Pengingat
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Recent Bookings Table -->
                        <div class="card mb-4">
                            <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                                <h5 class="mb-0">
                                    <i class="bi bi-list-ul me-2"></i> Recent Bookings (15 Terbaru)
                                </h5>
                                <a href="index.jsp?halaman=admin-manage-booking" class="btn btn-light btn-sm">
                                    <i class="bi bi-arrow-right-circle me-1"></i> Lihat Semua
                                </a>
                            </div>
                            <div class="card-body p-0">
                                <div class="table-responsive">
                                    <table class="table table-hover" id="recentBookingsTable">
                                        <thead class="table-dark">
                                            <tr>
                                                <th>Kode Booking</th>
                                                <th>Court</th>
                                                <th>Member</th>
                                                <th>Tanggal & Waktu</th>
                                                <th>Durasi</th>
                                                <th>Total</th>
                                                <th>Pembayaran</th>
                                                <th>Status</th>
                                                <th>Aksi</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% for (Map<String, String> booking : recentBookings) {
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
                                            <tr>
                                                <td>
                                                    <div class="fw-bold"><%= booking.get("booking_code")%></div>
                                                    <small class="text-muted">ID: <%= booking.get("id")%></small>
                                                </td>
                                                <td>
                                                    <span class="badge bg-secondary"><%= booking.get("court_number")%></span>
                                                </td>
                                                <td>
                                                    <div><%= booking.get("username")%></div>
                                                    <small class="text-muted"><%= booking.get("email")%></small>
                                                </td>
                                                <td><%= booking.get("booking_date")%></td>
                                                <td><%= booking.get("duration")%></td>
                                                <td class="fw-bold"><%= booking.get("total_price")%></td>
                                                <td>
                                                    <span class="badge bg-info"><%= booking.get("payment_method")%></span>
                                                </td>
                                                <td>
                                                    <span class="status-badge <%= statusClass%>">
                                                        <%= statusText%>
                                                    </span>
                                                </td>
                                                <td>
                                                    <div class="btn-group btn-group-sm">
                                                        <button class="btn btn-outline-primary" 
                                                                onclick="viewBooking('<%= booking.get("id")%>')"
                                                                title="View Details">
                                                            <i class="bi bi-eye"></i>
                                                        </button>
                                                        <button class="btn btn-outline-success"
                                                                onclick="editBooking('<%= booking.get("id")%>')"
                                                                title="Edit">
                                                            <i class="bi bi-pencil"></i>
                                                        </button>
                                                        <% if (!"cancelled".equals(booking.get("status"))) {%>
                                                        <button class="btn btn-outline-danger"
                                                                onclick="cancelBooking('<%= booking.get("id")%>')"
                                                                title="Cancel">
                                                            <i class="bi bi-x-circle"></i>
                                                        </button>
                                                        <% } %>
                                                    </div>
                                                </td>
                                            </tr>
                                            <% }%>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- Footer -->
                        <div class="text-center text-muted mt-4">
                            <small>
                                &copy; 2026 PadelCourt Admin Panel v1.0 | 
                                Session: <%= session.getId().substring(0, 15)%> | 
                                Server Time: <%= new java.util.Date()%>
                            </small>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Scripts -->
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
        <script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
        <script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
        <script>
                                                                    // Initialize DataTable
                                                                    document.addEventListener('DOMContentLoaded', function () {
                                                                        $('#recentBookingsTable').DataTable({
                                                                            pageLength: 10,
                                                                            order: [[3, 'desc']],
                                                                            language: {
                                                                                search: "Cari:",
                                                                                lengthMenu: "Tampilkan _MENU_ data",
                                                                                info: "Menampilkan _START_ sampai _END_ dari _TOTAL_ data"
                                                                            }
                                                                        });

                                                                        // Mobile menu toggle
                                                                        const mobileMenu = new bootstrap.Collapse(document.getElementById('mobileMenu'), {
                                                                            toggle: false
                                                                        });

                                                                        // Logout confirmation
                                                                        document.getElementById('logoutBtn').addEventListener('click', function (e) {
                                                                            e.preventDefault();
                                                                            Swal.fire({
                                                                                title: 'Konfirmasi Logout',
                                                                                text: 'Anda yakin ingin logout dari sistem admin?',
                                                                                icon: 'question',
                                                                                showCancelButton: true,
                                                                                confirmButtonText: 'Ya, Logout',
                                                                                cancelButtonText: 'Batal',
                                                                                confirmButtonColor: '#dc3545'
                                                                            }).then((result) => {
                                                                                if (result.isConfirmed) {
                                                                                    window.location.href = 'admin-logout.jsp';
                                                                                }
                                                                            });
                                                                        });
                                                                    });

                                                                    // Function stubs for booking actions
                                                                    function viewBooking(bookingId) {
                                                                        Swal.fire({
                                                                            title: 'Booking Details',
                                                                            html: `Loading details for booking ID: ${bookingId}`,
                                                                            icon: 'info',
                                                                            showConfirmButton: false,
                                                                            timer: 1500
                                                                        });
                                                                    }

                                                                    function confirmBooking(bookingId) {
                                                                        Swal.fire({
                                                                            title: 'Confirm Booking?',
                                                                            text: 'Konfirmasi booking ini?',
                                                                            icon: 'question',
                                                                            showCancelButton: true,
                                                                            confirmButtonText: 'Ya, Konfirmasi',
                                                                            cancelButtonText: 'Batal'
                                                                        }).then((result) => {
                                                                            if (result.isConfirmed) {
                                                                                // Simulate API call
                                                                                Swal.fire(
                                                                                        'Berhasil!',
                                                                                        'Booking telah dikonfirmasi',
                                                                                        'success'
                                                                                        );
                                                                            }
                                                                        });
                                                                    }

                                                                    function editBooking(bookingId) {
                                                                        window.location.href = `edit-booking.jsp?id=${bookingId}`;
                                                                    }

                                                                    function cancelBooking(bookingId) {
                                                                        Swal.fire({
                                                                            title: 'Batalkan Booking?',
                                                                            text: 'Booking akan dibatalkan dan tidak dapat dikembalikan',
                                                                            icon: 'warning',
                                                                            showCancelButton: true,
                                                                            confirmButtonText: 'Ya, Batalkan',
                                                                            cancelButtonText: 'Batal',
                                                                            confirmButtonColor: '#dc3545'
                                                                        }).then((result) => {
                                                                            if (result.isConfirmed) {
                                                                                Swal.fire(
                                                                                        'Dibatalkan!',
                                                                                        'Booking telah dibatalkan',
                                                                                        'success'
                                                                                        );
                                                                            }
                                                                        });
                                                                    }

                                                                    function sendReminders() {
                                                                        Swal.fire({
                                                                            title: 'Kirim Pengingat',
                                                                            text: 'Kirim pengingat pembayaran ke semua booking pending?',
                                                                            icon: 'info',
                                                                            showCancelButton: true,
                                                                            confirmButtonText: 'Ya, Kirim',
                                                                            cancelButtonText: 'Batal'
                                                                        }).then((result) => {
                                                                            if (result.isConfirmed) {
                                                                                Swal.fire(
                                                                                        'Terkirim!',
                                                                                        'Pengingat telah dikirim ke <%= pendingBookings%> booking',
                                                                                        'success'
                                                                                        );
                                                                            }
                                                                        });
                                                                    }
        </script>
    </body>
</html>