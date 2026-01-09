<%-- 
    Document   : dashboard
    Created on : 6 Jan 2026, 16.12.25
    Author     : Lenovo
--%>

<%-- File: dashboard.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, java.text.SimpleDateFormat" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("index.jsp?halaman=home&error=login");
        return;
    }

    // Get user info
    String userName = (String) session.getAttribute("userName");
    if (userName == null) {
        userName = "Guest";
    }

    // Check if admin (simple check)
    boolean isAdmin = userId == 1; // Assuming user ID 1 is admin

    // Create dummy statistics
    int totalBookings = 24;
    int todayBookings = 3;
    int activeBookings = 8;
    int totalIncome = 5600000;

    // Recent bookings
    List<Map<String, Object>> recentBookings = new ArrayList<>();
    Calendar cal = Calendar.getInstance();
    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");

    for (int i = 1; i <= 5; i++) {
        Map<String, Object> booking = new HashMap<>();
        booking.put("id", 100 + i);
        booking.put("lapangan", "Lapangan " + (i % 3 + 1));
        booking.put("tanggal", sdf.format(cal.getTime()));
        booking.put("waktu", String.format("%02d:00 - %02d:00", 8 + i, 10 + i));
        booking.put("status", i % 3 == 0 ? "selesai" : i % 3 == 1 ? "booking" : "diproses");
        booking.put("harga", (i * 150000));
        recentBookings.add(booking);
        cal.add(Calendar.DATE, -1);
    }
%>

