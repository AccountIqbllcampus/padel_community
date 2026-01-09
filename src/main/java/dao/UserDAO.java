/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import model.User;
import util.KoneksiDB;
import java.sql.*;
import java.util.*;

public class UserDAO {

    // ========== LOGIN METHOD ==========
    public User login(String email, String password) {
        User user = null;
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, password); // NOTE: sebaiknya password di-hash dulu

            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    user = new User();
                    user.setUserId(r.getInt("user_id"));
                    user.setNama(r.getString("nama"));
                    user.setEmail(r.getString("email"));
                    user.setPassword(r.getString("password"));
                    user.setNoHp(r.getString("no_hp"));
                    user.setRole(r.getString("role"));
                    user.setCreatedAt(r.getTimestamp("created_at"));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }

    // ========== GET USER BY ID ==========
    public User getById(int userId) {
        User user = null;
        String sql = "SELECT * FROM users WHERE user_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, userId);
            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    user = mapResultSetToUser(r);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }

    // ========== GET USER BY EMAIL ==========
    public User getByEmail(String email) {
        User user = null;
        String sql = "SELECT * FROM users WHERE email = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, email);
            try (ResultSet r = ps.executeQuery()) {
                if (r.next()) {
                    user = mapResultSetToUser(r);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return user;
    }

    // ========== GET ALL USERS ==========
    public List<User> getAll() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY user_id DESC";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                list.add(mapResultSetToUser(r));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // ========== CREATE USER ==========
    public boolean create(User user) {
        String sql = "INSERT INTO users (nama, email, password, no_hp, role) VALUES (?, ?, ?, ?, ?)";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, user.getNama());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getNoHp());
            ps.setString(5, user.getRole());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== UPDATE USER ==========
    public boolean update(User user) {
        String sql = "UPDATE users SET nama = ?, email = ?, no_hp = ?, role = ? WHERE user_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, user.getNama());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getNoHp());
            ps.setString(4, user.getRole());
            ps.setInt(5, user.getUserId());

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== UPDATE PASSWORD ==========
    public boolean updatePassword(int userId, String newPassword) {
        String sql = "UPDATE users SET password = ? WHERE user_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setString(1, newPassword);
            ps.setInt(2, userId);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== DELETE USER ==========
    public boolean delete(int userId) {
        String sql = "DELETE FROM users WHERE user_id = ?";

        try (Connection c = KoneksiDB.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {

            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== COUNT USERS ==========
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM users";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            if (r.next()) {
                return r.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ========== COUNT ADMINS ==========
    public int countAdmins() {
        String sql = "SELECT COUNT(*) FROM users WHERE role = 'admin'";

        try (Connection c = KoneksiDB.getConnection(); Statement s = c.createStatement(); ResultSet r = s.executeQuery(sql)) {

            if (r.next()) {
                return r.getInt(1);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // ========== HELPER METHOD ==========
    private User mapResultSetToUser(ResultSet r) throws SQLException {
        User user = new User();
        user.setUserId(r.getInt("user_id"));
        user.setNama(r.getString("nama"));
        user.setEmail(r.getString("email"));
        user.setPassword(r.getString("password"));
        user.setNoHp(r.getString("no_hp"));
        user.setRole(r.getString("role"));
        user.setCreatedAt(r.getTimestamp("created_at"));
        return user;
    }
}
