<%-- 
    Document   : community
    Created on : Jan 3, 2026, 11:13:56 PM
    Author     : rafli
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<style>
    /* Custom Styling untuk menyamai gambar */
    .community-card {
        border: none;
        border-radius: 15px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        transition: transform 0.2s;
        overflow: hidden;
    }
    .community-card:hover {
        transform: translateY(-5px);
    }
    .sport-type {
        font-size: 0.85rem;
        color: #6c757d;
        margin-bottom: 2px;
    }
    .team-name {
        font-weight: 800;
        font-size: 1.1rem;
        text-transform: uppercase;
        margin-bottom: 5px;
    }
    .level-badge {
        font-size: 0.8rem;
        color: #6c757d;
        display: flex;
        align-items: center;
        gap: 5px;
    }
    .info-row {
        font-size: 0.9rem;
        color: #495057;
        margin-bottom: 8px;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .info-row i {
        color: #adb5bd;
        width: 18px;
    }
    .price-tag {
        font-weight: 600;
    }
    .avatar-circle {
        width: 60px;
        height: 60px;
        border-radius: 50%;
        object-fit: cover;
        background-color: #f8f9fa;
        border: 1px solid #eee;
    }
</style>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h3>Komunitas Padel</h3>
        <button class="btn btn-outline-primary btn-sm">+ Buat Mabar</button>
    </div>

    <div class="row g-4">
        <div class="col-md-4">
            <div class="card community-card h-100">
                <div class="card-body">
                    <div class="d-flex align-items-center mb-3">
                        <img src="https://ui-avatars.com/api/?name=Padel+Club&background=0D6EFD&color=fff" class="avatar-circle me-3">
                        <div>
                            <div class="sport-type">Padel Match</div>
                            <div class="team-name">Padel Mania JKT</div>
                            <div class="level-badge">
                                <i class="bi bi-shield-check"></i> Level Putih I
                            </div>
                        </div>
                    </div>
                    
                    <div class="info-row">
                        <i class="bi bi-calendar3"></i> 10 Jan 2026 • 19:00
                    </div>
                    <div class="info-row">
                        <i class="bi bi-geo-alt"></i> Lapangan The Smash (Standard)
                    </div>
                    <div class="info-row">
                        <i class="bi bi-wallet2"></i> 
                        <span class="price-tag">Biaya • 150.000 | Dp • 50.000</span>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card community-card h-100">
                <div class="card-body">
                    <div class="d-flex align-items-center mb-3">
                        <img src="https://ui-avatars.com/api/?name=Pro+Player&background=FFD700&color=000" class="avatar-circle me-3">
                        <div>
                            <div class="sport-type">Padel Premium</div>
                            <div class="team-name">Elite Smasher</div>
                            <div class="level-badge text-warning">
                                <i class="bi bi-star-fill"></i> Level Gold • 5.00
                            </div>
                        </div>
                    </div>
                    
                    <div class="info-row">
                        <i class="bi bi-calendar3"></i> 11 Jan 2026 • 08:00
                    </div>
                    <div class="info-row">
                        <i class="bi bi-geo-alt"></i> Lapangan Grand Slam (Premium)
                    </div>
                    <div class="info-row">
                        <i class="bi bi-wallet2"></i> 
                        <span class="price-tag">Biaya • 250.000 | Dp • 100.000</span>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card community-card h-100">
                <div class="card-body">
                    <div class="d-flex align-items-center mb-3">
                        <img src="https://ui-avatars.com/api/?name=Lady+Padel&background=E83E8C&color=fff" class="avatar-circle me-3">
                        <div>
                            <div class="sport-type">Padel Match</div>
                            <div class="team-name">Lady Smasher</div>
                            <div class="level-badge">
                                <i class="bi bi-shield-check"></i> Level Putih I
                            </div>
                        </div>
                    </div>
                    
                    <div class="info-row">
                        <i class="bi bi-calendar3"></i> 12 Jan 2026 • 16:00
                    </div>
                    <div class="info-row">
                        <i class="bi bi-geo-alt"></i> Lapangan The Volley (Standard)
                    </div>
                    <div class="info-row">
                        <i class="bi bi-wallet2"></i> 
                        <span class="price-tag">Biaya • 150.000 | Dp • 0</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
