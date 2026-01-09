<%-- 
    Document   : admin-lapangan
    Created on : 8 Jan 2026, 09.36.43
    Author     : Lenovo
--%>

<%-- admin-lapangan.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Check if user is admin
    Integer userId = (Integer) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    if (userId == null || !"admin".equals(userRole)) {
        response.sendRedirect("index.jsp?halaman=home&error=access_denied");
        return;
    }

    // Handle actions
    String action = request.getParameter("action");
    if ("delete".equals(action)) {
        String id = request.getParameter("id");
        session.setAttribute("message", "Lapangan #" + id + " telah dihapus");
        response.sendRedirect("index.jsp?halaman=admin-lapangan");
        return;
    }

    // Dummy data for lapangan (in real app, from database)
    java.util.List<java.util.Map<String, Object>> lapanganList = new java.util.ArrayList<>();

    String[][] lapanganData = {
        {"1", "The Smash", "Indoor", "150000", "tersedia"},
        {"2", "The Volley", "Outdoor", "120000", "tersedia"},
        {"3", "Grand Slam", "VIP Indoor", "250000", "maintenance"},
        {"4", "Match Point", "Standard", "130000", "tersedia"}
    };

    for (String[] data : lapanganData) {
        java.util.Map<String, Object> lapangan = new java.util.HashMap<>();
        lapangan.put("id", data[0]);
        lapangan.put("nama", data[1]);
        lapangan.put("jenis", data[2]);
        lapangan.put("harga", Integer.parseInt(data[3]));
        lapangan.put("status", data[4]);
        lapanganList.add(lapangan);
    }
%>

<style>
    .table-actions {
        white-space: nowrap;
    }
    .status-badge {
        font-size: 0.75rem;
        padding: 5px 10px;
        border-radius: 10px;
    }
    .status-available {
        background: #d1e7dd;
        color: #0f5132;
    }
    .status-booked {
        background: #fff3cd;
        color: #856404;
    }
    .status-maintenance {
        background: #f8d7da;
        color: #842029;
    }
</style>

<div class="container-fluid py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2 class="fw-bold mb-0">Kelola Data Lapangan</h2>
            <p class="text-muted mb-0">Tambah, edit, dan hapus data lapangan</p>
        </div>
        <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addModal">
            <i class="bi bi-plus-circle me-2"></i> Tambah Lapangan
        </button>
    </div>

    <!-- Messages -->
    <% if (session.getAttribute("message") != null) {%>
    <div class="alert alert-success alert-dismissible fade show mb-4">
        <%= session.getAttribute("message")%>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% session.removeAttribute("message");
        } %>

    <!-- Lapangan Table -->
    <div class="card">
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead class="table-light">
                        <tr>
                            <th>ID</th>
                            <th>Nama Lapangan</th>
                            <th>Jenis</th>
                            <th>Harga/Jam</th>
                            <th>Status</th>
                            <th class="text-end">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (java.util.Map<String, Object> lapangan : lapanganList) {
                                String status = (String) lapangan.get("status");
                                String statusClass = "";
                                String statusText = "";

                                switch (status) {
                                    case "tersedia":
                                        statusClass = "status-available";
                                        statusText = "Tersedia";
                                        break;
                                    case "dibooking":
                                        statusClass = "status-booked";
                                        statusText = "Dibooking";
                                        break;
                                    case "maintenance":
                                        statusClass = "status-maintenance";
                                        statusText = "Maintenance";
                                        break;
                                }
                        %>
                        <tr>
                            <td>#<%= lapangan.get("id")%></td>
                            <td><strong><%= lapangan.get("nama")%></strong></td>
                            <td><%= lapangan.get("jenis")%></td>
                            <td>Rp <%= String.format("%,d", lapangan.get("harga"))%></td>
                            <td>
                                <span class="badge <%= statusClass%> status-badge"><%= statusText%></span>
                            </td>
                            <td class="text-end table-actions">
                                <button class="btn btn-sm btn-outline-primary me-1" 
                                        onclick="editLapangan('<%= lapangan.get("id")%>')">
                                    <i class="bi bi-pencil"></i> Edit
                                </button>
                                <button class="btn btn-sm btn-outline-danger"
                                        onclick="deleteLapangan('<%= lapangan.get("id")%>', '<%= lapangan.get("nama")%>')">
                                    <i class="bi bi-trash"></i> Hapus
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

<!-- Add Modal -->
<div class="modal fade" id="addModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Tambah Lapangan Baru</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="addForm" method="POST" action="index.jsp">
                <input type="hidden" name="halaman" value="admin-lapangan">
                <input type="hidden" name="action" value="add">

                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Nama Lapangan *</label>
                        <input type="text" name="nama" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Jenis Lapangan *</label>
                        <select name="jenis" class="form-select" required>
                            <option value="">-- Pilih Jenis --</option>
                            <option value="Indoor">Indoor</option>
                            <option value="Outdoor">Outdoor</option>
                            <option value="VIP Indoor">VIP Indoor</option>
                            <option value="Standard">Standard</option>
                        </select>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Harga per Jam (Rp) *</label>
                        <input type="number" name="harga" class="form-control" min="100000" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Status *</label>
                        <select name="status" class="form-select" required>
                            <option value="tersedia" selected>Tersedia</option>
                            <option value="dibooking">Dibooking</option>
                            <option value="maintenance">Maintenance</option>
                        </select>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Deskripsi (Opsional)</label>
                        <textarea name="deskripsi" class="form-control" rows="3"></textarea>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Batal</button>
                    <button type="submit" class="btn btn-primary">Simpan Lapangan</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function deleteLapangan(id, nama) {
        if (confirm(`Hapus lapangan "${nama}" (ID: #${id})?\n\nData yang dihapus tidak dapat dikembalikan.`)) {
            window.location.href = 'index.jsp?halaman=admin-lapangan&action=delete&id=' + id;
        }
    }

    function editLapangan(id) {
        alert('Edit lapangan #' + id + '\n\nFitur edit akan tersedia di versi berikutnya.');
        // window.location.href = 'index.jsp?halaman=admin-edit-lapangan&id=' + id;
    }

    // Form validation
    document.getElementById('addForm').addEventListener('submit', function (e) {
        const harga = this.querySelector('input[name="harga"]').value;
        if (harga < 100000) {
            e.preventDefault();
            alert('Harga minimum Rp 100.000 per jam');
            return;
        }
    });
</script>