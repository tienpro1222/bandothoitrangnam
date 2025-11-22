package Controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.DBConnect;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet(name = "HuyDonHangServlet", urlPatterns = {"/HuyDonHangServlet"})
public class HuyDonHangServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maHD = request.getParameter("maHD");
        
        if (maHD != null && !maHD.isEmpty()) {
            try {
                Connection con = new DBConnect().getConnection();
                // Chỉ cho phép hủy đơn nếu trạng thái là 0 (Mới đặt hàng)
                // Cập nhật trạng thái về -1 (Đã hủy)
                String sql = "UPDATE hoadon SET MaTrangThai = -1 WHERE MaHD = ? AND MaTrangThai = 0";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, maHD);
                
                int rows = ps.executeUpdate();
                ps.close();
                con.close();
                
                if (rows > 0) {
                    request.getSession().setAttribute("successMsg", "Đã hủy đơn hàng thành công!");
                } else {
                    request.getSession().setAttribute("errorMsg", "Không thể hủy đơn hàng này (có thể đơn đã được xử lý hoặc đã hủy).");
                }
            } catch (Exception e) {
                e.printStackTrace();
                request.getSession().setAttribute("errorMsg", "Lỗi hệ thống: " + e.getMessage());
            }
        }
        // Quay lại trang chi tiết
        response.sendRedirect("OrderDetailServlet?maHD=" + maHD);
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