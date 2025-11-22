package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.LienHe;
import util.DBConnect;

public class LienHeDAO {

    // Đóng kết nối gọn gàng
    private void closeConnections(Connection con, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // === 1. DÀNH CHO KHÁCH HÀNG: GỬI LIÊN HỆ ===
    public boolean themLienHe(String ten, String email, String noiDung, String maKH) {
        // Thêm MaKH vào để sau này khách có thể xem lại lịch sử
        String query = "INSERT INTO lienhe (TenNguoiGui, Email, NoiDung, NgayGui, TrangThai, MaKH) VALUES (?, ?, ?, NOW(), 0, ?)";
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = new DBConnect().getConnection(); // ĐÃ SỬA: Dùng new DBConnect()
            ps = con.prepareStatement(query);
            ps.setString(1, ten);
            ps.setString(2, email);
            ps.setString(3, noiDung);
            ps.setString(4, maKH); // Lưu mã khách hàng (có thể null nếu khách vãng lai)
            
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            closeConnections(con, ps, null);
        }
    }
    
    // Hỗ trợ hàm cũ (không có MaKH) để tránh lỗi code cũ
    public boolean themLienHe(String ten, String email, String noiDung) {
        return themLienHe(ten, email, noiDung, null);
    }

    // === 2. DÀNH CHO KHÁCH HÀNG: XEM LỊCH SỬ PHẢN HỒI ===
    public List<LienHe> getLienHeByMaKH(String maKH) {
        List<LienHe> list = new ArrayList<>();
        String sql = "SELECT * FROM lienhe WHERE MaKH = ? ORDER BY NgayGui DESC";
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setString(1, maKH);
            rs = ps.executeQuery();
            while (rs.next()) {
                LienHe lh = new LienHe();
                lh.setMaLienHe(rs.getInt("MaLienHe"));
                lh.setTenNguoiGui(rs.getString("TenNguoiGui"));
                lh.setEmail(rs.getString("Email"));
                lh.setNoiDung(rs.getString("NoiDung"));
                lh.setNgayGui(rs.getTimestamp("NgayGui"));
                
                // Xử lý an toàn cho các cột mới thêm
                try {
                    lh.setTrangThai(rs.getInt("TrangThai"));
                    lh.setTraLoi(rs.getString("TraLoi"));
                } catch (Exception e) {
                    lh.setTrangThai(0);
                }
                
                lh.setMaKH(rs.getString("MaKH"));
                list.add(lh);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }

    // === 3. DÀNH CHO ADMIN: QUẢN LÝ & TRẢ LỜI ===
    public List<LienHe> getAllLienHe() {
        List<LienHe> list = new ArrayList<>();
        String sql = "SELECT * FROM lienhe ORDER BY NgayGui DESC";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection(); // ĐÃ SỬA
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                LienHe lh = new LienHe();
                lh.setMaLienHe(rs.getInt("MaLienHe"));
                lh.setTenNguoiGui(rs.getString("TenNguoiGui"));
                lh.setEmail(rs.getString("Email"));
                lh.setNoiDung(rs.getString("NoiDung"));
                lh.setNgayGui(rs.getTimestamp("NgayGui"));
                try {
                    lh.setTrangThai(rs.getInt("TrangThai"));
                    lh.setTraLoi(rs.getString("TraLoi"));
                } catch (Exception e) { lh.setTrangThai(0); }
                lh.setMaKH(rs.getString("MaKH"));
                list.add(lh);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }

public boolean phanHoiLienHe(int maLienHe, String noiDungTraLoi) {
        String sql = "UPDATE lienhe SET TraLoi = ?, TrangThai = 2 WHERE MaLienHe = ?";
        Connection con = null;
        PreparedStatement ps = null;
        try {
            con = new DBConnect().getConnection(); // Kết nối đúng kiểu Instance
            ps = con.prepareStatement(sql);
            ps.setString(1, noiDungTraLoi);
            ps.setInt(2, maLienHe);
            
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (Exception e) {}
        }
    }}