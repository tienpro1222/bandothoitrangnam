<%@page import="model.NhanVien, model.TaiKhoan"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    // Lấy đối tượng user từ request (được set ở Servlet)
    TaiKhoan userToEdit = (TaiKhoan) request.getAttribute("user");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Sửa thông tin khách hàng</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="row justify-content-center">
            <div class="col-md-8 col-lg-6">
                <div class="d-flex align-items-center mb-4">
                    <a href="QuanLyKhachHangServlet" class="btn btn-light rounded-circle me-3 shadow-sm" style="width: 40px; height: 40px; display: flex; align-items: center; justify-content: center;">
                        <i class="fas fa-arrow-left"></i>
                    </a>
                    <h2 class="page-title m-0">Chỉnh sửa khách hàng</h2>
                </div>

                <div class="card shadow-sm border-0">
                    <div class="card-body p-4">
                        <form action="QuanLyKhachHangServlet" method="POST">
                            <input type="hidden" name="action" value="update">

                            <div class="mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Mã Khách Hàng</label>
                                <input type="text" name="maKH" class="form-control bg-light" value="${user.maKH}" readonly>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Họ và tên</label>
                                <input type="text" name="hoTen" class="form-control fw-bold" value="${user.hoTen}" required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Email</label>
                                <input type="email" name="email" class="form-control bg-light" value="${user.email}" readonly>
                            </div>

                            <div class="mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Số điện thoại</label>
                                <input type="text" name="dienThoai" class="form-control" value="${user.dienThoai}">
                            </div>

                            <div class="mb-4">
                                <label class="form-label text-muted small fw-bold text-uppercase">Địa chỉ</label>
                                <textarea name="diaChi" class="form-control" rows="3">${user.diaChi}</textarea>
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary fw-bold py-2">
                                    <i class="fas fa-save me-2"></i>Lưu thay đổi
                                </button>
                                <a href="QuanLyKhachHangServlet" class="btn btn-light text-muted">Hủy bỏ</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>