package model;

import java.sql.Timestamp;

public class LienHe {
    private int maLienHe;
    private String tenNguoiGui;
    private String email;
    private String noiDung;
    private Timestamp ngayGui;
    private int trangThai; // 0: Mới, 1: Đã xem, 2: Đã trả lời
    private String traLoi; // Nội dung admin trả lời
    private String maKH;

    public LienHe() {}

    public LienHe(int maLienHe, String tenNguoiGui, String email, String noiDung, Timestamp ngayGui, int trangThai, String traLoi, String maKH) {
        this.maLienHe = maLienHe;
        this.tenNguoiGui = tenNguoiGui;
        this.email = email;
        this.noiDung = noiDung;
        this.ngayGui = ngayGui;
        this.trangThai = trangThai;
        this.traLoi = traLoi;
        this.maKH = maKH;
    }

    // Getters and Setters
    public int getMaLienHe() { return maLienHe; }
    public void setMaLienHe(int maLienHe) { this.maLienHe = maLienHe; }

    public String getTenNguoiGui() { return tenNguoiGui; }
    public void setTenNguoiGui(String tenNguoiGui) { this.tenNguoiGui = tenNguoiGui; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getNoiDung() { return noiDung; }
    public void setNoiDung(String noiDung) { this.noiDung = noiDung; }

    public Timestamp getNgayGui() { return ngayGui; }
    public void setNgayGui(Timestamp ngayGui) { this.ngayGui = ngayGui; }

    public int getTrangThai() { return trangThai; }
    public void setTrangThai(int trangThai) { this.trangThai = trangThai; }

    public String getTraLoi() { return traLoi; }
    public void setTraLoi(String traLoi) { this.traLoi = traLoi; }

    public String getMaKH() { return maKH; }
    public void setMaKH(String maKH) { this.maKH = maKH; }
}