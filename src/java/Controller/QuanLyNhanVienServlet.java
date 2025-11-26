package Controller;

import DAO.TaiKhoanDAO;
import model.NhanVien;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "QuanLyNhanVienServlet", urlPatterns = {"/QuanLyNhanVienServlet"})
public class QuanLyNhanVienServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Nếu muốn bảo mật, chỉ cần check session != null
        HttpSession session = request.getSession();
        if (session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        TaiKhoanDAO dao = new TaiKhoanDAO();
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            String maNV = request.getParameter("id");
            dao.deleteNhanVien(maNV);
            session.setAttribute("message", "Đã xóa nhân viên: " + maNV);
            session.setAttribute("messageType", "success");
            response.sendRedirect("QuanLyNhanVienServlet");
            return;
        }

        List<NhanVien> listNV = dao.getAllNhanVien();
        request.setAttribute("listNV", listNV);
        request.setAttribute("activeTab", "staff");
        
        request.getRequestDispatcher("admin/admin_staff.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        TaiKhoanDAO dao = new TaiKhoanDAO();
        HttpSession session = request.getSession();
        
        try {
            if ("add".equals(action)) {
                String maNV = request.getParameter("maNV");
                String hoTen = request.getParameter("hoTen");
                String email = request.getParameter("email");
                String matKhau = request.getParameter("matKhau");
                int role = Integer.parseInt(request.getParameter("role"));
                
                // 1. Kiểm tra trùng Mã Nhân Viên
                if (dao.getNhanVienByMaNV(maNV) != null) {
                    session.setAttribute("message", "Thất bại: Mã nhân viên '" + maNV + "' đã tồn tại!");
                    session.setAttribute("messageType", "danger");
                    response.sendRedirect("QuanLyNhanVienServlet");
                    return;
                }

                // 2. Kiểm tra trùng Email 
                if (dao.checkEmailNhanVien(email)) {
                    session.setAttribute("message", "Thất bại: Email '" + email + "' đã được sử dụng!");
                    session.setAttribute("messageType", "danger");
                    response.sendRedirect("QuanLyNhanVienServlet");
                    return;
                }
                
                // 3. Nếu không trùng thì thêm mới
                // Sử dụng setter hoặc constructor tùy theo Model của bạn. 
                // Ở đây tôi dùng constructor cho gọn.
                NhanVien nv = new NhanVien(maNV, hoTen, email, matKhau, role);
                
                boolean success = dao.addNhanVien(nv);
                
                if (success) {
                    session.setAttribute("message", "Thêm nhân viên thành công!");
                    session.setAttribute("messageType", "success");
                } else {
                    session.setAttribute("message", "Lỗi khi lưu vào CSDL (Có thể do dữ liệu không hợp lệ).");
                    session.setAttribute("messageType", "danger");
                }
            } else if ("update".equals(action)) {
    // 1. Lấy dữ liệu từ form sửa
    String maNV = request.getParameter("maNV");
    String hoTen = request.getParameter("hoTen");
    String email = request.getParameter("email");
    String matKhau = request.getParameter("matKhau");
    int role = Integer.parseInt(request.getParameter("role"));

    // 2. Lấy thông tin nhân viên cũ để kiểm tra
    NhanVien nvCu = dao.getNhanVienByMaNV(maNV);
    
    if (nvCu != null) {
        // Logic thông minh: Nếu người dùng để trống mật khẩu -> Giữ nguyên mật khẩu cũ
        if (matKhau == null || matKhau.trim().isEmpty()) {
            matKhau = nvCu.getPassword();
        }

        // 3. Tạo đối tượng mới và gọi DAO cập nhật
        NhanVien nvMoi = new NhanVien(maNV, hoTen, email, matKhau, role);
        dao.updateNhanVien(nvMoi); // Hàm này đã có sẵn trong DAO của bạn

        session.setAttribute("message", "Cập nhật thông tin nhân viên [" + hoTen + "] thành công!");
        session.setAttribute("messageType", "success");
    } else {
        session.setAttribute("message", "Lỗi: Không tìm thấy nhân viên có mã " + maNV);
        session.setAttribute("messageType", "danger");
    }
}
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("message", "Lỗi hệ thống: " + e.getMessage());
            session.setAttribute("messageType", "danger");
        }
        response.sendRedirect("QuanLyNhanVienServlet");
    }
}