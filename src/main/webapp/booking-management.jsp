<%-- booking-management.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Check login
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = userId != null;
    if (!isLoggedIn) {
        response.sendRedirect("index.jsp?halaman=home&error=login");
        return;
    }

    // Handle cancel action
    String cancelAction = request.getParameter("cancel_action");
    if ("cancel".equals(cancelAction)) {
        String bookingId = request.getParameter("booking_id");
        session.setAttribute("message", "Booking #" + bookingId + " telah dibatalkan");
        response.sendRedirect("index.jsp?halaman=booking-management");
        return;
    }

    // Check for successful payment
    boolean showPaymentSuccess = "success".equals(request.getParameter("payment"));
    String paidBookingId = request.getParameter("booking_id");
    String paidAmount = request.getParameter("amount");

    // Create dummy bookings data
    java.util.List<java.util.Map<String, Object>> bookings = new java.util.ArrayList<>();

    // Add dummy data for bookings
    String[][] bookingData = {
        {"101", "The Smash", "2024-01-10", "10:00 - 12:00", "pending", "300000"},
        {"102", "Grand Slam", "2024-01-12", "14:00 - 16:00", "confirmed", "500000"},
        {"103", "The Volley", "2024-01-15", "18:00 - 20:00", "completed", "350000"},
        {"104", "Match Point", "2024-01-18", "08:00 - 10:00", "cancelled", "500000"}
    };

    for (String[] data : bookingData) {
        java.util.Map<String, Object> booking = new java.util.HashMap<>();
        booking.put("id", data[0]);
        booking.put("lapangan", data[1]);
        booking.put("tanggal", data[2]);
        booking.put("waktu", data[3]);
        booking.put("status", data[4]);
        booking.put("harga", Integer.parseInt(data[5]));
        bookings.add(booking);
    }

    // Jika ada booking baru dari payment, tambahkan ke list
    if (showPaymentSuccess && paidBookingId != null) {
        // Cek apakah booking ID sudah ada
        boolean exists = false;
        for (java.util.Map<String, Object> booking : bookings) {
            if (paidBookingId.equals(booking.get("id"))) {
                exists = true;
                break;
            }
        }

        // Jika belum ada, tambahkan booking baru
        if (!exists) {
            java.util.Map<String, Object> newBooking = new java.util.HashMap<>();
            newBooking.put("id", paidBookingId);
            newBooking.put("lapangan", "Lapangan Baru");
            newBooking.put("tanggal", new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()));
            newBooking.put("waktu", "10:00 - 12:00");
            newBooking.put("status", "confirmed"); // Status langsung confirmed setelah bayar
            try {
                newBooking.put("harga", paidAmount != null ? Integer.parseInt(paidAmount) * 3 : 270000); // Total = DP * 3
            } catch (Exception e) {
                newBooking.put("harga", 270000);
            }
            bookings.add(0, newBooking); // Tambah di awal list
        }
    }
%>

