package model;

import java.sql.Timestamp;

public class HoaDon {
    private int maHD;
    private String maKH; 
    private Timestamp ngayDatHang; 
    private double tongTien;        
    private String hoTenNguoiNhan;
    private String diaChiGiaoHang;
    private String sdtNguoiNhan;    
    private String emailNguoiNhan; 
    private String ghiChu;
    private int maTrangThai;
    private String tenTrangThai;
    private String cachThanhToan;
    
    // === ĐÃ THÊM LẠI ===
    private String cachVanChuyen; 
    
    private String maNV; 

    public HoaDon() {
    }

    public HoaDon(int maHD, String maKH, Timestamp ngayDatHang, double tongTien, String hoTenNguoiNhan,
                  String diaChiGiaoHang, String sdtNguoiNhan, String emailNguoiNhan,
                  String ghiChu, int maTrangThai, String tenTrangThai, String cachThanhToan, String cachVanChuyen, String maNV) {
        this.maHD = maHD;
        this.maKH = maKH;
        this.ngayDatHang = ngayDatHang;
        this.tongTien = tongTien;
        this.hoTenNguoiNhan = hoTenNguoiNhan;
        this.diaChiGiaoHang = diaChiGiaoHang;
        this.sdtNguoiNhan = sdtNguoiNhan;
        this.emailNguoiNhan = emailNguoiNhan;
        this.ghiChu = ghiChu;
        this.maTrangThai = maTrangThai;
        this.tenTrangThai = tenTrangThai;
        this.cachThanhToan = cachThanhToan;
        this.cachVanChuyen = cachVanChuyen;
        this.maNV = maNV;
    }

    // --- Getters and Setters ---

    public int getMaHD() { return maHD; }
    public void setMaHD(int maHD) { this.maHD = maHD; }

    public String getMaKH() { return maKH; }
    public void setMaKH(String maKH) { this.maKH = maKH; }

    public Timestamp getNgayDatHang() { return ngayDatHang; }
    public void setNgayDatHang(Timestamp ngayDatHang) { this.ngayDatHang = ngayDatHang; }

    public double getTongTien() { return tongTien; }
    public void setTongTien(double tongTien) { this.tongTien = tongTien; }

    public String getHoTenNguoiNhan() { return hoTenNguoiNhan; }
    public void setHoTenNguoiNhan(String hoTenNguoiNhan) { this.hoTenNguoiNhan = hoTenNguoiNhan; }

    public String getDiaChiGiaoHang() { return diaChiGiaoHang; }
    public void setDiaChiGiaoHang(String diaChiGiaoHang) { this.diaChiGiaoHang = diaChiGiaoHang; }

    public String getSdtNguoiNhan() { return sdtNguoiNhan; }
    public void setSdtNguoiNhan(String sdtNguoiNhan) { this.sdtNguoiNhan = sdtNguoiNhan; }

    public String getEmailNguoiNhan() { return emailNguoiNhan; }
    public void setEmailNguoiNhan(String emailNguoiNhan) { this.emailNguoiNhan = emailNguoiNhan; }

    public String getGhiChu() { return ghiChu; }
    public void setGhiChu(String ghiChu) { this.ghiChu = ghiChu; }

    public int getMaTrangThai() { return maTrangThai; }
    public void setMaTrangThai(int maTrangThai) { this.maTrangThai = maTrangThai; }

    public String getTenTrangThai() { return tenTrangThai; }
    public void setTenTrangThai(String tenTrangThai) { this.tenTrangThai = tenTrangThai; }

    public String getCachThanhToan() { return cachThanhToan; }
    public void setCachThanhToan(String cachThanhToan) { this.cachThanhToan = cachThanhToan; }
    
    public String getCachVanChuyen() { return cachVanChuyen; }
    public void setCachVanChuyen(String cachVanChuyen) { this.cachVanChuyen = cachVanChuyen; }

    public String getMaNV() { return maNV; }
    public void setMaNV(String maNV) { this.maNV = maNV; }
}