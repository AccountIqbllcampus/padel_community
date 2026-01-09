<%-- 
    Document   : admin-login
    Created on : 9 Jan 2026, 22.47.35
    Author     : Lenovo
--%>

<%-- admin-login.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Cek jika sudah login
    Boolean isAdminLoggedIn = (Boolean) session.getAttribute("adminLoggedIn");
    if (isAdminLoggedIn != null && isAdminLoggedIn) {
        response.sendRedirect("index.jsp?halaman=admin-dashboard");
        return;
    }
%>

<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Login Admin - PadelCourt</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
        <style>
            body {
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            }

            .login-container {
                max-width: 450px;
                width: 100%;
                margin: 0 auto;
                padding: 20px;
            }

            .login-card {
                background: white;
                border-radius: 20px;
                box-shadow: 0 20px 40px rgba(0,0,0,0.1);
                overflow: hidden;
            }

            .login-header {
                background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
                color: white;
                padding: 30px;
                text-align: center;
            }

            .login-body {
                padding: 30px;
            }

            .form-control {
                border: 2px solid #e1e5eb;
                border-radius: 10px;
                padding: 12px 15px;
                font-size: 16px;
                transition: all 0.3s;
            }

            .form-control:focus {
                border-color: #0d6efd;
                box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.25);
            }

            .input-group-text {
                background: #f8f9fa;
                border: 2px solid #e1e5eb;
                border-right: none;
            }

            .password-toggle {
                background: #f8f9fa;
                border: 2px solid #e1e5eb;
                border-left: none;
                cursor: pointer;
            }

            .password-toggle:hover {
                background: #e9ecef;
            }

            .btn-login {
                background: linear-gradient(135deg, #0d6efd 0%, #0dcaf0 100%);
                border: none;
                color: white;
                padding: 14px;
                font-weight: 600;
                border-radius: 10px;
                transition: all 0.3s;
            }

            .btn-login:hover {
                transform: translateY(-3px);
                box-shadow: 0 7px 15px rgba(13, 110, 253, 0.3);
            }

            .login-footer {
                padding: 20px 30px;
                text-align: center;
                background: #f8f9fa;
                border-top: 1px solid #e9ecef;
            }
        </style>
    </head>
    <body>
        <div class="login-container">
            <div class="login-card">
                <!-- Header -->
                <div class="login-header">
                    <i class="bi bi-shield-lock" style="font-size: 3.5rem;"></i>
                    <h2 class="mt-3">Admin Panel</h2>
                    <p class="mb-0 opacity-75">PadelCourt Management System</p>
                </div>

                <!-- Body -->
                <div class="login-body">
                    <form id="loginForm" method="POST" action="admin-auth.jsp">
                        <div class="mb-4">
                            <label class="form-label fw-bold">Username Admin</label>
                            <div class="input-group">
                                <span class="input-group-text">
                                    <i class="bi bi-person-fill"></i>
                                </span>
                                <input type="text" class="form-control" name="username" 
                                       placeholder="Masukkan username admin" required>
                            </div>
                        </div>

                        <div class="mb-4">
                            <label class="form-label fw-bold">Password</label>
                            <div class="input-group">
                                <span class="input-group-text">
                                    <i class="bi bi-key-fill"></i>
                                </span>
                                <input type="password" class="form-control" name="password" 
                                       id="password" placeholder="Masukkan password" required>
                                <span class="input-group-text password-toggle" onclick="togglePassword()">
                                    <i class="bi bi-eye" id="eyeIcon"></i>
                                </span>
                            </div>
                        </div>

                        <!-- Error message display -->
                        <%
                            String error = request.getParameter("error");
                            if (error != null) {
                        %>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="bi bi-exclamation-triangle-fill me-2"></i>
                            <strong>Login Gagal!</strong> 
                            <%= error.equals("invalid") ? "Username atau password salah"
                                : error.equals("timeout") ? "Sesi habis, silakan login kembali"
                                : "Terjadi kesalahan"%>
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% } %>

                        <!-- Success message (after logout) -->
                        <%
                            String logout = request.getParameter("logout");
                            if (logout != null && logout.equals("success")) {
                        %>
                        <div class="alert alert-success alert-dismissible fade show" role="alert">
                            <i class="bi bi-check-circle-fill me-2"></i>
                            <strong>Logout Berhasil!</strong> Anda telah keluar dari sistem.
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <% }%>

                        <div class="d-grid gap-2">
                            <button type="submit" class="btn btn-login btn-lg">
                                <i class="bi bi-box-arrow-in-right me-2"></i>Login ke Dashboard
                            </button>
                        </div>

                        <!-- Demo Credentials -->
                        <div class="mt-4 p-3 bg-light rounded">
                            <h6 class="mb-2"><i class="bi bi-info-circle me-2"></i>Demo Credentials</h6>
                            <p class="mb-1 small">Username: <code>admin</code></p>
                            <p class="mb-0 small">Password: <code>admin123</code></p>
                        </div>
                    </form>
                </div>

                <!-- Footer -->
                <div class="login-footer">
                    <a href="index.jsp" class="text-decoration-none text-primary">
                        <i class="bi bi-arrow-left me-1"></i>Kembali ke Website
                    </a>
                    <div class="mt-2">
                        <small class="text-muted">&copy; 2026 PadelCourt. All rights reserved.</small>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
        <script>
                                    function togglePassword() {
                                        const passwordInput = document.getElementById('password');
                                        const eyeIcon = document.getElementById('eyeIcon');

                                        if (passwordInput.type === 'password') {
                                            passwordInput.type = 'text';
                                            eyeIcon.className = 'bi bi-eye-slash';
                                        } else {
                                            passwordInput.type = 'password';
                                            eyeIcon.className = 'bi bi-eye';
                                        }
                                    }

                                    // Auto focus on username field
                                    document.addEventListener('DOMContentLoaded', function () {
                                        document.querySelector('input[name="username"]').focus();
                                    });
        </script>
    </body>
</html>