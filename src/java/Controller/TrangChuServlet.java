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
import model.SanPham;

@WebServlet(name = "TrangChuServlet", urlPatterns = {"/TrangChu", ""}) 
public class TrangChuServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
        try {
            SanPhamDAO dao = new SanPhamDAO();
            
            // Lấy 8 sản phẩm mới nhất
            List<SanPham> listNewSP = dao.getNewSanPham(8); 
            List<DanhMuc> listDanhMucs = dao.getAllDanhMuc();
            List<SanPham> listHero = dao.getTopViewed(3); 

            request.setAttribute("listNewSP", listNewSP);
            request.setAttribute("listDanhMucs", listDanhMucs);
            request.setAttribute("listHero", listHero);
            
            // ĐẶT BIẾN NÀY ĐỂ HEADER BIẾT ĐANG Ở TRANG CHỦ -> TÔ ĐỎ
            request.setAttribute("activeMenu", "home");

            request.getRequestDispatcher("index.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
}