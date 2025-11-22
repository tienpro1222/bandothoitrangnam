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
import model.TaiKhoan;

@WebServlet(name = "LichSuPhanHoiServlet", urlPatterns = {"/LichSuPhanHoiServlet"})
public class LichSuPhanHoiServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        TaiKhoan user = (TaiKhoan) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        LienHeDAO dao = new LienHeDAO();
        List<LienHe> listLienHe = dao.getLienHeByMaKH(user.getMaKH());
        
        request.setAttribute("listLienHe", listLienHe);
        request.getRequestDispatcher("lichsuphanhoi.jsp").forward(request, response);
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