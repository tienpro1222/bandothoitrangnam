package Controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import DAO.LienHeDAO;
import model.TaiKhoan;

@WebServlet(name = "ContactServlet", urlPatterns = {"/ContactServlet"})
public class ContactServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        
        String ten = request.getParameter("name");
        String email = request.getParameter("email");
        String noiDung = request.getParameter("noiDung");
        
        // Lấy mã khách hàng nếu đã đăng nhập
        HttpSession session = request.getSession();
        TaiKhoan user = (TaiKhoan) session.getAttribute("user");
        String maKH = (user != null) ? user.getMaKH() : null;

        LienHeDAO dao = new LienHeDAO();
        // Gọi hàm mới có MaKH
        boolean themThanhCong = dao.themLienHe(ten, email, noiDung, maKH);
        
        if (themThanhCong) {
            request.setAttribute("message", "Tin nhắn đã gửi thành công! " + (user != null ? "Bạn có thể xem lại trong Lịch sử phản hồi." : ""));
        } else {
            request.setAttribute("message", "Có lỗi xảy ra, vui lòng thử lại.");
        }

        request.getRequestDispatcher("contact.jsp").forward(request, response);
    }
}