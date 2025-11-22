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

@WebServlet(name = "XoaDonHangServlet", urlPatterns = {"/XoaDonHangServlet"})
public class XoaDonHangServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maHD = request.getParameter("maHD");
        String from = request.getParameter("from"); // Để biết quay lại trang nào (detail hay history)
        
        if (maHD != null && !maHD.isEmpty()) {
            Connection con = null;
            PreparedStatement ps = null;
            try {
                con = new DBConnect().getConnection();
                
                // Bước 1: Xóa chi tiết hóa đơn trước (để tránh lỗi khóa ngoại)
                String sqlDeleteDetail = "DELETE FROM chitiethd WHERE MaHD = ?";
                ps = con.prepareStatement(sqlDeleteDetail);
                ps.setString(1, maHD);
                ps.executeUpdate();
                ps.close();

                // Bước 2: Xóa hóa đơn
                // Chỉ xóa các đơn đã Hủy (-1) hoặc Hoàn thành (3) để an toàn
                String sqlDeleteOrder = "DELETE FROM hoadon WHERE MaHD = ? AND MaTrangThai IN (-1, 3)";
                ps = con.prepareStatement(sqlDeleteOrder);
                ps.setString(1, maHD);
                
                int rows = ps.executeUpdate();
                
                if (rows > 0) {
                    request.getSession().setAttribute("successMsg", "Đã xóa vĩnh viễn đơn hàng khỏi lịch sử!");
                } else {
                    request.getSession().setAttribute("errorMsg", "Không thể xóa đơn hàng (Đơn hàng đang xử lý hoặc không tồn tại).");
                }
            } catch (Exception e) {
                e.printStackTrace();
                request.getSession().setAttribute("errorMsg", "Lỗi khi xóa đơn hàng: " + e.getMessage());
            } finally {
                try { if(ps != null) ps.close(); if(con != null) con.close(); } catch(Exception ex){}
            }
        }

        // Điều hướng sau khi xóa
        // Nếu xóa từ trang chi tiết -> bắt buộc về trang lịch sử (vì trang chi tiết không còn tồn tại)
        // Nếu xóa từ trang lịch sử -> reload trang lịch sử
        response.sendRedirect("LichSuHoaDonServlet");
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