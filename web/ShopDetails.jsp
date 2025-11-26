<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${sp.tenSP} | Chi tiết sản phẩm</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <link rel="stylesheet" href="css/font-awesome.min.css">
    <link rel="stylesheet" href="css/owl.carousel.min.css">
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="css/custom.css">
</head>

<body>
    <jsp:include page="header.jsp" />

    <section class="breadcrumb-option py-3">
        <div class="container">
            <div class="breadcrumb__text">
                <h4>Chi tiết sản phẩm</h4>
                <div class="breadcrumb__links">
                    <a href="TrangChu">Trang chủ</a>
                    <a href="ShopServlet">Shop</a>
                    <span>${sp.tenSP}</span>
                </div>
            </div>
        </div>
    </section>

    <div class="container mt-3">
        <c:if test="${not empty sessionScope.errorMsg}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                ${sessionScope.errorMsg}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <c:remove var="errorMsg" scope="session" />
        </c:if>
        <c:if test="${not empty sessionScope.successMsg}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                ${sessionScope.successMsg}
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <c:remove var="successMsg" scope="session" />
        </c:if>
    </div>

    <section class="shop-details spad">
        <div class="container">
            <c:set var="firstImage" value="${!empty listAnh ? listAnh[0].urlHinhAnh : 'placeholder.jpg'}"/>

            <div class="row align-items-start g-5 mt-4">
                <div class="col-lg-6">
                    <div class="product-gallery shadow-sm rounded-4 bg-white p-4">
                        <div class="main-image text-center mb-3">
                            <img id="mainImage" src="${pageContext.request.contextPath}/img/product/${firstImage}" 
                                 alt="${sp.tenSP}" style="max-height: 500px; object-fit: contain;">
                            <button type="button" class="gallery-nav-btn prev" id="prevImage">‹</button>
                            <button type="button" class="gallery-nav-btn next" id="nextImage">›</button>
                        </div>
                         
                        <div class="owl-carousel owl-theme">
                            <c:forEach items="${listAnh}" var="anh">
                                <div class="item-thumb">
                                    <img src="${pageContext.request.contextPath}/img/product/${anh.urlHinhAnh}" 
                                         data-img="${pageContext.request.contextPath}/img/product/${anh.urlHinhAnh}" 
                                         alt="Thumb" style="cursor:pointer; border: 1px solid #ddd;">
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div class="product-info shadow-sm rounded-4 bg-white p-4">
                        <h2>${sp.tenSP}</h2>
                        
                        <div class="d-flex align-items-center mb-3 mt-2">
                            <span class="badge bg-light text-dark border px-3 py-2 rounded-pill">
                                <i class="fa fa-eye me-2" style="color: #555;"></i>
                                <span class="fw-bold">${sp.luotXem}</span> lượt xem
                            </span>
                        </div>
                        <div class="mb-3">
                            <span class="text-secondary small d-block">Mã SP: ${sp.maSP}</span>
                            <span class="text-secondary small d-block">Thương hiệu: ${sp.tenNhaCungCap}</span>
                        </div>

                        <c:if test="${not empty listSize}">
                            <h3 class="mb-4" style="color: #e53637; font-weight: bold;">
                                <fmt:formatNumber value="${listSize[0].giaBan}" type="number" /> VNĐ
                            </h3>
                        </c:if>

                        <form action="ThemGioHangServlet" method="POST">
                            <div class="mb-4">
                                <div class="d-flex align-items-center">
                                    <span class="fw-semibold">Kích cỡ:</span>
                                    <span id="tinhTrang" class="ms-3 fw-bold small"></span>
                                </div>
                                <div class="mt-2 d-flex flex-wrap gap-2">
                                    <c:forEach items="${listSize}" var="s" varStatus="loop">
                                        <input type="radio" class="btn-check" name="maCTSP" 
                                               id="size-${s.maCTSP}" value="${s.maCTSP}" 
                                               data-tonkho="${s.soLuongTon}"
                                               ${loop.first ? 'checked' : ''}>
                                        <label class="btn btn-outline-dark rounded-pill px-3 py-2" for="size-${s.maCTSP}">
                                            ${s.tenKichCo}
                                        </label>
                                    </c:forEach>
                                </div>
                            </div>

                            <div class="mb-4 d-flex align-items-center">
                                <span class="fw-semibold me-3">Số lượng:</span>
                                <div class="input-group" style="width:130px;">
                                    <button type="button" class="btn btn-outline-secondary" onclick="decreaseValue(this)">−</button>
                                    <input type="number" class="form-control text-center fw-bold" name="soLuong" id="soLuongInput" value="1" min="1" max="99">
                                    <button type="button" class="btn btn-outline-secondary" onclick="increaseValue(this)">+</button>
                                </div>
                            </div>

                            <button type="submit" id="addToCartBtn" class="btn btn-danger rounded-pill px-5 py-3 fw-bold add-to-cart-btn w-100">
                                <i class="fa fa-cart-plus me-2"></i> THÊM VÀO GIỎ HÀNG
                            </button>
                        </form>
                        
                        <div class="product__details__tab mt-4">
                            <ul class="nav nav-tabs">
                                <li class="nav-item">
                                    <a class="nav-link active" data-toggle="tab" href="#mota">Mô tả sản phẩm</a>
                                </li>
                            </ul>
                            <div class="tab-content p-3 bg-white rounded-bottom border border-top-0">
                                <div id="mota" class="tab-pane fade show active">
                                    <p>${sp.moTa}</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <jsp:include page="footer.jsp" />

    <script src="js/jquery-3.3.1.min.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script src="js/owl.carousel.min.js"></script>
    <script>
     function decreaseValue(btn){ 
         const input = btn.parentElement.querySelector("input[type='number']");
         var value = parseInt(input.value, 10);
         if (isNaN(value)) value = 1;
         if (value > 1) {
             input.value = value - 1;
         }
     }

     function increaseValue(btn){ 
         const input = btn.parentElement.querySelector("input[type='number']");
         var value = parseInt(input.value, 10);
         var max = parseInt(input.getAttribute('max'), 10) || 99;
         if (isNaN(value)) value = 1;
         if (value < max) { 
             input.value = value + 1;
         } else {
             alert("Số lượng bạn chọn đã đạt mức tối đa trong kho!");
         }
     }

     $(document).ready(function(){
         var owl = $(".owl-carousel");
         owl.owlCarousel({ loop:false, margin:10, items:4, nav:false });
 
         // --- KHÔI PHỤC AUTO SLIDE ---
         var allThumbnails = $(".item-thumb img");
         var totalImages = allThumbnails.length;
         var currentIndex = 0; 
         var autoSlideInterval;

         function changeImage(index) {
             if (index >= totalImages) index = 0;
             if (index < 0) index = totalImages - 1;
             currentIndex = index;
             var nextImgSrc = $(allThumbnails[currentIndex]).data("img");
             // Hiệu ứng Fade
             $("#mainImage").fadeOut(200, function() {
                 $(this).attr("src", nextImgSrc).fadeIn(200);
             });
         }

         function startAutoSlide() {
             autoSlideInterval = setInterval(function() {
                 changeImage(currentIndex + 1);
             }, 3000); // 3 giây đổi ảnh
         }
         
         function resetAutoSlide() {
             clearInterval(autoSlideInterval);
             startAutoSlide();
         }

         // Event click thumbnail
         allThumbnails.click(function(){
             var newImgSrc = $(this).data("img");
             $("#mainImage").attr("src", newImgSrc);
             allThumbnails.each(function(i) {
                 if ($(this).data("img") === newImgSrc) currentIndex = i;
             });
             resetAutoSlide();
         });
         // Event Next/Prev Button
         $("#nextImage").click(function() {
             changeImage(currentIndex + 1);
             resetAutoSlide();
         });
         $("#prevImage").click(function() {
             changeImage(currentIndex - 1);
             resetAutoSlide();
         });
         // Kích hoạt slide nếu có nhiều ảnh
         if(totalImages > 1) {
             startAutoSlide();
         }
         
         // --- Logic Tồn kho (Giữ nguyên như cũ) ---
         function updateStockStatus() {
            var selectedRadio = $('input[name="maCTSP"]:checked');
            if (selectedRadio.length > 0) {
                var tonKho = parseInt(selectedRadio.data('tonkho'));
                var inputSl = $('#soLuongInput');
                var btnAdd = $('#addToCartBtn');
                var labelStatus = $('#tinhTrang');

                inputSl.attr('max', tonKho);
                if (parseInt(inputSl.val()) > tonKho) {
                    inputSl.val(tonKho > 0 ? tonKho : 1);
                }

                if (tonKho > 0) {
                    labelStatus.text('Còn hàng (Sẵn có: ' + tonKho + ')').css('color', '#198754');
                    btnAdd.prop('disabled', false);
                    btnAdd.removeClass('btn-secondary').addClass('btn-danger');
                    inputSl.prop('disabled', false);
                    btnAdd.html('<i class="fa fa-cart-plus me-2"></i> THÊM VÀO GIỎ HÀNG');
                } else {
                    labelStatus.text('Hết hàng').css('color', '#dc3545');
                    btnAdd.prop('disabled', true);
                    btnAdd.removeClass('btn-danger').addClass('btn-secondary');
                    inputSl.val(0);
                    inputSl.prop('disabled', true);
                    btnAdd.html('<i class="fa fa-ban me-2"></i> HẾT HÀNG');
                }
            }
        }

        $('input[name="maCTSP"]').change(function() {
            var tonKho = parseInt($(this).data('tonkho'));
            if(tonKho > 0) $('#soLuongInput').val(1);
            updateStockStatus();
        });
        updateStockStatus();
        
        // Fix tab
        var triggerTabList = [].slice.call(document.querySelectorAll('.product__details__tab a'))
        triggerTabList.forEach(function (triggerEl) {
            var tabTrigger = new bootstrap.Tab(triggerEl)
            triggerEl.addEventListener('click', function (event) {
                event.preventDefault()
                tabTrigger.show()
            })
        });
     });
    </script>
</body>
</html>