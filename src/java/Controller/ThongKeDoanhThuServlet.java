package Controller;

import DAO.HoaDonDAO;
import DAO.SanPhamDAO;
import DAO.TaiKhoanDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.ThongKeDoanhThu;
import model.ThongKeSanPham;

@WebServlet(name = "ThongKeDoanhThuServlet", urlPatterns = {"/ThongKeDoanhThuServlet"})
public class ThongKeDoanhThuServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // ĐÃ XÓA CHECK QUYỀN

        // 2. Gọi các DAO để lấy dữ liệu thống kê
        HoaDonDAO hdDAO = new HoaDonDAO();
        TaiKhoanDAO tkDAO = new TaiKhoanDAO();
        SanPhamDAO spDAO = new SanPhamDAO();

        // a. Số liệu tổng quan
        double tongDoanhThu = hdDAO.getTongDoanhThu();
        int tongSoDonHang = hdDAO.getTongSoDonHang();
        int tongSoKhachHang = tkDAO.getTongSoKhachHang();

        // b. Biểu đồ doanh thu
        List<ThongKeDoanhThu> dataDoanhThu = hdDAO.getThongKeDoanhThu7NgayQua();
        List<ThongKeDoanhThu> dataDoanhThuThang = hdDAO.getThongKeDoanhThuTheoThang(); // Mới
        List<ThongKeDoanhThu> dataDoanhThuQuy = hdDAO.getThongKeDoanhThuTheoQuy();     // Mới

        // c. Top sản phẩm bán chạy
        List<ThongKeSanPham> topSanPham = spDAO.getThongKeTopSanPham(5); 

        // 3. Đẩy dữ liệu sang JSP
        request.setAttribute("tongDoanhThu", tongDoanhThu);
        request.setAttribute("tongSoDonHang", tongSoDonHang);
        request.setAttribute("tongSoKhachHang", tongSoKhachHang);
        request.setAttribute("dataDoanhThu", dataDoanhThu);
        request.setAttribute("topSanPham", topSanPham);
        request.setAttribute("dataDoanhThuThang", dataDoanhThuThang); // Mới
        request.setAttribute("dataDoanhThuQuy", dataDoanhThuQuy);
        List<ThongKeDoanhThu> dataTrangThai = hdDAO.getTyLeTrangThaiDonHang();
        request.setAttribute("dataTrangThai", dataTrangThai);
        
        request.setAttribute("activeTab", "dashboard");

        request.getRequestDispatcher("admin/admin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}