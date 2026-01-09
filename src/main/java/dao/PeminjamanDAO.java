/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import model.Peminjaman;
import model.User;
import model.Lapangan;
import util.KoneksiDB;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

public class PeminjamanDAO {

    // ========== GET ALL BOOKINGS ==========
    public List<Peminjaman> getAll() {
        List<Peminjaman> list = new ArrayList<>();
        String sql = "SELECT p.*, u.nama as user_nama, u.email, u.no_hp, "
                + "l.nama_lapangan, l.jenis, l.harga_per_jam, l.status as lapangan_status "
                + "FROM peminjaman p "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "ORDER BY p.tanggal DESC, p.jam_mulai DESC";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToPeminjaman(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET BY USER ID ==========
    public List<Peminjaman> getByUserId(int userId) {
        List<Peminjaman> list = new ArrayList<>();
        String sql = "SELECT p.*, u.nama as user_nama, u.email, u.no_hp, "
                + "l.nama_lapangan, l.jenis, l.harga_per_jam, l.status as lapangan_status "
                + "FROM peminjaman p "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE p.user_id = ? "
                + "ORDER BY p.tanggal DESC, p.jam_mulai DESC";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet r = ps.executeQuery()) {
                while (r.next()) {
                    list.add(mapResultSetToPeminjaman(r));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET BY ID ==========
    public Peminjaman getById(int peminjamanId) {
        Peminjaman peminjaman = null;
        String sql = "SELECT p.*, u.nama as user_nama, u.email, u.no_hp, "
                + "l.nama_lapangan, l.jenis, l.harga_per_jam, l.status as lapangan_status "
                + "FROM peminjaman p "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE p.peminjaman_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, peminjamanId);
            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    peminjaman = mapResultSetToPeminjaman(r);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return peminjaman;
    }

    // ========== GET BY DATE (SQL DATE) ==========
    public List<Peminjaman> getByDate(java.sql.Date tanggal) {
        List<Peminjaman> list = new ArrayList<>();
        String sql = "SELECT p.*, u.nama as user_nama, u.email, u.no_hp, "
                + "l.nama_lapangan, l.jenis, l.harga_per_jam, l.status as lapangan_status "
                + "FROM peminjaman p "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE p.tanggal = ? "
                + "ORDER BY p.jam_mulai";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setDate(1, tanggal);
            try (ResultSet r = ps.executeQuery()) {
                while (r.next()) {
                    list.add(mapResultSetToPeminjaman(r));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET BY DATE (STRING) ==========
    public List<Peminjaman> getByDateString(String dateString) {
        try {
            if (dateString == null || dateString.trim().isEmpty()) {
                return new ArrayList<>();
            }
            java.sql.Date sqlDate = java.sql.Date.valueOf(dateString);
            return getByDate(sqlDate);
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // ========== GET TODAY'S BOOKINGS ==========
    public List<Peminjaman> getTodayBookings() {
        java.sql.Date today = new java.sql.Date(System.currentTimeMillis());
        return getByDate(today);
    }

    // ========== INSERT NEW BOOKING ==========
    public int insert(Peminjaman peminjaman) {
        String sql = "INSERT INTO peminjaman (user_id, lapangan_id, tanggal, jam_mulai, jam_selesai, status) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, peminjaman.getUserId());
            ps.setInt(2, peminjaman.getLapanganId());
            ps.setDate(3, new java.sql.Date(peminjaman.getTanggal().getTime()));
            ps.setTime(4, peminjaman.getJamMulai());
            ps.setTime(5, peminjaman.getJamSelesai());
            ps.setString(6, peminjaman.getStatus());

            int affectedRows = ps.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }

            return 0;

        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // ========== UPDATE BOOKING ==========
    public boolean update(Peminjaman peminjaman) {
        String sql = "UPDATE peminjaman SET user_id = ?, lapangan_id = ?, tanggal = ?, "
                + "jam_mulai = ?, jam_selesai = ?, status = ? WHERE peminjaman_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, peminjaman.getUserId());
            ps.setInt(2, peminjaman.getLapanganId());
            ps.setDate(3, new java.sql.Date(peminjaman.getTanggal().getTime()));
            ps.setTime(4, peminjaman.getJamMulai());
            ps.setTime(5, peminjaman.getJamSelesai());
            ps.setString(6, peminjaman.getStatus());
            ps.setInt(7, peminjaman.getPeminjamanId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== UPDATE STATUS ==========
    public boolean updateStatus(int peminjamanId, String status) {
        String sql = "UPDATE peminjaman SET status = ? WHERE peminjaman_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, peminjamanId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== DELETE BOOKING ==========
    public boolean delete(int peminjamanId) {
        String sql = "DELETE FROM peminjaman WHERE peminjaman_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, peminjamanId);
            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== CHECK AVAILABILITY ==========
    public boolean isLapanganAvailable(int lapanganId, java.sql.Date tanggal,
            Time jamMulai, Time jamSelesai,
            int excludePeminjamanId) {
        String sql = "SELECT COUNT(*) FROM peminjaman "
                + "WHERE lapangan_id = ? AND tanggal = ? "
                + "AND status NOT IN ('batal', 'selesai') "
                + "AND ((jam_mulai < ? AND jam_selesai > ?) "
                + "OR (jam_mulai < ? AND jam_selesai > ?) "
                + "OR (jam_mulai >= ? AND jam_mulai < ?) "
                + "OR (jam_selesai > ? AND jam_selesai <= ?))";

        if (excludePeminjamanId > 0) {
            sql += " AND peminjaman_id != ?";
        }

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            int paramIndex = 1;
            ps.setInt(paramIndex++, lapanganId);
            ps.setDate(paramIndex++, tanggal);
            ps.setTime(paramIndex++, jamSelesai);
            ps.setTime(paramIndex++, jamMulai);
            ps.setTime(paramIndex++, jamSelesai);
            ps.setTime(paramIndex++, jamMulai);
            ps.setTime(paramIndex++, jamMulai);
            ps.setTime(paramIndex++, jamSelesai);
            ps.setTime(paramIndex++, jamMulai);
            ps.setTime(paramIndex++, jamSelesai);

            if (excludePeminjamanId > 0) {
                ps.setInt(paramIndex, excludePeminjamanId);
            }

            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    return r.getInt(1) == 0;
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // ========== GET BOOKED TIME SLOTS ==========
    public List<String> getBookedTimeSlots(int lapanganId, java.sql.Date tanggal) {
        List<String> bookedSlots = new ArrayList<>();
        String sql = "SELECT jam_mulai FROM peminjaman "
                + "WHERE lapangan_id = ? AND tanggal = ? "
                + "AND status NOT IN ('batal', 'selesai') "
                + "ORDER BY jam_mulai";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, lapanganId);
            ps.setDate(2, tanggal);

            try (ResultSet r = ps.executeQuery()) {
                while (r.next()) {
                    Time jamMulai = r.getTime("jam_mulai");
                    bookedSlots.add(jamMulai.toString().substring(0, 5));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return bookedSlots;
    }

    // ========== HELPER METHOD: MAP RESULT SET ==========
    private Peminjaman mapResultSetToPeminjaman(ResultSet r) throws SQLException {
        Peminjaman p = new Peminjaman();
        p.setPeminjamanId(r.getInt("peminjaman_id"));
        p.setUserId(r.getInt("user_id"));
        p.setLapanganId(r.getInt("lapangan_id"));
        p.setTanggal(r.getDate("tanggal"));
        p.setJamMulai(r.getTime("jam_mulai"));
        p.setJamSelesai(r.getTime("jam_selesai"));
        p.setStatus(r.getString("status"));
        p.setCreatedAt(r.getTimestamp("created_at"));

        // Set user data
        if (r.getString("user_nama") != null) {
            User user = new User();
            user.setNama(r.getString("user_nama"));
            user.setEmail(r.getString("email"));
            user.setNoHp(r.getString("no_hp"));
            p.setUser(user);
        }

        // Set lapangan data
        if (r.getString("nama_lapangan") != null) {
            Lapangan lapangan = new Lapangan();
            lapangan.setNamaLapangan(r.getString("nama_lapangan"));
            lapangan.setJenis(r.getString("jenis"));
            lapangan.setHargaPerJam(r.getInt("harga_per_jam"));
            lapangan.setStatus(r.getString("lapangan_status"));
            p.setLapangan(lapangan);
        }

        return p;
    }

    // ========== HELPER METHOD: FORMAT STATUS BADGE ==========
    public static String getStatusBadge(String status) {
        if (status == null) {
            return "";
        }

        switch (status.toLowerCase()) {
            case "booking":
                return "<span class='badge bg-warning'>Booking</span>";
            case "diproses":
                return "<span class='badge bg-info'>Diproses</span>";
            case "selesai":
                return "<span class='badge bg-success'>Selesai</span>";
            case "batal":
                return "<span class='badge bg-danger'>Batal</span>";
            default:
                return "<span class='badge bg-secondary'>" + status + "</span>";
        }
    }

    // ========== GET ACTIVE BOOKINGS ==========
    public List<Peminjaman> getActiveBookings() {
        List<Peminjaman> list = new ArrayList<>();
        String sql = "SELECT p.*, u.nama as user_nama, u.email, u.no_hp, "
                + "l.nama_lapangan, l.jenis, l.harga_per_jam, l.status as lapangan_status "
                + "FROM peminjaman p "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE p.status IN ('booking', 'diproses') "
                + "ORDER BY p.tanggal, p.jam_mulai";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToPeminjaman(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== COUNT TODAY'S BOOKINGS ==========
    public int getTodayBookingCount() {
        String sql = "SELECT COUNT(*) FROM peminjaman WHERE tanggal = CURRENT_DATE";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            if (r.next()) {
                return r.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }
}
