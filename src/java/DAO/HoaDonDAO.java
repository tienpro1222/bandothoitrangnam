package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.ChiTietHD;
import model.GioHang;
import model.HoaDon;
import model.ThongKeDoanhThu;
import model.TrangThaiDonHang;
import util.DBConnect;

public class HoaDonDAO {
    
    // Hàm đóng kết nối chung để code gọn hơn
    private void closeConnections(Connection con, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<ChiTietHD> getChiTietHDByMaHD(int maHD) {
        List<ChiTietHD> listCT = new ArrayList<>();
        String sql = "SELECT ct.MaCT, ct.MaHD, ct.MaCTSP, ct.DonGia, ct.SoLuong, "
                + "sp.TenSP, kc.TenKichCo, hinhsp.URLHinhAnh "
                + "FROM chitiethd ct "
                + "JOIN chitietsp ctsp ON ct.MaCTSP = ctsp.MaCTSP "
                + "JOIN sanpham sp ON ctsp.MaSP = sp.MaSP "
                + "JOIN kichco kc ON ctsp.MaKC = kc.MaKC "
                + "LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 "
                + "WHERE ct.MaHD = ?";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maHD);
            rs = ps.executeQuery();
            while (rs.next()) {
                 ChiTietHD ct = new ChiTietHD(
                        rs.getInt("MaCT"),
                        rs.getInt("MaHD"),
                        rs.getInt("MaCTSP"),
                        rs.getDouble("DonGia"),
                        rs.getInt("SoLuong"),
                        rs.getString("TenSP"),
                        rs.getString("TenKichCo")
                );
                ct.setHinhAnh(rs.getString("URLHinhAnh")); 
                listCT.add(ct);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs); 
        }
        return listCT;
    }

    public List<TrangThaiDonHang> getAllTrangThai() {
        List<TrangThaiDonHang> list = new ArrayList<>();
        String sql = "SELECT * FROM trangthaidonhang";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while(rs.next()) {
                list.add(new TrangThaiDonHang(
                        rs.getInt("MaTrangThai"), 
                        rs.getString("TenTrangThai"), 
                        rs.getString("MoTa")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }

    public List<HoaDon> getAllHoaDon() { 
        List<HoaDon> list = new ArrayList<>();
        String sql = "SELECT hd.*, tt.TenTrangThai, " +
                     " (SELECT SUM(ct.DonGia * ct.SoLuong) FROM chitiethd ct WHERE ct.MaHD = hd.MaHD) AS TongTienHoaDon " +
                     " FROM hoadon hd " +
                     " LEFT JOIN trangthaidonhang tt ON hd.MaTrangThai = tt.MaTrangThai " + 
                     " ORDER BY hd.NgayDat DESC"; 
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                HoaDon hd = new HoaDon();
                hd.setMaHD(rs.getInt("MaHD"));
                hd.setMaKH(rs.getString("MaKH")); 
                hd.setNgayDatHang(rs.getTimestamp("NgayDat"));
                hd.setTongTien(rs.getDouble("TongTienHoaDon")); 
                hd.setDiaChiGiaoHang(rs.getString("DiaChiGiaoHang"));
                hd.setHoTenNguoiNhan(rs.getString("TenNguoiNhan"));
                hd.setGhiChu(rs.getString("GhiChu"));
                hd.setMaTrangThai(rs.getInt("MaTrangThai"));
                hd.setMaNV(rs.getString("MaNV")); 
                
                String tenTT = rs.getString("TenTrangThai");
                hd.setTenTrangThai(tenTT != null ? tenTT : "Chờ xác nhận");
                
                String pttt = rs.getString("CachThanhToan");
                if (pttt == null || pttt.isEmpty()) pttt = "Tiền mặt";
                hd.setCachThanhToan(pttt);
                
                hd.setCachVanChuyen(rs.getString("CachVanChuyen"));
                
                list.add(hd);
            }
        } catch (Exception e) {
            e.printStackTrace(); 
        } finally {
            closeConnections(con, ps, rs); 
        }
        return list;
    }    

    public boolean updateTrangThaiDonHang(int maHD, int maTrangThaiMoi, String maNV) {
        String sqlUpdate = "UPDATE hoadon SET MaTrangThai = ?, MaNV = ? WHERE MaHD = ?";
        String sqlRestoreStock = "UPDATE chitietsp ctsp " +
                                 "JOIN chitiethd cthd ON ctsp.MaCTSP = cthd.MaCTSP " +
                                 "SET ctsp.SoLuongTon = ctsp.SoLuongTon + cthd.SoLuong " +
                                 "WHERE cthd.MaHD = ?";
        Connection con = null;
        PreparedStatement ps = null;
        PreparedStatement psStock = null;
        try {
            con = new DBConnect().getConnection();
            con.setAutoCommit(false); 
            ps = con.prepareStatement(sqlUpdate);
            ps.setInt(1, maTrangThaiMoi);
            ps.setString(2, maNV); 
            ps.setInt(3, maHD);
            int rows = ps.executeUpdate();
            
            // Nếu hủy đơn (Trạng thái = -1 hoặc mã tương ứng với hủy), hoàn lại kho
            // Giả sử trạng thái Hủy là 4 hoặc -1 tùy DB của bạn, ở đây check đơn giản
            // Bạn cần đảm bảo logic này khớp với DB (ví dụ: 4 là Đã hủy)
            if (rows > 0 && (maTrangThaiMoi == 4 || maTrangThaiMoi == -1)) { 
                psStock = con.prepareStatement(sqlRestoreStock);
                psStock.setInt(1, maHD);
                psStock.executeUpdate();
            }
            con.commit();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            try { if(con!=null) con.rollback(); } catch(Exception ex){}
            return false;
        } finally {
            try { if(psStock!=null) psStock.close(); } catch(Exception ex){}
            closeConnections(con, ps, null);
        }
    }

    public boolean deleteHoaDon(int maHD) {
        String sql = "DELETE FROM hoadon WHERE MaHD = ?";
        Connection con = null;
        PreparedStatement ps = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maHD);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            closeConnections(con, ps, null);
        }
    }

    public int createHoaDon(HoaDon hd, List<GioHang> cartItems) { 
        Connection con = null;
        PreparedStatement ps_hd = null;
        PreparedStatement ps_cthd = null;
        PreparedStatement ps_stock = null;
        PreparedStatement ps_clearCart = null;
        ResultSet rs_key = null;
        
        int maHD = 0; 

        String sql_hd = "INSERT INTO hoadon (MaKH, NgayDat, TenNguoiNhan, DiaChiGiaoHang, GhiChu, MaTrangThai, CachThanhToan, CachVanChuyen) "
                + "VALUES (?, NOW(), ?, ?, ?, 0, ?, ?)";
        String sql_cthd = "INSERT INTO chitiethd (MaHD, MaCTSP, DonGia, SoLuong) VALUES (?, ?, ?, ?)";
        String sql_update_stock = "UPDATE chitietsp SET SoLuongTon = SoLuongTon - ? WHERE MaCTSP = ?";
        String sql_delete_cart = "DELETE FROM giohang WHERE MaKH = ?"; 

        try {
            con = new DBConnect().getConnection();
            con.setAutoCommit(false); 

            ps_hd = con.prepareStatement(sql_hd, Statement.RETURN_GENERATED_KEYS);
            ps_hd.setString(1, hd.getMaKH());            
            ps_hd.setString(2, hd.getHoTenNguoiNhan());  
            ps_hd.setString(3, hd.getDiaChiGiaoHang());
            ps_hd.setString(4, hd.getGhiChu());          
            ps_hd.setString(5, hd.getCachThanhToan() != null ? hd.getCachThanhToan() : "Tiền mặt");
            ps_hd.setString(6, hd.getCachVanChuyen() != null ? hd.getCachVanChuyen() : "Chuyển phát nhanh");
            
            ps_hd.executeUpdate();

            rs_key = ps_hd.getGeneratedKeys();
            if (rs_key.next()) {
                maHD = rs_key.getInt(1); 
            } else {
                throw new Exception("Không thể tạo hóa đơn.");
            }

            ps_cthd = con.prepareStatement(sql_cthd);
            ps_stock = con.prepareStatement(sql_update_stock);

            for (GioHang item : cartItems) {
                ps_cthd.setInt(1, maHD);
                ps_cthd.setInt(2, item.getMaCTSP());
                ps_cthd.setDouble(3, item.getGiaBan());
                ps_cthd.setInt(4, item.getSoLuong());
                ps_cthd.addBatch();

                ps_stock.setInt(1, item.getSoLuong());
                ps_stock.setInt(2, item.getMaCTSP());
                ps_stock.addBatch();
            }
            ps_cthd.executeBatch();
            ps_stock.executeBatch();

            ps_clearCart = con.prepareStatement(sql_delete_cart);
            ps_clearCart.setString(1, hd.getMaKH());
            ps_clearCart.executeUpdate();

            con.commit(); 
            return maHD; 

        } catch (Exception e) {
            e.printStackTrace();
            try { if (con != null) con.rollback(); } catch (Exception ex) {}
            return 0; 
        } finally {
            try {
                if (rs_key != null) rs_key.close();
                if (ps_hd != null) ps_hd.close();
                if (ps_cthd != null) ps_cthd.close();
                if (ps_stock != null) ps_stock.close();
                if (ps_clearCart != null) ps_clearCart.close();
                if (con != null) { con.setAutoCommit(true); con.close(); }
            } catch (Exception e) { e.printStackTrace(); }
        }
    }

    public List<HoaDon> getHoaDonByMaKH(String maKH) { 
        List<HoaDon> list = new ArrayList<>();
        String sql = "SELECT hd.*, tt.TenTrangThai, " +
                     " (SELECT SUM(ct.DonGia * ct.SoLuong) FROM chitiethd ct WHERE ct.MaHD = hd.MaHD) AS TongTienHoaDon " +
                     " FROM hoadon hd " +
                     " LEFT JOIN trangthaidonhang tt ON hd.MaTrangThai = tt.MaTrangThai " +
                     " WHERE hd.MaKH = ? ORDER BY hd.NgayDat DESC";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setString(1, maKH.trim()); 
            rs = ps.executeQuery();
            while (rs.next()) {
                HoaDon hd = new HoaDon();
                hd.setMaHD(rs.getInt("MaHD"));
                hd.setMaKH(rs.getString("MaKH")); 
                hd.setNgayDatHang(rs.getTimestamp("NgayDat"));
                double tongTien = rs.getDouble("TongTienHoaDon");
                hd.setTongTien(rs.wasNull() ? 0 : tongTien);
                hd.setDiaChiGiaoHang(rs.getString("DiaChiGiaoHang"));
                hd.setHoTenNguoiNhan(rs.getString("TenNguoiNhan"));
                hd.setGhiChu(rs.getString("GhiChu"));
                hd.setMaTrangThai(rs.getInt("MaTrangThai"));
                hd.setMaNV(rs.getString("MaNV")); 
                String tenTT = rs.getString("TenTrangThai");
                hd.setTenTrangThai(tenTT != null ? tenTT : "Chưa xác định");
                String pttt = rs.getString("CachThanhToan");
                hd.setCachThanhToan(pttt != null && !pttt.isEmpty() ? pttt : "Tiền mặt");
                hd.setCachVanChuyen(rs.getString("CachVanChuyen"));
                
                list.add(hd);
            }
        } catch (Exception e) {
            e.printStackTrace(); 
        } finally {
            closeConnections(con, ps, rs); 
        }
        return list;
    }    

