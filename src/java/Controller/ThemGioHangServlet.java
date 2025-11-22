package Controller;

import DAO.GioHangDAO;
import DAO.SanPhamDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.GioHang;
import model.TaiKhoan;

@WebServlet(name = "ThemGioHangServlet", urlPatterns = {"/ThemGioHangServlet"})
public class ThemGioHangServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String isAjax = request.getParameter("isAjax");
        
        HttpSession session = request.getSession();
        TaiKhoan user = (TaiKhoan) session.getAttribute("user");

        // 1. Check đăng nhập
        if (user == null) {
            if ("true".equals(isAjax)) {
                response.setContentType("application/json");
                response.getWriter().write("{\"status\":\"login_required\"}");
            } else {
                response.sendRedirect("login.jsp");
            }
            return;
        }

        try {
            int maCTSP = Integer.parseInt(request.getParameter("maCTSP"));
            int soLuong = Integer.parseInt(request.getParameter("soLuong"));
            String maKH = user.getMaKH();

            GioHangDAO dao = new GioHangDAO();
            SanPhamDAO spDao = new SanPhamDAO();

            // 2. Check tồn kho
            int tonKho = spDao.getSoLuongTonByMaCTSP(maCTSP);
            if (tonKho < soLuong) {
                if ("true".equals(isAjax)) {
                    response.setContentType("application/json");
                    response.setCharacterEncoding("UTF-8");
                    response.getWriter().write("{\"status\":\"error\", \"message\":\"Số lượng trong kho không đủ!\"}");
                } else {
                    session.setAttribute("errorMsg", "Số lượng trong kho không đủ!");
                    response.sendRedirect(request.getHeader("Referer"));
                }
                return;
            }

            // 3. Thực hiện thêm/sửa và kiểm tra kết quả
            boolean isSuccess = false;
            GioHang itemTonTai = dao.checkItemTonTai(maKH, maCTSP);
            
            if (itemTonTai != null) {
                isSuccess = dao.updateItem(maKH, maCTSP, itemTonTai.getSoLuong() + soLuong);
            } else {
                isSuccess = dao.addItem(maKH, maCTSP, soLuong);
            }

            // 4. Phản hồi kết quả
            if (isSuccess) {
                // Cập nhật session đếm số lượng
                int newCount = dao.getSoLuongTrongGio(maKH);
                session.setAttribute("cartCount", newCount);

                if ("true".equals(isAjax)) {
                    response.setContentType("application/json");
                    response.setCharacterEncoding("UTF-8");
                    // Trả về newCartCount để JS cập nhật
                    response.getWriter().write("{\"status\":\"success\", \"newCartCount\":" + newCount + ", \"message\":\"Đã thêm vào giỏ hàng thành công!\"}");
                } else {
                    session.setAttribute("successMsg", "Đã thêm vào giỏ hàng thành công!");
                    response.sendRedirect(request.getHeader("Referer"));
                }
            } else {
                // Nếu DB lỗi (isSuccess = false)
                if ("true".equals(isAjax)) {
                    response.setContentType("application/json");
                    response.setCharacterEncoding("UTF-8");
                    response.getWriter().write("{\"status\":\"error\", \"message\":\"Lỗi DB: Không thể thêm sản phẩm.\"}");
                } else {
                    session.setAttribute("errorMsg", "Lỗi hệ thống, không thể thêm vào giỏ.");
                    response.sendRedirect(request.getHeader("Referer"));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            if ("true".equals(isAjax)) {
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                response.getWriter().write("{\"status\":\"error\", \"message\":\"Lỗi hệ thống: " + e.getMessage() + "\"}");
            } else {
                response.sendRedirect("404.jsp");
            }
        }
    }

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
}