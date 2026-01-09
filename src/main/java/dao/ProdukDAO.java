package dao;

import model.Produk;
import util.KoneksiDB;
import java.sql.*;
import java.util.*;

public class ProdukDAO {

    public List<Produk> getAll() {
        List<Produk> list = new ArrayList<>();

        String sql =
            "SELECT id, kode, nama, harga, stok " +
            "FROM produk " +
            "ORDER BY id DESC";

        try (Connection c = KoneksiDB.getConnection();
             Statement s = c.createStatement();
             ResultSet r = s.executeQuery(sql)) {

            while (r.next()) {
                Produk p = new Produk();
                p.setId(r.getInt("id"));
                p.setKode(r.getString("kode"));
                p.setNama(r.getString("nama"));
                p.setHarga(r.getInt("harga"));
                p.setStok(r.getInt("stok"));
                list.add(p);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}
