package Controller;

import DAO.GioHangDAO;
import DAO.HoaDonDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.GioHang;
import model.HoaDon;
import model.TaiKhoan;

@WebServlet(name = "PlaceOrderServlet", urlPatterns = {"/PlaceOrderServlet"})
public class PlaceOrderServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        TaiKhoan user = (TaiKhoan) session.getAttribute("user");

        // 1. Kiểm tra đăng nhập
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            // 2. Lấy thông tin từ form
            String hoTenNguoiNhan = request.getParameter("hoTenNguoiNhan");
            String diaChiGiaoHang = request.getParameter("diaChiGiaoHang");
            String sdtNguoiNhan = request.getParameter("sdtNguoiNhan");
            String emailNguoiNhan = request.getParameter("emailNguoiNhan");
            String ghiChu = request.getParameter("ghiChu");
            String cachThanhToan = request.getParameter("cachThanhToan");
            
            // === LẤY LẠI DỮ LIỆU TỪ FORM ===
            String cachVanChuyen = request.getParameter("cachVanChuyen"); 

            // Validate cơ bản
            if (diaChiGiaoHang == null || diaChiGiaoHang.trim().isEmpty()) {
                request.setAttribute("errorMessage", "Vui lòng nhập địa chỉ giao hàng.");
                request.getRequestDispatcher("checkout.jsp").forward(request, response);
                return;
            }

            // 3. Lấy giỏ hàng
            String maKH = user.getMaKH();
            GioHangDAO ghDAO = new GioHangDAO();
            List<GioHang> listGioHang = ghDAO.getGioHangByMaKH(maKH);

            if (listGioHang.isEmpty()) {
                response.sendRedirect("ShopServlet"); 
                return;
            }

            // 4. Tạo đối tượng Hóa Đơn
            HoaDon hd = new HoaDon();
            hd.setMaKH(maKH);
            hd.setHoTenNguoiNhan(hoTenNguoiNhan);
            // Gộp SĐT vào địa chỉ để lưu (nếu muốn)
            hd.setDiaChiGiaoHang(diaChiGiaoHang + " - SĐT: " + sdtNguoiNhan); 
            hd.setEmailNguoiNhan(emailNguoiNhan);
            hd.setGhiChu(ghiChu);
            hd.setCachThanhToan(cachThanhToan);
            
            // === SET CÁCH VẬN CHUYỂN ===
            hd.setCachVanChuyen(cachVanChuyen); 

            // 5. Gọi DAO
            HoaDonDAO hoaDonDAO = new HoaDonDAO();
            int maHDMoi = hoaDonDAO.createHoaDon(hd, listGioHang);

            if (maHDMoi > 0) {
                // --- THÀNH CÔNG ---
                session.removeAttribute("listGioHang");
                session.removeAttribute("cart");        
                session.removeAttribute("giohang");     
                session.removeAttribute("tongTien");    
                session.removeAttribute("size");        
                session.setAttribute("cartCount", 0); 

                response.sendRedirect("OrderDetailServlet?maHD=" + maHDMoi);
                
            } else {
                // --- THẤT BẠI ---
                request.setAttribute("errorMessage", "Đặt hàng thất bại. Có lỗi xảy ra khi lưu vào cơ sở dữ liệu.");
                request.getRequestDispatcher("checkout.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}