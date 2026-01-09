<%-- 
    Document   : how-to-booking
    Created on : Jan 3, 2026, 11:17:29 PM
    Author     : rafli
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>

<style>
    .step-number {
        width: 40px;
        height: 40px;
        background-color: #0d6efd;
        color: white;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        margin-bottom: 15px;
    }
    .booking-card {
        border: none;
        border-radius: 15px;
        background-color: #f8f9fa;
        padding: 25px;
        height: 100%;
    }
    .premium-text {
        color: #d4af37;
        font-weight: bold;
    }
</style>

<div class="container py-4">
    <div class="text-center mb-5">
        <h2 class="fw-bold">Cara Booking Lapangan</h2>
        <p class="text-muted">Ikuti 4 langkah mudah untuk mulai bermain Padel</p>
    </div>

    <div class="row g-4 mb-5">
        <div class="col-md-3">
            <div class="booking-card text-center">
                <div class="step-number mx-auto">1</div>
                <h5>Pilih Lapangan</h5>
                <p class="small text-muted">Tentukan ingin main di <b>Standard Court</b> atau <b>Premium Court</b>.</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="booking-card text-center">
                <div class="step-number mx-auto">2</div>
                <h5>Cek Jadwal</h5>
                <p class="small text-muted">Pilih tanggal dan jam yang tersedia di kalender booking kami.</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="booking-card text-center">
                <div class="step-number mx-auto">3</div>
                <h5>Pembayaran</h5>
                <p class="small text-muted">Lakukan pembayaran DP atau Lunas via Transfer/E-Wallet untuk mengunci jadwal.</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="booking-card text-center">
                <div class="step-number mx-auto">4</div>
                <h5>Main!</h5>
                <p class="small text-muted">Tunjukkan e-receipt saat datang ke lokasi. Lapangan siap digunakan!</p>
            </div>
        </div>
    </div>

    <hr class="my-5">

    <div class="row">
        <div class="col-md-6 mb-4">
            <div class="card h-100 shadow-sm border-0">
                <div class="card-body">
                    <h5 class="mb-3"><i class="bi bi-info-circle text-primary me-2"></i> Ketentuan Lapangan</h5>
                    <ul class="list-group list-group-flush">
                        <li class="list-group-item d-flex justify-content-between align-items-center">
                            4 Lapangan Biasa (Standard)
                            <span class="badge bg-primary rounded-pill">Sedia</span>
                        </li>
                        <li class="list-group-item d-flex justify-content-between align-items-center">
                            2 Lapangan Premium (Panoramic)
                            <span class="badge bg-warning text-dark rounded-pill">Eksklusif</span>
                        </li>
                        <li class="list-group-item">Maksimal 4 pemain per lapangan.</li>
                        <li class="list-group-item">Wajib menggunakan sepatu olahraga (non-marking).</li>
                    </ul>
                </div>
            </div>
        </div>

        <div class="col-md-6 mb-4">
            <div class="card h-100 shadow-sm border-0">
                <div class="card-body">
                    <h5 class="mb-3"><i class="bi bi-question-circle text-primary me-2"></i> FAQ (Tanya Jawab)</h5>
                    <div class="accordion accordion-flush" id="faqBooking">
                        <div class="accordion-item">
                            <h2 class="accordion-header">
                                <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#q1">
                                    Apakah bisa sewa raket dan bola?
                                </button>
                            </h2>
                            <div id="q1" class="accordion-collapse collapse" data-bs-parent="#faqBooking">
                                <div class="accordion-body">Ya! Kami menyewakan raket (Rp 50rb/sesi) dan bola tersedia untuk dibeli atau dipinjam.</div>
                            </div>
                        </div>
                        <div class="accordion-item">
                            <h2 class="accordion-header">
                                <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#q2">
                                    Bagaimana jika hujan?
                                </button>
                            </h2>
                            <div id="q2" class="accordion-collapse collapse" data-bs-parent="#faqBooking">
                                <div class="accordion-body">Untuk lapangan outdoor, jadwal bisa di-reschedule jika terjadi hujan deras saat jam main.</div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="text-center mt-4">
        <a href="index.jsp?halaman=about" class="btn btn-primary btn-lg px-5 shadow">Booking Sekarang</a>    </div>
</div>
<%-- Tambahkan script untuk alert sukses --%>
<script>
    // Cek jika ada parameter success dari proses booking
    if (new URLSearchParams(window.location.search).has('success')) {
        showSuccessAlert();
    }

    function showSuccessAlert() {
        const alertHTML = `
            <div id="successAlert" class="alert alert-success alert-dismissible fade show position-fixed top-0 start-50 translate-middle-x mt-3 shadow-lg" style="z-index: 1050; min-width: 400px;" role="alert">
                <div class="d-flex align-items-center">
                    <i class="bi bi-check-circle-fill fs-4 me-3"></i>
                    <div>
                        <h5 class="alert-heading mb-1">Pembayaran Berhasil!</h5>
                        <p class="mb-0">Booking Anda telah dikonfirmasi. Scroll ke bawah untuk melihat detail.</p>
                    </div>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        `;

        document.body.insertAdjacentHTML('afterbegin', alertHTML);

        // Auto hide setelah 5 detik
        setTimeout(() => {
            const alert = document.getElementById('successAlert');
            if (alert)
                alert.remove();
        }, 5000);
    }
</script>
