<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử đơn hàng | Male-Fashion</title>
    
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/custom.css'/>">

    <style>
        /* CSS Tùy chỉnh cho trang Lịch sử */
        body { background-color: #f8f9fa; }
        .order-history-container { padding: 50px 0; }
        
        .order-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            border: none;
            margin-bottom: 20px;
            overflow: hidden;
            transition: transform 0.2s;
        }
        .order-card:hover { transform: translateY(-3px); box-shadow: 0 8px 25px rgba(0,0,0,0.1); }
        
        .order-header {
            background-color: #fff;
            padding: 15px 20px;
            border-bottom: 1px solid #f1f1f1;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .order-id { font-weight: 700; color: #333; }
        .order-date { color: #888; font-size: 0.9rem; }
        
        .order-body { padding: 20px; }
        .order-info-row { display: flex; margin-bottom: 8px; font-size: 0.95rem; }
        .order-label { width: 100px; color: #666; font-weight: 500; }
        .order-value { color: #333; font-weight: 600; flex: 1; }
        
        .order-total {
            font-size: 1.2rem;
            color: #e53637;
            font-weight: 800;
            text-align: right;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px dashed #eee;
        }
        
        .status-badge {
            padding: 6px 12px;
            border-radius: 30px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            display: inline-block;
        }
        /* Màu sắc trạng thái */
        .badge-new { background-color: #e2e6ea; color: #495057; }
        .badge-paid { background-color: #cff4fc; color: #055160; }
        .badge-shipping { background-color: #fff3cd; color: #664d03; }
        .badge-completed { background-color: #d1e7dd; color: #0f5132; }
        .badge-cancelled { background-color: #f8d7da; color: #842029; }

        .order-actions {
            padding: 15px 20px;
            background-color: #fdfdfd;
            border-top: 1px solid #f1f1f1;
            text-align: right;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }
        
        .btn-custom-sm { padding: 5px 15px; font-size: 0.85rem; border-radius: 4px; font-weight: 600; }
        .empty-state { text-align: center; padding: 50px 0; }
        .empty-state img { width: 150px; margin-bottom: 20px; opacity: 0.5; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <section class="breadcrumb-option py-4 bg-white border-bottom">
        <div class="container">
            <div class="breadcrumb__text">
                <h4 class="mb-1">Lịch sử hóa đơn</h4>
                <div class="breadcrumb__links small">
                    <a href="<c:url value='/TrangChu'/>">Trang chủ</a>
                    <span class="text-muted">Lịch sử mua hàng</span>
                </div>
            </div>
        </div>
    </section>

    <div class="order-history-container">
        <div class="container">
            <div class="row">
                <div class="col-lg-10 offset-lg-1">
                    
                    <c:if test="${empty listHoaDon}">
                        <div class="empty-state">
                            <img src="<c:url value='/img/icon/cart.png'/>" alt="Empty">
                            <h4>Bạn chưa có đơn hàng nào</h4>
                            <p class="text-muted mb-4">Hãy khám phá các sản phẩm thời trang tại cửa hàng của chúng tôi.</p>
                            <a href="<c:url value='/ShopServlet'/>" class="primary-btn">Đến Cửa Hàng Ngay</a>
                        </div>
                    </c:if>

                    <c:if test="${not empty listHoaDon}">
                        <div class="row">
                            <c:forEach items="${listHoaDon}" var="hd">
                                <div class="col-12">
                                    <div class="order-card">
                                        <div class="order-header">
                                            <div>
                                                <span class="order-id">Đơn hàng #${hd.maHD}</span>
                                                <span class="mx-2 text-muted">|</span>
                                                <span class="order-date"><i class="fa fa-calendar me-1"></i> <fmt:formatDate value="${hd.ngayDatHang}" pattern="dd/MM/yyyy"/></span>
                                            </div>
                                            
                                            <div>
                                                <c:choose>
                                                    <c:when test="${hd.maTrangThai == 0}"><span class="status-badge badge-new">Mới đặt hàng</span></c:when>
                                                    <c:when test="${hd.maTrangThai == 1}"><span class="status-badge badge-paid">Đã thanh toán</span></c:when>
                                                    <c:when test="${hd.maTrangThai == 2}"><span class="status-badge badge-shipping">Đang giao hàng</span></c:when>
                                                    <c:when test="${hd.maTrangThai == 3}"><span class="status-badge badge-completed">Hoàn thành</span></c:when>
                                                    <c:when test="${hd.maTrangThai == -1}"><span class="status-badge badge-cancelled">Đã hủy</span></c:when>
                                                    <c:otherwise><span class="status-badge badge-new">Đang xử lý</span></c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>

                                        <div class="order-body">
                                            <div class="row">
                                                <div class="col-md-8">
                                                    <div class="order-info-row">
                                                        <span class="order-label">Người nhận:</span>
                                                        <span class="order-value">${hd.hoTenNguoiNhan}</span>
                                                    </div>
                                                    <div class="order-info-row">
                                                        <span class="order-label">Địa chỉ:</span>
                                                        <span class="order-value">${hd.diaChiGiaoHang}</span>
                                                    </div>
                                                    <div class="order-info-row">
                                                        <span class="order-label">Ghi chú:</span>
                                                        <span class="order-value text-muted font-italic">${empty hd.ghiChu ? 'Không có' : hd.ghiChu}</span>
                                                    </div>
                                                </div>
                                                <div class="col-md-4 d-flex flex-column justify-content-center">
                                                    <div class="order-total">
                                                        Tổng tiền: <fmt:formatNumber value="${hd.tongTien}" type="number"/> VNĐ
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="order-actions">
                                            <a href="<c:url value='/OrderDetailServlet?maHD=${hd.maHD}'/>" class="btn btn-outline-dark btn-custom-sm">
                                                <i class="fa fa-eye"></i> Xem chi tiết
                                            </a>

                                            <c:if test="${hd.maTrangThai == 1 || hd.maTrangThai == 3}">
                                                <a href="<c:url value='/OrderDetailServlet?maHD=${hd.maHD}&autoDownload=true'/>" 
                                                   target="_blank"
                                                   class="btn btn-outline-primary btn-custom-sm">
                                                    <i class="fa fa-download"></i> Tải HĐ PDF
                                                </a>
                                            </c:if>

                                            <c:if test="${hd.maTrangThai == -1 || hd.maTrangThai == 3}">
                                                <a href="<c:url value='/XoaDonHangServlet?maHD=${hd.maHD}'/>" 
                                                   class="btn btn-outline-danger btn-custom-sm"
                                                   onclick="return confirm('Bạn có chắc muốn xóa lịch sử đơn hàng này không? Dữ liệu sẽ không thể khôi phục.');">
                                                    <i class="fa fa-trash"></i> Xóa
                                                </a>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:if>
                </div>
            </div>
        </div>
    </div>

    <jsp:include page="footer.jsp" />

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script src="<c:url value='/js/main.js'/>"></script>
</body>
</html>