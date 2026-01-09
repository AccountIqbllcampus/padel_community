<%-- about.jsp --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page isELIgnored="true" %>
<%
    // Check login
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = userId != null;

    // Create lapangan data
    java.util.List<java.util.Map<String, Object>> lapanganList = new java.util.ArrayList<>();

    String[][] lapanganData = {
        {"1", "The Smash", "standard", "150000", "tersedia", "card1.svg"},
        {"2", "The Volley", "standard", "175000", "tersedia", "card2.svg"},
        {"3", "The Lob", "standard", "150000", "dibooking", "card3.svg"},
        {"4", "The Drive", "standard", "150000", "tersedia", "card4.svg"},
        {"5", "Grand Slam", "premium", "250000", "tersedia", "card5.svg"},
        {"6", "Match Point", "premium", "250000", "tersedia", "card6.svg"}
    };

    for (String[] data : lapanganData) {
        java.util.Map<String, Object> lapangan = new java.util.HashMap<>();
        lapangan.put("id", data[0]);
        lapangan.put("nama", data[1]);
        lapangan.put("jenis", data[2]);
        lapangan.put("harga", Integer.parseInt(data[3]));
        lapangan.put("status", data[4]);
        lapangan.put("gambar", data[5]);
        lapanganList.add(lapangan);
    }

    // Get current date for default booking
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
    java.util.Date currentDate = new java.util.Date();
    String currentDateStr = sdf.format(currentDate);

    // Tomorrow's date for booking
    java.util.Calendar cal = java.util.Calendar.getInstance();
    cal.setTime(currentDate);
    cal.add(java.util.Calendar.DATE, 1);
    String tomorrowStr = sdf.format(cal.getTime());
%>

