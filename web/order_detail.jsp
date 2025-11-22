<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Chi tiết đơn hàng #${hd.maHD}</title>

        <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
        <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>">
        <link rel="stylesheet" href="<c:url value='/css/style.css'/>">

        <style>
            body { background-color: #f5f7fa; font-family: "Nunito Sans", sans-serif; color: #333; }
            /* --- TRACKING PROGRESS BAR --- */
            .track-container { margin-bottom: 30px; }
            .track { position: relative; background-color: #ddd; height: 5px; display: flex; margin-bottom: 60px; margin-top: 40px; border-radius: 10px; }
            .track .step { flex-grow: 1; width: 25%; margin-top: -18px; text-align: center; position: relative; }
            .track .step.active:before { background: #28a745; }
            .track .step::before { height: 15px; position: absolute; content: ""; width: 100%; left: 0; top: 18px; }
            .track .icon { display: inline-block; width: 40px; height: 40px; line-height: 40px; position: relative; border-radius: 100%; background: #ddd; color: #fff; z-index: 2; }
            .track .step.active .icon { background: #28a745; color: #fff; box-shadow: 0 0 0 5px rgba(40, 167, 69, 0.2); }
            .track .text { display: block; margin-top: 10px; font-size: 13px; font-weight: 600; color: #999; }
            .track .step.active .text { color: #000; }
            .progress-bar-custom { position: absolute; height: 5px; background-color: #28a745; top: 0; left: 0; z-index: 1; transition: width 0.5s; }
            /* --- INVOICE CARD DESIGN --- */
            .invoice-wrapper { background: #fff; border-radius: 12px; box-shadow: 0 10px 30px rgba(0,0,0,0.08); overflow: hidden; margin-bottom: 50px; }
            .invoice-top-bar { background: #333; color: #fff; padding: 20px 40px; display: flex; justify-content: space-between; align-items: center; }
            .invoice-body { padding: 40px; }
            .info-box { background: #f9f9f9; border-radius: 8px; padding: 20px; height: 100%; }
            .info-label { font-size: 12px; text-transform: uppercase; color: #888; font-weight: 700; letter-spacing: 0.5px; margin-bottom: 8px; }
            .info-value { font-size: 15px; font-weight: 600; color: #333; margin-bottom: 0; }
            /* Table Styling */
            .table-invoice thead th { border-bottom: 2px solid #eee; color: #888; font-weight: 700; text-transform: uppercase; font-size: 12px; padding-bottom: 15px; }
            .table-invoice tbody td { padding: 20px 10px; border-bottom: 1px solid #f1f1f1; vertical-align: middle; }
            .product-name { font-weight: 700; color: #333; font-size: 15px; }
            .product-size { font-size: 13px; color: #888; display: inline-block; background: #eee; padding: 2px 8px; border-radius: 4px; margin-top: 4px; }
            /* Summary Section */
            .summary-box { margin-left: auto; width: 300px; }
            .summary-row { display: flex; justify-content: space-between; margin-bottom: 10px; font-size: 14px; }
            .summary-row.total { border-top: 2px solid #eee; padding-top: 15px; margin-top: 15px; font-size: 18px; font-weight: 800; color: #e53637; }
            /* Cancelled State */
            .cancelled-alert { background-color: #ffebe6; color: #de3618; padding: 30px; text-align: center; border-radius: 8px; margin-bottom: 30px; border: 1px dashed #de3618; }
            @media print { .no-print { display: none !important; } .invoice-wrapper { box-shadow: none; border: 1px solid #ddd; } body { background: #fff; } }
        </style>
    </head>
    <body>
        <jsp:include page="header.jsp" />

        <div class="container py-5">

            <div class="d-flex justify-content-between align-items-center mb-4 no-print">
                <div>
                    <h3 class="fw-bold mb-0">Chi tiết đơn hàng</h3>
                    <span class="text-muted">Mã đơn: #${hd.maHD}</span>
                </div>
                <div class="d-flex gap-2">
                    <a href="LichSuHoaDonServlet" class="btn btn-outline-secondary rounded-pill px-3">
                        <i class="fa fa-arrow-left me-2"></i> Quay lại
                    </a>

                    <c:if test="${hd.maTrangThai == 0}">
                        <a href="HuyDonHangServlet?maHD=${hd.maHD}" 
                           class="btn btn-warning rounded-pill px-3 shadow-sm text-white fw-bold"
                           onclick="return confirm('Bạn có chắc chắn muốn hủy đơn hàng này không?');">
                            <i class="fa fa-times-circle me-2"></i> Hủy đơn hàng
                        </a>
                    </c:if>

                    <c:if test="${hd.maTrangThai == -1 || hd.maTrangThai == 3}">
                        <a href="XoaDonHangServlet?maHD=${hd.maHD}&from=detail" 
                           class="btn btn-outline-danger rounded-pill px-3 shadow-sm"
                           onclick="return confirm('Bạn có chắc muốn xóa vĩnh viễn đơn hàng này không? Hành động này không thể hoàn tác.');">
                            <i class="fa fa-trash me-2"></i> Xóa đơn hàng
                        </a>
                    </c:if>

                    <button onclick="downloadPDF()" class="btn btn-danger rounded-pill px-3 shadow-sm">
                        <i class="fa fa-download me-2"></i> Tải Hóa Đơn
                    </button>
                </div>
            </div>

            <c:if test="${hd.maTrangThai != -1}">
                <div class="card border-0 shadow-sm mb-4 no-print">
                    <div class="card-body p-4">
                        <div class="track">
                            <c:set var="progressWidth" value="0" />
                            <c:choose>
                                <c:when test="${hd.maTrangThai == 0}"><c:set var="progressWidth" value="0" /></c:when>
                                <c:when test="${hd.maTrangThai == 1}"><c:set var="progressWidth" value="33" /></c:when>
                                <c:when test="${hd.maTrangThai == 2}"><c:set var="progressWidth" value="66" /></c:when>
                                <c:when test="${hd.maTrangThai == 3}"><c:set var="progressWidth" value="100" /></c:when>
                            </c:choose>

                            <div class="progress-bar-custom" style="width: ${progressWidth}%;"></div>

                            <div class="step active">
                                <span class="icon"><i class="fa fa-file-text"></i></span>
                                <span class="text">Đặt hàng</span>
                            </div>
                            <div class="step ${hd.maTrangThai >= 1 ? 'active' : ''}">
                                <span class="icon"><i class="fa fa-money"></i></span>
                                <span class="text">Thanh toán</span>
                            </div>
                            <div class="step ${hd.maTrangThai >= 2 ? 'active' : ''}">
                                <span class="icon"><i class="fa fa-truck"></i></span>
                                <span class="text">Vận chuyển</span>
                            </div>
                            <div class="step ${hd.maTrangThai == 3 ? 'active' : ''}">
                                <span class="icon"><i class="fa fa-check"></i></span>
                                <span class="text">Hoàn thành</span>
                            </div>
                        </div>
                    </div>
                </div>
            </c:if>

            <c:if test="${hd.maTrangThai == -1}">
                <div class="cancelled-alert no-print">
                    <i class="fa fa-times-circle fa-3x mb-3"></i>
                    <h4>Đơn hàng đã bị hủy</h4>
                    <p class="mb-0">Đơn hàng này đã bị hủy và dừng xử lý. Vui lòng liên hệ CSKH nếu có nhầm lẫn.</p>
                </div>
            </c:if>

            <div class="invoice-wrapper" id="invoice-content">
                <div class="invoice-top-bar">
                    <div class="fw-bold fs-4 text-uppercase">Male Fashion</div>
                    <div class="text-end">
                        <div class="small opacity-75">Ngày đặt hàng</div>
                        <div class="fw-bold"><fmt:formatDate value="${hd.ngayDatHang}" pattern="dd 'tháng' MM, yyyy"/></div>
                    </div>
                </div>

                <div class="invoice-body">
                    <div class="row g-4 mb-5">
                        <div class="col-md-6">
                            <div class="info-box">
                                <div class="d-flex align-items-center mb-3">
                                    <i class="fa fa-user-circle fa-2x text-secondary me-3"></i>
                                    <div>
                                        <div class="info-label">Khách hàng</div>
                                        <div class="info-value">${hd.hoTenNguoiNhan}</div>
                                    </div>
                                </div>
                                <div class="mb-2"><i class="fa fa-map-marker me-2 text-muted"></i> ${hd.diaChiGiaoHang}</div>
                                <div class="mb-0 fst-italic text-muted small"><i class="fa fa-comment-o me-2"></i> Note: ${empty hd.ghiChu ? 'Không có' : hd.ghiChu}</div>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="info-box border border-light bg-white">
                                <div class="info-title">Phương thức thanh toán</div>
                                <p class="mb-1 fw-bold text-primary">${hd.cachThanhToan}</p> 
                                
                                <p class="mb-0 text-muted">${hd.cachVanChuyen}</p>
                                
                                <div class="info-label text-end mt-4">Trạng thái đơn</div>
                                <div class="text-end">
                                    <c:choose>
                                        <c:when test="${hd.maTrangThai == 1 || hd.maTrangThai == 3}">
                                            <span class="badge bg-success px-3 py-2">ĐÃ THANH TOÁN</span>
                                        </c:when>
                                        <c:when test="${hd.maTrangThai == -1}">
                                            <span class="badge bg-danger px-3 py-2">ĐÃ HỦY</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-warning text-dark px-3 py-2">CHƯA THANH TOÁN</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>

                    <h5 class="fw-bold mb-3 border-bottom pb-2">Chi tiết sản phẩm</h5>
                    <div class="table-responsive mb-4">
                        <table class="table table-invoice">
                            <thead>
                                <tr>
                                    <th style="width: 5%">#</th>
                                    <th style="width: 50%">Sản phẩm</th>
                                    <th class="text-center" style="width: 15%">Đơn giá</th>
                                    <th class="text-center" style="width: 10%">SL</th>
                                    <th class="text-end" style="width: 20%">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${listChiTiet}" var="ct" varStatus="loop">
                                    <tr>
                                        <td>${loop.count}</td>
                                        <td>
                                            <div class="product-name">${ct.tenSP}</div>
                                            <span class="product-size">Size: ${ct.tenKichCo}</span>
                                        </td>
                                        <td class="text-center"><fmt:formatNumber value="${ct.donGia}" type="number"/> ₫</td>
                                        <td class="text-center fw-bold">${ct.soLuong}</td>
                                        <td class="text-end fw-bold text-dark">
                                            <fmt:formatNumber value="${ct.donGia * ct.soLuong}" type="number"/> ₫
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <div class="row">
                        <div class="col-md-6">
                            <p class="text-muted small">
                                Cảm ơn bạn đã mua sắm tại Male Fashion.
                                Nếu có bất kỳ thắc mắc nào về hóa đơn này, vui lòng liên hệ hotline 1900 1234.
                            </p>
                        </div>
                        <div class="col-md-6">
                            <div class="summary-box">
                                <div class="summary-row">
                                    <span class="text-muted">Tạm tính:</span>
                                    <span><fmt:formatNumber value="${hd.tongTien}" type="number"/> ₫</span>
                                </div>
                                <div class="summary-row">
                                    <span class="text-muted">Phí vận chuyển:</span>
                                    <span>0 ₫</span>
                                </div>
                                <div class="summary-row total">
                                    <span>TỔNG CỘNG:</span>
                                    <span><fmt:formatNumber value="${hd.tongTien}" type="number"/> ₫</span>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="bg-light p-3 text-center text-muted small border-top">
                    Male Fashion - Trao phong cách, nhận niềm tin
                </div>
            </div>

        </div>

        <jsp:include page="footer.jsp" />

        <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
        <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
        <script>
            function downloadPDF() {
                var element = document.getElementById('invoice-content');
                var opt = {
                    margin: 0.3,
                    filename: 'HoaDon_MaleFashion_${hd.maHD}.pdf',
                    image: {type: 'jpeg', quality: 0.98},
                    html2canvas: {scale: 2, useCORS: true},
                    jsPDF: {unit: 'in', format: 'a4', orientation: 'portrait'}
                };
                var btn = document.querySelector('button[onclick="downloadPDF()"]');
                var originalText = btn.innerHTML;
                btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Đang tạo...';
                btn.disabled = true;
                html2pdf().set(opt).from(element).save().then(function () {
                    btn.innerHTML = originalText;
                    btn.disabled = false;
                });
            }

            $(document).ready(function () {
                const urlParams = new URLSearchParams(window.location.search);
                if (urlParams.get('autoDownload') === 'true') {
                    setTimeout(downloadPDF, 1000);
                }
            });
        </script>
    </body>
</html>