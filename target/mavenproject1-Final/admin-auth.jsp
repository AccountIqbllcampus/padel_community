<%-- 
    Document   : admin-auth
    Created on : 9 Jan 2026, 22.49.50
    Author     : Lenovo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.sql.*, javax.servlet.http.*" %>

<%
    // Database configuration (gunakan yang sesuai dengan setup kamu)
    String dbURL = "jdbc:mysql://localhost:3306/padelcourt_db";
    String dbUser = "root";
    String dbPass = "";

    // In-memory admin credentials (fallback jika database tidak ada)
    Map<String, String> adminUsers = new HashMap<>();
    adminUsers.put("admin", "admin123");
    adminUsers.put("superadmin", "super123");
    adminUsers.put("manager", "manager123");

    // Get form data
    String username = request.getParameter("username");
    String password = request.getParameter("password");
    String rememberMe = request.getParameter("rememberMe");
    String redirectTo = request.getParameter("redirect");

    if (redirectTo == null || redirectTo.isEmpty()) {
        redirectTo = "admin-dashboard.jsp";
    }

    boolean authenticated = false;
    String userRole = "admin";

    try {
        // Coba koneksi database
        Class.forName("com.mysql.jdbc.Driver");
        Connection conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

        // Query untuk cek admin
        String sql = "SELECT * FROM admin_users WHERE username = ? AND password = ? AND status = 'active'";
        PreparedStatement stmt = conn.prepareStatement(sql);
        stmt.setString(1, username);
        stmt.setString(2, password); // Dalam real app, gunakan hashing!

        ResultSet rs = stmt.executeQuery();

        if (rs.next()) {
            authenticated = true;
            userRole = rs.getString("role");

            // Log aktivitas
            String logSql = "INSERT INTO admin_logs (admin_id, action, ip_address) VALUES (?, 'login', ?)";
            PreparedStatement logStmt = conn.prepareStatement(logSql);
            logStmt.setInt(1, rs.getInt("id"));
            logStmt.setString(2, request.getRemoteAddr());
            logStmt.executeUpdate();

            logStmt.close();
        }

        rs.close();
        stmt.close();
        conn.close();

    } catch (Exception e) {
        // Jika database error, gunakan in-memory auth
        System.out.println("Database error, using in-memory auth: " + e.getMessage());

        // Check in-memory credentials
        if (adminUsers.containsKey(username) && adminUsers.get(username).equals(password)) {
            authenticated = true;
            userRole = username.equals("superadmin") ? "superadmin" : "admin";
        }
    }

    if (authenticated) {
        // Set session attributes
        HttpSession userSession = request.getSession();
        userSession.setAttribute("adminLoggedIn", true);
        userSession.setAttribute("adminUsername", username);
        userSession.setAttribute("adminRole", userRole);
        userSession.setAttribute("loginTime", new java.util.Date());

        // Set session timeout (30 menit)
        userSession.setMaxInactiveInterval(1800);

        // Set cookie for remember me (7 hari)
        if ("on".equals(rememberMe)) {
            Cookie userCookie = new Cookie("adminUser", username);
            userCookie.setMaxAge(7 * 24 * 60 * 60); // 7 hari
            userCookie.setHttpOnly(true);
            userCookie.setPath("/");
            response.addCookie(userCookie);
        }

        // Redirect ke dashboard
        response.sendRedirect(redirectTo);

    } else {
        // Login gagal, redirect kembali ke login page dengan error
        response.sendRedirect("admin-login.jsp?error=invalid&redirect=" + redirectTo);
    }
%>