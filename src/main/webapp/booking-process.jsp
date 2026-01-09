<%-- booking-process.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // Log untuk debugging
    System.out.println("=== BOOKING-PROCESS.JSP DIAKSES ===");
    System.out.println("Method: " + request.getMethod());

    // GET request - show form
    String lapanganId = request.getParameter("lapangan_id");
    String tanggal = request.getParameter("tanggal");
    String jamMulai = request.getParameter("jam_mulai");
    String durasi = request.getParameter("durasi");

    // Validate required parameters
    if (lapanganId == null || tanggal == null || jamMulai == null) {
        response.sendRedirect("index.jsp?halaman=about");
        return;
    }

    // Dummy data for lapangan
    int hargaPerJam = 0;
    String namaLapangan = "";

    try {
        int id = Integer.parseInt(lapanganId);
        switch (id) {
            case 1:
                hargaPerJam = 150000;
                namaLapangan = "The Smash";
                break;
            case 2:
                hargaPerJam = 175000;
                namaLapangan = "The Volley";
                break;
            case 3:
                hargaPerJam = 150000;
                namaLapangan = "The Lob";
                break;
            case 4:
                hargaPerJam = 150000;
                namaLapangan = "The Drive";
                break;
            case 5:
                hargaPerJam = 250000;
                namaLapangan = "Grand Slam";
                break;
            case 6:
                hargaPerJam = 250000;
                namaLapangan = "Match Point";
                break;
            default:
                hargaPerJam = 150000;
                namaLapangan = "Lapangan Standard";
        }
    } catch (Exception e) {
        hargaPerJam = 150000;
        namaLapangan = "Lapangan Standard";
    }

    // Calculate total price
    int durasiJam = 2; // default
    try {
        if (durasi != null) {
            durasiJam = Integer.parseInt(durasi);
        }
    } catch (Exception e) {
        durasiJam = 2;
    }

    int totalHarga = hargaPerJam * durasiJam;

    // Calculate end time
    String jamSelesai = "12:00";
    try {
        String[] parts = jamMulai.split(":");
        int hour = Integer.parseInt(parts[0]);
        hour += durasiJam;
        jamSelesai = String.format("%02d:00", hour);
    } catch (Exception e) {
        jamSelesai = "12:00";
    }

    // Get user info from session
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    String userPhone = (String) session.getAttribute("userPhone");

    if (userName == null) {
        userName = "";
    }
    if (userEmail == null) {
        userEmail = "";
    }
    if (userPhone == null) {
        userPhone = "";
    }

    // Generate booking ID
    String bookingId = "BK" + System.currentTimeMillis();

    // Save to session for payment page
    session.setAttribute("current_booking_id", bookingId);
    session.setAttribute("current_booking_total", totalHarga);
    session.setAttribute("current_lapangan_name", namaLapangan);
    session.setAttribute("current_booking_date", tanggal);
    session.setAttribute("current_booking_time", jamMulai + " - " + jamSelesai);
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Proses Booking - Padel Community</title>
        <link href="css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
        <style>
            .booking-steps {
                display: flex;
                justify-content: space-between;
                margin-bottom: 30px;
                position: relative;
            }
            .booking-steps::before {
                content: '';
                position: absolute;
                top: 20px;
                left: 10%;
                right: 10%;
                height: 2px;
                background: #dee2e6;
                z-index: 1;
            }
            .step {
                text-align: center;
                position: relative;
                z-index: 2;
                flex: 1;
            }
            .step-circle {
                width: 40px;
                height: 40px;
                border-radius: 50%;
                background: #6c757d;
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                margin: 0 auto 10px;
                font-weight: bold;
            }
            .step-circle.active {
                background: #0d6efd;
            }
            .step-circle.completed {
                background: #198754;
            }
            .booking-card {
                border: 2px solid #e9ecef;
                border-radius: 10px;
                padding: 20px;
                margin-bottom: 20px;
            }
            .price-highlight {
                background: #f8f9fa;
                border-left: 4px solid #198754;
                padding: 15px;
                border-radius: 5px;
            }
        </style>
    </head>
    <body>
        <div class="container py-4">
            <!-- Booking Steps -->
            <div class="booking-steps">
                <div class="step">
                    <div class="step-circle completed">1</div>
                    <div class="small">Pilih Jadwal</div>
                </div>
                <div class="step">
                    <div class="step-circle active">2</div>
                    <div class="fw-bold">Data Diri</div>
                </div>
                <div class="step">
                    <div class="step-circle">3</div>
                    <div class="small">Pembayaran</div>
                </div>
                <div class="step">
                    <div class="step-circle">4</div>
                    <div class="small">Konfirmasi</div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-8">
                    <!-- Booking Details Card -->
                    <div class="card booking-card">
                        <div class="card-header bg-light">
                            <h5 class="mb-0">Detail Booking</h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6">
                                    <p><strong>Lapangan:</strong> <%= namaLapangan%></p>
                                    <p><strong>Tanggal:</strong> <%= tanggal%></p>
                                </div>
                                <div class="col-md-6">
                                    <p><strong>Jam:</strong> <%= jamMulai%> - <%= jamSelesai%></p>
                                    <p><strong>Durasi:</strong> <%= durasiJam%> jam</p>
                                </div>
                            </div>

                            <div class="price-highlight mt-3">
                                <div class="row">
                                    <div class="col-md-6">
                                        <p class="mb-1"><strong>Harga per jam:</strong></p>
                                        <h4 class="text-primary">Rp <%= String.format("%,d", hargaPerJam)%></h4>
                                    </div>
                                    <div class="col-md-6">
                                        <p class="mb-1"><strong>Total:</strong></p>
                                        <h4 class="text-success">Rp <%= String.format("%,d", totalHarga)%></h4>
                                        <p class="small text-muted mb-0">DP Minimum: Rp <%= String.format("%,d", (int) Math.ceil(totalHarga * 0.3))%></p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Personal Data Form -->
                    <form method="GET" action="index.jsp" id="bookingForm">
                        <!-- Hidden fields for payment page -->
                        <input type="hidden" name="halaman" value="payment">
                        <input type="hidden" name="booking_id" value="<%= bookingId%>">
                        <input type="hidden" name="total" value="<%= totalHarga%>">

                        <!-- Original booking data (optional, bisa dipake di payment) -->
                        <input type="hidden" name="lapangan_name" value="<%= namaLapangan%>">
                        <input type="hidden" name="booking_date" value="<%= tanggal%>">
                        <input type="hidden" name="booking_time" value="<%= jamMulai%> - <%= jamSelesai%>">

                        <div class="card booking-card">
                            <div class="card-header bg-light">
                                <h5 class="mb-0">Data Pemesan</h5>
                            </div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Nama Lengkap *</label>
                                        <input type="text" name="nama" class="form-control" 
                                               value="<%= userName%>" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Email *</label>
                                        <input type="email" name="email" class="form-control" 
                                               value="<%= userEmail%>" required>
                                    </div>
                                </div>

                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Nomor WhatsApp *</label>
                                        <input type="tel" name="no_hp" class="form-control" 
                                               value="<%= userPhone%>" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Metode Pembayaran *</label>
                                        <select name="metode" class="form-select" required>
                                            <option value="">-- Pilih --</option>
                                            <option value="transfer_bank">Transfer Bank</option>
                                            <option value="ewallet">E-Wallet (Gopay/OVO/DANA)</option>
                                            <option value="cash">Cash di Tempat</option>
                                        </select>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label">Catatan Tambahan (Opsional)</label>
                                    <textarea name="catatan" class="form-control" rows="3" 
                                              placeholder="Contoh: minta raket sewa, air mineral, dll."></textarea>
                                </div>

                                <div class="form-check mb-4">
                                    <input class="form-check-input" type="checkbox" id="terms" required>
                                    <label class="form-check-label small" for="terms">
                                        Saya menyetujui syarat dan ketentuan yang berlaku
                                    </label>
                                </div>
                            </div>
                        </div>

                        <!-- Action Buttons -->
                        <div class="d-flex justify-content-between mt-4">
                            <a href="index.jsp?halaman=about" class="btn btn-outline-secondary">
                                <i class="bi bi-arrow-left me-1"></i> Kembali
                            </a>
                            <button type="submit" class="btn btn-primary btn-lg">
                                Lanjut ke Pembayaran 
                                <i class="bi bi-arrow-right ms-1"></i>
                            </button>
                        </div>
                    </form>
                </div>

                <div class="col-md-4">
                    <!-- Information Sidebar -->
                    <div class="card booking-card">
                        <div class="card-header bg-info text-white">
                            <h5 class="mb-0"><i class="bi bi-info-circle me-2"></i>Informasi Penting</h5>
                        </div>
                        <div class="card-body">
                            <div class="alert alert-warning">
                                <h6><i class="bi bi-exclamation-triangle me-2"></i>Perhatian!</h6>
                                <p class="small mb-0">
                                    Booking hanya akan aktif setelah pembayaran DP minimum 30% dikonfirmasi oleh admin.
                                </p>
                            </div>

                            <h6 class="mt-4">Jam Operasional:</h6>
                            <ul class="small">
                                <li>Senin - Jumat: 08:00 - 22:00</li>
                                <li>Sabtu - Minggu: 07:00 - 23:00</li>
                            </ul>

                            <h6 class="mt-4">Kontak Darurat:</h6>
                            <p class="small mb-1">
                                <i class="bi bi-whatsapp text-success me-2"></i>
                                WhatsApp: 0812-3456-7890
                            </p>
                            <p class="small mb-0">
                                <i class="bi bi-telephone text-primary me-2"></i>
                                Telepon: (021) 123-4567
                            </p>

                            <hr>

                            <h6 class="mt-3">Fasilitas:</h6>
                            <div class="d-flex flex-wrap gap-2">
                                <span class="badge bg-light text-dark">Raket Sewa</span>
                                <span class="badge bg-light text-dark">Bola Gratis</span>
                                <span class="badge bg-light text-dark">Loker</span>
                                <span class="badge bg-light text-dark">Shower</span>
                                <span class="badge bg-light text-dark">Cafe</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Bootstrap JS -->
        <script src="js/bootstrap.bundle.min.js"></script>

        <script>
            // Form validation
            document.getElementById('bookingForm').addEventListener('submit', function (e) {
                const terms = document.getElementById('terms');
                if (!terms.checked) {
                    e.preventDefault();
                    alert('Anda harus menyetujui syarat dan ketentuan terlebih dahulu!');
                    return;
                }

                // Optional: Show loading
                const submitBtn = this.querySelector('button[type="submit"]');
                submitBtn.innerHTML = '<i class="bi bi-hourglass-split me-2"></i>Memproses...';
                submitBtn.disabled = true;
            });

            console.log('Booking Process Loaded');
            console.log('Booking ID: <%= bookingId%>');
            console.log('Total: <%= totalHarga%>');
        </script>
    </body>
</html>