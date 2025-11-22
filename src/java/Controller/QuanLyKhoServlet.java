package Controller;

import DAO.SanPhamDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.SanPhamSize;

@WebServlet(name = "QuanLyKhoServlet", urlPatterns = {"/QuanLyKhoServlet"})
public class QuanLyKhoServlet extends HttpServlet {

    // Xử lý hiển thị danh sách (GET)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Kiểm tra đăng nhập cơ bản
        HttpSession session = request.getSession();
        if (session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        SanPhamDAO spDAO = new SanPhamDAO();

        // Phân trang
        int pageSize = 10; 
        int page = 1;
        if (request.getParameter("page") != null) {
            try {
                page = Integer.parseInt(request.getParameter("page"));
            } catch (NumberFormatException e) { page = 1; }
        }

        int totalItems = spDAO.getTongSoChiTietSP();
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
        
        // Lấy dữ liệu kho
        List<SanPhamSize> listStock = spDAO.getDanhSachTonKhoTheoTrang(page, pageSize);

        request.setAttribute("listStock", listStock);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("activeTab", "stock"); // Để active sidebar

        request.getRequestDispatcher("admin/admin_stock.jsp").forward(request, response);
    }

    // Xử lý cập nhật số lượng (POST)
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String maCTSP_str = request.getParameter("maCTSP");
        String soLuongMoi_str = request.getParameter("soLuongMoi");
        String pageCurrent = request.getParameter("page");

        HttpSession session = request.getSession();
        SanPhamDAO spDAO = new SanPhamDAO();

        try {
            int maCTSP = Integer.parseInt(maCTSP_str);
            int soLuongMoi = Integer.parseInt(soLuongMoi_str);

            if (soLuongMoi < 0) {
                session.setAttribute("message", "Số lượng không được âm!");
                session.setAttribute("messageType", "danger");
            } else {
                boolean check = spDAO.updateSoLuongTon(maCTSP, soLuongMoi);
                if (check) {
                    session.setAttribute("message", "Cập nhật thành công mã CTSP: " + maCTSP);
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Cập nhật thất bại!");
                    session.setAttribute("messageType", "danger");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("message", "Lỗi dữ liệu đầu vào!");
            session.setAttribute("messageType", "danger");
        }

        // Chuyển hướng về trang hiện tại để thấy kết quả
        response.sendRedirect("QuanLyKhoServlet?page=" + (pageCurrent != null ? pageCurrent : "1"));
    }
}