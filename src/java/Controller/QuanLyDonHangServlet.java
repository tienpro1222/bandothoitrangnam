package Controller;

import DAO.HoaDonDAO;
import model.HoaDon;
import model.NhanVien;
import model.TrangThaiDonHang;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "QuanLyDonHangServlet", urlPatterns = {"/QuanLyDonHangServlet"})
public class QuanLyDonHangServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        HoaDonDAO dao = new HoaDonDAO();
        HttpSession session = request.getSession();

        // SỬA LỖI FOREIGN KEY:
        // Lấy Mã NV thực tế từ session người dùng đang đăng nhập
        Object userObj = session.getAttribute("user");
        String currentMaNV = null;
        
        if (userObj != null && userObj instanceof NhanVien) {
            currentMaNV = ((NhanVien) userObj).getMaNV();
        } 
        
        // Nếu session bị lỗi hoặc null, dùng 'admin01' (Mã này có thật trong DB)
        // Thay vì dùng 'ADMIN' (Không có trong DB -> Gây lỗi)
        if (currentMaNV == null) {
            currentMaNV = "admin01"; 
        }

        if ("update_status".equals(action)) {
            try {
                int maHD = Integer.parseInt(request.getParameter("maHD"));
                int trangThaiMoi = Integer.parseInt(request.getParameter("trangThai"));
                
                // Truyền mã nhân viên hợp lệ vào đây
                boolean success = dao.updateTrangThaiDonHang(maHD, trangThaiMoi, currentMaNV);
                
                if (success) {
                    session.setAttribute("message", "Cập nhật trạng thái đơn #" + maHD + " thành công!");
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Cập nhật thất bại!");
                    session.setAttribute("messageType", "danger");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("message", "Lỗi: " + e.getMessage());
                session.setAttribute("messageType", "danger");
            }
            response.sendRedirect("QuanLyDonHangServlet");
            
        } else if ("update_info".equals(action)) {
            // Xử lý cập nhật thông tin giao hàng
            try {
                int maHD = Integer.parseInt(request.getParameter("maHD"));
                String tenNguoiNhan = request.getParameter("tenNguoiNhan");
                String diaChi = request.getParameter("diaChiGiaoHang");
                String cachThanhToan = request.getParameter("cachThanhToan");
                String cachVanChuyen = request.getParameter("cachVanChuyen");
                String ghiChu = request.getParameter("ghiChu");

                boolean success = dao.updateThongTinHoaDon(maHD, tenNguoiNhan, diaChi, ghiChu, cachThanhToan, cachVanChuyen);

                if (success) {
                    session.setAttribute("message", "Đã cập nhật thông tin đơn hàng #" + maHD);
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Lỗi khi cập nhật thông tin!");
                    session.setAttribute("messageType", "danger");
                }
                // Quay lại trang chi tiết
                response.sendRedirect("QuanLyDonHangServlet?action=view_detail&id=" + maHD);
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("QuanLyDonHangServlet");
            }
        } else {
            response.sendRedirect("QuanLyDonHangServlet");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HoaDonDAO dao = new HoaDonDAO();
        String action = request.getParameter("action");

        if ("view_detail".equals(action)) {
            try {
                int maHD = Integer.parseInt(request.getParameter("id"));
                HoaDon hd = dao.getHoaDonByMaHD(maHD);
                
                if (hd == null) {
                    response.sendRedirect("QuanLyDonHangServlet");
                    return;
                }
                
                request.setAttribute("orderDetail", hd);
                request.setAttribute("listChiTiet", dao.getChiTietHDByMaHD(maHD));
                request.getRequestDispatcher("admin/admin_order_detail_view.jsp").forward(request, response);
            } catch (NumberFormatException e) {
                response.sendRedirect("QuanLyDonHangServlet");
            }
        } else {
            List<HoaDon> listHD = dao.getAllHoaDon();
            List<TrangThaiDonHang> listTT = dao.getAllTrangThai();
            
            request.setAttribute("listHD", listHD);
            request.setAttribute("listTrangThai", listTT);
            request.setAttribute("activeTab", "orders");
            
            request.getRequestDispatcher("admin/admin_orders.jsp").forward(request, response);
        }
    }
}