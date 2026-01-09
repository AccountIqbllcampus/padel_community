/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import model.Pembayaran;
import model.Peminjaman;
import util.KoneksiDB;
import java.sql.*;
import java.util.*;

public class PembayaranDAO {

    // ========== GET ALL PAYMENTS ==========
    public List<Pembayaran> getAll() {
        List<Pembayaran> list = new ArrayList<>();
        String sql = "SELECT pb.*, p.tanggal, p.jam_mulai, p.jam_selesai, "
                + "u.nama as user_nama, l.nama_lapangan "
                + "FROM pembayaran pb "
                + "LEFT JOIN peminjaman p ON pb.peminjaman_id = p.peminjaman_id "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "ORDER BY pb.pembayaran_id DESC";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToPembayaran(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET BY PEMINJAMAN ID ==========
    public List<Pembayaran> getByPeminjamanId(int peminjamanId) {
        List<Pembayaran> list = new ArrayList<>();
        String sql = "SELECT pb.*, p.tanggal, p.jam_mulai, p.jam_selesai, "
                + "u.nama as user_nama, l.nama_lapangan "
                + "FROM pembayaran pb "
                + "LEFT JOIN peminjaman p ON pb.peminjaman_id = p.peminjaman_id "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE pb.peminjaman_id = ? "
                + "ORDER BY pb.pembayaran_id DESC";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, peminjamanId);
            try (ResultSet r = ps.executeQuery()) {
                while (r.next()) {
                    list.add(mapResultSetToPembayaran(r));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET BY ID ==========
    public Pembayaran getById(int pembayaranId) {
        Pembayaran pembayaran = null;
        String sql = "SELECT pb.*, p.tanggal, p.jam_mulai, p.jam_selesai, "
                + "u.nama as user_nama, l.nama_lapangan "
                + "FROM pembayaran pb "
                + "LEFT JOIN peminjaman p ON pb.peminjaman_id = p.peminjaman_id "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE pb.pembayaran_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, pembayaranId);
            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    pembayaran = mapResultSetToPembayaran(r);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return pembayaran;
    }

    // ========== INSERT NEW PAYMENT ==========
    public int insert(Pembayaran pembayaran) {
        String sql = "INSERT INTO pembayaran (peminjaman_id, metode, total_bayar, status, tanggal_bayar) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, pembayaran.getPeminjamanId());
            ps.setString(2, pembayaran.getMetode());
            ps.setInt(3, pembayaran.getTotalBayar());
            ps.setString(4, pembayaran.getStatus());

            if (pembayaran.getTanggalBayar() != null) {
                ps.setTimestamp(5, pembayaran.getTanggalBayar());
            } else {
                ps.setTimestamp(5, null);
            }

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

    // ========== UPDATE PAYMENT ==========
    public boolean update(Pembayaran pembayaran) {
        String sql = "UPDATE pembayaran SET peminjaman_id = ?, metode = ?, total_bayar = ?, "
                + "status = ?, tanggal_bayar = ? WHERE pembayaran_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, pembayaran.getPeminjamanId());
            ps.setString(2, pembayaran.getMetode());
            ps.setInt(3, pembayaran.getTotalBayar());
            ps.setString(4, pembayaran.getStatus());

            if (pembayaran.getTanggalBayar() != null) {
                ps.setTimestamp(5, pembayaran.getTanggalBayar());
            } else {
                ps.setTimestamp(5, null);
            }

            ps.setInt(6, pembayaran.getPembayaranId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== UPDATE PAYMENT STATUS ==========
    public boolean updateStatus(int pembayaranId, String status) {
        String sql = "UPDATE pembayaran SET status = ?";

        if ("lunas".equalsIgnoreCase(status)) {
            sql += ", tanggal_bayar = NOW()";
        }

        sql += " WHERE pembayaran_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, pembayaranId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== DELETE PAYMENT ==========
    public boolean delete(int pembayaranId) {
        String sql = "DELETE FROM pembayaran WHERE pembayaran_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, pembayaranId);
            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== GET TOTAL PAYMENT BY BOOKING ==========
    public int getTotalBayarByPeminjaman(int peminjamanId) {
        String sql = "SELECT SUM(total_bayar) FROM pembayaran WHERE peminjaman_id = ? AND status = 'lunas'";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, peminjamanId);
            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    return r.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ========== CHECK IF PAYMENT COMPLETE ==========
    public boolean isPaymentComplete(int peminjamanId, int totalHarga) {
        int totalBayar = getTotalBayarByPeminjaman(peminjamanId);
        return totalBayar >= totalHarga;
    }

    // ========== GET PENDING PAYMENTS ==========
    public List<Pembayaran> getPendingPayments() {
        List<Pembayaran> list = new ArrayList<>();
        String sql = "SELECT pb.*, p.tanggal, p.jam_mulai, p.jam_selesai, "
                + "u.nama as user_nama, l.nama_lapangan "
                + "FROM pembayaran pb "
                + "LEFT JOIN peminjaman p ON pb.peminjaman_id = p.peminjaman_id "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE pb.status = 'belum bayar' "
                + "ORDER BY pb.pembayaran_id DESC";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToPembayaran(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET TODAY'S PAYMENTS ==========
    public List<Pembayaran> getTodayPayments() {
        List<Pembayaran> list = new ArrayList<>();
        String sql = "SELECT pb.*, p.tanggal, p.jam_mulai, p.jam_selesai, "
                + "u.nama as user_nama, l.nama_lapangan "
                + "FROM pembayaran pb "
                + "LEFT JOIN peminjaman p ON pb.peminjaman_id = p.peminjaman_id "
                + "LEFT JOIN users u ON p.user_id = u.user_id "
                + "LEFT JOIN lapangan l ON p.lapangan_id = l.lapangan_id "
                + "WHERE DATE(pb.tanggal_bayar) = CURRENT_DATE "
                + "ORDER BY pb.tanggal_bayar DESC";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToPembayaran(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== GET TOTAL INCOME BY MONTH ==========
    public int getTotalIncomeByMonth(int year, int month) {
        String sql = "SELECT SUM(total_bayar) FROM pembayaran "
                + "WHERE status = 'lunas' "
                + "AND EXTRACT(YEAR FROM tanggal_bayar) = ? "
                + "AND EXTRACT(MONTH FROM tanggal_bayar) = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, year);
            ps.setInt(2, month);

            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    return r.getInt(1);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ========== HELPER METHOD: MAP RESULT SET ==========
    private Pembayaran mapResultSetToPembayaran(ResultSet r) throws SQLException {
        Pembayaran pb = new Pembayaran();
        pb.setPembayaranId(r.getInt("pembayaran_id"));
        pb.setPeminjamanId(r.getInt("peminjaman_id"));
        pb.setMetode(r.getString("metode"));
        pb.setTotalBayar(r.getInt("total_bayar"));
        pb.setStatus(r.getString("status"));
        pb.setTanggalBayar(r.getTimestamp("tanggal_bayar"));

        // Set peminjaman data
        if (r.getString("nama_lapangan") != null) {
            Peminjaman peminjaman = new Peminjaman();
            peminjaman.setTanggal(r.getDate("tanggal"));
            peminjaman.setJamMulai(r.getTime("jam_mulai"));
            peminjaman.setJamSelesai(r.getTime("jam_selesai"));
            pb.setPeminjaman(peminjaman);
        }

        return pb;
    }

    // ========== HELPER METHOD: FORMAT PAYMENT STATUS ==========
    public static String getPaymentStatusBadge(String status) {
        if (status == null) {
            return "";
        }

        switch (status.toLowerCase()) {
            case "lunas":
                return "<span class='badge bg-success'>Lunas</span>";
            case "belum bayar":
                return "<span class='badge bg-warning'>Belum Bayar</span>";
            case "dp":
                return "<span class='badge bg-info'>DP</span>";
            case "batal":
                return "<span class='badge bg-danger'>Batal</span>";
            default:
                return "<span class='badge bg-secondary'>" + status + "</span>";
        }
    }

    // ========== GET PAYMENT SUMMARY ==========
    public Map<String, Integer> getPaymentSummary() {
        Map<String, Integer> summary = new HashMap<>();
        String sql = "SELECT status, COUNT(*) as count, SUM(total_bayar) as total "
                + "FROM pembayaran GROUP BY status";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                String status = r.getString("status");
                int count = r.getInt("count");
                summary.put(status + "_count", count);
                summary.put(status + "_total", r.getInt("total"));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return summary;
    }
}