<style>
    .stats-card {
        border: none;
        border-radius: 15px;
        color: white;
        transition: transform 0.3s;
        overflow: hidden;
        position: relative;
    }
    .stats-card:hover {
        transform: translateY(-5px);
    }
    .stats-icon {
        position: absolute;
        right: 20px;
        bottom: 20px;
        opacity: 0.3;
        font-size: 3rem;
    }
    .dashboard-card {
        border: none;
        border-radius: 15px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        transition: 0.3s;
    }
    .dashboard-card:hover {
        box-shadow: 0 10px 25px rgba(0,0,0,0.12);
    }
    .quick-action {
        border: 2px solid #f8f9fa;
        border-radius: 10px;
        padding: 20px;
        text-align: center;
        cursor: pointer;
        transition: all 0.3s;
    }
    .quick-action:hover {
        border-color: #0d6efd;
        background-color: #f0f7ff;
        transform: translateY(-3px);
    }
    .chart-container {
        height: 300px;
        position: relative;
    }
    .user-avatar {
        width: 80px;
        height: 80px;
        border-radius: 50%;
        background: linear-gradient(135deg, #0d6efd, #0b5ed7);
        color: white;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 2rem;
        font-weight: bold;
        margin: 0 auto;
    }
    .badge-status {
        font-size: 0.7rem;
        padding: 3px 8px;
        border-radius: 10px;
    }
</style>

<div class="container-fluid py-4">
    <!-- Welcome Section -->
    <div class="row mb-4">
        <div class="col-12">
            <div class="card dashboard-card">
                <div class="card-body">
                    <div class="row align-items-center">
                        <div class="col-md-8">
                            <h3 class="mb-2">Selamat Datang, <%= userName%>!</h3>
                            <p class="text-muted mb-0">
                                <% if (isAdmin) { %>
                                Dashboard Admin - Pantau semua aktivitas booking
                                <% } else { %>
                                Dashboard Member - Kelola booking dan aktivitas Anda
                                <% }%>
                            </p>
                        </div>
                        <div class="col-md-4 text-md-end">
                            <div class="user-avatar">
                                <%= userName.substring(0, 1).toUpperCase()%>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Statistics Cards -->
    <div class="row mb-4">
        <div class="col-md-3">
            <div class="card stats-card" style="background: linear-gradient(135deg, #0d6efd, #0b5ed7);">
                <div class="card-body">
                    <h6 class="text-white-50">Total Booking</h6>
                    <h2 class="text-white"><%= totalBookings%></h2>
                    <p class="text-white-50 mb-0">All Time</p>
                    <i class="bi bi-calendar-check stats-icon"></i>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card stats-card" style="background: linear-gradient(135deg, #198754, #157347);">
                <div class="card-body">
                    <h6 class="text-white-50">Booking Hari Ini</h6>
                    <h2 class="text-white"><%= todayBookings%></h2>
                    <p class="text-white-50 mb-0">Today</p>
                    <i class="bi bi-calendar-day stats-icon"></i>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card stats-card" style="background: linear-gradient(135deg, #fd7e14, #e8590c);">
                <div class="card-body">
                    <h6 class="text-white-50">Active Bookings</h6>
                    <h2 class="text-white"><%= activeBookings%></h2>
                    <p class="text-white-50 mb-0">In Progress</p>
                    <i class="bi bi-clock stats-icon"></i>
                </div>
            </div>
        </div>

        <div class="col-md-3">
            <div class="card stats-card" style="background: linear-gradient(135deg, #6f42c1, #5a32a3);">
                <div class="card-body">
                    <h6 class="text-white-50">Total Income</h6>
                    <h2 class="text-white">Rp <%= String.format("%,d", totalIncome)%></h2>
                    <p class="text-white-50 mb-0">This Month</p>
                    <i class="bi bi-cash-coin stats-icon"></i>
                </div>
            </div>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="row mb-4">
        <div class="col-12">
            <div class="card dashboard-card">
                <div class="card-header">
                    <h5 class="mb-0">Aksi Cepat</h5>
                </div>
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-3">
                            <div class="quick-action" onclick="window.location.href = 'index.jsp?halaman=about'">
                                <i class="bi bi-plus-circle" style="font-size: 2rem; color: #0d6efd;"></i>
                                <h6 class="mt-3">Booking Baru</h6>
                                <p class="small text-muted">Buat booking lapangan baru</p>
                            </div>
                        </div>

                        <div class="col-md-3">
                            <div class="quick-action" onclick="window.location.href = 'index.jsp?halaman=booking-management'">
                                <i class="bi bi-calendar-check" style="font-size: 2rem; color: #198754;"></i>
                                <h6 class="mt-3">Lihat Booking</h6>
                                <p class="small text-muted">Kelola semua booking Anda</p>
                            </div>
                        </div>

                        <div class="col-md-3">
                            <div class="quick-action" onclick="window.location.href = 'index.jsp?halaman=payment'">
                                <i class="bi bi-credit-card" style="font-size: 2rem; color: #fd7e14;"></i>
                                <h6 class="mt-3">Pembayaran</h6>
                                <p class="small text-muted">Konfirmasi pembayaran</p>
                            </div>
                        </div>

                        <div class="col-md-3">
                            <div class="quick-action" onclick="showProfile()">
                                <i class="bi bi-person-circle" style="font-size: 2rem; color: #6f42c1;"></i>
                                <h6 class="mt-3">Profil Saya</h6>
                                <p class="small text-muted">Ubah data profil</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="row">
        <!-- Recent Bookings -->
        <div class="col-md-8">
            <div class="card dashboard-card h-100">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h5 class="mb-0">Booking Terbaru</h5>
                    <a href="index.jsp?halaman=booking-management" class="btn btn-sm btn-outline-primary">
                        Lihat Semua
                    </a>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Lapangan</th>
                                    <th>Tanggal</th>
                                    <th>Waktu</th>
                                    <th>Status</th>
                                    <th>Aksi</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Map<String, Object> booking : recentBookings) {
                                        String status = (String) booking.get("status");
                                        String statusClass = "";
                                        String statusText = "";

                                        switch (status) {
                                            case "booking":
                                                statusClass = "bg-warning text-dark";
                                                statusText = "Booking";
                                                break;
                                            case "diproses":
                                                statusClass = "bg-info text-white";
                                                statusText = "Diproses";
                                                break;
                                            case "selesai":
                                                statusClass = "bg-success text-white";
                                                statusText = "Selesai";
                                                break;
                                        }
                                %>
                                <tr>
                                    <td>#<%= booking.get("id")%></td>
                                    <td><%= booking.get("lapangan")%></td>
                                    <td><%= booking.get("tanggal")%></td>
                                    <td><%= booking.get("waktu")%></td>
                                    <td>
                                        <span class="badge <%= statusClass%> badge-status">
                                            <%= statusText%>
                                        </span>
                                    </td>
                                    <td>
                                        <button class="btn btn-sm btn-outline-primary" 
                                                onclick="viewBooking(<%= booking.get("id")%>)">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <!-- Calendar & Info -->
        <div class="col-md-4">
            <!-- Calendar -->
            <div class="card dashboard-card mb-4">
                <div class="card-header">
                    <h5 class="mb-0">Kalender</h5>
                </div>
                <div class="card-body">
                    <div id="miniCalendar"></div>
                </div>
            </div>

            <!-- System Info -->
            <div class="card dashboard-card">
                <div class="card-header">
                    <h5 class="mb-0">Informasi Sistem</h5>
                </div>
                <div class="card-body">
                    <div class="mb-3">
                        <h6>Status Server:</h6>
                        <div class="d-flex align-items-center">
                            <div class="bg-success rounded-circle me-2" style="width: 10px; height: 10px;"></div>
                            <span class="text-success">Online</span>
                        </div>
                    </div>

                    <div class="mb-3">
                        <h6>Terakhir Login:</h6>
                        <p class="text-muted mb-0">
                            <%= new SimpleDateFormat("dd MMM yyyy HH:mm").format(new Date())%>
                        </p>
                    </div>

                    <div class="mb-3">
                        <h6>Role:</h6>
                        <span class="badge <%= isAdmin ? "bg-danger" : "bg-primary"%>">
                            <%= isAdmin ? "Administrator" : "Member"%>
                        </span>
                    </div>

                    <% if (isAdmin) { %>
                    <div class="border-top pt-3">
                        <h6>Admin Tools:</h6>
                        <div class="d-grid gap-2">
                            <button class="btn btn-sm btn-outline-danger" onclick="manageUsers()">
                                <i class="bi bi-people"></i> Kelola User
                            </button>
                            <button class="btn btn-sm btn-outline-warning" onclick="manageLapangan()">
                                <i class="bi bi-gear"></i> Kelola Lapangan
                            </button>
                        </div>
                    </div>
                    <% }%>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function viewBooking(bookingId) {
        window.location.href = 'index.jsp?halaman=booking-detail&id=' + bookingId;
    }

    function showProfile() {
        alert('Fitur profil sedang dalam pengembangan');
        // window.location.href = 'index.jsp?halaman=profile';
    }

    function manageUsers() {
        alert('Fitur kelola user hanya untuk admin');
    }

    function manageLapangan() {
        alert('Fitur kelola lapangan hanya untuk admin');
    }

    // Initialize mini calendar
    document.addEventListener('DOMContentLoaded', function () {
        const today = new Date();
        const month = today.toLocaleString('id-ID', {month: 'long'});
        const year = today.getFullYear();

        const calendarHTML = `
            <div class="text-center mb-3">
                <h5 class="mb-0">${month} ${year}</h5>
            </div>
            <div class="table table-sm mb-0">
                <thead>
                    <tr>
                        <th class="text-center">M</th>
                        <th class="text-center">S</th>
                        <th class="text-center">S</th>
                        <th class="text-center">R</th>
                        <th class="text-center">K</th>
                        <th class="text-center">J</th>
                        <th class="text-center">S</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td class="text-center text-muted">28</td>
                        <td class="text-center text-muted">29</td>
                        <td class="text-center text-muted">30</td>
                        <td class="text-center">1</td>
                        <td class="text-center">2</td>
                        <td class="text-center">3</td>
                        <td class="text-center">4</td>
                    </tr>
                    <tr>
                        <td class="text-center">5</td>
                        <td class="text-center">6</td>
                        <td class="text-center">7</td>
                        <td class="text-center">8</td>
                        <td class="text-center">9</td>
                        <td class="text-center">10</td>
                        <td class="text-center">11</td>
                    </tr>
                    <tr>
                        <td class="text-center">12</td>
                        <td class="text-center">13</td>
                        <td class="text-center">14</td>
                        <td class="text-center">15</td>
                        <td class="text-center">16</td>
                        <td class="text-center bg-primary text-white rounded-circle">17</td>
                        <td class="text-center">18</td>
                    </tr>
                    <tr>
                        <td class="text-center">19</td>
                        <td class="text-center">20</td>
                        <td class="text-center">21</td>
                        <td class="text-center">22</td>
                        <td class="text-center">23</td>
                        <td class="text-center">24</td>
                        <td class="text-center">25</td>
                    </tr>
                    <tr>
                        <td class="text-center">26</td>
                        <td class="text-center">27</td>
                        <td class="text-center">28</td>
                        <td class="text-center">29</td>
                        <td class="text-center">30</td>
                        <td class="text-center">31</td>
                        <td class="text-center text-muted">1</td>
                    </tr>
                </tbody>
            </div>
        `;

        document.getElementById('miniCalendar').innerHTML = calendarHTML;
    });
</script>
