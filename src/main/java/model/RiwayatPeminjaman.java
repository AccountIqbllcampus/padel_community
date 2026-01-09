/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.io.Serializable;
import java.sql.Date;
import java.sql.Time;
import java.sql.Timestamp;

public class RiwayatPeminjaman implements Serializable {

    private int riwayatId;
    private int peminjamanId;
    private int userId;
    private int lapanganId;
    private Date tanggal;
    private Time jamMulai;
    private Time jamSelesai;
    private String status;
    private Timestamp selesaiPada;

    public RiwayatPeminjaman() {
    }

    public int getRiwayatId() {
        return riwayatId;
    }

    public void setRiwayatId(int riwayatId) {
        this.riwayatId = riwayatId;
    }

    public int getPeminjamanId() {
        return peminjamanId;
    }

    public void setPeminjamanId(int peminjamanId) {
        this.peminjamanId = peminjamanId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getLapanganId() {
        return lapanganId;
    }

    public void setLapanganId(int lapanganId) {
        this.lapanganId = lapanganId;
    }

    public Date getTanggal() {
        return tanggal;
    }

    public void setTanggal(Date tanggal) {
        this.tanggal = tanggal;
    }

    public Time getJamMulai() {
        return jamMulai;
    }

    public void setJamMulai(Time jamMulai) {
        this.jamMulai = jamMulai;
    }

    public Time getJamSelesai() {
        return jamSelesai;
    }

    public void setJamSelesai(Time jamSelesai) {
        this.jamSelesai = jamSelesai;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getSelesaiPada() {
        return selesaiPada;
    }

    public void setSelesaiPada(Timestamp selesaiPada) {
        this.selesaiPada = selesaiPada;
    }
}
