package Controller;

import DAO.HoaDonDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.ChiTietHD;
import model.HoaDon;
import model.TaiKhoan;

@WebServlet(name = "OrderDetailServlet", urlPatterns = {"/OrderDetailServlet"})
public class OrderDetailServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        TaiKhoan user = (TaiKhoan) session.getAttribute("user");

        // 1. Kiểm tra đăng nhập
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            // 2. Lấy mã hóa đơn từ URL
            String maHDStr = request.getParameter("maHD");
            if (maHDStr == null || maHDStr.isEmpty()) {
                response.sendRedirect("LichSuHoaDonServlet");
                return;
            }
            int maHD = Integer.parseInt(maHDStr);

            HoaDonDAO dao = new HoaDonDAO();

            // 3. Lấy thông tin hóa đơn (SỬA TÊN HÀM cho khớp với DAO mới)
            HoaDon hd = dao.getHoaDonByMaHD(maHD);

            // Kiểm tra bảo mật: Nếu hóa đơn không tồn tại hoặc không phải của user này -> Đá về trang lịch sử
            // Role 1 là Admin (giả định), Role 0 là Khách hàng
            if (hd == null || (!hd.getMaKH().equals(user.getMaKH()) && user.getRole() != 1)) { 
                response.sendRedirect("LichSuHoaDonServlet");
                return;
            }

            // 4. Lấy danh sách chi tiết sản phẩm
            List<ChiTietHD> listChiTiet = dao.getChiTietHDByMaHD(maHD);
            
            // 5. Tính lại Tổng tiền cho hóa đơn (Vì hàm getHoaDonByMaHD trong DAO mới chưa tính sum)
            double tongTien = 0;
            for (ChiTietHD ct : listChiTiet) {
                tongTien += ct.getDonGia() * ct.getSoLuong();
            }
            hd.setTongTien(tongTien);

            // 6. Đẩy dữ liệu sang JSP
            request.setAttribute("hd", hd);
            request.setAttribute("listChiTiet", listChiTiet);

            // Kiểm tra xem có yêu cầu tải PDF không (nếu code JSP có nút in)
            String autoDownload = request.getParameter("autoDownload");
            if(autoDownload != null && autoDownload.equals("true")){
                request.setAttribute("autoDownload", true);
            }

            request.getRequestDispatcher("order_detail.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("LichSuHoaDonServlet");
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