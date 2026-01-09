<%-- 
    Document   : user-profile
    Created on : 6 Jan 2026, 16.14.36
    Author     : Lenovo
--%>

<%-- File: user-profile.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("index.jsp?halaman=home&error=login");
        return;
    }

    // Get user info from session
    String userName = (String) session.getAttribute("userName");
    if (userName == null) {
        userName = "Guest";
    }

    // Get user email and phone from session or set default
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        userEmail = "user@example.com";
    }

    String userPhone = (String) session.getAttribute("userPhone");
    if (userPhone == null)
        userPhone = "0812-3456-7890";
%>

<style>
    .profile-card {
        border: none;
        border-radius: 15px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        transition: 0.3s;
    }
    .profile-card:hover {
        box-shadow: 0 10px 25px rgba(0,0,0,0.12);
    }
    .profile-avatar {
        width: 120px;
        height: 120px;
        border-radius: 50%;
        background: linear-gradient(135deg, #0d6efd, #0b5ed7);
        color: white;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 3rem;
        font-weight: bold;
        margin: 0 auto 20px;
    }
    .info-item {
        border-bottom: 1px solid #f0f0f0;
        padding: 15px 0;
    }
    .info-item:last-child {
        border-bottom: none;
    }
    .edit-btn {
        position: absolute;
        right: 20px;
        top: 20px;
    }
    .tab-content {
        padding: 20px;
        background-color: white;
        border-radius: 0 0 15px 15px;
    }
    .nav-tabs .nav-link {
        border: none;
        color: #6c757d;
        font-weight: 500;
        padding: 12px 25px;
    }
    .nav-tabs .nav-link.active {
        color: #0d6efd;
        border-bottom: 3px solid #0d6efd;
        background-color: transparent;
    }
</style>

<div class="container py-4">
    <div class="row">
        <!-- Profile Sidebar -->
        <div class="col-md-4">
            <div class="card profile-card sticky-top" style="top: 20px;">
                <div class="card-body text-center">
                    <div class="profile-avatar">
                        <%= userName.substring(0, 1).toUpperCase()%>
                    </div>

                    <h4><%= userName%></h4>
                    <p class="text-muted">Member Padel Community</p>

                    <div class="d-grid gap-2 mt-4">
                        <button class="btn btn-primary" onclick="editProfile()">
                            <i class="bi bi-pencil-square me-2"></i> Edit Profil
                        </button>
                        <button class="btn btn-outline-danger" onclick="logout()">
                            <i class="bi bi-box-arrow-right me-2"></i> Logout
                        </button>
                    </div>

                    <div class="mt-4 pt-3 border-top">
                        <h6>Member Sejak</h6>
                        <p class="text-muted">Januari 2024</p>
                    </div>
                </div>
            </div>
        </div>

        <!-- Main Content -->
        <div class="col-md-8">
            <!-- Tabs -->
            <ul class="nav nav-tabs" id="profileTab" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="info-tab" data-bs-toggle="tab" 
                            data-bs-target="#info" type="button">Informasi Profil</button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="booking-tab" data-bs-toggle="tab" 
                            data-bs-target="#booking" type="button">Riwayat Booking</button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="settings-tab" data-bs-toggle="tab" 
                            data-bs-target="#settings" type="button">Pengaturan</button>
                </li>
            </ul>

            <!-- Tab Content -->
            <div class="tab-content profile-card">
                <!-- Informasi Profil Tab -->
                <div class="tab-pane fade show active" id="info">
                    <h5 class="mb-4">Informasi Profil</h5>

                    <div class="info-item">
                        <div class="row">
                            <div class="col-md-3">
                                <strong>Nama Lengkap</strong>
                            </div>
                            <div class="col-md-9">
                                <%= userName%>
                            </div>
                        </div>
                    </div>

                    <div class="info-item">
                        <div class="row">
                            <div class="col-md-3">
                                <strong>Email</strong>
                            </div>
                            <div class="col-md-9">
                                <%= userEmail%>
                            </div>
                        </div>
                    </div>

                    <div class="info-item">
                        <div class="row">
                            <div class="col-md-3">
                                <strong>No. Telepon</strong>
                            </div>
                            <div class="col-md-9">
                                <%= userPhone%>
                            </div>
                        </div>
                    </div>

                    <div class="info-item">
                        <div class="row">
                            <div class="col-md-3">
                                <strong>Alamat</strong>
                            </div>
                            <div class="col-md-9">
                                Jl. Contoh No. 123, Jakarta
                            </div>
                        </div>
                    </div>

                    <div class="info-item">
                        <div class="row">
                            <div class="col-md-3">
                                <strong>Member ID</strong>
                            </div>
                            <div class="col-md-9">
                                PC<%= String.format("%04d", userId)%>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Riwayat Booking Tab -->
                <div class="tab-pane fade" id="booking">
                    <h5 class="mb-4">Riwayat Booking</h5>

                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Lapangan</th>
                                    <th>Tanggal</th>
                                    <th>Status</th>
                                    <th>Aksi</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    // Dummy booking history
                                    String[][] bookings = {
                                        {"101", "The Smash", "10 Jan 2024", "Selesai"},
                                        {"102", "Grand Slam", "12 Jan 2024", "Selesai"},
                                        {"103", "The Volley", "15 Jan 2024", "Booking"},
                                        {"104", "Match Point", "18 Jan 2024", "Diproses"}
                                    };

                                    for (String[] booking : bookings) {
                                        String statusClass = "";
                                        switch (booking[3]) {
                                            case "Selesai":
                                                statusClass = "bg-success";
                                                break;
                                            case "Booking":
                                                statusClass = "bg-warning text-dark";
                                                break;
                                            case "Diproses":
                                                statusClass = "bg-info";
                                                break;
                                        }
                                %>
                                <tr>
                                    <td>#<%= booking[0]%></td>
                                    <td><%= booking[1]%></td>
                                    <td><%= booking[2]%></td>
                                    <td>
                                        <span class="badge <%= statusClass%>">
                                            <%= booking[3]%>
                                        </span>
                                    </td>
                                    <td>
                                        <button class="btn btn-sm btn-outline-primary">
                                            <i class="bi bi-eye"></i>
                                        </button>
                                    </td>
                                </tr>
                                <% }%>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- Pengaturan Tab -->
                <div class="tab-pane fade" id="settings">
                    <h5 class="mb-4">Pengaturan Akun</h5>

                    <form id="settingsForm">
                        <div class="mb-3">
                            <label class="form-label">Email Notifikasi</label>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" id="emailBooking" checked>
                                <label class="form-check-label" for="emailBooking">
                                    Konfirmasi booking & pembayaran
                                </label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" id="emailPromo" checked>
                                <label class="form-check-label" for="emailPromo">
                                    Promo & penawaran khusus
                                </label>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Notifikasi WhatsApp</label>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" id="waReminder" checked>
                                <label class="form-check-label" for="waReminder">
                                    Reminder booking 1 hari sebelumnya
                                </label>
                            </div>
                        </div>

                        <div class="mb-4">
                            <label class="form-label">Bahasa</label>
                            <select class="form-select" id="language">
                                <option selected>Bahasa Indonesia</option>
                                <option>English</option>
                            </select>
                        </div>

                        <div class="d-grid gap-2">
                            <button type="button" class="btn btn-primary" onclick="saveSettings()">
                                <i class="bi bi-check-circle me-2"></i> Simpan Pengaturan
                            </button>
                        </div>
                    </form>

                    <div class="mt-5 pt-4 border-top">
                        <h6 class="text-danger">Zona Berbahaya</h6>
                        <p class="text-muted small">Hapus akun Anda secara permanen</p>
                        <button class="btn btn-outline-danger btn-sm" onclick="deleteAccount()">
                            <i class="bi bi-trash me-1"></i> Hapus Akun
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function editProfile() {
        // Show edit modal
        alert('Fitur edit profil sedang dalam pengembangan');
    }

    function logout() {
        if (confirm('Apakah Anda yakin ingin logout?')) {
            window.location.href = 'index.jsp?halaman=home&action=logout';
        }
    }

    function saveSettings() {
        const emailBooking = document.getElementById('emailBooking').checked;
        const emailPromo = document.getElementById('emailPromo').checked;
        const waReminder = document.getElementById('waReminder').checked;
        const language = document.getElementById('language').value;

        // Show loading
        const btn = document.querySelector('#settingsForm button');
        const originalText = btn.innerHTML;
        btn.disabled = true;
        btn.innerHTML = '<i class="bi bi-hourglass-split me-2"></i>Menyimpan...';

        // Simulate API call
        setTimeout(() => {
            btn.disabled = false;
            btn.innerHTML = originalText;
            alert('Pengaturan berhasil disimpan!');
        }, 1000);
    }

    function deleteAccount() {
        if (confirm('PERINGATAN!\n\nAkun Anda akan dihapus permanen.\nSemua data booking akan hilang.\n\nApakah Anda yakin?')) {
            alert('Fitur hapus akun sedang dalam pengembangan');
        }
    }
</script>
