<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<nav class="sidebar">
    <div class="sidebar-brand">
        <i class="fas fa-rocket"></i> <span>FASHION MEN</span>
    </div>
    
    <ul class="sidebar-menu">
        <li class="menu-header">Quản lý chính</li>
        
        <li>
            <a href="${pageContext.request.contextPath}/ThongKeDoanhThuServlet" class="${activeTab == 'dashboard' ? 'active' : ''}">
                <i class="fas fa-th-large"></i> <span>Dashboard</span>
            </a>
        </li>
        
        <li>
            <a href="${pageContext.request.contextPath}/QuanLySanPhamServlet" class="${activeTab == 'products' ? 'active' : ''}">
                <i class="fas fa-box-open"></i> <span>Sản phẩm</span>
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/QuanLyDonHangServlet" class="${activeTab == 'orders' ? 'active' : ''}">
                <i class="fas fa-shopping-cart"></i> <span>Đơn hàng</span>
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/QuanLyKhoServlet" class="${activeTab == 'stock' ? 'active' : ''}">
                <i class="fas fa-warehouse"></i> <span>Kho hàng</span>
            </a>
        </li>

        <li class="menu-header">Người dùng</li>

        <li>
            <a href="${pageContext.request.contextPath}/QuanLyKhachHangServlet" class="${activeTab == 'users' ? 'active' : ''}">
                <i class="fas fa-users"></i> <span>Khách hàng</span>
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/QuanLyLienHeServlet" class="${activeTab == 'feedback' ? 'active' : ''}">
                <i class="fas fa-comments"></i> <span>Phản hồi & CSKH</span>
            </a>
        </li>

        <%-- SỬA: Cho phép Role 1 HOẶC Role 2 đều thấy menu Nhân viên --%>
        <c:if test="${sessionScope.user.role == 1 || sessionScope.user.role == 2}">
            <li>
                <a href="${pageContext.request.contextPath}/QuanLyNhanVienServlet" class="${activeTab == 'staff' ? 'active' : ''}">
                    <i class="fas fa-user-shield"></i> <span>Nhân viên</span>
                </a>
            </li>
        </c:if>

        <li class="mt-5 px-3">
            <a href="${pageContext.request.contextPath}/DangXuatServlet" class="btn btn-danger w-100 text-white justify-content-center shadow-sm">
                <i class="fas fa-sign-out-alt me-2"></i> Đăng xuất
            </a>
        </li>
    </ul>
</nav>