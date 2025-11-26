package DAO;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement; 
import java.util.ArrayList;
import java.util.List;
import model.HinhAnhSanPham;
import model.SanPham;
import model.SanPhamSize;
import util.DBConnect;
import model.DanhMuc;
import model.KichCo;
import model.ThongKeSanPham;

public class SanPhamDAO {

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // --- HÀM ĐÓNG KẾT NỐI ---
    private void closeConnections() {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ============================================================
    // PHẦN 1: CÁC HÀM MỚI (CHO GIỎ HÀNG & TỒN KHO)
    // ============================================================
    
    public int getSoLuongTonByMaCTSP(int maCTSP) {
        String sql = "SELECT SoLuongTon FROM chitietsp WHERE MaCTSP = ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maCTSP);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("SoLuongTon");
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return 0;
    }

public boolean updateSoLuongTon(int maCTSP, int soLuongMoi) {
        String sql = "UPDATE chitietsp SET SoLuongTon = ? WHERE MaCTSP = ?";
        Connection con = null;
        PreparedStatement ps = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, soLuongMoi);
            ps.setInt(2, maCTSP);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        } finally {
            // Nhớ đóng kết nối
            try { if(ps!=null) ps.close(); if(con!=null) con.close(); } catch(Exception e){}
        }
    }

    // Hàm đếm tổng số chi tiết (cho phân trang)
    public int getTongSoChiTietSP() {
        String sql = "SELECT COUNT(*) FROM chitietsp";
        try (Connection con = new DBConnect().getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    // Hàm lấy danh sách kho có phân trang + ảnh
    public List<SanPhamSize> getDanhSachTonKhoTheoTrang(int pageNumber, int pageSize) {
        List<SanPhamSize> list = new ArrayList<>();
        int offset = (pageNumber - 1) * pageSize;
        String sql = "SELECT ct.MaCTSP, sp.TenSP, kc.TenKichCo, ct.SoLuongTon, hinhsp.URLHinhAnh " +
                     "FROM chitietsp ct " +
                     "JOIN sanpham sp ON ct.MaSP = sp.MaSP " +
                     "JOIN kichco kc ON ct.MaKC = kc.MaKC " +
                     "LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 " +
                     "ORDER BY sp.TenSP ASC, kc.MaKC ASC " +
                     "LIMIT ? OFFSET ?";
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, pageSize);
            ps.setInt(2, offset);
            rs = ps.executeQuery();
            while (rs.next()) {
                SanPhamSize sps = new SanPhamSize();
                sps.setMaCTSP(rs.getInt("MaCTSP"));
                sps.setTenSP(rs.getString("TenSP"));
                sps.setTenKichCo(rs.getString("TenKichCo"));
                sps.setSoLuongTon(rs.getInt("SoLuongTon"));
                sps.setHinhAnh(rs.getString("URLHinhAnh")); // Model đã có thuộc tính này rồi
                list.add(sps);
            }
        } catch (Exception e) { e.printStackTrace(); } 
        finally { try { if(rs!=null) rs.close(); if(ps!=null) ps.close(); if(con!=null) con.close(); } catch(Exception e){} }
        return list;
    }

    // ============================================================
    // PHẦN 2: CÁC HÀM CŨ
    // ============================================================

    public void addSanPham(SanPham sp) {
        String sqlSP = "INSERT INTO sanpham (TenSP, MaDM, MoTaDonVi, GiaCoBan, NgaySanXuat, LuotXem, MoTa, MaNCC) VALUES (?, ?, ?, ?, NOW(), 0, ?, ?)";
        String sqlImg = "INSERT INTO hinhanhsanpham (MaSP, URLHinhAnh, IsDefault) VALUES (?, ?, 1)";
        
        try {
            con = new DBConnect().getConnection();
            con.setAutoCommit(false); 

            // Sử dụng Statement.RETURN_GENERATED_KEYS (Cần import java.sql.Statement)
            ps = con.prepareStatement(sqlSP, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, sp.getTenSP());
            ps.setInt(2, sp.getMaDM());
            ps.setString(3, sp.getMoTaDonVi());
            ps.setDouble(4, sp.getGiaCoBan());
            ps.setString(5, sp.getMoTa());
            ps.setString(6, sp.getMaNCC());
            ps.executeUpdate();

            rs = ps.getGeneratedKeys();
            int newMaSP = 0;
            if (rs.next()) {
                newMaSP = rs.getInt(1);
            }

            if (newMaSP > 0 && sp.getHinhAnh() != null && !sp.getHinhAnh().isEmpty()) {
                PreparedStatement psImg = con.prepareStatement(sqlImg);
                psImg.setInt(1, newMaSP);
                psImg.setString(2, sp.getHinhAnh());
                psImg.executeUpdate();
                psImg.close();
            }

            con.commit(); 
        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ex) {} 
            e.printStackTrace();
        } finally {
            try { if (con != null) con.setAutoCommit(true); } catch (Exception ex) {}
            closeConnections();
        }
    }

    public List<SanPham> getNewSanPham(int topN) {
        List<SanPham> list = new ArrayList<>();
        String sql = "SELECT sp.*, hinhsp.URLHinhAnh FROM sanpham sp LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 ORDER BY sp.NgaySanXuat DESC LIMIT ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, topN);
            rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham(rs.getInt("MaSP"), rs.getString("TenSP"), rs.getInt("MaDM"), rs.getString("MoTaDonVi"), rs.getDouble("GiaCoBan"), rs.getDate("NgaySanXuat"), rs.getInt("LuotXem"), rs.getString("MoTa"), rs.getString("MaNCC"));
                sp.setHinhAnh(rs.getString("URLHinhAnh"));
                list.add(sp);
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return list;
    }

    public void deleteSanPham(int maSP) {
        String sql = "DELETE FROM sanpham WHERE MaSP = ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maSP);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
    }

    public void updateSanPham(SanPham sp) {
        String sqlUpdateSP = "UPDATE sanpham SET TenSP = ?, MaDM = ?, MoTaDonVi = ?, GiaCoBan = ?, MoTa = ?, MaNCC = ? WHERE MaSP = ?";
        String sqlUpdateImg = "UPDATE hinhanhsanpham SET URLHinhAnh = ? WHERE MaSP = ? AND IsDefault = 1";
        String sqlCheckImg = "SELECT MaHinhAnh FROM hinhanhsanpham WHERE MaSP = ? AND IsDefault = 1";
        String sqlInsertImg = "INSERT INTO hinhanhsanpham (MaSP, URLHinhAnh, IsDefault) VALUES (?, ?, 1)";

        try {
            con = new DBConnect().getConnection();
            con.setAutoCommit(false);

            ps = con.prepareStatement(sqlUpdateSP);
            ps.setString(1, sp.getTenSP());
            ps.setInt(2, sp.getMaDM());
            ps.setString(3, sp.getMoTaDonVi());
            ps.setDouble(4, sp.getGiaCoBan());
            ps.setString(5, sp.getMoTa());
            ps.setString(6, sp.getMaNCC());
            ps.setInt(7, sp.getMaSP());
            ps.executeUpdate();
            ps.close();

            if (sp.getHinhAnh() != null && !sp.getHinhAnh().trim().isEmpty()) {
                PreparedStatement psCheck = con.prepareStatement(sqlCheckImg);
                psCheck.setInt(1, sp.getMaSP());
                ResultSet rsCheck = psCheck.executeQuery();
                
                if (rsCheck.next()) {
                    PreparedStatement psUpdImg = con.prepareStatement(sqlUpdateImg);
                    psUpdImg.setString(1, sp.getHinhAnh());
                    psUpdImg.setInt(2, sp.getMaSP());
                    psUpdImg.executeUpdate();
                    psUpdImg.close();
                } else {
                    PreparedStatement psInsImg = con.prepareStatement(sqlInsertImg);
                    psInsImg.setInt(1, sp.getMaSP());
                    psInsImg.setString(2, sp.getHinhAnh());
                    psInsImg.executeUpdate();
                    psInsImg.close();
                }
                rsCheck.close();
                psCheck.close();
            }

            con.commit();
        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ex) {}
            e.printStackTrace();
        } finally {
            try { if (con != null) con.setAutoCommit(true); } catch (Exception ex) {}
            closeConnections();
        }
    }

    public List<KichCo> getAllKichCo() {
        List<KichCo> listKC = new ArrayList<>();
        String sql = "SELECT * FROM kichco ORDER BY MaKC";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) { listKC.add(new KichCo(rs.getInt("MaKC"), rs.getString("TenKichCo"))); }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listKC;
    }

    public List<SanPham> getAllSanPhamSortedByDate() {
        List<SanPham> listSP = new ArrayList<>();
        String sql = "SELECT sp.*, hinhsp.URLHinhAnh FROM sanpham sp LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 ORDER BY sp.NgaySanXuat DESC";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham(rs.getInt("MaSP"), rs.getString("TenSP"), rs.getInt("MaDM"), rs.getString("MoTaDonVi"), rs.getDouble("GiaCoBan"), rs.getDate("NgaySanXuat"), rs.getInt("LuotXem"), rs.getString("MoTa"), rs.getString("MaNCC"));
                sp.setHinhAnh(rs.getString("URLHinhAnh")); listSP.add(sp);
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listSP;
    }

    public int countSanPhamByFilter(String maDM, String keyword) {
        StringBuilder sql = new StringBuilder("SELECT count(*) FROM sanpham sp");
        List<Object> params = new ArrayList<>();
        List<String> conditions = new ArrayList<>();

        if (maDM != null && !maDM.isEmpty()) { conditions.add("sp.MaDM = ?"); params.add(maDM); }
        if (keyword != null && !keyword.trim().isEmpty()) { conditions.add("sp.TenSP LIKE ?"); params.add("%" + keyword.trim() + "%"); }
        if (!conditions.isEmpty()) { sql.append(" WHERE ").append(String.join(" AND ", conditions)); }

        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) ps.setObject(i + 1, params.get(i));
            rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return 0;
    }

    public List<SanPham> getSanPhamByFilter(String maDM, String keyword, String sort, int page, int pageSize) {
        List<SanPham> list = new ArrayList<>();
        
        StringBuilder sql = new StringBuilder(
                "SELECT sp.*, hinhsp.URLHinhAnh "
                + "FROM sanpham sp "
                + "LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1"
        );

        List<Object> params = new ArrayList<>();
        List<String> conditions = new ArrayList<>();

        if (maDM != null && !maDM.isEmpty()) {
            conditions.add("sp.MaDM = ?");
            params.add(maDM);
        }

        if (keyword != null && !keyword.trim().isEmpty()) {
            conditions.add("sp.TenSP LIKE ?");
            params.add("%" + keyword.trim() + "%");
        }

        if (!conditions.isEmpty()) {
            sql.append(" WHERE ").append(String.join(" AND ", conditions));
        }

        boolean isSorted = false;
        if (sort != null && !sort.isEmpty()) {
            if ("price_asc".equals(sort)) {
                sql.append(" ORDER BY sp.GiaCoBan ASC");
                isSorted = true;
            } else if ("price_desc".equals(sort)) {
                sql.append(" ORDER BY sp.GiaCoBan DESC");
                isSorted = true;
            } else if ("name_asc".equals(sort)) {
                sql.append(" ORDER BY sp.TenSP ASC");
                isSorted = true;
            }
        }
        
        if (!isSorted) {
            sql.append(" ORDER BY sp.NgaySanXuat DESC, sp.MaSP DESC");
        }

        sql.append(" LIMIT ? OFFSET ?");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham();
                sp.setMaSP(rs.getInt("MaSP"));
                sp.setTenSP(rs.getString("TenSP"));
                sp.setMaDM(rs.getInt("MaDM"));
                sp.setMoTaDonVi(rs.getString("MoTaDonVi"));
                sp.setGiaCoBan(rs.getDouble("GiaCoBan"));
                sp.setNgaySanXuat(rs.getDate("NgaySanXuat"));
                sp.setLuotXem(rs.getInt("LuotXem"));
                sp.setMoTa(rs.getString("MoTa"));
                sp.setMaNCC(rs.getString("MaNCC"));
                sp.setHinhAnh(rs.getString("URLHinhAnh"));
                list.add(sp);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
        return list;
    }

    public List<SanPham> getTopViewed(int topN) {
        List<SanPham> list = new ArrayList<>();
        String sql = "SELECT sp.*, hinhsp.URLHinhAnh FROM sanpham sp LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 ORDER BY sp.LuotXem DESC LIMIT ?";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, topN); rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham(rs.getInt("MaSP"), rs.getString("TenSP"), rs.getInt("MaDM"), rs.getString("MoTaDonVi"), rs.getDouble("GiaCoBan"), rs.getDate("NgaySanXuat"), rs.getInt("LuotXem"), rs.getString("MoTa"), rs.getString("MaNCC"));
                sp.setHinhAnh(rs.getString("URLHinhAnh")); list.add(sp);
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return list;
    }

    public SanPham getSanPhamByMaSP(int maSP) {
        String sql = "SELECT sp.*, dm.TenDM, ncc.TenCty FROM sanpham sp JOIN danhmuc dm ON sp.MaDM = dm.MaDM JOIN nhacc ncc ON sp.MaNCC = ncc.MaNCC WHERE sp.MaSP = ?";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, maSP); rs = ps.executeQuery();
            if (rs.next()) {
                SanPham sp = new SanPham(rs.getInt("MaSP"), rs.getString("TenSP"), rs.getInt("MaDM"), rs.getString("MoTaDonVi"), rs.getDouble("GiaCoBan"), rs.getDate("NgaySanXuat"), rs.getInt("LuotXem"), rs.getString("MoTa"), rs.getString("MaNCC"));
                sp.setTenDanhMuc(rs.getString("TenDM")); sp.setTenNhaCungCap(rs.getString("TenCty")); return sp;
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return null;
    }

    public List<SanPhamSize> getChiTietSPByMaSP(int maSP) {
        List<SanPhamSize> listSize = new ArrayList<>();
        String sql = "SELECT ct.MaCTSP, ct.MaSP, kc.TenKichCo, ct.SoLuongTon, ct.GiaBan FROM chitietsp ct JOIN kichco kc ON ct.MaKC = kc.MaKC WHERE ct.MaSP = ?";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, maSP); rs = ps.executeQuery();
            while (rs.next()) { listSize.add(new SanPhamSize(rs.getInt("MaCTSP"), rs.getInt("MaSP"), rs.getString("TenKichCo"), rs.getInt("SoLuongTon"), rs.getDouble("GiaBan"))); }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listSize;
    }

    public List<HinhAnhSanPham> getListHinhAnhByMaSP(int maSP) {
        List<HinhAnhSanPham> listAnh = new ArrayList<>();
        String sql = "SELECT * FROM hinhanhsanpham WHERE MaSP = ?";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, maSP); rs = ps.executeQuery();
            while (rs.next()) { listAnh.add(new HinhAnhSanPham(rs.getInt("MaHinhAnh"), rs.getInt("MaSP"), rs.getString("URLHinhAnh"), rs.getBoolean("IsDefault"))); }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listAnh;
    }

    public List<SanPham> getSanPhamLienQuan(int maDM, int maSP_hienTai) {
        List<SanPham> listSP = new ArrayList<>();
        String sql = "SELECT sp.*, hinhsp.URLHinhAnh FROM sanpham sp LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 WHERE sp.MaDM = ? AND sp.MaSP != ? ORDER BY NgaySanXuat DESC LIMIT 4";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, maDM); ps.setInt(2, maSP_hienTai); rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham(rs.getInt("MaSP"), rs.getString("TenSP"), rs.getInt("MaDM"), rs.getString("MoTaDonVi"), rs.getDouble("GiaCoBan"), rs.getDate("NgaySanXuat"), rs.getInt("LuotXem"), rs.getString("MoTa"), rs.getString("MaNCC"));
                sp.setHinhAnh(rs.getString("URLHinhAnh")); listSP.add(sp);
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listSP;
    }

    public List<DanhMuc> getAllDanhMuc() {
        List<DanhMuc> listDM = new ArrayList<>();
        String sql = "SELECT * FROM danhmuc";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); rs = ps.executeQuery();
            while (rs.next()) { listDM.add(new DanhMuc(rs.getInt("MaDM"), rs.getString("TenDM"), rs.getString("MoTa"), rs.getString("Hinh"))); }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return listDM;
    }

    public DanhMuc getDanhMucByMaDM(int maDM) {
        String sql = "SELECT * FROM danhmuc WHERE MaDM = ?";
        try {
            con = new DBConnect().getConnection(); ps = con.prepareStatement(sql); ps.setInt(1, maDM); rs = ps.executeQuery();
            if (rs.next()) { return new DanhMuc(rs.getInt("MaDM"), rs.getString("TenDM"), rs.getString("MoTa"), rs.getString("Hinh")); }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return null;
    }
    
    // --- [FIX 2 & 3] ĐÃ SỬA LOGIC SQL VÀ CỘT ẢNH ---
    public List<SanPham> getTopSanPhamBanChay(int limit) {
        List<SanPham> list = new ArrayList<>();
        // Sửa SQL: 
        // 1. Thêm JOIN chitietsp để liên kết đúng: SanPham -> ChiTietSP -> ChiTietHD
        // 2. Thêm LEFT JOIN hinhanhsanpham để lấy URLHinhAnh
        String sql = "SELECT sp.*, hinhsp.URLHinhAnh, SUM(ct.SoLuong) as DaBan " +
                     "FROM sanpham sp " +
                     "LEFT JOIN hinhanhsanpham hinhsp ON sp.MaSP = hinhsp.MaSP AND hinhsp.IsDefault = 1 " + 
                     "JOIN chitietsp ctsp ON sp.MaSP = ctsp.MaSP " +
                     "JOIN chitiethd ct ON ctsp.MaCTSP = ct.MaCTSP " +
                     "JOIN hoadon hd ON ct.MaHD = hd.MaHD " +
                     "WHERE hd.MaTrangThai IN (1, 3) " +
                     "GROUP BY sp.MaSP, sp.TenSP, hinhsp.URLHinhAnh " +
                     "ORDER BY DaBan DESC LIMIT ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                SanPham sp = new SanPham();
                sp.setMaSP(rs.getInt("MaSP"));
                sp.setTenSP(rs.getString("TenSP"));
                sp.setGiaCoBan(rs.getDouble("GiaCoBan"));
                sp.setHinhAnh(rs.getString("URLHinhAnh")); // Lấy đúng cột URLHinhAnh
                list.add(sp);
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        } finally { 
            closeConnections(); 
        }
        return list;
    }

    public List<ThongKeSanPham> getThongKeTopSanPham(int limit) { 
        List<ThongKeSanPham> list = new ArrayList<>();
        String sql = "SELECT sp.TenSP, SUM(ct.SoLuong) AS TongSoLuongBan " +
                     "FROM chitiethd ct " +
                     "JOIN chitietsp ctsp ON ct.MaCTSP = ctsp.MaCTSP " +
                     "JOIN sanpham sp ON ctsp.MaSP = sp.MaSP " +
                     "JOIN hoadon hd ON ct.MaHD = hd.MaHD " +
                     "WHERE hd.MaTrangThai IN (1, 3) " +
                     "GROUP BY sp.MaSP, sp.TenSP " +
                     "ORDER BY TongSoLuongBan DESC LIMIT ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new ThongKeSanPham(
                    rs.getString("TenSP"), 
                    rs.getInt("TongSoLuongBan")
                ));
            }
        } catch (Exception e) { e.printStackTrace(); } finally { closeConnections(); }
        return list;
    }

    // --- HÀM MỚI: TĂNG LƯỢT XEM SẢN PHẨM ---
    public void tangLuotXem(int maSP) {
        String sql = "UPDATE sanpham SET LuotXem = LuotXem + 1 WHERE MaSP = ?";
        try {
            con = new DBConnect().getConnection();
            ps = con.prepareStatement(sql);
            ps.setInt(1, maSP);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            closeConnections();
        }
    }
}