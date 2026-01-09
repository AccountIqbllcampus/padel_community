<%-- 
    Document   : login
    Created on : 6 Jan 2026, 17.17.41
    Author     : Lenovo
--%>

<%-- login.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Redirect jika sudah login
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId != null) {
        response.sendRedirect("index.jsp?halaman=dashboard");
        return;
    }
%>

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card shadow">
                <div class="card-header bg-primary text-white">
                    <h4 class="mb-0 text-center">Login ke Padel Community</h4>
                </div>
                <div class="card-body">
                    <form id="loginForm">
                        <div class="mb-3">
                            <label for="email" class="form-label">Email</label>
                            <input type="email" class="form-control" id="email" 
                                   placeholder="nama@email.com" required>
                        </div>
                        <div class="mb-3">
                            <label for="password" class="form-label">Password</label>
                            <input type="password" class="form-control" id="password" 
                                   placeholder="Password" required>
                        </div>
                        <div class="mb-3 form-check">
                            <input type="checkbox" class="form-check-input" id="remember">
                            <label class="form-check-label" for="remember">Ingat saya</label>
                        </div>
                        <div class="d-grid">
                            <button type="submit" class="btn btn-primary btn-lg">
                                <i class="bi bi-box-arrow-in-right me-2"></i> Login
                            </button>
                        </div>
                    </form>

                    <hr class="my-4">

                    <div class="text-center">
                        <p class="mb-3">Atau login dengan akun demo:</p>
                        <div class="row g-3">
                            <div class="col-6">
                                <button onclick="loginAs('member')" class="btn btn-outline-primary w-100">
                                    <i class="bi bi-person me-2"></i> Member
                                </button>
                            </div>
                            <div class="col-6">
                                <button onclick="loginAs('admin')" class="btn btn-outline-success w-100">
                                    <i class="bi bi-shield-check me-2"></i> Admin
                                </button>
                            </div>
                        </div>
                    </div>

                    <div class="mt-4 text-center">
                        <p class="text-muted">
                            Belum punya akun? 
                            <a href="#" onclick="showRegister()">Daftar di sini</a>
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    document.getElementById('loginForm').addEventListener('submit', function (e) {
        e.preventDefault();
        const email = document.getElementById('email').value;
        const password = document.getElementById('password').value;

        // Simple validation
        if (!email || !password) {
            alert('Harap isi email dan password');
            return;
        }

        // Simulate login
        alert('Login berhasil! Menggunakan akun demo.');
        loginAs('member');
    });

    function loginAs(role) {
        if (role === 'member') {
            window.location.href = 'index.jsp?halaman=dashboard&login=demo';
        } else if (role === 'admin') {
            window.location.href = 'index.jsp?halaman=dashboard&login=admin';
        }
    }

    function showRegister() {
        alert('Fitur registrasi akan segera hadir!');
    }
</script>