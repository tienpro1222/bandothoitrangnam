package Controller;

import DAO.SanPhamDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.SanPham;
import model.SanPhamSize;

@WebServlet(name = "GetQuickViewServlet", urlPatterns = {"/GetQuickViewServlet"})
public class GetQuickViewServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            int maSP = Integer.parseInt(request.getParameter("maSP"));
            SanPhamDAO dao = new SanPhamDAO();
            
            // Lấy thông tin SP và List Size
            SanPham sp = dao.getSanPhamByMaSP(maSP);
            List<SanPhamSize> listSize = dao.getChiTietSPByMaSP(maSP);
            
            // Tạo chuỗi JSON thủ công (Do không dùng thư viện Gson/Jackson)
            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"maSP\":").append(sp.getMaSP()).append(",");
            json.append("\"tenSP\":\"").append(sp.getTenSP().replace("\"", "\\\"")).append("\",");
            json.append("\"giaCoBan\":").append(sp.getGiaCoBan()).append(",");
            json.append("\"hinhAnh\":\"").append(sp.getHinhAnh() != null ? sp.getHinhAnh() : "product-1.jpg").append("\",");
            
            json.append("\"sizes\":[");
            for (int i = 0; i < listSize.size(); i++) {
                SanPhamSize s = listSize.get(i);
                json.append("{");
                json.append("\"maCTSP\":").append(s.getMaCTSP()).append(",");
                json.append("\"tenKichCo\":\"").append(s.getTenKichCo()).append("\",");
                json.append("\"soLuongTon\":").append(s.getSoLuongTon()).append(",");
                json.append("\"giaBan\":").append(s.getGiaBan());
                json.append("}");
                if (i < listSize.size() - 1) json.append(",");
            }
            json.append("]");
            json.append("}");
            
            out.print(json.toString());
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    @Override protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
    @Override protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException { processRequest(request, response); }
}