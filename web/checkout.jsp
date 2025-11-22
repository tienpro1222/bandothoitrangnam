<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh Toán | Male-Fashion</title>
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    <style>
        body { background-color: #f5f5f5; }
        .checkout-container { margin: 50px 0; }
        .card-custom { border: none; border-radius: 10px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); background: #fff; }
        .card-header-custom { background: #111; color: #fff; padding: 15px 25px; font-weight: 700; text-transform: uppercase; }
        .form-label { font-weight: 600; color: #555; }
        .payment-option { border: 1px solid #eee; padding: 15px; border-radius: 8px; margin-bottom: 15px; cursor: pointer; }
        .payment-option.active { border-color: #e53637; background: #fff5f5; }
        .btn-checkout { background: #e53637; color: #fff; padding: 15px; width: 100%; font-weight: 700; text-transform: uppercase; border: none; border-radius: 50px; }
        .btn-checkout:hover { background: #c92a2b; }
        #bank-info { display: none; background: #e9ecef; padding: 15px; border-radius: 5px; margin-top: 10px; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="container checkout-container">
        <form action="PlaceOrderServlet" method="POST">
            <div class="row g-5">
                <div class="col-lg-7">
                    <div class="card-custom mb-4">
                        <div class="card-header-custom"><i class="fa fa-id-card me-2"></i> Thông tin giao hàng</div>
                        <div class="card-body p-4">
                            <div class="mb-3">
                                <label class="form-label">Họ tên người nhận *</label>
                                <input type="text" class="form-control" name="hoTenNguoiNhan" value="${sessionScope.user.hoTen}" required>
                            </div>
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label class="form-label">Số điện thoại *</label>
                                    <input type="text" class="form-control" name="sdtNguoiNhan" value="${sessionScope.user.dienThoai}" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label class="form-label">Email</label>
                                    <input type="email" class="form-control" name="emailNguoiNhan" value="${sessionScope.user.email}">
                                </div>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Địa chỉ *</label>
                                <input type="text" class="form-control" name="diaChiGiaoHang" value="${sessionScope.user.diaChi}" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Ghi chú</label>
                                <textarea class="form-control" name="ghiChu" rows="3"></textarea>
                            </div>
                        </div>
                    </div>

                    <div class="card-custom">
                        <div class="card-header-custom"><i class="fa fa-credit-card me-2"></i> Thanh toán & Vận chuyển</div>
                        <div class="card-body p-4">
                            <div class="mb-4">
                                <label class="form-label">Vận chuyển</label>
                                <div class="payment-option active">
                                    <input class="form-check-input me-2" type="radio" name="cachVanChuyen" value="Chuyển phát nhanh" checked>
                                    <span class="fw-bold">Chuyển phát nhanh (Miễn phí)</span>
                                </div>
                            </div>
                            <div class="mb-2">
                                <label class="form-label">Thanh toán</label>
                                
                                <div class="payment-option active">
                                    <input class="form-check-input me-2" type="radio" name="cachThanhToan" value="Tiền mặt" checked>
                                    <span class="fw-bold">Tiền mặt (COD)</span>
                                </div>
                                
                                <div class="payment-option">
                                    <input class="form-check-input me-2" type="radio" name="cachThanhToan" value="Chuyển khoản">
                                    <span class="fw-bold">Chuyển khoản ngân hàng</span>
                                    <div id="bank-info">
                                        <p class="mb-1"><strong>VCB:</strong> 1031789233 - NGUYEN THE PHUONG</p>
                                        <p class="mb-0 small text-danger">Nội dung: [SĐT] - Thanh toan</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-5">
                    <div class="card-custom p-4 sticky-top" style="top: 100px;">
                        <h4 class="mb-4 fw-bold border-bottom pb-2">Đơn hàng của bạn</h4>
                        <c:forEach items="${listGioHang}" var="item">
                            <div class="d-flex justify-content-between align-items-center mb-3 pb-3 border-bottom border-light">
                                <div>
                                    <div class="fw-bold text-dark">${item.tenSP}</div>
                                    <small class="text-muted">Size: ${item.tenKichCo} | SL: ${item.soLuong}</small>
                                </div>
                                <div class="fw-bold"><fmt:formatNumber value="${item.giaBan * item.soLuong}" type="number"/> đ</div>
                            </div>
                        </c:forEach>
                        <div class="d-flex justify-content-between mt-3 pt-2">
                            <span class="h5 fw-bold">Tổng cộng:</span>
                            <span class="h5 fw-bold text-danger"><fmt:formatNumber value="${tongTien}" type="number"/> đ</span>
                        </div>
                        <button type="submit" class="btn-checkout mt-4">ĐẶT HÀNG NGAY</button>
                    </div>
                </div>
            </div>
        </form>
    </div>

    <jsp:include page="footer.jsp" />
    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.bundle.min.js'/>"></script>
    <script>
        $(document).ready(function(){
            $('input[name="cachThanhToan"]').on('change', function(){
                $('.payment-option').removeClass('active');
                $(this).closest('.payment-option').addClass('active');
                if($(this).val() === 'Chuyển khoản') $('#bank-info').slideDown(); else $('#bank-info').slideUp();
            });
        });
    </script>
</body>
</html>