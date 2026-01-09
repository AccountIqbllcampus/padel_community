<%-- menu.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Cek status login
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = userId != null;
    boolean isAdmin = "admin".equals(session.getAttribute("userRole"));
%>

<!-- Navigation Menu -->
<nav class="navbar navbar-expand-lg navbar-light bg-white shadow-sm mb-4">
    <div class="container">
        <!-- Brand Logo -->
        <a class="navbar-brand fw-bold text-primary" href="index.jsp?halaman=home">
            <i class="bi bi-person-arms-up me-2"></i>Padel<span class="text-success">Community</span>
        </a>

        <!-- Mobile Toggle -->
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>

        <!-- Menu Items -->
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav me-auto">
                <!-- Home -->
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp?halaman=home">
                        <i class="bi bi-house-door me-1"></i> Beranda
                    </a>
                </li>

                <!-- Lapangan -->
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp?halaman=about">
                        <i class="bi bi-calendar-check me-1"></i> Booking Lapangan
                    </a>
                </li>

                <!-- Community -->
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp?halaman=community">
                        <i class="bi bi-people me-1"></i> Komunitas
                    </a>
                </li>

                <!-- How to Book -->
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp?halaman=how-to-booking">
                        <i class="bi bi-question-circle me-1"></i> Cara Booking
                    </a>
                </li>

                <!-- Contact -->
                <li class="nav-item">
                    <a class="nav-link" href="index.jsp?halaman=contact">
                        <i class="bi bi-telephone me-1"></i> Contact
                    </a>
                </li>

                <!-- ADMIN MENU (hanya muncul untuk admin) -->
                <% if (isAdmin) { %>
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle" href="dashboard.jsp" role="button" data-bs-toggle="dropdown">
                        <i class="bi bi-shield-check me-1"></i> Admin
                    </a>
                    <ul class="dropdown-menu">
                        <li><a class="dropdown-item" href="index.jsp?halaman=dashboard">
                                <i class="bi bi-speedometer2 me-2"></i> Dashboard
                            </a></li>
                        <li><hr class="dropdown-divider"></li>
                        
                        <li><a class="dropdown-item" href="index.jsp?halaman=jenis">
                            <i class="bi bi-tags me-2"></i> Data Jenis
                        </a></li>
                        <li><a class="dropdown-item" href="index.jsp?halaman=produk">
                            <i class="bi bi-box-seam me-2"></i> Data Produk
                        </a></li>
                        
                        <li><a class="dropdown-item disabled text-muted">
                                <i class="bi bi-tags me-2"></i> Data Jenis (Coming Soon)
                            </a></li>
                        <li><a class="dropdown-item disabled text-muted">
                                <i class="bi bi-box-seam me-2"></i> Data Produk (Coming Soon)
                            </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="index.jsp?halaman=booking-management">
                                <i class="bi bi-calendar-check me-2"></i> Kelola Booking
                            </a></li>
                    </ul>
                </li>
                <% } %>
            </ul>

            <!-- Right Side: User/Auth -->
            <div class="navbar-nav">
                <% if (isLoggedIn) {%>
                <!-- User is logged in -->
                <li class="nav-item dropdown">
                    <a class="nav-link dropdown-toggle d-flex align-items-center" href="#" role="button" data-bs-toggle="dropdown">
                        <div class="bg-primary rounded-circle d-flex align-items-center justify-content-center me-2" 
                             style="width: 32px; height: 32px;">
                            <i class="bi bi-person text-white"></i>
                        </div>
                        <span class="fw-medium">
                            <%= session.getAttribute("userName")%>
                            <% if (isAdmin) { %>
                            <span class="badge bg-danger ms-1">Admin</span>
                            <% } else { %>
                            <span class="badge bg-primary ms-1">Member</span>
                            <% } %>
                        </span>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="index.jsp?halaman=dashboard">
                                <i class="bi bi-speedometer2 me-2"></i> Dashboard
                            </a></li>
                        <li><a class="dropdown-item" href="index.jsp?halaman=booking-management">
                                <i class="bi bi-calendar-check me-2"></i> Booking Saya
                            </a></li>
                        <li><a class="dropdown-item" href="index.jsp?halaman=user-profile">
                                <i class="bi bi-person-circle me-2"></i> Profil Saya
                            </a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="index.jsp?action=logout">
                                <i class="bi bi-box-arrow-right me-2"></i> Logout
                            </a></li>
                    </ul>
                </li>
                <% } else { %>
                <!-- User not logged in -->
                <li class="nav-item">
                    <a class="nav-link" href="#" onclick="loginAs('member')">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Login Demo
                    </a>
                </li>
                <li class="nav-item ms-2">
                    <a class="btn btn-primary" href="index.jsp?halaman=about">
                        <i class="bi bi-calendar-plus me-1"></i> Booking Sekarang
                    </a>
                </li>
                <% }%>
            </div>
        </div>
    </div>
</nav>

<!-- Script untuk login demo -->
<script>
    function loginAs(role) {
        if (role === 'member') {
            window.location.href = 'index.jsp?halaman=dashboard&login=demo';
        } else if (role === 'admin') {
            window.location.href = 'index.jsp?halaman=dashboard&login=admin';
        }
    }
</script>