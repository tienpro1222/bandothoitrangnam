package Controller;

import DAO.TaiKhoanDAO;
import model.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "QuanLyKhachHangServlet", urlPatterns = {"/QuanLyKhachHangServlet"})
public class QuanLyKhachHangServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        TaiKhoanDAO dao = new TaiKhoanDAO();
        HttpSession session = request.getSession();

        // 1. XỬ LÝ KHÓA / MỞ KHÓA
        if ("lock".equals(action) || "unlock".equals(action)) {
            String maKH = request.getParameter("id");
            boolean newStatus = "unlock".equals(action); // true = unlock, false = lock
            dao.updateHieuLuc(maKH, newStatus);
            
            session.setAttribute("message", (newStatus ? "Mở khóa" : "Khóa") + " khách hàng thành công!");
            session.setAttribute("messageType", newStatus ? "success" : "warning");
            response.sendRedirect("QuanLyKhachHangServlet");
            
        // 2. XỬ LÝ LẤY THÔNG TIN ĐỂ SỬA (HIỂN THỊ FORM)
        } else if ("edit".equals(action)) {
            String maKH = request.getParameter("id");
            TaiKhoan kh = dao.getKhachHangByMaKH(maKH);
            if (kh != null) {
                request.setAttribute("user", kh); // Đặt tên biến là 'user' cho khớp với JSP
                request.getRequestDispatcher("admin/edit_user.jsp").forward(request, response);
            } else {
                response.sendRedirect("QuanLyKhachHangServlet");
            }

        // 3. MẶC ĐỊNH: HIỂN THỊ DANH SÁCH
        } else {
            List<TaiKhoan> listKH = dao.getAllKhachHang();
            request.setAttribute("listKH", listKH);
            request.setAttribute("activeTab", "users");
            request.getRequestDispatcher("admin/admin_users.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        TaiKhoanDAO dao = new TaiKhoanDAO();
        HttpSession session = request.getSession();

        // 4. XỬ LÝ CẬP NHẬT THÔNG TIN TỪ FORM
        if ("update".equals(action)) {
            try {
                String maKH = request.getParameter("maKH");
                String hoTen = request.getParameter("hoTen");
                String email = request.getParameter("email");
                String soDienThoai = request.getParameter("dienThoai");
                String diaChi = request.getParameter("diaChi");

                TaiKhoan kh = new TaiKhoan();
                kh.setMaKH(maKH);
                kh.setHoTen(hoTen);
                kh.setEmail(email);
                kh.setDienThoai(soDienThoai);
                kh.setDiaChi(diaChi);

                boolean success = dao.updateKhachHang(kh);

                if (success) {
                    session.setAttribute("message", "Cập nhật khách hàng thành công!");
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Cập nhật thất bại!");
                    session.setAttribute("messageType", "danger");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("message", "Lỗi hệ thống: " + e.getMessage());
            }
            response.sendRedirect("QuanLyKhachHangServlet");
        }
    }
}