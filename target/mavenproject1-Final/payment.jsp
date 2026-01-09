<%-- 
    Document   : payment
    Created on : 6 Jan 2026, 16.05.59
    Author     : Lenovo
--%>

<%-- File: payment.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Get parameters
    String bookingId = request.getParameter("booking_id");
    String totalStr = request.getParameter("total");

    if (bookingId == null || totalStr == null) {
        // Try to get from session
        bookingId = (String) session.getAttribute("current_booking_id");
        totalStr = String.valueOf(session.getAttribute("current_booking_total"));

        if (bookingId == null || totalStr == null) {
            response.sendRedirect("index.jsp?halaman=booking-management");
            return;
        }
    }

    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("index.jsp?halaman=home&error=login");
        return;
    }

    int totalHarga = 0;
    try {
        totalHarga = Integer.parseInt(totalStr);
    } catch (Exception e) {
        totalHarga = 150000; // default
    }

    int dpMinimum = (int) Math.ceil(totalHarga * 0.3);

    // Get booking info from session or create dummy
    String lapanganName = (String) session.getAttribute("current_lapangan_name");
    if (lapanganName == null) {
        lapanganName = "Lapangan " + (System.currentTimeMillis() % 3 + 1);
    }

    String tanggal = (String) session.getAttribute("current_booking_date");
    if (tanggal == null) {
        tanggal = new java.text.SimpleDateFormat("dd MMM yyyy").format(new java.util.Date());
    }

    String waktu = (String) session.getAttribute("current_booking_time");
    if (waktu == null) {
        waktu = "10:00 - 12:00";
    }
%>

