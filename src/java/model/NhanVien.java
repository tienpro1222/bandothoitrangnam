package model;

public class NhanVien {
    private String maNV;
    private String hoTen;
    private String email;
    private String password; 
    private int role;        // VaiTro

    public NhanVien() {
    }

    public NhanVien(String maNV, String hoTen, String email, String password, int role) {
        this.maNV = maNV;
        this.hoTen = hoTen;
        this.email = email;
        this.password = password;
        this.role = role;
    }

    // Getters
    public String getMaNV() { return maNV; }
    public String getHoTen() { return hoTen; }
    public String getEmail() { return email; }
    public String getPassword() { return password; }
    public int getRole() { return role; }

    // Setters (Quan trọng cho Servlet mới)
    public void setMaNV(String maNV) { this.maNV = maNV; }
    public void setHoTen(String hoTen) { this.hoTen = hoTen; }
    public void setEmail(String email) { this.email = email; }
    public void setPassword(String password) { this.password = password; }
    public void setRole(int role) { this.role = role; }
}