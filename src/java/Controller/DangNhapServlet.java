package Controller;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import DAO.TaiKhoanDAO;
import jakarta.servlet.annotation.WebServlet; 
import model.NhanVien;
import model.TaiKhoan;
import DAO.GioHangDAO;

@WebServlet(name = "DangNhapServlet", urlPatterns = {"/DangNhapServlet"})
public class DangNhapServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String userOrEmail = request.getParameter("tendn");
        String mk = request.getParameter("matkhau");

        TaiKhoanDAO dao = new TaiKhoanDAO();
        GioHangDAO ghDAO = new GioHangDAO();
        HttpSession session = request.getSession();

        // --- BƯỚC 1: KIỂM TRA ADMIN (NHÂN VIÊN) TRƯỚC ---
        // Lý do: Để đảm bảo nếu là admin thì session "user" sẽ là đối tượng NhanVien
        NhanVien nv = dao.checkNhanVienLogin(userOrEmail, mk); 

        if (nv != null && nv.getRole() == 2) { 
            // Đăng nhập thành công: Admin
            session.setAttribute("user", nv);
            session.setAttribute("role", nv.getRole()); 
            session.setAttribute("tenHienThi", nv.getHoTen()); // Thêm tên hiển thị cho Admin nếu cần

response.sendRedirect("ThongKeDoanhThuServlet");            return; // Kết thúc xử lý để không chạy xuống phần khách hàng
        }

        // --- BƯỚC 2: KIỂM TRA KHÁCH HÀNG ---
        TaiKhoan kh = dao.checkKhachHangLogin(userOrEmail, mk); 

        if (kh != null) {
            // Đăng nhập thành công: Khách hàng
            session.setAttribute("user", kh);
            session.setAttribute("role", kh.getRole());
            session.setAttribute("tenHienThi", kh.getHoTen());
            
            int cartCount = ghDAO.getSoLuongTrongGio(kh.getMaKH()); 
            session.setAttribute("cartCount", cartCount);

            response.sendRedirect(request.getContextPath() + "/TrangChu");
            
        } else {
            // Đăng nhập thất bại (Không phải Admin cũng không phải Khách hàng)
            request.setAttribute("error", "Sai tên đăng nhập hoặc mật khẩu!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }
}