<style>
    .payment-card {
        border: 2px solid #198754;
        border-radius: 15px;
        overflow: hidden;
    }
    .payment-header {
        background: linear-gradient(135deg, #198754, #157347);
        color: white;
        padding: 20px;
    }
    .payment-method-card {
        border: 2px solid #dee2e6;
        border-radius: 10px;
        padding: 20px;
        cursor: pointer;
        transition: all 0.3s;
        height: 100%;
    }
    .payment-method-card:hover {
        border-color: #198754;
        background-color: #f8f9fa;
    }
    .payment-method-card.selected {
        border-color: #198754;
        background-color: #e7f5ee;
        box-shadow: 0 5px 15px rgba(25, 135, 84, 0.1);
    }
    .btn-pay {
        background: linear-gradient(135deg, #198754, #157347);
        color: white;
        padding: 15px 30px;
        border-radius: 10px;
        font-weight: bold;
        border: none;
        transition: 0.3s;
        font-size: 1.1rem;
    }
    .btn-pay:hover:not(:disabled) {
        transform: scale(1.05);
        box-shadow: 0 5px 15px rgba(25, 135, 84, 0.3);
    }
    .btn-pay:disabled {
        background: #6c757d;
        cursor: not-allowed;
    }
    .bank-details {
        background-color: #f8f9fa;
        border-radius: 10px;
        padding: 20px;
        border-left: 4px solid #198754;
    }
    .qr-code {
        width: 200px;
        height: 200px;
        background-color: #f8f9fa;
        border: 1px solid #dee2e6;
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        margin: 0 auto;
    }
    .upload-area {
        border: 2px dashed #198754;
        border-radius: 10px;
        padding: 40px 20px;
        text-align: center;
        cursor: pointer;
        transition: 0.3s;
    }
    .upload-area:hover {
        background-color: #f8f9fa;
    }
    .payment-timeline {
        display: flex;
        justify-content: space-between;
        position: relative;
        margin-bottom: 30px;
    }
    .payment-timeline::before {
        content: '';
        position: absolute;
        top: 20px;
        left: 10%;
        right: 10%;
        height: 2px;
        background-color: #dee2e6;
        z-index: 1;
    }
    .timeline-step {
        text-align: center;
        position: relative;
        z-index: 2;
        flex: 1;
    }
    .step-circle {
        width: 40px;
        height: 40px;
        border-radius: 50%;
        background-color: #dee2e6;
        color: #6c757d;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        margin: 0 auto 10px;
        transition: 0.3s;
    }
    .step-circle.active {
        background-color: #198754;
        color: white;
    }
    .step-circle.completed {
        background-color: #198754;
        color: white;
    }
    .loading-spinner {
        display: none;
        text-align: center;
        padding: 20px;
    }
</style>

<div class="container py-4">
    <!-- Payment Steps -->
    <div class="row mb-5">
        <div class="col-12">
            <div class="payment-timeline">
                <div class="timeline-step">
                    <div class="step-circle completed">1</div>
                    <div class="small">Booking</div>
                </div>
                <div class="timeline-step">
                    <div class="step-circle completed">2</div>
                    <div class="small">Data Diri</div>
                </div>
                <div class="timeline-step">
                    <div class="step-circle active">3</div>
                    <div class="fw-bold">Pembayaran</div>
                </div>
                <div class="timeline-step">
                    <div class="step-circle">4</div>
                    <div class="small">Konfirmasi</div>
                </div>
            </div>
        </div>
    </div>

    <!-- Loading Spinner -->
    <div id="loadingSpinner" class="loading-spinner">
        <div class="spinner-border text-success" role="status" style="width: 3rem; height: 3rem;">
            <span class="visually-hidden">Loading...</span>
        </div>
        <h5 class="mt-3 text-success">Memproses pembayaran...</h5>
        <p class="text-muted">Harap tunggu sebentar</p>
    </div>

    <div class="row" id="paymentContent">
        <div class="col-md-8">
            <!-- Payment Method Selection -->
            <div class="card payment-card mb-4">
                <div class="payment-header">
                    <h5 class="mb-0">Pilih Metode Pembayaran</h5>
                </div>
                <div class="card-body">
                    <div class="row g-4">
                        <!-- Transfer Bank -->
                        <div class="col-md-6">
                            <div class="payment-method-card selected" id="transferCard" onclick="selectPaymentMethod('transfer')">
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" name="paymentMethod" 
                                           id="transfer" value="transfer" checked>
                                    <label class="form-check-label d-block" for="transfer">
                                        <div class="text-center mb-3">
                                            <i class="bi bi-bank" style="font-size: 3rem; color: #198754;"></i>
                                        </div>
                                        <h5 class="text-center">Transfer Bank</h5>
                                        <p class="text-muted small text-center">BCA, Mandiri, BRI, BNI</p>
                                    </label>
                                </div>
                            </div>
                        </div>

                        <!-- E-Wallet -->
                        <div class="col-md-6">
                            <div class="payment-method-card" id="ewalletCard" onclick="selectPaymentMethod('ewallet')">
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" name="paymentMethod" 
                                           id="ewallet" value="ewallet">
                                    <label class="form-check-label d-block" for="ewallet">
                                        <div class="text-center mb-3">
                                            <i class="bi bi-phone" style="font-size: 3rem; color: #0d6efd;"></i>
                                        </div>
                                        <h5 class="text-center">E-Wallet</h5>
                                        <p class="text-muted small text-center">Gopay, OVO, DANA, ShopeePay</p>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Transfer Bank Details -->
                    <div id="transferDetails" class="mt-4">
                        <h5 class="mb-3">Transfer ke Rekening:</h5>
                        <div class="bank-details mb-4">
                            <div class="row">
                                <div class="col-md-6">
                                    <p class="mb-2"><strong>Bank Central Asia (BCA)</strong></p>
                                    <p class="mb-1">No. Rekening: <span class="fw-bold">123-456-7890</span></p>
                                    <p class="mb-1">Atas Nama: <span class="fw-bold">PADEL COMMUNITY</span></p>
                                    <p class="mb-0">Cabang: <span class="fw-bold">Jakarta Pusat</span></p>
                                </div>
                                <div class="col-md-6">
                                    <p class="mb-2"><strong>Total yang harus dibayar:</strong></p>
                                    <h4 class="text-success">Rp <%= String.format("%,d", dpMinimum)%></h4>
                                    <p class="small text-muted mb-0">(DP Minimum 30%)</p>
                                </div>
                            </div>
                        </div>

                        <div class="text-center mb-4">
                            <div class="qr-code">
                                <i class="bi bi-qr-code" style="font-size: 4rem; color: #6c757d;"></i>
                            </div>
                            <p class="text-muted small mt-2">Scan QR Code untuk pembayaran cepat</p>
                        </div>

                        <div class="mb-4">
                            <h5>Upload Bukti Transfer (Opsional)</h5>
                            <div class="upload-area" onclick="document.getElementById('fileInput').click()">
                                <i class="bi bi-cloud-upload" style="font-size: 3rem; color: #198754;"></i>
                                <p class="mt-3">Klik atau drag file bukti transfer</p>
                                <p class="text-muted small">Format: JPG, PNG, PDF (max 2MB)</p>
                            </div>
                            <input type="file" id="fileInput" accept="image/*,.pdf" style="display: none;">
                            <div id="fileName" class="mt-2 small text-muted"></div>
                        </div>
                    </div>

                    <!-- E-Wallet Details -->
                    <div id="ewalletDetails" class="mt-4" style="display: none;">
                        <h5 class="mb-3">Pilih E-Wallet:</h5>
                        <div class="row g-3">
                            <div class="col-md-3">
                                <div class="payment-method-card text-center" onclick="selectEWallet('gopay')">
                                    <i class="bi bi-wallet2" style="font-size: 2rem; color: #00a96e;"></i>
                                    <p class="mt-2 mb-0">Gopay</p>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="payment-method-card text-center" onclick="selectEWallet('ovo')">
                                    <i class="bi bi-lightning-charge" style="font-size: 2rem; color: #4c2a86;"></i>
                                    <p class="mt-2 mb-0">OVO</p>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="payment-method-card text-center" onclick="selectEWallet('dana')">
                                    <i class="bi bi-cash-stack" style="font-size: 2rem; color: #108ee9;"></i>
                                    <p class="mt-2 mb-0">DANA</p>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="payment-method-card text-center" onclick="selectEWallet('shopeepay')">
                                    <i class="bi bi-bag" style="font-size: 2rem; color: #ee4d2d;"></i>
                                    <p class="mt-2 mb-0">ShopeePay</p>
                                </div>
                            </div>
                        </div>

                        <div class="bank-details mt-4">
                            <p class="mb-2"><strong>Nomor Telepon/ID:</strong></p>
                            <input type="text" class="form-control mb-3" placeholder="Masukkan nomor telepon atau ID" id="ewalletId">

                            <p class="mb-2"><strong>Total Pembayaran:</strong></p>
                            <h4 class="text-success">Rp <%= String.format("%,d", dpMinimum)%></h4>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Payment Instructions -->
            <div class="card mb-4">
                <div class="card-header bg-light">
                    <h6 class="mb-0">Instruksi Pembayaran</h6>
                </div>
                <div class="card-body">
                    <ol class="small">
                        <li>Pilih metode pembayaran di atas</li>
                        <li>Lakukan pembayaran sesuai jumlah yang tertera</li>
                        <li>Simpan bukti pembayaran (screenshot/PDF)</li>
                        <li>Upload bukti pembayaran di form atas (opsional)</li>
                        <li>Klik tombol "Konfirmasi Pembayaran"</li>
                        <li>Anda akan diarahkan ke halaman konfirmasi</li>
                    </ol>
                </div>
            </div>
        </div>

        <!-- Order Summary -->
        <div class="col-md-4">
            <div class="card sticky-top" style="top: 20px;">
                <div class="card-header bg-success text-white">
                    <h5 class="mb-0">Ringkasan Pesanan</h5>
                </div>
                <div class="card-body">
                    <div class="mb-4">
                        <h6>Detail Booking:</h6>
                        <table class="table table-sm">
                            <tr>
                                <td>Booking ID:</td>
                                <td class="text-end">#<%= bookingId%></td>
                            </tr>
                            <tr>
                                <td>Lapangan:</td>
                                <td class="text-end"><%= lapanganName%></td>
                            </tr>
                            <tr>
                                <td>Tanggal:</td>
                                <td class="text-end"><%= tanggal%></td>
                            </tr>
                            <tr>
                                <td>Waktu:</td>
                                <td class="text-end"><%= waktu%></td>
                            </tr>
                        </table>
                    </div>

                    <div class="mb-4">
                        <h6>Rincian Biaya:</h6>
                        <table class="table table-sm">
                            <tr>
                                <td>Total Harga:</td>
                                <td class="text-end">Rp <%= String.format("%,d", totalHarga)%></td>
                            </tr>
                            <tr>
                                <td>DP Minimum (30%):</td>
                                <td class="text-end text-success fw-bold">
                                    Rp <%= String.format("%,d", dpMinimum)%>
                                </td>
                            </tr>
                            <tr class="border-top">
                                <td><strong>Yang harus dibayar:</strong></td>
                                <td class="text-end text-success fw-bold">
                                    Rp <%= String.format("%,d", dpMinimum)%>
                                </td>
                            </tr>
                        </table>
                    </div>

                    <div class="d-grid gap-2">
                        <button class="btn btn-pay" onclick="processPayment()" id="payButton">
                            <i class="bi bi-check-circle me-2"></i> Konfirmasi Pembayaran
                        </button>

                        <a href="index.jsp?halaman=about" class="btn btn-outline-secondary">
                            <i class="bi bi-arrow-left me-2"></i> Kembali ke Lapangan
                        </a>
                    </div>

                    <div class="mt-4 pt-3 border-top">
                        <h6 class="text-muted mb-2">Perhatian:</h6>
                        <ul class="small text-muted">
                            <li>Booking akan aktif setelah pembayaran dikonfirmasi</li>
                            <li>Konfirmasi manual oleh admin (max 24 jam)</li>
                            <li>Hubungi WhatsApp 0812-3456-7890 jika ada kendala</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    let selectedPaymentMethod = 'transfer';
    let selectedEWallet = '';

    function selectPaymentMethod(method) {
        selectedPaymentMethod = method;

        // Update radio button
        document.getElementById(method).checked = true;

        // Update UI
        document.querySelectorAll('.payment-method-card').forEach(card => {
            card.classList.remove('selected');
        });

        if (method === 'transfer') {
            document.getElementById('transferCard').classList.add('selected');
            document.getElementById('transferDetails').style.display = 'block';
            document.getElementById('ewalletDetails').style.display = 'none';
        } else {
            document.getElementById('ewalletCard').classList.add('selected');
            document.getElementById('transferDetails').style.display = 'none';
            document.getElementById('ewalletDetails').style.display = 'block';
        }
    }

    function selectEWallet(wallet) {
        selectedEWallet = wallet;

        // Update UI
        document.querySelectorAll('#ewalletDetails .payment-method-card').forEach(card => {
            card.classList.remove('selected');
        });

        event.currentTarget.classList.add('selected');
    }

    // File upload handling
    document.getElementById('fileInput').addEventListener('change', function (e) {
        const file = e.target.files[0];
        if (file) {
            document.getElementById('fileName').textContent = 'File terpilih: ' + file.name;

            // Validate file size
            if (file.size > 2 * 1024 * 1024) {
                alert('File terlalu besar! Maksimum 2MB.');
                this.value = '';
                document.getElementById('fileName').textContent = '';
            }
        }
    });

    // SIMPLE & WORKING PAYMENT FUNCTION
    function processPayment() {
        // Optional e-wallet validation
        if (selectedPaymentMethod === 'ewallet') {
            if (!selectedEWallet) {
                alert('Silakan pilih jenis e-wallet!');
                return;
            }

            const ewalletId = document.getElementById('ewalletId').value;
            if (!ewalletId) {
                alert('Silakan masukkan nomor telepon/ID e-wallet!');
                return;
            }
        }

        // Ask for confirmation
        if (!confirm('Konfirmasi pembayaran untuk Booking #<%= bookingId%>?\n\nTotal: Rp <%= String.format("%,d", dpMinimum)%>')) {
            return;
        }

        // Show loading
        document.getElementById('loadingSpinner').style.display = 'block';
        document.getElementById('paymentContent').style.display = 'none';

        // Disable button
        const payBtn = document.getElementById('payButton');
        payBtn.disabled = true;
        payBtn.innerHTML = '<i class="bi bi-hourglass-split me-2"></i>Memproses...';

        // Simulate processing for 2 seconds
        setTimeout(() => {
            // SIMPLE REDIRECT - NO COMPLEX FORM SUBMISSION
            window.location.href = 'index.jsp?halaman=booking-management&payment=success&booking_id=<%= bookingId%>&amount=<%= dpMinimum%>';
        }, 2000);
    }

    // Initialize
    document.addEventListener('DOMContentLoaded', function () {
        selectPaymentMethod('transfer');

        // Check URL for success parameters
        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.has('payment_success')) {
            alert('Pembayaran berhasil!');
        }
    });
</script>