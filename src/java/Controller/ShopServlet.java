package Controller;

import DAO.SanPhamDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.DanhMuc;
import model.KichCo;
import model.SanPham;

@WebServlet(name = "ShopServlet", urlPatterns = {"/ShopServlet"})
public class ShopServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8"); // Đảm bảo nhận tiếng Việt đúng

        try {
            SanPhamDAO dao = new SanPhamDAO();

            // 1. Nhận tham số (Xử lý null an toàn)
            String maDM = request.getParameter("maDM");
            String keyword = request.getParameter("keyword");
            String sort = request.getParameter("sort");
            
            // Xử lý từ khóa tìm kiếm (Trim khoảng trắng thừa)
            if (keyword != null) keyword = keyword.trim();

            // 2. Phân trang
            int page = 1;
            int pageSize = 6; // Số sản phẩm mỗi trang
            try {
                String pageStr = request.getParameter("page");
                if (pageStr != null && !pageStr.isEmpty()) {
                    page = Integer.parseInt(pageStr);
                }
            } catch (NumberFormatException e) {
                page = 1; // Nếu lỗi format số, mặc định về trang 1
            }

            // 3. Gọi DAO lấy dữ liệu
            List<SanPham> listSP = dao.getSanPhamByFilter(maDM, keyword, sort, page, pageSize);
            int totalProducts = dao.countSanPhamByFilter(maDM, keyword);
            
            // Tính tổng số trang (Sửa logic chia số nguyên)
            int totalPages = (int) Math.ceil((double) totalProducts / pageSize);

            // 4. Lấy dữ liệu Sidebar (Danh mục, Size)
            List<DanhMuc> listDM = dao.getAllDanhMuc();
            List<KichCo> listKC = dao.getAllKichCo();

            // 5. Gửi dữ liệu ra JSP
            request.setAttribute("listSP", listSP);
            request.setAttribute("listDM", listDM);
            request.setAttribute("listKC", listKC);
            
            request.setAttribute("totalProducts", totalProducts);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("currentPage", page);
            
            // Giữ trạng thái Filter để hiển thị lại trên giao diện
            request.setAttribute("maDM_active", maDM);
            request.setAttribute("sort_active", sort);
            request.setAttribute("keyword", keyword); // Quan trọng: Để thanh tìm kiếm hiện lại từ khóa vừa nhập
            
            request.setAttribute("activeMenu", "shop");

            request.getRequestDispatcher("shop.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            // Nếu lỗi nặng, về trang chủ
            response.sendRedirect("TrangChu");
        }
    }

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
}