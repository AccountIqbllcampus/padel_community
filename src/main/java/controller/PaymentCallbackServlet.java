/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package controller;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import org.json.JSONObject;

@WebServlet("/payment-callback")
public class PaymentCallbackServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Baca JSON body dari payment gateway
        StringBuilder jsonBuffer = new StringBuilder();
        String line;
        try {
            while ((line = request.getReader().readLine()) != null) {
                jsonBuffer.append(line);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid request body");
            return;
        }

        String jsonBody = jsonBuffer.toString();
        System.out.println("📨 Received callback: " + jsonBody);

        // Parse JSON
        String orderId = "";
        String transactionStatus = "";
        String grossAmount = "";

        try {
            JSONObject json = new JSONObject(jsonBody);
            orderId = json.getString("order_id");
            transactionStatus = json.getString("transaction_status");
            grossAmount = json.getString("gross_amount");
        } catch (Exception e) {
            // Jika bukan JSON, coba ambil dari parameter biasa
            orderId = request.getParameter("order_id");
            transactionStatus = request.getParameter("transaction_status");
            grossAmount = request.getParameter("gross_amount");
        }

        if (orderId == null || orderId.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing order_id");
            return;
        }

        Connection conn = null;
        PreparedStatement stmt = null;

        try {
            // Koneksi PostgreSQL - GANTI PASSWORD DI SINI
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(
                    "jdbc:postgresql://localhost:5432/padel_community",
                    "postgres",
                    "iqbalaja21" // 🔴 GANTI DENGAN PASSWORD POSTGRESQL KAMU
            );

            conn.setAutoCommit(false);

            // 1. Cari peminjaman_id berdasarkan kode_booking
            String sqlFind = "SELECT peminjaman_id FROM peminjaman WHERE kode_booking = ?";
            stmt = conn.prepareStatement(sqlFind);
            stmt.setString(1, orderId);
            ResultSet rs = stmt.executeQuery();

            int peminjamanId = 0;
            if (rs.next()) {
                peminjamanId = rs.getInt("peminjaman_id");
            }
            rs.close();

            if (peminjamanId == 0) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Booking not found: " + orderId);
                return;
            }

            // 2. Tentukan status pembayaran
            String statusPembayaran = "belum bayar";
            if (transactionStatus != null) {
                if (transactionStatus.equals("capture") || transactionStatus.equals("settlement")) {
                    statusPembayaran = "lunas";
                } else if (transactionStatus.equals("deny") || transactionStatus.equals("cancel") || transactionStatus.equals("expire")) {
                    statusPembayaran = "gagal";
                }
            }

            // 3. Update atau Insert ke tabel pembayaran
            String sqlCheck = "SELECT pembayaran_id FROM pembayaran WHERE peminjaman_id = ?";
            stmt = conn.prepareStatement(sqlCheck);
            stmt.setInt(1, peminjamanId);
            rs = stmt.executeQuery();

            int totalBayar = 0;
            try {
                totalBayar = Integer.parseInt(grossAmount);
            } catch (NumberFormatException e) {
                totalBayar = 0;
            }

            if (rs.next()) {
                // Update existing
                String sqlUpdate = "UPDATE pembayaran SET status = ?, total_bayar = ?, tanggal_bayar = NOW() WHERE peminjaman_id = ?";
                stmt = conn.prepareStatement(sqlUpdate);
                stmt.setString(1, statusPembayaran);
                stmt.setInt(2, totalBayar);
                stmt.setInt(3, peminjamanId);
                stmt.executeUpdate();
            } else {
                // Insert new
                String sqlInsert = "INSERT INTO pembayaran (peminjaman_id, metode, total_bayar, status, tanggal_bayar) VALUES (?, ?, ?, ?, NOW())";
                stmt = conn.prepareStatement(sqlInsert);
                stmt.setInt(1, peminjamanId);
                stmt.setString(2, "MIDTRANS");
                stmt.setInt(3, totalBayar);
                stmt.setString(4, statusPembayaran);
                stmt.executeUpdate();
            }
            rs.close();

            // 4. Update status peminjaman
            String statusPeminjaman = "booking";
            if (statusPembayaran.equals("lunas")) {
                statusPeminjaman = "confirmed";
            } else if (statusPembayaran.equals("gagal")) {
                statusPeminjaman = "cancelled";
            }

            String sqlUpdatePeminjaman = "UPDATE peminjaman SET status = ? WHERE peminjaman_id = ?";
            stmt = conn.prepareStatement(sqlUpdatePeminjaman);
            stmt.setString(1, statusPeminjaman);
            stmt.setInt(2, peminjamanId);
            stmt.executeUpdate();

            conn.commit();

            System.out.println("✅ Payment callback success: " + orderId + " -> " + statusPembayaran);

            // Response ke payment gateway
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.getWriter().print("{\"status\":\"OK\", \"message\":\"Callback processed\"}");

        } catch (ClassNotFoundException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database driver not found");
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                }
            }
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error: " + e.getMessage());
        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (Exception ex) {
                }
            }
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Internal Server Error: " + e.getMessage());
        } finally {
            try {
                if (stmt != null) {
                    stmt.close();
                }
            } catch (Exception e) {
            }
            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (Exception e) {
            }
        }
    }

    // Juga handle GET untuk testing
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html");
        response.getWriter().println("<html>");
        response.getWriter().println("<head><title>Payment Callback Endpoint</title></head>");
        response.getWriter().println("<body>");
        response.getWriter().println("<h3>Payment Callback Endpoint</h3>");
        response.getWriter().println("<p>This endpoint should receive POST from payment gateway.</p>");
        response.getWriter().println("<p>Current Time: " + new java.util.Date() + "</p>");
        response.getWriter().println("</body>");
        response.getWriter().println("</html>");
    }
}
