<%-- index.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Handle demo login untuk member
    String action = request.getParameter("action");
    if ("login".equals(action)) {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // Demo credentials check
        if ("demo".equals(username) && "demo123".equals(password)) {
            session.setAttribute("userId", 999);
            session.setAttribute("userName", "Demo User");
            session.setAttribute("userRole", "member");
            response.sendRedirect("index.jsp?halaman=dashboard");
        }
    } else if ("logout".equals(action)) {
        // Logout member
        session.removeAttribute("userId");
        session.removeAttribute("userName");
        session.removeAttribute("userRole");
        response.sendRedirect("index.jsp");
    }

    // Get current page
    String halaman = request.getParameter("halaman");
    if (halaman == null)
        halaman = "home";
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>PadelCourt - <%= halaman.substring(0, 1).toUpperCase() + halaman.substring(1)%></title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
        <style>
            .navbar-brand {
                font-weight: 700;
                font-size: 1.5rem;
            }
            .nav-link.active {
                font-weight: 600;
                color: #0d6efd !important;
            }
            .profile-dropdown {
                min-width: 200px;
            }
            .footer {
                background-color: #f8f9fa;
                border-top: 1px solid #e9ecef;
            }
        </style>
    </head>
    <body>
        <!-- Navbar -->
        <nav class="navbar navbar-expand-lg navbar-light bg-white shadow-sm sticky-top">
            <div class="container">
                <a class="navbar-brand text-primary" href="index.jsp">
                    <i class="bi bi-hurricane me-2"></i>PadelCourt
                </a>

                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>

                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav me-auto">
                        <li class="nav-item">
                            <a class="nav-link <%= "home".equals(halaman) ? "active" : ""%>" href="index.jsp">
                                <i class="bi bi-house-door me-1"></i>Home
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link <%= "about".equals(halaman) ? "active" : ""%>" href="index.jsp?halaman=about">
                                <i class="bi bi-calendar-check me-1"></i>Booking
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link <%= "how-to-booking".equals(halaman) ? "active" : ""%>" href="index.jsp?halaman=how-to-booking">
                                <i class="bi bi-info-circle me-1"></i>How to Book
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link <%= "community".equals(halaman) ? "active" : ""%>" href="index.jsp?halaman=community">
                                <i class="bi bi-people me-1"></i>Community
                            </a>
                        </li>
                    </ul>

                    <!-- Di dalam navbar index.jsp -->
                    <div class="d-flex align-items-center">
                        <!-- Admin Button -->
                        <%
                            Boolean isAdminLoggedIn = (Boolean) session.getAttribute("adminLoggedIn");
                            Integer userId = (Integer) session.getAttribute("userId");
                            String userRole = (String) session.getAttribute("userRole");

                            boolean isAdmin = false;
                            String adminName = "";

                            if (isAdminLoggedIn != null && isAdminLoggedIn) {
                                isAdmin = true;
                                adminName = (String) session.getAttribute("adminUsername");
                            } else if (userId != null && "admin".equals(userRole)) {
                                isAdmin = true;
                                adminName = (String) session.getAttribute("userName");
                            }

                            if (isAdmin) {
                        %>
                        <div class="dropdown me-2">
                            <button class="btn btn-info btn-sm dropdown-toggle" type="button" 
                                    data-bs-toggle="dropdown">
                                <i class="bi bi-shield-check me-1"></i>
                                Admin: <%= adminName%>
                            </button>
                            <ul class="dropdown-menu dropdown-menu-end">
                                <li><h6 class="dropdown-header">Admin Panel</h6></li>
                                <li><a class="dropdown-item" href="index.jsp?halaman=admin-dashboard">
                                        <i class="bi bi-speedometer2 me-2"></i>Dashboard
                                    </a></li>
                                <li><a class="dropdown-item" href="index.jsp?halaman=admin-manage-booking">
                                        <i class="bi bi-calendar-check me-2"></i>Kelola Booking
                                    </a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item text-danger" href="admin-logout.jsp">
                                        <i class="bi bi-box-arrow-right me-2"></i>Logout Admin
                                    </a></li>
                            </ul>
                        </div>
                        <% } else { %>
                        <a href="admin-login.jsp" class="btn btn-outline-primary btn-sm me-2">
                            <i class="bi bi-person-lock me-1"></i>Admin
                        </a>
                        <% } %>

                        <!-- User Profile (untuk member) -->
                        <% if (userId != null && !isAdmin) {
                                String userName = (String) session.getAttribute("userName");
                        %>
                        <div class="dropdown">
                            <button class="btn btn-outline-success btn-sm dropdown-toggle" type="button" 
                                    data-bs-toggle="dropdown">
                                <i class="bi bi-person-circle me-1"></i>
                                <%= userName%>
                            </button>
                            <ul class="dropdown-menu dropdown-menu-end">
                                <li><h6 class="dropdown-header">My Account</h6></li>
                                <li><a class="dropdown-item" href="index.jsp?halaman=dashboard">
                                        <i class="bi bi-speedometer2 me-2"></i>Dashboard
                                    </a></li>
                                <li><a class="dropdown-item" href="index.jsp?halaman=booking-management">
                                        <i class="bi bi-calendar-week me-2"></i>My Bookings
                                    </a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item text-danger" href="index.jsp?action=logout">
                                        <i class="bi bi-box-arrow-right me-2"></i>Logout
                                    </a></li>
                            </ul>
                        </div>
                        <% } else if (!isAdmin) { %>
                        <button onclick="loginAs('member')" class="btn btn-primary btn-sm">
                            <i class="bi bi-box-arrow-in-right me-1"></i>Login
                        </button>
                        <% } %>
                    </div>
                    </nav>

                    <!-- Main Content -->
                    <main>
                        <%
                            // Include halaman yang sesuai
                            String pageToInclude = halaman + ".jsp";
                        %>
                        <jsp:include page="<%= pageToInclude%>" />
                    </main>

                    <!-- Footer -->
                    <footer class="footer py-4 mt-5">
                        <div class="container">
                            <div class="row">
                                <div class="col-md-4">
                                    <h5><i class="bi bi-hurricane me-2"></i>PadelCourt</h5>
                                    <p>Booking lapangan padel premium dengan pengalaman terbaik.</p>
                                </div>
                                <div class="col-md-4">
                                    <h5>Quick Links</h5>
                                    <ul class="list-unstyled">
                                        <li><a href="index.jsp" class="text-decoration-none">Home</a></li>
                                        <li><a href="index.jsp?halaman=about" class="text-decoration-none">Booking</a></li>
                                        <li><a href="admin-login.jsp" class="text-decoration-none">Admin Login</a></li>
                                    </ul>
                                </div>
                                <div class="col-md-4">
                                    <h5>Contact</h5>
                                    <p><i class="bi bi-geo-alt me-2"></i> Jakarta, Indonesia</p>
                                    <p><i class="bi bi-telephone me-2"></i> (021) 1234-5678</p>
                                    <p><i class="bi bi-envelope me-2"></i> info@padelcourt.com</p>
                                </div>
                            </div>
                            <hr class="my-3">
                            <div class="text-center">
                                <small>&copy; 2026 PadelCourt. All rights reserved.</small>
                            </div>
                        </div>
                    </footer>

                    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
                    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
                    <script>
                    function loginAs(role) {
                        if (role === 'member') {
                            // Show login modal or redirect
                            window.location.href = 'index.jsp?action=login&username=demo&password=demo123';
                        } else if (role === 'admin') {
                            window.location.href = 'admin-login.jsp';
                        }
                    }

                    // Show success alert if redirected from booking
                    document.addEventListener('DOMContentLoaded', function () {
                        const urlParams = new URLSearchParams(window.location.search);
                        if (urlParams.has('success')) {
                            Swal.fire({
                                title: 'Booking Berhasil!',
                                text: 'Pembayaran Anda telah dikonfirmasi.',
                                icon: 'success',
                                confirmButtonText: 'OK'
                            });
                        }
                    });
                    </script>
                    </body>
                    </html>