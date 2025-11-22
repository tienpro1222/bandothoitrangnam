<%@page import="model.NhanVien"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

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
    <title>Quản lý Đơn Hàng</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
    <style>
        .status-badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 600;
            display: inline-block;
            min-width: 110px;
            text-align: center;
        }
        .status-0 { background-color: #fff3cd; color: #ffc107; border: 1px solid #ffecb5; } /* Mới */
        .status-1 { background-color: #cff4fc; color: #0dcaf0; border: 1px solid #b6effb; } /* Đã TT */
        .status-2 { background-color: #ffe7d9; color: #fd7e14; border: 1px solid #ffd8c2; } /* Giao */
        .status-3 { background-color: #d1e7dd; color: #198754; border: 1px solid #badbcc; } /* Xong */
        .status--1 { background-color: #f8d7da; color: #dc3545; border: 1px solid #f5c6cb; } /* Hủy */
        
        .table-hover tbody tr:hover {
            background-color: #f8f9fa;
            cursor: pointer;
        }
        .order-card {
            transition: all 0.3s ease;
        }
        .btn-action {
            width: 32px; height: 32px;
            display: inline-flex; align-items: center; justify-content: center;
            border-radius: 50%; margin: 0 2px;
        }
    </style>
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title m-0 fw-bold">📦 Danh sách Đơn hàng</h2>
                <p class="text-muted m-0">Quản lý và theo dõi trạng thái đơn hàng</p>
            </div>
            <div class="card bg-primary text-white shadow-sm border-0">
                <div class="card-body py-2 px-4">
                    <div class="fs-4 fw-bold">${listHD.size()}</div>
                    <div class="small text-white-50">Tổng đơn hàng</div>
                </div>
            </div>
        </div>

        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show shadow-sm border-0" role="alert">
                <i class="fas fa-check-circle me-2"></i>${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("message"); session.removeAttribute("messageType"); %>
        </c:if>

        <div class="card shadow border-0 rounded-3 overflow-hidden">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="bg-light text-uppercase text-secondary" style="font-size: 0.8rem; letter-spacing: 0.5px;">
                            <tr>
                                <th class="ps-4 py-3">Mã ĐH</th>
                                <th>Khách hàng / Ngày đặt</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái hiện tại</th>
                                <th>Cập nhật nhanh</th>
                                <th class="text-end pe-4">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listHD}" var="o">
                                <tr>
                                    <td class="ps-4">
                                        <span class="fw-bold text-primary">#${o.maHD}</span>
                                    </td>
                                    <td>
                                        <div class="d-flex flex-column">
                                            <span class="fw-bold text-dark">${o.hoTenNguoiNhan}</span>
                                            <small class="text-muted">
                                                <i class="far fa-clock me-1"></i><fmt:formatDate value="${o.ngayDatHang}" pattern="dd/MM/yyyy HH:mm"/>
                                            </small>
                                        </div>
                                    </td>
                                    <td>
                                        <span class="fw-bold text-danger fs-6">
                                            <fmt:formatNumber value="${o.tongTien}" type="number"/> ₫
                                        </span>
                                        <div class="small text-muted" style="font-size: 0.75rem;">${o.cachThanhToan}</div>
                                    </td>
                                    <td>
                                        <span class="status-badge status-${o.maTrangThai}">
                                            <c:choose>
                                                <c:when test="${o.maTrangThai == 0}">Mới đặt</c:when>
                                                <c:when test="${o.maTrangThai == 1}">Đã thanh toán</c:when>
                                                <c:when test="${o.maTrangThai == 2}">Đang giao</c:when>
                                                <c:when test="${o.maTrangThai == 3}">Hoàn thành</c:when>
                                                <c:when test="${o.maTrangThai == -1}">Đã hủy</c:when>
                                                <c:otherwise>Khác</c:otherwise>
                                            </c:choose>
                                        </span>
                                    </td>
                                    <td>
                                        <form action="QuanLyDonHangServlet" method="POST" class="d-flex">
                                            <input type="hidden" name="action" value="update_status">
                                            <input type="hidden" name="maHD" value="${o.maHD}">
                                            <select name="trangThai" class="form-select form-select-sm border-0 bg-light shadow-none" 
                                                    style="width: 130px; cursor: pointer;"
                                                    onchange="if(confirm('Cập nhật trạng thái đơn #${o.maHD}?')) this.form.submit();">
                                                <c:forEach items="${listTrangThai}" var="tt">
                                                    <option value="${tt.maTrangThai}" ${o.maTrangThai == tt.maTrangThai ? 'selected' : ''}>
                                                        ${tt.tenTrangThai}
                                                    </option>
                                                </c:forEach>
                                            </select>
                                        </form>
                                    </td>
                                    <td class="text-end pe-4">
                                        <a href="QuanLyDonHangServlet?action=view_detail&id=${o.maHD}" 
                                           class="btn btn-light btn-action text-primary shadow-sm" title="Xem & Sửa">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                            
                            <c:if test="${empty listHD}">
                                <tr>
                                    <td colspan="6" class="text-center py-5 text-muted">
                                        <img src="https://cdn-icons-png.flaticon.com/512/4076/4076432.png" width="64" class="mb-3 opacity-50">
                                        <p class="m-0">Chưa có đơn hàng nào trong hệ thống.</p>
                                    </td>
                                </tr>
                            </c:if>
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