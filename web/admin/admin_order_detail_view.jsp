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
    <title>Chi tiết đơn hàng #${orderDetail.maHD}</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
    <style>
        .form-control-plaintext:focus {
            background-color: #fff;
            border-color: #86b7fe;
            outline: 0;
            box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.25);
        }
        .product-img {
            width: 60px; height: 60px; object-fit: cover; border-radius: 8px; border: 1px solid #eee;
        }
    </style>
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex align-items-center mb-4">
            <a href="QuanLyDonHangServlet" class="btn btn-white border shadow-sm rounded-circle me-3" style="width: 45px; height: 45px; display: flex; align-items: center; justify-content: center;">
                <i class="fas fa-arrow-left text-secondary"></i>
            </a>
            <div>
                <div class="d-flex align-items-center gap-3">
                    <h2 class="page-title m-0">Đơn hàng #${orderDetail.maHD}</h2>
                    <span class="badge bg-${orderDetail.maTrangThai == 3 ? 'success' : (orderDetail.maTrangThai == -1 ? 'danger' : 'warning')} rounded-pill px-3">
                        ${orderDetail.tenTrangThai}
                    </span>
                </div>
                <span class="text-muted small">
                    Ngày đặt: <fmt:formatDate value="${orderDetail.ngayDatHang}" pattern="dd/MM/yyyy HH:mm:ss"/>
                </span>
            </div>
        </div>
        
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show mb-4" role="alert">
                ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% session.removeAttribute("message"); session.removeAttribute("messageType"); %>
        </c:if>

        <div class="row">
            <div class="col-lg-4 mb-4">
                <div class="card shadow-sm border-0 h-100">
                    <div class="card-header bg-white py-3">
                        <h6 class="m-0 fw-bold text-primary"><i class="fas fa-user-edit me-2"></i>Thông tin giao hàng</h6>
                    </div>
                    <div class="card-body">
                        <form action="QuanLyDonHangServlet" method="POST">
                            <input type="hidden" name="action" value="update_info">
                            <input type="hidden" name="maHD" value="${orderDetail.maHD}">
                            
                            <div class="mb-3">
                                <label class="form-label text-muted small text-uppercase fw-bold">Người nhận</label>
                                <input type="text" name="tenNguoiNhan" class="form-control fw-bold" value="${orderDetail.hoTenNguoiNhan}" required>
                            </div>
                            
                            <div class="mb-3">
                                <label class="form-label text-muted small text-uppercase fw-bold">Địa chỉ giao</label>
                                <textarea name="diaChiGiaoHang" class="form-control" rows="3" required>${orderDetail.diaChiGiaoHang}</textarea>
                            </div>
                            
                            <div class="row">
                                <div class="col-6 mb-3">
                                    <label class="form-label text-muted small text-uppercase fw-bold">Thanh toán</label>
                                    <select name="cachThanhToan" class="form-select">
                                        <option value="Tiền mặt" ${orderDetail.cachThanhToan == 'Tiền mặt' ? 'selected' : ''}>Tiền mặt</option>
                                        <option value="Chuyển khoản" ${orderDetail.cachThanhToan == 'Chuyển khoản' ? 'selected' : ''}>Chuyển khoản</option>
                                    </select>
                                </div>
                                <div class="col-6 mb-3">
                                    <label class="form-label text-muted small text-uppercase fw-bold">Vận chuyển</label>
                                    <select name="cachVanChuyen" class="form-select">
                                        <option value="Chuyển phát nhanh" ${orderDetail.cachVanChuyen == 'Chuyển phát nhanh' ? 'selected' : ''}>Nhanh</option>
                                        <option value="Tiêu chuẩn" ${orderDetail.cachVanChuyen == 'Tiêu chuẩn' ? 'selected' : ''}>Tiêu chuẩn</option>
                                        <option value="Hỏa tốc" ${orderDetail.cachVanChuyen == 'Hỏa tốc' ? 'selected' : ''}>Hỏa tốc</option>
                                    </select>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label text-muted small text-uppercase fw-bold">Ghi chú khách hàng</label>
                                <textarea name="ghiChu" class="form-control bg-light text-danger" rows="2">${orderDetail.ghiChu}</textarea>
                            </div>

                            <div class="d-grid">
                                <button type="submit" class="btn btn-primary fw-bold py-2">
                                    <i class="fas fa-save me-2"></i>Lưu thay đổi
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>

            <div class="col-lg-8 mb-4">
                <div class="card shadow-sm border-0 h-100">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <h6 class="m-0 fw-bold text-primary"><i class="fas fa-box-open me-2"></i>Sản phẩm đã đặt</h6>
                        <span class="badge bg-light text-dark border">${listChiTiet.size()} món</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="bg-light text-muted small text-uppercase">
                                    <tr>
                                        <th class="ps-4">Sản phẩm</th>
                                        <th class="text-center">Đơn giá</th>
                                        <th class="text-center">Số lượng</th>
                                        <th class="text-end pe-4">Thành tiền</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:set var="grandTotal" value="0"/>
                                    <c:forEach items="${listChiTiet}" var="ct">
                                        <tr>
                                            <td class="ps-4">
                                                <div class="d-flex align-items-center">
                                                    <img src="<c:url value='/img/product/${ct.hinhAnh}'/>" 
                                                         class="product-img me-3"
                                                         onerror="this.src='https://via.placeholder.com/60'">
                                                    <div>
                                                        <div class="fw-bold text-dark">${ct.tenSP}</div>
                                                        <span class="badge bg-secondary bg-opacity-10 text-secondary border">
                                                            Size: ${ct.tenKichCo}
                                                        </span>
                                                    </div>
                                                </div>
                                            </td>
                                            <td class="text-center text-muted">
                                                <fmt:formatNumber value="${ct.donGia}" type="number"/> ₫
                                            </td>
                                            <td class="text-center fw-bold">x${ct.soLuong}</td>
                                            <td class="text-end pe-4 fw-bold text-dark">
                                                <fmt:formatNumber value="${ct.donGia * ct.soLuong}" type="number"/> ₫
                                            </td>
                                        </tr>
                                        <c:set var="grandTotal" value="${grandTotal + (ct.donGia * ct.soLuong)}"/>
                                    </c:forEach>
                                </tbody>
                                <tfoot class="bg-light">
                                    <tr>
                                        <td colspan="3" class="text-end py-3 fw-bold text-uppercase text-muted">Tổng thanh toán:</td>
                                        <td class="text-end pe-4 py-3">
                                            <span class="fs-4 fw-bold text-danger">
                                                <fmt:formatNumber value="${grandTotal}" type="number"/> ₫
                                            </span>
                                        </td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>