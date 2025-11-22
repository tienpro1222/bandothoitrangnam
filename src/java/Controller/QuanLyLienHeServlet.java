package Controller;

import DAO.LienHeDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.LienHe;
import model.NhanVien; 

@WebServlet(name = "QuanLyLienHeServlet", urlPatterns = {"/QuanLyLienHeServlet"})
public class QuanLyLienHeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        LienHeDAO dao = new LienHeDAO();
        List<LienHe> listLienHe = dao.getAllLienHe();
        
        request.setAttribute("listLienHe", listLienHe);
        request.setAttribute("activeTab", "feedback");
        
        request.getRequestDispatcher("admin/admin_feedback.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        
        if ("reply".equals(action)) {
            try {
                int maLH = Integer.parseInt(request.getParameter("maLienHe"));
                String noiDungTraLoi = request.getParameter("noiDungTraLoi");
                
                LienHeDAO dao = new LienHeDAO();
                boolean ketQua = dao.phanHoiLienHe(maLH, noiDungTraLoi);
                
                if (ketQua) {
                    response.sendRedirect("QuanLyLienHeServlet");
                } else {
                    response.sendRedirect("QuanLyLienHeServlet?error=1");
                }
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("QuanLyLienHeServlet?error=1");
            }
        }
    }
}