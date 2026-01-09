/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.io.Serializable;
import java.sql.Timestamp;

public class Pembayaran implements Serializable {

    private int pembayaranId;
    private int peminjamanId;
    private String metode;
    private int totalBayar;
    private String status;
    private Timestamp tanggalBayar;

    // Tambahan untuk join data
    private Peminjaman peminjaman;

    public Pembayaran() {
    }

    public int getPembayaranId() {
        return pembayaranId;
    }

    public void setPembayaranId(int pembayaranId) {
        this.pembayaranId = pembayaranId;
    }

    public int getPeminjamanId() {
        return peminjamanId;
    }

    public void setPeminjamanId(int peminjamanId) {
        this.peminjamanId = peminjamanId;
    }

    public String getMetode() {
        return metode;
    }

    public void setMetode(String metode) {
        this.metode = metode;
    }

    public int getTotalBayar() {
        return totalBayar;
    }

    public void setTotalBayar(int totalBayar) {
        this.totalBayar = totalBayar;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getTanggalBayar() {
        return tanggalBayar;
    }

    public void setTanggalBayar(Timestamp tanggalBayar) {
        this.tanggalBayar = tanggalBayar;
    }

    public Peminjaman getPeminjaman() {
        return peminjaman;
    }

    public void setPeminjaman(Peminjaman peminjaman) {
        this.peminjaman = peminjaman;
    }
}
