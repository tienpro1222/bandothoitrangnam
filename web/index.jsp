<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Male-Fashion | Trang Chủ</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/OwlCarousel2/2.3.4/assets/owl.carousel.min.css"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/OwlCarousel2/2.3.4/assets/owl.theme.default.min.css"/>
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/custom.css'/>">

    <style>
        .header .container { background: transparent; margin-top: 0; }
        .hero { padding-top: 175px; }
        .category-slider-section { padding-top: 100px; padding-bottom: 50px; }
        .category-slider__item img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.3s ease; }
        .category-slider__item:hover img { transform: scale(1.05); }
        .product-card { position: relative; overflow: hidden; }
        .cart-icon-btn {
            position: absolute; top: 10px; right: 10px; width: 35px; height: 35px;
            background: #fff; border-radius: 50%; display: flex; justify-content: center; align-items: center;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2); transition: all 0.3s; z-index: 10; cursor: pointer;
            text-decoration: none; /* Fix gạch chân */
        }
        .cart-icon-btn:hover { background: #e53637; color: #fff !important; }
        .cart-icon-btn i { color: #e53637; }
        .cart-icon-btn:hover i { color: #fff; }
        
        /* Fix ảnh popup */
        .quickview__item__img img { width: 100%; object-fit: cover; border-radius: 8px; }
        
        /* Fix lỗi input số lượng bị gạch/xấu */
        .qv-quantity-control input { 
            border-left: 0; border-right: 0; 
            background: #fff !important;
            box-shadow: none !important;
        }
        .qv-quantity-control button {
            border-color: #ced4da;
            color: #333;
        }
        .qv-quantity-control button:hover {
            background-color: #f8f9fa;
            color: #e53637;
        }
    </style>
</head>
<body>
    <div id="preloder"><div class="loader"></div></div>

    <jsp:include page="header.jsp" />

    <section class="hero-slider owl-carousel">
        <c:forEach var="hero" items="${requestScope.listHero}" varStatus="loop">
            <div class="hero-item" style="background-image: url('${pageContext.request.contextPath}/img/hero/hero-${loop.count}.jpg');">
                <div class="container">
                    <div class="hero-content text-white">
                        <h6 style="color: #e53637; font-weight: 700; letter-spacing: 2px; margin-bottom: 20px;">BỘ SƯU TẬP MÙA HÈ</h6>
                        <h1 style="color: white; text-shadow: 2px 2px 4px rgba(0,0,0,0.6); font-size: 60px; margin-bottom: 30px;">${hero.tenSP}</h1>
                        <a href="ShopDetailsServlet?maSP=${hero.maSP}" class="primary-btn" style="background: #e53637; border: none;">Xem Ngay <i class="fa fa-arrow-right ms-2"></i></a>
                    </div>
                </div>
            </div>
        </c:forEach>
    </section>

    <section class="category-slider-section py-5">
        <div class="container">
            <h2 class="mb-4 font-weight-bold">Danh Mục Nổi Bật</h2>
            <div class="owl-carousel category-slider">
                <c:forEach var="dm" items="${requestScope.listDanhMucs}">
                    <div class="category-card position-relative overflow-hidden rounded" style="box-shadow: 0 5px 15px rgba(0,0,0,0.1);">
                        <img src="<c:url value='/img/${dm.hinhAnh}'/>" alt="${dm.tenDM}" style="height: 280px; object-fit: cover; width: 100%;">
                        <div class="position-absolute w-100 h-100 top-0 start-0 d-flex flex-column justify-content-end p-4" style="background: linear-gradient(to top, rgba(0,0,0,0.7), transparent);">
                            <h4 class="text-white mb-2">${dm.tenDM}</h4>
                            <a href="<c:url value='/ShopServlet?maDM=${dm.maDM}'/>" class="text-white small text-uppercase fw-bold text-decoration-none">Xem ngay <i class="fa fa-angle-right"></i></a>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </section>

    <section class="product-slider-section py-5 bg-light">
        <div class="container">
            <h2 class="mb-4 font-weight-bold">Sản Phẩm Mới</h2>
            <div class="owl-carousel product__slider">
                <c:forEach var="sp" items="${requestScope.listNewSP}">
                    <div class="card product-card border-0 shadow-sm h-100">
                        <div style="position: relative; overflow: hidden;">
                            <img src="<c:url value='img/product/${sp.hinhAnh}'/>" class="card-img-top" alt="${sp.tenSP}">
                            <a href="javascript:void(0);" onclick="openQuickView(${sp.maSP})" class="cart-icon-btn" title="Thêm vào giỏ">
                                <i class="fa fa-shopping-cart"></i>
                            </a>
                        </div>
                        <div class="card-body text-center d-flex flex-column">
                            <h6 class="card-title mb-2" style="font-size: 16px; min-height: 40px;">${sp.tenSP}</h6>
                            <div class="mt-auto">
                                <p class="text-danger fw-bold mb-2" style="font-size: 18px;"><fmt:formatNumber type="number" value="${sp.giaCoBan}" /> VNĐ</p>
                                <a href="ShopDetailsServlet?maSP=${sp.maSP}" class="btn btn-outline-dark btn-sm w-100">Xem chi tiết</a>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </section>

    <jsp:include page="footer.jsp" />

    <div class="modal fade" id="quickViewModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg">
                <div class="modal-header border-0 pb-0">
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body pb-5 pt-0 px-5">
                    <div class="row align-items-center">
                        <div class="col-lg-6 mb-4 mb-lg-0">
                            <div class="quickview__item__img">
                                <img id="qv-image" src="" alt="Product" class="img-fluid rounded shadow-sm">
                            </div>
                        </div>
                        <div class="col-lg-6">
                            <div class="product__details__text">
                                <h3 id="qv-name" class="fw-bold mb-3 text-dark"></h3>
                                <h4 class="text-danger fw-bold mb-4" style="font-size: 24px;"><span id="qv-price"></span> VNĐ</h4>
                                
                                <form id="addToCartForm" onsubmit="addToCartAjax(event)">
                                    <input type="hidden" name="isAjax" value="true">
                                    <div class="mb-4">
                                        <span class="fw-bold d-block mb-2 text-uppercase small text-muted">Kích cỡ:</span>
                                        <div id="qv-sizes" class="d-flex flex-wrap gap-2"></div>
                                        <div id="size-error" class="text-danger small mt-1" style="display:none;">
                                            <i class="fa fa-exclamation-circle"></i> Vui lòng chọn kích cỡ
                                        </div>
                                    </div>
                                    
                                    <div class="d-flex align-items-center gap-3">
                                        <div class="input-group qv-quantity-control" style="width: 140px;">
                                            <button class="btn btn-outline-secondary" type="button" onclick="updateQty(-1)">-</button>
                                            <input type="number" name="soLuong" id="qv-quantity" value="1" min="1" class="form-control text-center fw-bold" readonly>
                                            <button class="btn btn-outline-secondary" type="button" onclick="updateQty(1)">+</button>
                                        </div>
                                        
                                        <button type="submit" class="btn btn-danger fw-bold py-2 px-4 shadow-sm flex-grow-1">
                                            <i class="fa fa-shopping-cart me-2"></i> THÊM VÀO GIỎ
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script src="<c:url value='/js/owl.carousel.min.js'/>"></script>
    <script src="<c:url value='/js/main.js'/>"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    
    <script>
        const formatter = new Intl.NumberFormat('vi-VN');

        // Hàm tăng giảm số lượng riêng cho Popup (Không dùng chung với main.js)
        function updateQty(change) {
            let qtyInput = document.getElementById('qv-quantity');
            let currentVal = parseInt(qtyInput.value);
            if (!isNaN(currentVal)) {
                let newVal = currentVal + change;
                if (newVal < 1) newVal = 1;
                qtyInput.value = newVal;
            }
        }

        function openQuickView(maSP) {
            $.ajax({
                url: 'GetQuickViewServlet',
                type: 'GET',
                data: { maSP: maSP },
                success: function(data) {
                    $('#qv-name').text(data.tenSP);
                    $('#qv-price').text(formatter.format(data.giaCoBan));
                    $('#qv-image').attr('src', 'img/product/' + data.hinhAnh);
                    
                    let sizeHtml = '';
                    if (data.sizes && data.sizes.length > 0) {
                        data.sizes.forEach((s, index) => {
                            let disabled = s.soLuongTon <= 0 ? 'disabled' : '';
                            let opacityClass = s.soLuongTon <= 0 ? 'opacity-50' : '';
                            // Dùng class btn-check của Bootstrap để tạo style radio button đẹp
                            sizeHtml += `
                                <input type="radio" class="btn-check" name="maCTSP" id="size-\${s.maCTSP}" value="\${s.maCTSP}" \${disabled}>
                                <label class="btn btn-outline-dark \${opacityClass}" for="size-\${s.maCTSP}" style="min-width: 60px;">
                                    \${s.tenKichCo}
                                </label>
                            `;
                        });
                    } else { sizeHtml = '<span class="text-muted">Hết hàng</span>'; }
                    
                    $('#qv-sizes').html(sizeHtml);
                    $('#qv-quantity').val(1);
                    $('#size-error').hide();
                    
                    var myModal = new bootstrap.Modal(document.getElementById('quickViewModal'));
                    myModal.show();
                },
                error: function() { Swal.fire('Lỗi', 'Không tải được dữ liệu', 'error'); }
            });
        }

        function addToCartAjax(event) {
            event.preventDefault();
            if (!$('input[name="maCTSP"]:checked').val()) {
                $('#size-error').show(); return;
            }
            $('#size-error').hide();

            $.ajax({
                url: 'ThemGioHangServlet', type: 'POST', data: $('#addToCartForm').serialize(),
                success: function(response) {
                    bootstrap.Modal.getInstance(document.getElementById('quickViewModal')).hide();
                    if (response.status === 'success') {
                        // Hiệu ứng thông báo đẹp
                        Swal.fire({ icon: 'success', title: 'Thành công', text: response.message, showConfirmButton: false, timer: 1500 });
                    } else if (response.status === 'login_required') {
                        Swal.fire({ icon: 'warning', title: 'Đăng nhập', text: 'Bạn cần đăng nhập để mua hàng', confirmButtonText: 'Đến trang đăng nhập' })
                        .then((res) => { if(res.isConfirmed) window.location.href='login.jsp'; });
                    } else {
                        Swal.fire('Lỗi', response.message, 'error');
                    }
                }
            });
        }
        
        // CẤU HÌNH LẠI SLIDER Ở ĐÂY ĐỂ ĐẢM BẢO CHẠY
        $(document).ready(function(){
            // Hero Slider - Tự động chạy
            $(".hero-slider").owlCarousel({
                loop: true,
                margin: 0,
                items: 1,
                dots: true,
                nav: false,
                autoplay: true,           // Bật tự động chạy
                autoplayTimeout: 4000,    // 4 giây chuyển 1 lần
                animateOut: 'fadeOut',
                animateIn: 'fadeIn',
                smartSpeed: 1200
            });

            // Category Slider
            $(".category-slider").owlCarousel({
                loop: true, margin: 25, nav: false, dots: true, autoplay: true,
                responsive:{ 0:{items:1}, 600:{items:2}, 1000:{items:4} }
            });

            // Product Slider
            $(".product__slider").owlCarousel({
                loop: true, margin: 25, nav: false, dots: true, autoplay: true,
                responsive:{ 0:{items:1}, 600:{items:2}, 1000:{items:4} }
            });
        });
    </script>
</body>
</html>