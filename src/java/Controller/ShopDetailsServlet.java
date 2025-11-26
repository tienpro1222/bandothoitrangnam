package Controller;

import DAO.SanPhamDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.HinhAnhSanPham;
import model.SanPham;
import model.SanPhamSize;

@WebServlet(name = "ShopDetailsServlet", urlPatterns = {"/ShopDetailsServlet"})
public class ShopDetailsServlet extends HttpServlet {

protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
        try {
            // 1. Lấy mã sản phẩm từ tham số URL
            String maSP_raw = request.getParameter("maSP");
            if (maSP_raw == null || maSP_raw.isEmpty()) {
                response.sendRedirect("ShopServlet");
                return;
            }
            int maSP = Integer.parseInt(maSP_raw);

            SanPhamDAO dao = new SanPhamDAO();

            // 2. Lấy thông tin chi tiết sản phẩm
            SanPham sp = dao.getSanPhamByMaSP(maSP);
            
            // Nếu không tìm thấy sản phẩm (id sai), quay về shop
            if (sp == null) {
                response.sendRedirect("ShopServlet");
                return;
            }

            // =======================================================
            //  TĂNG LƯỢT XEM LÊN 1 KHI KHÁCH VÀO XEM
            // =======================================================
            dao.tangLuotXem(maSP); 
            
            // Cập nhật lại số lượt xem trong đối tượng sp để hiển thị đúng ngay lập tức trên giao diện
            sp.setLuotXem(sp.getLuotXem() + 1);

            // 3. Lấy các dữ liệu phụ trợ (Size, Ảnh, Liên quan)
            List<SanPhamSize> listSize = dao.getChiTietSPByMaSP(maSP);
            List<HinhAnhSanPham> listAnh = dao.getListHinhAnhByMaSP(maSP);
            List<SanPham> listLienQuan = dao.getSanPhamLienQuan(sp.getMaDM(), maSP);

            // 4. Đẩy dữ liệu sang JSP
            request.setAttribute("sp", sp);
            request.setAttribute("listSize", listSize);
            request.setAttribute("listAnh", listAnh);
            request.setAttribute("listSP_LienQuan", listLienQuan);
            
            // 5. Chuyển hướng đến trang giao diện
            request.getRequestDispatcher("ShopDetails.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("ShopServlet");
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