<style>
    .court-card {
        border: none;
        border-radius: 15px;
        overflow: hidden;
        transition: all 0.3s ease;
        height: 100%;
    }
    .court-card:hover {
        transform: translateY(-10px);
        box-shadow: 0 10px 25px rgba(0,0,0,0.15);
    }
    .court-img {
        height: 200px;
        object-fit: cover;
        width: 100%;
    }
    .court-badge {
        position: absolute;
        top: 15px;
        right: 15px;
    }
    .price-tag {
        font-size: 1.5rem;
        font-weight: bold;
        color: #198754;
    }
    .status-badge {
        font-size: 0.8rem;
        padding: 5px 10px;
        border-radius: 20px;
    }
    .available {
        background-color: #d1e7dd;
        color: #0f5132;
    }
    .booked {
        background-color: #f8d7da;
        color: #842029;
    }
    .premium-label {
        background: linear-gradient(45deg, #FFD700, #FFA500);
        color: #000;
        font-weight: bold;
    }
    .btn-booking {
        background: linear-gradient(45deg, #0d6efd, #0b5ed7);
        color: white;
        border: none;
        padding: 10px 20px;
        border-radius: 8px;
        font-weight: 600;
        transition: 0.3s;
        width: 100%;
    }
    .btn-booking:hover {
        background: linear-gradient(45deg, #0b5ed7, #0a58ca);
        transform: scale(1.05);
    }
    .btn-booking:disabled {
        background: #6c757d;
        cursor: not-allowed;
    }
    .court-item {
        transition: all 0.3s ease;
    }
</style>

<div class="container py-4">
    <!-- Header -->
    <div class="row mb-4">
        <div class="col-md-8">
            <h2 class="fw-bold">Pilih Lapangan Favorit Anda</h2>
            <p class="text-muted">Booking lapangan premium dengan fasilitas terbaik</p>
        </div>
        <div class="col-md-4 text-end">
            <div class="btn-group">
                <button class="btn btn-outline-primary active" onclick="filterCourts('all')">All</button>
                <button class="btn btn-outline-primary" onclick="filterCourts('standard')">Standard</button>
                <button class="btn btn-outline-primary" onclick="filterCourts('premium')">Premium</button>
            </div>
        </div>
    </div>

    <!-- Lapangan Grid -->
    <div class="row g-4" id="courtsGrid">
        <% for (java.util.Map<String, Object> lapangan : lapanganList) {
                int id = Integer.parseInt((String) lapangan.get("id"));
                String nama = (String) lapangan.get("nama");
                String jenis = (String) lapangan.get("jenis");
                int harga = (int) lapangan.get("harga");
                String status = (String) lapangan.get("status");
                String gambar = (String) lapangan.get("gambar");

                boolean isAvailable = "tersedia".equals(status);
                boolean isPremium = "premium".equals(jenis);
                String statusClass = isAvailable ? "available" : "booked";
                String statusText = isAvailable ? "Tersedia" : "Dibooking";
        %>
        <div class="col-md-4 col-sm-6 court-item" data-jenis="<%= jenis%>" data-status="<%= status%>">
            <div class="card court-card shadow-sm">
                <div class="position-relative">
                    <img src="images/<%= gambar%>" class="court-img" alt="<%= nama%>">
                    <div class="court-badge">
                        <% if (isPremium) { %>
                        <span class="badge premium-label">PREMIUM</span>
                        <% } else {%>
                        <span class="badge bg-primary"><%= jenis.toUpperCase()%></span>
                        <% }%>
                    </div>
                </div>

                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start mb-2">
                        <h5 class="card-title mb-0"><%= nama%></h5>
                        <span class="status-badge <%= statusClass%>"><%= statusText%></span>
                    </div>

                    <div class="mb-3">
                        <div class="price-tag">Rp <%= String.format("%,d", harga)%>/jam</div>
                        <small class="text-muted">Minimal booking 1 jam</small>
                    </div>

                    <div class="mb-3">
                        <h6>Fasilitas:</h6>
                        <div class="d-flex flex-wrap gap-2">
                            <span class="badge bg-light text-dark">Raket Pro</span>
                            <span class="badge bg-light text-dark">Bola Baru</span>
                            <% if (isPremium) { %>
                            <span class="badge bg-warning">AC Ruangan</span>
                            <span class="badge bg-warning">Lounge VIP</span>
                            <% } %>
                        </div>
                    </div>

                    <div class="d-grid gap-2">
                        <% if (isLoggedIn) { %>
                        <% if (isAvailable) {%>
                        <!-- SIMPLE BOOKING LINK - NO MODAL -->
                        <a href="index.jsp?halaman=booking-process&lapangan_id=<%= id%>&tanggal=<%= tomorrowStr%>&jam_mulai=10:00&durasi=2" 
                           class="btn btn-booking">
                            <i class="bi bi-calendar-check me-2"></i> Booking Sekarang
                        </a>
                        <% } else { %>
                        <button class="btn btn-secondary" disabled>
                            <i class="bi bi-calendar-x me-2"></i> Tidak Tersedia
                        </button>
                        <% } %>
                        <% } else { %>
                        <button class="btn btn-booking" onclick="showLoginAlert()">
                            <i class="bi bi-lock me-2"></i> Login untuk Booking
                        </button>
                        <% }%>

                        <button class="btn btn-outline-primary" onclick="showCourtDetail(<%= id%>, '<%= nama%>', '<%= jenis%>', <%= harga%>, '<%= status%>')">
                            <i class="bi bi-info-circle me-2"></i> Detail Lapangan
                        </button>
                    </div>
                </div>
            </div>
        </div>
        <% }%>
    </div>

    <!-- Booking Tips -->
    <div class="row mt-5">
        <div class="col-12">
            <div class="card border-info">
                <div class="card-header bg-info text-white">
                    <h5 class="mb-0"><i class="bi bi-lightbulb me-2"></i> Tips Booking</h5>
                </div>
                <div class="card-body">
                    <div class="row">
                        <div class="col-md-4">
                            <h6><i class="bi bi-clock text-primary me-2"></i> Jam Sibuk</h6>
                            <p class="small">18:00 - 21:00 (Weekdays)<br>09:00 - 21:00 (Weekend)</p>
                        </div>
                        <div class="col-md-4">
                            <h6><i class="bi bi-cash-coin text-success me-2"></i> Diskon</h6>
                            <p class="small">Booking 3 jam dapat diskon 10%<br>Member VIP diskon 15%</p>
                        </div>
                        <div class="col-md-4">
                            <h6><i class="bi bi-people text-warning me-2"></i> Kapasitas</h6>
                            <p class="small">Maksimal 4 pemain per lapangan<br>Minimal 2 pemain untuk booking</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Court Detail Modal -->
<div class="modal fade" id="detailModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="detailTitle"></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body" id="detailContent">
                <!-- Content will be filled by JavaScript -->
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Tutup</button>
                <button type="button" class="btn btn-primary" data-bs-dismiss="modal">OK</button>
            </div>
        </div>
    </div>
</div>

<script>
    // Filter courts
    function filterCourts(filter) {
        const items = document.querySelectorAll('.court-item');
        const buttons = document.querySelectorAll('.btn-group .btn');

        // Update active button
        buttons.forEach(btn => {
            btn.classList.remove('active');
            if (btn.textContent.toLowerCase() === filter) {
                btn.classList.add('active');
            } else if (filter === 'all' && btn.textContent === 'All') {
                btn.classList.add('active');
            }
        });

        // Filter items
        items.forEach(item => {
            if (filter === 'all' || item.dataset.jenis === filter) {
                item.style.display = 'block';
            } else {
                item.style.display = 'none';
            }
        });
    }

    // Show court details
    function showCourtDetail(id, name, type, price, status) {
        const isPremium = type === 'premium';
        const isAvailable = status === 'tersedia';

        // Create button HTML based on availability
        let buttonHtml = '';
        if (isAvailable) {
            // Tomorrow's date
            const tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            const tomorrowStr = tomorrow.toISOString().split('T')[0];

            buttonHtml = '<a href="index.jsp?halaman=booking-process&lapangan_id=' + id +
                    '&tanggal=' + tomorrowStr + '&jam_mulai=10:00&durasi=2" ' +
                    'class="btn btn-primary w-100 mb-2">' +
                    '<i class="bi bi-calendar-check me-2"></i> Booking Sekarang' +
                    '</a>';
        } else {
            buttonHtml = '<button class="btn btn-secondary w-100 mb-2" disabled>' +
                    '<i class="bi bi-calendar-x me-2"></i> Penuh' +
                    '</button>';
        }

        const detailContent = `
            <div class="mb-3">
                <h6>Informasi Lapangan:</h6>
                <p><strong>Nama:</strong> ${name}</p>
                <p><strong>Tipe:</strong> <span class="badge ${isPremium ? 'premium-label' : 'bg-primary'}">${isPremium ? 'PREMIUM' : 'STANDARD'}</span></p>
                <p><strong>Harga:</strong> Rp <span class="format-price">${price}</span>/jam</p>
                <p><strong>Status:</strong> <span class="badge ${isAvailable ? 'available' : 'booked'}">${isAvailable ? 'TERSEDIA' : 'DIBOOKING'}</span></p>
            </div>
            <div class="mb-3">
                <h6>Fasilitas:</h6>
                <ul class="list-group">
    ${isPremium ? 
      '<li class="list-group-item">✓ Lapangan Indoor Ber-AC</li>' +
      '<li class="list-group-item">✓ Lounge VIP dengan minuman gratis</li>' +
      '<li class="list-group-item">✓ Raket Professional Grade</li>' +
      '<li class="list-group-item">✓ Bola baru setiap sesi</li>' +
      '<li class="list-group-item">✓ Parkir khusus member</li>' +
      '<li class="list-group-item">✓ Locker room dengan shower</li>' :
      '<li class="list-group-item">✓ Lapangan Outdoor Standar</li>' +
      '<li class="list-group-item">✓ Raket standar tersedia</li>' +
      '<li class="list-group-item">✓ Bola baru (opsional)</li>' +
      '<li class="list-group-item">✓ Parkir umum</li>' +
      '<li class="list-group-item">✓ Ruang ganti</li>'
    }
                </ul>
            </div>
            <div class="mb-3">
                <h6>Jam Operasional:</h6>
                <p>Senin - Jumat: 08:00 - 22:00 WIB</p>
                <p>Sabtu - Minggu: 07:00 - 23:00 WIB</p>
            </div>
    ${buttonHtml}
        `;

        document.getElementById('detailTitle').textContent = 'Detail: ' + name;
        document.getElementById('detailContent').innerHTML = detailContent;
        const detailModal = new bootstrap.Modal(document.getElementById('detailModal'));
        detailModal.show();
    }

    // Login alert
    function showLoginAlert() {
        if (confirm('Silakan login terlebih dahulu untuk melakukan booking.\nLogin sekarang?')) {
            window.location.href = 'index.jsp?halaman=dashboard&login=demo';
        }
    }

    // Initialize filter buttons
    document.addEventListener('DOMContentLoaded', function () {
        const filterButtons = document.querySelectorAll('.btn-group .btn');
        filterButtons.forEach(btn => {
            btn.addEventListener('click', function () {
                filterButtons.forEach(b => b.classList.remove('active'));
                this.classList.add('active');
            });
        });
    });
</script>