<style>
    .booking-card {
        border: none;
        border-radius: 15px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.08);
        transition: 0.3s;
        margin-bottom: 20px;
    }
    .booking-card:hover {
        box-shadow: 0 8px 20px rgba(0,0,0,0.12);
    }
    .status-badge {
        font-size: 0.75rem;
        padding: 5px 12px;
        border-radius: 20px;
    }
    .status-pending {
        background-color: #fff3cd;
        color: #856404;
    }
    .status-confirmed {
        background-color: #d1e7dd;
        color: #0f5132;
    }
    .status-completed {
        background-color: #cfe2ff;
        color: #084298;
    }
    .status-cancelled {
        background-color: #f8d7da;
        color: #721c24;
    }
    .status-paid {
        background-color: #198754;
        color: white;
    }
    .btn-action {
        padding: 5px 15px;
        font-size: 0.875rem;
    }
    .payment-success-alert {
        border-left: 5px solid #198754;
        animation: fadeIn 0.5s;
    }
    @keyframes fadeIn {
        from {
            opacity: 0;
            transform: translateY(-10px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
</style>

<div class="container py-4">
    <h2 class="fw-bold mb-4">Kelola Booking Anda</h2>

    <!-- Payment Success Alert -->
    <% if (showPaymentSuccess) {%>
    <div class="alert payment-success-alert alert-success alert-dismissible fade show mb-4">
        <div class="d-flex align-items-center">
            <i class="bi bi-check-circle-fill me-3" style="font-size: 2rem;"></i>
            <div>
                <h5 class="alert-heading mb-1">✅ Pembayaran Berhasil!</h5>
                <p class="mb-0">
                    Booking <strong>#<%= paidBookingId%></strong> telah dibayar sebesar 
                    <strong>Rp <%= paidAmount != null ? String.format("%,d", Integer.parseInt(paidAmount)) : "0"%></strong> (DP 30%).
                    Status booking: <span class="badge bg-success">LUNAS - MENUNGGU KONFIRMASI</span>
                </p>
                <p class="mb-0 mt-2">
                    <small>
                        <i class="bi bi-info-circle me-1"></i>
                        Admin akan memverifikasi pembayaran Anda dalam 24 jam. Booking akan aktif setelah dikonfirmasi.
                    </small>
                </p>
            </div>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>

        <!-- Quick Actions -->
        <div class="mt-3 pt-3 border-top">
            <div class="btn-group">
                <a href="index.jsp?halaman=about" class="btn btn-outline-primary btn-sm">
                    <i class="bi bi-plus-circle me-1"></i> Booking Lagi
                </a>
                <button class="btn btn-outline-success btn-sm" onclick="printInvoice('<%= paidBookingId%>')">
                    <i class="bi bi-receipt me-1"></i> Cetak Invoice
                </button>
                <a href="#booking-<%= paidBookingId%>" class="btn btn-outline-info btn-sm">
                    <i class="bi bi-eye me-1"></i> Lihat Detail
                </a>
            </div>
        </div>
    </div>
    <% } %>

    <!-- Alert for messages -->
    <% if (session.getAttribute("message") != null) {%>
    <div class="alert alert-success alert-dismissible fade show">
        <%= session.getAttribute("message")%>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% session.removeAttribute("message"); %>
    <% } %>

    <!-- Booking List -->
    <div class="row">
        <%
            int bookingIndex = 0;
            for (java.util.Map<String, Object> booking : bookings) {
                String status = (String) booking.get("status");
                String statusClass = "";
                String statusText = "";
                String bookingIdStr = (String) booking.get("id");

                // Highlight booking yang baru dibayar
                boolean isNewPayment = showPaymentSuccess && paidBookingId != null && paidBookingId.equals(bookingIdStr);

                switch (status) {
                    case "pending":
                        statusClass = "status-pending";
                        statusText = "Menunggu";
                        break;
                    case "confirmed":
                        statusClass = isNewPayment ? "status-paid" : "status-confirmed";
                        statusText = isNewPayment ? "LUNAS" : "Dikonfirmasi";
                        break;
                    case "completed":
                        statusClass = "status-completed";
                        statusText = "Selesai";
                        break;
                    case "cancelled":
                        statusClass = "status-cancelled";
                        statusText = "Dibatalkan";
                        break;
                }
        %>
        <div class="col-md-6 mb-4" id="booking-<%= bookingIdStr%>">
            <div class="card booking-card <%= isNewPayment ? "border-success border-2" : ""%>">
                <% if (isNewPayment) { %>
                <div class="card-header bg-success text-white py-2">
                    <small><i class="bi bi-star-fill me-1"></i> BARU DIBAYAR</small>
                </div>
                <% }%>
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start mb-3">
                        <div>
                            <h5 class="card-title mb-1"><%= booking.get("lapangan")%></h5>
                            <p class="text-muted mb-0">Booking ID: #<%= bookingIdStr%></p>
                        </div>
                        <span class="badge <%= statusClass%> status-badge"><%= statusText%></span>
                    </div>

                    <div class="mb-4">
                        <div class="row">
                            <div class="col-6">
                                <small class="text-muted">Tanggal</small>
                                <p class="mb-0"><i class="bi bi-calendar3 me-2"></i><%= booking.get("tanggal")%></p>
                            </div>
                            <div class="col-6">
                                <small class="text-muted">Waktu</small>
                                <p class="mb-0"><i class="bi bi-clock me-2"></i><%= booking.get("waktu")%></p>
                            </div>
                        </div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <h5 class="text-success mb-0">Rp <%= String.format("%,d", booking.get("harga"))%></h5>
                            <small class="text-muted">Total biaya</small>
                            <% if (isNewPayment && paidAmount != null) {%>
                            <div class="mt-1">
                                <small class="text-muted">DP dibayar: Rp <%= String.format("%,d", Integer.parseInt(paidAmount))%></small>
                            </div>
                            <% } %>
                        </div>

                        <div class="btn-group">
                            <% if ("pending".equals(status) || "confirmed".equals(status)) {%>
                            <button class="btn btn-outline-danger btn-action"
                                    onclick="cancelBooking('<%= bookingIdStr%>')">
                                <i class="bi bi-x-circle"></i> Batal
                            </button>
                            <% }%>

                            <button class="btn btn-outline-primary btn-action"
                                    onclick="viewBookingDetail('<%= bookingIdStr%>')">
                                <i class="bi bi-eye"></i> Detail
                            </button>

                            <% if ("pending".equals(status)) {%>
                            <a href="index.jsp?halaman=payment&booking_id=<%= bookingIdStr%>&total=<%= booking.get("harga")%>"
                               class="btn btn-outline-success btn-action">
                                <i class="bi bi-credit-card"></i> Bayar
                            </a>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <%
                bookingIndex++;
            } %>
    </div>

    <!-- Empty state -->
    <% if (bookings.isEmpty()) { %>
    <div class="text-center py-5">
        <i class="bi bi-calendar-x" style="font-size: 4rem; color: #6c757d;"></i>
        <h4 class="mt-3">Belum ada booking</h4>
        <p class="text-muted">Silakan booking lapangan terlebih dahulu</p>
        <a href="index.jsp?halaman=about" class="btn btn-primary">
            <i class="bi bi-plus-circle me-2"></i> Booking Lapangan
        </a>
    </div>
    <% }%>
</div>

<script>
    function cancelBooking(bookingId) {
        if (confirm('Yakin ingin membatalkan booking ini?')) {
            window.location.href = 'index.jsp?halaman=booking-management&cancel_action=cancel&booking_id=' + bookingId;
        }
    }

    function viewBookingDetail(bookingId) {
        // Show modal with booking details
        const detailHTML = `
            <div class="modal fade" id="detailModal" tabindex="-1">
                <div class="modal-dialog">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h5 class="modal-title">Detail Booking #${bookingId}</h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                            <p>Detail booking akan ditampilkan di sini.</p>
                            <p>Fitur detail lengkap akan tersedia di versi berikutnya.</p>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Tutup</button>
                        </div>
                    </div>
                </div>
            </div>
        `;

        // Create and show modal
        const modalContainer = document.createElement('div');
        modalContainer.innerHTML = detailHTML;
        document.body.appendChild(modalContainer);

        const modal = new bootstrap.Modal(document.getElementById('detailModal'));
        modal.show();

        // Remove modal after hide
        document.getElementById('detailModal').addEventListener('hidden.bs.modal', function () {
            modalContainer.remove();
        });
    }

    function printInvoice(bookingId) {
        alert('Invoice untuk booking #' + bookingId + ' akan dicetak.\n\nFitur cetak invoice akan tersedia di versi berikutnya.');
        // window.location.href = 'invoice.jsp?booking_id=' + bookingId;
    }

    // Auto-scroll to new booking if payment success
    document.addEventListener('DOMContentLoaded', function () {
    <% if (showPaymentSuccess && paidBookingId != null) {%>
        setTimeout(function () {
            const newBooking = document.getElementById('booking-<%= paidBookingId%>');
            if (newBooking) {
                newBooking.scrollIntoView({behavior: 'smooth', block: 'center'});

                // Add highlight animation
                newBooking.classList.add('highlight-pulse');
                setTimeout(() => {
                    newBooking.classList.remove('highlight-pulse');
                }, 2000);
            }
        }, 500);
    <% }%>
    });
</script>

<style>
    .highlight-pulse {
        animation: pulse 2s infinite;
    }
    @keyframes pulse {
        0% {
            box-shadow: 0 0 0 0 rgba(25, 135, 84, 0.4);
        }
        70% {
            box-shadow: 0 0 0 10px rgba(25, 135, 84, 0);
        }
        100% {
            box-shadow: 0 0 0 0 rgba(25, 135, 84, 0);
        }
    }
</style>