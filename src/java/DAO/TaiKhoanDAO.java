package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.NhanVien;
import model.TaiKhoan;
import util.DBConnect;

public class TaiKhoanDAO {

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // --- HÀM ĐÓNG KẾT NỐI CHUNG ---
    private void closeConnections() {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // --- CÁC HÀM ĐĂNG NHẬP & TÀI KHOẢN KHÁCH HÀNG ---
    
    public TaiKhoan checkKhachHangLogin(String userOrEmail, String pass) {
        String sql = "SELECT * FROM khachhang WHERE email = ? AND MatKhau = ?"; 
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, userOrEmail);
            ps.setString(2, pass); 
            
            rs = ps.executeQuery();
            if (rs.next()) {
                return new TaiKhoan(
                        rs.getString("MaKH"), 
                        rs.getString("HoTen"),
                        rs.getString("DiaChi"),
                        rs.getString("DienThoai"),
                        rs.getString("Email"),
                        rs.getString("Email"),      
                        rs.getString("MatKhau"),    
                        rs.getInt("VaiTro")       
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return null;
    }
    
    public NhanVien checkNhanVienLogin(String userOrEmail, String pass) {
        String sql = "SELECT * FROM nhanvien WHERE (MaNV = ? OR email = ?) AND MatKhau = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, userOrEmail);
            ps.setString(2, userOrEmail);
            ps.setString(3, pass); 
            
            rs = ps.executeQuery();
            if (rs.next()) {
                return new NhanVien(
                        rs.getString("MaNV"), 
                        rs.getString("HoTen"),
                        rs.getString("Email"),
                        rs.getString("MatKhau"), // Sửa lại thứ tự constructor nếu cần
                        rs.getInt("VaiTro")     
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return null;
    }

    public TaiKhoan checkTaiKhoanTonTai(String email) {
        String sql = "SELECT * FROM khachhang WHERE email = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) {
                return new TaiKhoan(
                        rs.getString("MaKH"), 
                        rs.getString("HoTen"),
                        rs.getString("DiaChi"),
                        rs.getString("DienThoai"),
                        rs.getString("Email"),
                        rs.getString("Email"),      
                        rs.getString("MatKhau"),    
                        rs.getInt("VaiTro")       
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return null;
    }

    public boolean signup(String user, String pass, String email, String ten, String sdt, String diaChi) {
        String maKH = generateMaKH();
        String sql = "INSERT INTO khachhang (MaKH, HoTen, DiaChi, DienThoai, Email, MatKhau, VaiTro, HieuLuc) "
                   + "VALUES (?, ?, ?, ?, ?, ?, 0, ?)"; 
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, maKH);    
            ps.setString(2, ten);      
            ps.setString(3, diaChi);  
            ps.setString(4, sdt);     
            ps.setString(5, email);   
            ps.setString(6, pass);    
            ps.setBoolean(7, true);     
            
            return ps.executeUpdate() > 0; 
        } catch (Exception e) {
            e.printStackTrace(); 
            return false; 
        } finally {
            closeConnections();
        }
    }

    public List<TaiKhoan> getAllKhachHang() {
        List<TaiKhoan> list = new ArrayList<>();
        String sql = "SELECT * FROM khachhang WHERE VaiTro = 0";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new TaiKhoan(
                        rs.getString("MaKH"),
                        rs.getString("HoTen"),
                        rs.getString("DiaChi"),
                        rs.getString("DienThoai"),
                        rs.getString("Email"),
                        rs.getString("Email"), 
                        rs.getString("MatKhau"),
                        rs.getInt("VaiTro"),
                        rs.getBoolean("HieuLuc")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    public boolean updateHieuLuc(String maKH, boolean hieuLucMoi) {
        String sql = "UPDATE khachhang SET HieuLuc = ? WHERE MaKH = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setBoolean(1, hieuLucMoi);
            ps.setString(2, maKH);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            closeConnections();
        }
    }

    public TaiKhoan getKhachHangByMaKH(String maKH) {
        String sql = "SELECT * FROM khachhang WHERE MaKH = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, maKH);
            rs = ps.executeQuery();
            if (rs.next()) {
                TaiKhoan tk = new TaiKhoan();
                tk.setMaKH(rs.getString("MaKH"));
                tk.setHoTen(rs.getString("HoTen"));
                tk.setEmail(rs.getString("Email"));
                tk.setDienThoai(rs.getString("DienThoai"));
                tk.setDiaChi(rs.getString("DiaChi"));
                tk.setRole(rs.getInt("VaiTro"));
                tk.setHieuLuc(rs.getBoolean("HieuLuc"));
                tk.setPassword(rs.getString("MatKhau")); 
                return tk;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return null;
    }

    public boolean updateKhachHang(TaiKhoan kh) {
        String sql = "UPDATE khachhang SET HoTen = ?, Email = ?, DienThoai = ?, DiaChi = ? WHERE MaKH = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, kh.getHoTen());
            ps.setString(2, kh.getEmail());
            ps.setString(3, kh.getDienThoai());
            ps.setString(4, kh.getDiaChi());
            ps.setString(5, kh.getMaKH());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            closeConnections();
        }
    }

    // --- CÁC HÀM QUẢN LÝ NHÂN VIÊN ---

    public List<NhanVien> getAllNhanVien() {
        List<NhanVien> list = new ArrayList<>();
        String sql = "SELECT * FROM nhanvien";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new NhanVien(
                        rs.getString("MaNV"),
                        rs.getString("HoTen"),
                        rs.getString("Email"),
                        rs.getString("MatKhau"),
                        rs.getInt("VaiTro")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    public NhanVien getNhanVienByMaNV(String maNV) {
        String sql = "SELECT * FROM nhanvien WHERE MaNV = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, maNV);
            rs = ps.executeQuery();
            if (rs.next()) {
                return new NhanVien(
                        rs.getString("MaNV"),
                        rs.getString("HoTen"),
                        rs.getString("Email"),
                        rs.getString("MatKhau"),
                        rs.getInt("VaiTro")
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return null;
    }

    // MỚI: Kiểm tra Email nhân viên có tồn tại không (Tránh lỗi Duplicate Entry)
    public boolean checkEmailNhanVien(String email) {
        String sql = "SELECT MaNV FROM nhanvien WHERE Email = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            rs = ps.executeQuery();
            if (rs.next()) {
                return true; // Đã tồn tại
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return false;
    }

    // SỬA: Trả về boolean để biết thêm thành công hay thất bại
    public boolean addNhanVien(NhanVien nv) {
        String sql = "INSERT INTO nhanvien (MaNV, HoTen, Email, MatKhau, VaiTro) VALUES (?, ?, ?, ?, ?)";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, nv.getMaNV());
            ps.setString(2, nv.getHoTen());
            ps.setString(3, nv.getEmail());
            ps.setString(4, nv.getPassword());
            ps.setInt(5, nv.getRole());
            return ps.executeUpdate() > 0; // Trả về true nếu thêm được
        } catch (Exception e) {
            e.printStackTrace();
            return false; // Trả về false nếu lỗi
        } finally {
            closeConnections();
        }
    }

    public void updateNhanVien(NhanVien nv) {
        String sql = "UPDATE nhanvien SET HoTen = ?, Email = ?, MatKhau = ?, VaiTro = ? WHERE MaNV = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, nv.getHoTen());
            ps.setString(2, nv.getEmail());
            ps.setString(3, nv.getPassword());
            ps.setInt(4, nv.getRole());
            ps.setString(5, nv.getMaNV());
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
    }

    public void deleteNhanVien(String maNV) {
        String sql = "DELETE FROM nhanvien WHERE MaNV = ?";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, maNV);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
    }

    // --- CÁC HÀM THỐNG KÊ ---
    
    public double getTongDoanhThu() {
        String sql = "SELECT SUM(ct.DonGia * ct.SoLuong) FROM chitiethd ct JOIN hoadon hd ON ct.MaHD = hd.MaHD WHERE hd.MaTrangThai IN (1, 3)";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return 0;
    }

    public int getTongSoDonHang() {
        String sql = "SELECT COUNT(*) FROM hoadon WHERE MaTrangThai IN (1, 3)";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return 0;
    }

    public int getTongSoKhachHang() {
        String sql = "SELECT COUNT(*) FROM khachhang WHERE VaiTro = 0";
        try {
            conn = new DBConnect().getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return 0;
    }

    private String generateMaKH() {
        String timestamp = String.valueOf(System.currentTimeMillis());
        return "KH" + timestamp; 
    }
}