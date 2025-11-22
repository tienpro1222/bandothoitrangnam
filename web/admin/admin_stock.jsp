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
    <title>Quản lý Kho hàng</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title m-0 fw-bold">📦 Quản lý Kho hàng</h2>
                <p class="text-muted m-0">Kiểm soát số lượng tồn kho của từng biến thể sản phẩm</p>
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
                                <th class="ps-4">Sản phẩm</th>
                                <th class="text-center">Phân loại</th>
                                <th class="text-center">Tồn kho hiện tại</th>
                                <th class="text-center">Cập nhật</th>
                                <th class="text-center">Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listStock}" var="s">
                                <tr>
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center">
                                            <img src="<c:url value='/img/product/${s.hinhAnh}'/>" 
                                                 style="width: 45px; height: 45px; border-radius: 6px; object-fit: cover; border: 1px solid #eee;" 
                                                 class="me-3"
                                                 onerror="this.src='https://via.placeholder.com/45'">
                                            <div>
                                                <div class="fw-bold text-dark">${s.tenSP}</div>
                                                <small class="text-muted">Mã CTSP: ${s.maCTSP}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="text-center">
                                        <span class="badge bg-light text-dark border border-secondary">
                                            Size: ${s.tenKichCo}
                                        </span>
                                    </td>
                                    <td class="text-center fw-bold fs-5 ${s.soLuongTon < 10 ? 'text-danger' : 'text-success'}">
                                        ${s.soLuongTon}
                                    </td>
                                    <td class="text-center" style="width: 200px;">
                                        <form action="QuanLyKhoServlet" method="POST" class="d-flex justify-content-center">
                                            <input type="hidden" name="maCTSP" value="${s.maCTSP}">
                                            <input type="hidden" name="page" value="${currentPage}">
                                            
                                            <div class="input-group input-group-sm">
                                                <input type="number" name="soLuongMoi" value="${s.soLuongTon}" 
                                                       class="form-control text-center fw-bold" min="0" style="max-width: 80px;">
                                                <button type="submit" class="btn btn-primary" title="Lưu lại">
                                                    <i class="fas fa-save"></i>
                                                </button>
                                            </div>
                                        </form>
                                    </td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${s.soLuongTon == 0}">
                                                <span class="badge bg-danger">Hết hàng</span>
                                            </c:when>
                                            <c:when test="${s.soLuongTon < 10}">
                                                <span class="badge bg-warning text-dark">Sắp hết</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-success">Sẵn sàng</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
            
            <div class="card-footer bg-white d-flex justify-content-end py-3">
                <nav>
                    <ul class="pagination mb-0">
                        <c:if test="${currentPage > 1}">
                            <li class="page-item">
                                <a class="page-link border-0 text-secondary" href="QuanLyKhoServlet?page=${currentPage - 1}">
                                    <i class="fas fa-chevron-left"></i>
                                </a>
                            </li>
                        </c:if>
                        
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${currentPage == i ? 'active' : ''}">
                                <a class="page-link border-0 rounded-circle mx-1 ${currentPage == i ? 'bg-primary text-white shadow-sm' : 'text-secondary'}" 
                                   href="QuanLyKhoServlet?page=${i}">${i}</a>
                            </li>
                        </c:forEach>
                        
                        <c:if test="${currentPage < totalPages}">
                            <li class="page-item">
                                <a class="page-link border-0 text-secondary" href="QuanLyKhoServlet?page=${currentPage + 1}">
                                    <i class="fas fa-chevron-right"></i>
                                </a>
                            </li>
                        </c:if>
                    </ul>
                </nav>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>