<%-- home.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Check login status
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = userId != null;
    String userName = (String) session.getAttribute("userName");
    if (userName == null) {
        userName = "Guest";
    }

    // Check admin login status
    Boolean isAdminLoggedIn = (Boolean) session.getAttribute("adminLoggedIn");
    String adminUsername = (String) session.getAttribute("adminUsername");

    // TAMBAHKAN INI: Deklarasi variabel isAdmin
    boolean isAdmin = false;

    // Logika untuk menentukan apakah user adalah admin
    if (isAdminLoggedIn != null && isAdminLoggedIn) {
        isAdmin = true;
    } else if (userId != null && "admin".equals(session.getAttribute("userRole"))) {
        isAdmin = true;
    }
%>

<div class="container py-5">
    <!-- Hero Section -->
    <div class="row align-items-center mb-5">
        <div class="col-md-6">
            <h1 class="display-4 fw-bold text-primary">
                ELITE PADEL <span class="text-success">EXPERIENCE</span>
            </h1>
            <p class="lead mt-3">
                Booking lapangan padel premium dengan mudah. Fasilitas lengkap, standar internasional, dan komunitas aktif.
            </p>
            <div class="mt-4">
                <a href="index.jsp?halaman=about" class="btn btn-primary btn-lg px-4 me-3">
                    <i class="bi bi-calendar-check me-2"></i> Booking Sekarang
                </a>
                <a href="index.jsp?halaman=community" class="btn btn-outline-primary btn-lg px-4">
                    <i class="bi bi-people me-2"></i> Join Community
                </a>
            </div>
        </div>
        <div class="col-md-6 text-center">
            <img src="images/pa1.svg" alt="Padel Court" class="img-fluid rounded shadow" style="max-height: 400px;">
        </div>
    </div>

    <!-- Welcome Message -->
    <% if (isLoggedIn) {%>
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <h4 class="alert-heading">Welcome back, <%= userName%>!</h4>
        <p>Selamat datang di Padel Community. Siap bermain hari ini?</p>
        <a href="index.jsp?halaman=dashboard" class="btn btn-success">Go to Dashboard</a>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% } %>

    <!-- Admin Welcome Message -->
    <% if (isAdminLoggedIn != null && isAdminLoggedIn) {%>
    <div class="alert alert-info alert-dismissible fade show" role="alert">
        <h4 class="alert-heading"><i class="bi bi-shield-check me-2"></i> Welcome, Admin <%= adminUsername%>!</h4>
        <p>Anda login sebagai administrator. Akses penuh ke sistem manajemen.</p>
        <div class="mt-2">
            <a href="index.jsp?halaman=admin-dashboard" class="btn btn-info me-2">
                <i class="bi bi-speedometer2 me-1"></i> Admin Dashboard
            </a>
            <a href="admin-logout.jsp" class="btn btn-outline-danger">
                <i class="bi bi-box-arrow-right me-1"></i> Logout Admin
            </a>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% } %>

    <!-- Quick Stats -->
    <div class="row g-4 mb-5">
        <div class="col-md-3">
            <div class="card text-center border-primary">
                <div class="card-body">
                    <i class="bi bi-calendar-check text-primary" style="font-size: 2.5rem;"></i>
                    <h3 class="mt-3">150+</h3>
                    <p class="text-muted">Bookings per Month</p>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-center border-success">
                <div class="card-body">
                    <i class="bi bi-people text-success" style="font-size: 2.5rem;"></i>
                    <h3 class="mt-3">500+</h3>
                    <p class="text-muted">Active Members</p>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-center border-warning">
                <div class="card-body">
                    <i class="bi bi-star text-warning" style="font-size: 2.5rem;"></i>
                    <h3 class="mt-3">4.9</h3>
                    <p class="text-muted">Average Rating</p>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-center border-info">
                <div class="card-body">
                    <i class="bi bi-award text-info" style="font-size: 2.5rem;"></i>
                    <h3 class="mt-3">6</h3>
                    <p class="text-muted">Courts Available</p>
                </div>
            </div>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="row mb-5">
        <div class="col-12">
            <h3 class="mb-4">Quick Actions</h3>
            <div class="row g-3">
                <div class="col-md-3">
                    <div class="card h-100 shadow-sm border-0">
                        <div class="card-body text-center">
                            <i class="bi bi-calendar-plus text-primary" style="font-size: 3rem;"></i>
                            <h5 class="mt-3">Booking Cepat</h5>
                            <p>Booking lapangan dalam 3 langkah mudah</p>
                            <a href="index.jsp?halaman=about" class="btn btn-outline-primary w-100">Book Now</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card h-100 shadow-sm border-0">
                        <div class="card-body text-center">
                            <i class="bi bi-whatsapp text-success" style="font-size: 3rem;"></i>
                            <h5 class="mt-3">Find Partner</h5>
                            <p>Cari partner bermain di komunitas</p>
                            <a href="index.jsp?halaman=community" class="btn btn-outline-success w-100">Find Now</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card h-100 shadow-sm border-0">
                        <div class="card-body text-center">
                            <i class="bi bi-trophy text-warning" style="font-size: 3rem;"></i>
                            <h5 class="mt-3">Join Tournament</h5>
                            <p>Ikuti turnamen padel bulanan</p>
                            <a href="index.jsp?halaman=community" class="btn btn-outline-warning w-100">View Events</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card h-100 shadow-sm border-0">
                        <div class="card-body text-center">
                            <i class="bi bi-shield-check text-danger" style="font-size: 3rem;"></i>
                            <h5 class="mt-3">Admin Panel</h5>
                            <p>Kelola sistem untuk administrator</p>
                            <% if (isAdmin) { %>
                            <a href="index.jsp?halaman=admin-dashboard" class="btn btn-danger w-100">
                                <i class="bi bi-speedometer2 me-1"></i> Dashboard
                            </a>
                            <% } else { %>
                            <button onclick="showLoginAlert('admin')" class="btn btn-outline-danger w-100">Admin Login</button>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Login Demo Section -->
    <div class="row">
        <div class="col-md-8 offset-md-2">
            <div class="card border-primary">
                <div class="card-header bg-primary text-white">
                    <h4 class="mb-0">Coba Semua Fitur</h4>
                </div>
                <div class="card-body text-center">
                    <%
                        boolean showDemoSection = true;

                        // Jangan tampilkan demo section jika sudah login
                        if (isLoggedIn || isAdmin) {
                            showDemoSection = false;
                        }
                    %>

                    <% if (showDemoSection) { %>
                    <p class="lead">Login dengan akun demo untuk mencoba semua fitur booking</p>
                    <div class="row g-3 mt-4">
                        <div class="col-md-6">
                            <button onclick="loginAs('member')" class="btn btn-primary btn-lg w-100">
                                <i class="bi bi-person me-2"></i> Login as Member
                            </button>
                            <p class="small text-muted mt-2">Akses booking & pembayaran</p>
                        </div>
                        <div class="col-md-6">
                            <button onclick="loginAs('admin')" class="btn btn-success btn-lg w-100">
                                <i class="bi bi-shield-check me-2"></i> Login as Admin
                            </button>
                            <p class="small text-muted mt-2">Akses dashboard admin lengkap</p>
                        </div>
                    </div>

                    <!-- Credentials Info -->
                    <div class="mt-4 p-3 bg-light rounded">
                        <h6><i class="bi bi-info-circle me-2"></i>Demo Credentials:</h6>
                        <div class="row mt-2">
                            <div class="col-md-6">
                                <p class="mb-1"><strong>Member:</strong></p>
                                <p class="mb-1 small">Username: <code>demo</code></p>
                                <p class="mb-1 small">Password: <code>demo123</code></p>
                            </div>
                            <div class="col-md-6">
                                <p class="mb-1"><strong>Admin:</strong></p>
                                <p class="mb-1 small">Username: <code>admin</code></p>
                                <p class="mb-1 small">Password: <code>admin123</code></p>
                            </div>
                        </div>
                    </div>
                    <% } else {
                        // Tampilkan status login
                        String userType = "";
                        String username = "";

                        if (isAdmin) {
                            userType = "Administrator";
                            username = (adminUsername != null) ? adminUsername : userName;
                        } else if (isLoggedIn) {
                            userType = "Member";
                            username = userName;
                        }
                    %>
                    <div class="alert alert-info">
                        <h5><i class="bi bi-check-circle me-2"></i> Anda sudah login!</h5>
                        <p>
                            Sebagai: <strong><%= username%></strong> | 
                            Role: <span class="badge bg-primary"><%= userType%></span>
                        </p>
                        <div class="mt-3">
                            <% if (isAdmin) { %>
                            <a href="index.jsp?halaman=admin-dashboard" class="btn btn-info me-2">
                                <i class="bi bi-speedometer2 me-1"></i> Admin Dashboard
                            </a>
                            <a href="index.jsp?halaman=about" class="btn btn-primary me-2">
                                <i class="bi bi-calendar-plus me-1"></i> Booking Lapangan
                            </a>
                            <a href="admin-logout.jsp" class="btn btn-outline-danger">
                                <i class="bi bi-box-arrow-right me-1"></i> Logout Admin
                            </a>
                            <% } else { %>
                            <a href="index.jsp?halaman=dashboard" class="btn btn-primary me-2">
                                <i class="bi bi-speedometer2 me-1"></i> Dashboard
                            </a>
                            <a href="index.jsp?halaman=about" class="btn btn-success me-2">
                                <i class="bi bi-calendar-plus me-1"></i> Booking Baru
                            </a>
                            <a href="index.jsp?action=logout" class="btn btn-outline-danger">
                                <i class="bi bi-box-arrow-right me-1"></i> Logout
                            </a>
                            <% } %>
                        </div>
                    </div>
                    <% }%>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function showLoginAlert(role) {
        const title = role === 'admin' ? 'Admin Login Required' : 'Login Required';
        const text = role === 'admin'
                ? 'Silakan login sebagai administrator untuk mengakses panel admin'
                : 'Silakan login terlebih dahulu untuk mengakses fitur ini';

        Swal.fire({
            title: title,
            text: text,
            icon: 'warning',
            confirmButtonText: 'Login Now',
            showCancelButton: true,
            cancelButtonText: 'Cancel'
        }).then((result) => {
            if (result.isConfirmed) {
                loginAs(role);
            }
        });
    }

    function loginAs(role) {
        if (role === 'member') {
            // Simulasi login member
            window.location.href = 'index.jsp?action=login&username=demo&password=demo123';
        } else if (role === 'admin') {
            // Redirect ke halaman login admin
            window.location.href = 'admin-login.jsp';
        }
    }
</script>

<!-- SweetAlert JS sudah include di index.jsp -->