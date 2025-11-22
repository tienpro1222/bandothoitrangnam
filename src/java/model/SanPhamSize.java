package model;

public class SanPhamSize {
    private int maCTSP;
    private int maSP;
    private String tenSP;      // Tên sản phẩm
    private String tenKichCo;  // Tên kích cỡ (S, M, L...)
    private int soLuongTon;    // Số lượng tồn
    private double giaBan;
    private String hinhAnh;    // <--- THÊM THUỘC TÍNH NÀY

    public SanPhamSize() {
    }

    public SanPhamSize(int maCTSP, int maSP, String tenKichCo, int soLuongTon, double giaBan) {
        this.maCTSP = maCTSP;
        this.maSP = maSP;
        this.tenKichCo = tenKichCo;
        this.soLuongTon = soLuongTon;
        this.giaBan = giaBan;
    }

    // Getters và Setters
    public int getMaCTSP() { return maCTSP; }
    public void setMaCTSP(int maCTSP) { this.maCTSP = maCTSP; }

    public int getMaSP() { return maSP; }
    public void setMaSP(int maSP) { this.maSP = maSP; }

    public String getTenSP() { return tenSP; }
    public void setTenSP(String tenSP) { this.tenSP = tenSP; }

    public String getTenKichCo() { return tenKichCo; }
    public void setTenKichCo(String tenKichCo) { this.tenKichCo = tenKichCo; }

    public int getSoLuongTon() { return soLuongTon; }
    public void setSoLuongTon(int soLuongTon) { this.soLuongTon = soLuongTon; }

    public double getGiaBan() { return giaBan; }
    public void setGiaBan(double giaBan) { this.giaBan = giaBan; }

    public String getHinhAnh() { return hinhAnh; }
    public void setHinhAnh(String hinhAnh) { this.hinhAnh = hinhAnh; }
}