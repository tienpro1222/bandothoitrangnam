<%@page import="model.NhanVien"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    // Kiểm tra đăng nhập
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Nhân sự</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title m-0 fw-bold">👔 Quản lý Nhân sự</h2>
                <p class="text-muted m-0">Danh sách quản trị viên và nhân viên cửa hàng</p>
            </div>
            <button type="button" class="btn btn-primary shadow-sm" data-bs-toggle="modal" data-bs-target="#addStaffModal">
                <i class="fas fa-plus me-2"></i>Thêm nhân viên
            </button>
        </div>

        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show shadow-sm" role="alert">
                <i class="fas fa-info-circle me-2"></i>${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("message"); session.removeAttribute("messageType"); %>
        </c:if>

        <div class="card shadow-sm border-0">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="bg-light text-uppercase text-muted small">
                            <tr>
                                <th class="ps-4">Nhân viên</th>
                                <th>Liên hệ (Email)</th>
                                <th class="text-center">Vai trò</th>
                                <th class="text-center">Mật khẩu</th>
                                <th class="text-end pe-4">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listNV}" var="nv">
                                <tr>
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center">
                                            <div class="avatar-circle me-3" style="width: 40px; height: 40px; font-size: 1rem; background: #e2e8f0; color: #475569;">
                                                ${nv.hoTen.substring(0,1)}
                                            </div>
                                            <div>
                                                <div class="fw-bold text-dark">${nv.hoTen}</div>
                                                <small class="text-muted">Mã: ${nv.maNV}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="text-muted">${nv.email}</td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${nv.role == 1}">
                                                <span class="badge bg-danger"><i class="fas fa-crown me-1"></i>Quản trị viên</span>
                                            </c:when>
                                            <c:when test="${nv.role == 2}">
                                                <span class="badge bg-primary"><i class="fas fa-user-tie me-1"></i>Nhân viên</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary">Khác</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center text-muted">******</td>
                                    <td class="text-end pe-4">
                                        <a href="QuanLyNhanVienServlet?action=delete&id=${nv.maNV}" 
                                           class="btn btn-light btn-sm text-danger shadow-sm" 
                                           onclick="return confirm('Bạn có chắc muốn xóa nhân viên [${nv.hoTen}] không?');" 
                                           title="Xóa">
                                            <i class="fas fa-trash-alt"></i>
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

 <div class="modal fade" id="addStaffModal" tabindex="-1" aria-labelledby="addStaffModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold" id="addStaffModalLabel">Thêm nhân viên mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <form action="QuanLyNhanVienServlet" method="POST">
                        <input type="hidden" name="action" value="add">
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Mã Nhân Viên (*)</label>
                            <input type="text" name="maNV" class="form-control" placeholder="Ví dụ: nv99" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Họ và Tên</label>
                            <input type="text" name="hoTen" class="form-control" placeholder="Nhập họ tên đầy đủ" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Email Đăng Nhập (*)</label>
                            <input type="email" name="email" class="form-control" placeholder="email@shop.com" required>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Mật khẩu</label>
                                <input type="password" name="matKhau" class="form-control" required>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Vai trò</label>
                                <select name="role" class="form-select">
                                    <option value="2">Nhân viên</option>
                                    <option value="1">Quản trị viên (Admin)</option>
                                </select>
                            </div>
                        </div>

                        <div class="d-grid mt-3">
                            <button type="submit" class="btn btn-primary fw-bold py-2">
                                <i class="fas fa-save me-2"></i>Lưu Nhân Viên
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>