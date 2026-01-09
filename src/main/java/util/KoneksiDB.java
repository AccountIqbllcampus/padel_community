package util;

import java.sql.Connection;
import java.sql.DriverManager;

public class KoneksiDB {
    private static Connection koneksi;

    public static Connection getConnection() {
        if (koneksi == null) {
            try {
                Class.forName("org.postgresql.Driver");
                koneksi = DriverManager.getConnection(
                    "jdbc:postgresql://localhost:5432/padel_community",
                    "postgres",
                    "iqbalaja21"
                );
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return koneksi;
    }
}
