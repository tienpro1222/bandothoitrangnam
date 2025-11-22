<%@page import="model.NhanVien"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Khách Hàng</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title m-0 fw-bold">👥 Danh sách Khách Hàng</h2>
                <p class="text-muted m-0">Quản lý thông tin và tài khoản người dùng</p>
            </div>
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
                                <th class="ps-4">Thông tin cá nhân</th>
                                <th>Liên hệ</th>
                                <th>Địa chỉ</th>
                                <th class="text-center">Trạng thái</th>
                                <th class="text-end pe-4">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listKH}" var="kh">
                                <tr>
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center">
                                            <div class="avatar-circle me-3" style="width: 40px; height: 40px; font-size: 1rem;">
                                                ${kh.hoTen.substring(0,1)}
                                            </div>
                                            <div>
                                                <div class="fw-bold text-dark">${kh.hoTen}</div>
                                                <small class="text-muted">ID: ${kh.maKH}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="d-flex flex-column">
                                            <small class="text-dark mb-1"><i class="fas fa-envelope me-2 text-muted"></i>${kh.email}</small>
                                            <small class="text-muted"><i class="fas fa-phone me-2"></i>${kh.dienThoai != null ? kh.dienThoai : '---'}</small>
                                        </div>
                                    </td>
                                    <td>
                                        <span class="text-truncate d-inline-block" style="max-width: 200px;">
                                            ${kh.diaChi != null ? kh.diaChi : '<span class="text-muted fst-italic">Chưa cập nhật</span>'}
                                        </span>
                                    </td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${kh.hieuLuc}">
                                                <span class="badge bg-success">Hoạt động</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger">Đã khóa</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-end pe-4">
                                        <a href="QuanLyKhachHangServlet?action=edit&id=${kh.maKH}" 
                                           class="btn btn-light btn-sm text-primary me-1 shadow-sm" title="Sửa">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        
                                        <c:choose>
                                            <c:when test="${kh.hieuLuc}">
                                                <a href="QuanLyKhachHangServlet?action=lock&id=${kh.maKH}" 
                                                   class="btn btn-light btn-sm text-danger shadow-sm" 
                                                   onclick="return confirm('Bạn có chắc muốn KHÓA tài khoản này?');" title="Khóa">
                                                    <i class="fas fa-lock"></i>
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="QuanLyKhachHangServlet?action=unlock&id=${kh.maKH}" 
                                                   class="btn btn-light btn-sm text-success shadow-sm" 
                                                   onclick="return confirm('Mở khóa tài khoản này?');" title="Mở khóa">
                                                    <i class="fas fa-unlock"></i>
                                                </a>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>