public double getTongDoanhThu() {
        // SỬA: Tính tổng từ bảng chitiethd vì bảng hoadon không có cột TongTien
        String sql = "SELECT SUM(ct.DonGia * ct.SoLuong) " +
                     "FROM chitiethd ct " +
                     "JOIN hoadon hd ON ct.MaHD = hd.MaHD " +
                     "WHERE hd.MaTrangThai IN (1, 3)";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) { 
            e.printStackTrace(); 
        } finally {
            closeConnections(con, ps, rs);
        }
        return 0;
    }

    // 2. Tổng số đơn hàng thành công
    public int getTongSoDonHang() {
        String sql = "SELECT COUNT(*) FROM hoadon WHERE MaTrangThai IN (1, 3)";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { 
            e.printStackTrace(); 
        } finally {
            closeConnections(con, ps, rs);
        }
        return 0;
    }

    // 3. Thống kê doanh thu 7 ngày qua - ĐÃ SỬA LỖI SQL
// 3. Thống kê doanh thu 7 ngày qua - ĐÃ SỬA SQL CHO ĐÚNG VỚI CSDL CỦA BẠN
    public List<ThongKeDoanhThu> getThongKeDoanhThu7NgayQua() {
        List<ThongKeDoanhThu> list = new ArrayList<>();
        
        // SQL Mới: Tính tổng tiền từ bảng chitiethd (DonGia * SoLuong)
        // Thay vì SUM(TongTien) bị lỗi cột không tồn tại
        String sql = "SELECT DATE_FORMAT(hd.NgayDat, '%d/%m') as Ngay, " +
                     "SUM(ct.DonGia * ct.SoLuong) as TongTien " +
                     "FROM hoadon hd " +
                     "JOIN chitiethd ct ON hd.MaHD = ct.MaHD " +
                     "WHERE hd.NgayDat >= DATE(NOW()) - INTERVAL 7 DAY " +
                     "AND hd.MaTrangThai IN (1, 3) " + // Chỉ tính đơn đã thanh toán/giao
                     "GROUP BY DATE_FORMAT(hd.NgayDat, '%d/%m') " +
                     "ORDER BY hd.NgayDat ASC";
                     
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new ThongKeDoanhThu(
                    rs.getString("Ngay"),
                    rs.getDouble("TongTien")
                ));
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }
    // Thêm vào cuối file HoaDonDAO.java trước dấu đóng ngoặc cuối cùng

    // 4. Thống kê doanh thu theo 12 tháng trong năm hiện tại
    public List<ThongKeDoanhThu> getThongKeDoanhThuTheoThang() {
        List<ThongKeDoanhThu> list = new ArrayList<>();
        String sql = "SELECT DATE_FORMAT(hd.NgayDat, '%m/%Y') as ThoiGian, " +
                     "SUM(ct.DonGia * ct.SoLuong) as TongTien " +
                     "FROM hoadon hd " +
                     "JOIN chitiethd ct ON hd.MaHD = ct.MaHD " +
                     "WHERE YEAR(hd.NgayDat) = YEAR(NOW()) " +
                     "AND hd.MaTrangThai IN (1, 3) " +
                     "GROUP BY DATE_FORMAT(hd.NgayDat, '%m/%Y') " +
                     "ORDER BY hd.NgayDat ASC";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new ThongKeDoanhThu(
                    "T" + rs.getString("ThoiGian"), // Ví dụ: T01/2023
                    rs.getDouble("TongTien")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }

    // 5. Thống kê doanh thu theo 4 Quý trong năm
    public List<ThongKeDoanhThu> getThongKeDoanhThuTheoQuy() {
        List<ThongKeDoanhThu> list = new ArrayList<>();
        String sql = "SELECT CONCAT('Quý ', QUARTER(hd.NgayDat), '/', YEAR(hd.NgayDat)) as ThoiGian, " +
                     "SUM(ct.DonGia * ct.SoLuong) as TongTien " +
                     "FROM hoadon hd " +
                     "JOIN chitiethd ct ON hd.MaHD = ct.MaHD " +
                     "WHERE YEAR(hd.NgayDat) = YEAR(NOW()) " +
                     "AND hd.MaTrangThai IN (1, 3) " +
                     "GROUP BY QUARTER(hd.NgayDat), YEAR(hd.NgayDat) " +
                     "ORDER BY YEAR(hd.NgayDat), QUARTER(hd.NgayDat) ASC";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new ThongKeDoanhThu(
                    rs.getString("ThoiGian"),
                    rs.getDouble("TongTien")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }
    public HoaDon getHoaDonByMaHD(int maHD) {
        String sql = "SELECT hd.*, tt.TenTrangThai FROM hoadon hd JOIN trangthaidonhang tt ON hd.MaTrangThai = tt.MaTrangThai WHERE hd.MaHD = ?";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maHD);
            rs = ps.executeQuery();
            if (rs.next()) {
                HoaDon hd = new HoaDon();
                hd.setMaHD(rs.getInt("MaHD"));
                hd.setMaKH(rs.getString("MaKH")); 
                hd.setNgayDatHang(rs.getTimestamp("NgayDat"));
                hd.setHoTenNguoiNhan(rs.getString("TenNguoiNhan"));
                hd.setDiaChiGiaoHang(rs.getString("DiaChiGiaoHang"));
                hd.setGhiChu(rs.getString("GhiChu"));
                hd.setMaTrangThai(rs.getInt("MaTrangThai"));
                hd.setTenTrangThai(rs.getString("TenTrangThai"));
                hd.setMaNV(rs.getString("MaNV"));
                hd.setTongTien(0); 
                String pttt = rs.getString("CachThanhToan"); 
                if (pttt == null || pttt.isEmpty()) pttt = "Tiền mặt"; 
                hd.setCachThanhToan(pttt);
                
                hd.setCachVanChuyen(rs.getString("CachVanChuyen"));
                
                return hd;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return null;
    }
    /**
     * MỚI: Cập nhật thông tin giao hàng của hóa đơn
     */
    public boolean updateThongTinHoaDon(int maHD, String tenNguoiNhan, String diaChi, String ghiChu, String cachThanhToan, String cachVanChuyen) {
        String sql = "UPDATE hoadon SET TenNguoiNhan = ?, DiaChiGiaoHang = ?, GhiChu = ?, CachThanhToan = ?, CachVanChuyen = ? WHERE MaHD = ?";
        Connection con = null;
        PreparedStatement ps = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setString(1, tenNguoiNhan);
            ps.setString(2, diaChi);
            ps.setString(3, ghiChu);
            ps.setString(4, cachThanhToan);
            ps.setString(5, cachVanChuyen);
            ps.setInt(6, maHD);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            try { if (ps != null) ps.close(); if (con != null) con.close(); } catch (Exception e) {}
        }
    }
    // 6. Thống kê số lượng đơn hàng theo từng trạng thái (Cho biểu đồ tròn)
    public List<ThongKeDoanhThu> getTyLeTrangThaiDonHang() {
        List<ThongKeDoanhThu> list = new ArrayList<>();
        // Lưu ý: Tận dụng lớp ThongKeDoanhThu (biến ngay -> Tên trạng thái, tongTien -> Số lượng) để đỡ phải tạo class mới
        String sql = "SELECT tt.TenTrangThai, COUNT(hd.MaHD) as SoLuong " +
                     "FROM hoadon hd " +
                     "JOIN trangthaidonhang tt ON hd.MaTrangThai = tt.MaTrangThai " +
                     "GROUP BY tt.TenTrangThai";
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new ThongKeDoanhThu(
                    rs.getString("TenTrangThai"),
                    rs.getDouble("SoLuong")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections(con, ps, rs);
        }
        return list;
    }
}