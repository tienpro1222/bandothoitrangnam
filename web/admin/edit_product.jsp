<%@page import="model.NhanVien"%>
<%@page import="model.DanhMuc"%>
<%@page import="model.SanPham"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    Object userObj = session.getAttribute("user");
    Integer role = (Integer) session.getAttribute("role");
    if (userObj == null || role == null || role != 2 || !(userObj instanceof NhanVien)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    // Lấy sản phẩm cần sửa từ attribute
    SanPham sp = (SanPham) request.getAttribute("sanPham");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Sửa sản phẩm #${sanPham.maSP}</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="row justify-content-center">
            <div class="col-lg-8">
                <div class="d-flex align-items-center mb-4">
                    <a href="${pageContext.request.contextPath}/QuanLySanPhamServlet" class="btn btn-light rounded-circle me-3 shadow-sm" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;">
                        <i class="fas fa-arrow-left"></i>
                    </a>
                    <h2 class="page-title m-0">Chỉnh sửa sản phẩm</h2>
                </div>

                <div class="card shadow-lg border-0">
                    <div class="card-body p-5">
                        <form action="${pageContext.request.contextPath}/QuanLySanPhamServlet" method="POST">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="maSP" value="${sanPham.maSP}">

                            <div class="row">
                                <div class="col-md-8">
                                    <div class="mb-4">
                                        <label class="form-label fw-bold text-uppercase small text-muted">Tên sản phẩm</label>
                                        <input type="text" name="tenSP" class="form-control form-control-lg fw-bold" value="${sanPham.tenSP}" required>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="mb-4">
                                        <label class="form-label fw-bold text-uppercase small text-muted">Mã SP</label>
                                        <input type="text" class="form-control form-control-lg bg-light" value="#${sanPham.maSP}" readonly>
                                    </div>
                                </div>
                            </div>

                            <div class="row">
                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-bold text-uppercase small text-muted">Danh mục</label>
                                    <select name="maDM" class="form-select form-control">
                                        <c:forEach items="${listDM}" var="dm">
                                            <option value="${dm.maDM}" ${sanPham.maDM == dm.maDM ? 'selected' : ''}>${dm.tenDM}</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div class="col-md-6 mb-4">
                                    <label class="form-label fw-bold text-uppercase small text-muted">Nhà cung cấp</label>
                                    <input type="text" name="maNCC" class="form-control" value="${sanPham.maNCC}" required>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-bold text-uppercase small text-muted">Giá bán (VNĐ)</label>
                                <div class="input-group">
                                    <input type="number" name="giaCoBan" class="form-control fw-bold text-primary" value="${Math.round(sanPham.giaCoBan)}" required>
                                    <span class="input-group-text fw-bold">₫</span>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-bold text-uppercase small text-muted">Hình ảnh (Tên file)</label>
                                <div class="d-flex">
                                    <input type="text" name="hinhAnh" id="imgInput" class="form-control me-3" value="${sanPham.hinhAnh}" required>
                                    <img id="imgPreview" src="<c:url value='/img/product/${sanPham.hinhAnh}'/>" style="width: 60px; height: 60px; border-radius: 8px; object-fit: cover; border: 1px solid #eee;">
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-bold text-uppercase small text-muted">Mô tả chi tiết</label>
                                <textarea name="moTa" class="form-control" rows="6">${sanPham.moTa}</textarea>
                            </div>

                            <div class="d-flex justify-content-end gap-3 mt-5">
                                <a href="${pageContext.request.contextPath}/QuanLySanPhamServlet" class="btn btn-light px-4 py-2 fw-bold">Hủy bỏ</a>
                                <button type="submit" class="btn btn-primary px-5 py-2 fw-bold shadow">
                                    <i class="fas fa-save me-2"></i>Lưu thay đổi
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script>
        $('#imgInput').on('input', function(){
            var url = "${pageContext.request.contextPath}/img/product/" + $(this).val();
            $('#imgPreview').attr('src', url);
        });
    </script>
</body>
</html>