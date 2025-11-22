package Controller;

import DAO.SanPhamDAO;
import model.DanhMuc;
import model.SanPham;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "QuanLySanPhamServlet", urlPatterns = {"/QuanLySanPhamServlet"})
public class QuanLySanPhamServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        SanPhamDAO dao = new SanPhamDAO();

        try {
            if ("add".equals(action)) {
                String tenSP = request.getParameter("tenSP");
                int maDM = Integer.parseInt(request.getParameter("maDM"));
                double giaCoBan = Double.parseDouble(request.getParameter("giaCoBan"));
                String hinhAnh = request.getParameter("hinhAnh");
                String maNCC = request.getParameter("maNCC");
                String moTa = request.getParameter("moTa");
                String moTaDonVi = request.getParameter("moTaDonVi");

                SanPham sp = new SanPham();
                sp.setTenSP(tenSP);
                sp.setMaDM(maDM);
                sp.setGiaCoBan(giaCoBan);
                sp.setHinhAnh(hinhAnh);
                sp.setMaNCC(maNCC);
                sp.setMoTa(moTa);
                sp.setMoTaDonVi(moTaDonVi != null ? moTaDonVi : "");
                
                dao.addSanPham(sp);
                request.getSession().setAttribute("message", "Thêm sản phẩm thành công!");

            } else if ("update".equals(action)) {
                int maSP = Integer.parseInt(request.getParameter("maSP"));
                String tenSP = request.getParameter("tenSP");
                int maDM = Integer.parseInt(request.getParameter("maDM"));
                double giaCoBan = Double.parseDouble(request.getParameter("giaCoBan"));
                String hinhAnhMoi = request.getParameter("hinhAnh"); 
                String maNCC = request.getParameter("maNCC");
                String moTa = request.getParameter("moTa");
                String moTaDonVi = request.getParameter("moTaDonVi");

                SanPham sp = new SanPham();
                sp.setMaSP(maSP);
                sp.setTenSP(tenSP);
                sp.setMaDM(maDM);
                sp.setGiaCoBan(giaCoBan);
                sp.setMaNCC(maNCC);
                sp.setMoTa(moTa);
                sp.setMoTaDonVi(moTaDonVi != null ? moTaDonVi : "");

                if (hinhAnhMoi != null && !hinhAnhMoi.trim().isEmpty()) {
                    sp.setHinhAnh(hinhAnhMoi);
                } else {
                    List<model.HinhAnhSanPham> images = dao.getListHinhAnhByMaSP(maSP);
                    if(images != null && !images.isEmpty()){
                         sp.setHinhAnh(images.get(0).getUrlHinhAnh());
                    }
                }

                dao.updateSanPham(sp);
                request.getSession().setAttribute("message", "Cập nhật thành công!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi: " + e.getMessage());
        }
        
        response.sendRedirect("QuanLySanPhamServlet");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        String id_raw = request.getParameter("id");
        SanPhamDAO dao = new SanPhamDAO();

        try {
            if ("delete".equals(action) && id_raw != null) {
                int maSP = Integer.parseInt(id_raw);
                dao.deleteSanPham(maSP);
                response.sendRedirect("QuanLySanPhamServlet");
                
            } else if ("edit".equals(action) && id_raw != null) {
                int maSP = Integer.parseInt(id_raw);
                SanPham sp = dao.getSanPhamByMaSP(maSP); 
                
                List<model.HinhAnhSanPham> images = dao.getListHinhAnhByMaSP(maSP);
                if(images != null && !images.isEmpty()){
                     sp.setHinhAnh(images.get(0).getUrlHinhAnh());
                }
                
                List<DanhMuc> listDM = dao.getAllDanhMuc();
                
                // SỬA LỖI Ở ĐÂY: Đổi tên attribute từ "sanPhamToEdit" thành "sanPham" để khớp với JSP
                request.setAttribute("sanPham", sp);
                request.setAttribute("listDM", listDM);
                
                request.getRequestDispatcher("admin/edit_product.jsp").forward(request, response);
                
            } else {
                loadProductPage(request, response, dao);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/admin.jsp");
        }
    }

    private void loadProductPage(HttpServletRequest request, HttpServletResponse response, SanPhamDAO dao)
            throws ServletException, IOException {
        List<SanPham> listSP = dao.getAllSanPhamSortedByDate();
        List<DanhMuc> listDM = dao.getAllDanhMuc();
        
        request.setAttribute("listSP", listSP);
        request.setAttribute("listDM", listDM);
        request.setAttribute("activeTab", "products"); 
        
        request.getRequestDispatcher("admin/admin_products.jsp").forward(request, response);
    }
}