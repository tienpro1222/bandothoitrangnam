<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cửa Hàng | Danh Sách Sản Phẩm</title>
    
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>" />
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>" />
    <link rel="stylesheet" href="<c:url value='/css/custom.css'/>">
    
    <style>
        .product__item__pic { position: relative; overflow: hidden; }
        
        /* Icon thêm vào giỏ hàng nhanh */
        .cart-icon-btn {
            position: absolute; top: 10px; right: 10px; width: 40px; height: 40px;
            background: #fff; border-radius: 50%; display: flex; justify-content: center; align-items: center;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2); transition: all 0.3s; z-index: 10; color: #111; font-size: 16px; cursor: pointer; text-decoration: none !important;
        }
        .cart-icon-btn:hover { background: #e53637; color: #fff !important; transform: scale(1.1); }
        
        /* Nút xem chi tiết */
        .view-detail-btn {
            position: absolute; left: 0; bottom: -50px; width: 100%; border-radius: 0; transition: all 0.3s; opacity: 0;
        }
        .product__item:hover .view-detail-btn { bottom: 0; opacity: 1; }
        
        /* CSS Fix cho Modal */
        .quickview__item__img img { width: 100%; object-fit: contain; max-height: 400px; }
        
        /* Fix input số lượng */
        .qv-quantity-control input { border-left: 0; border-right: 0; background: #fff !important; box-shadow: none !important; }
        .qv-quantity-control button { border-color: #ced4da; color: #333; }
        .qv-quantity-control button:hover { background-color: #f8f9fa; color: #e53637; }
    </style>
</head>

<body>
    <jsp:include page="header.jsp" />

    <section class="breadcrumb-option py-4">
        <div class="container">
            <div class="breadcrumb__text">
                <h4 style="color:#e53637;">Cửa hàng</h4>
                <div class="breadcrumb__links">
                    <a href="${pageContext.request.contextPath}/">Trang chủ</a>
                    <span>Cửa hàng</span>
                </div>
            </div>
        </div>
    </section>

    <section class="shop spad py-5">
        <div class="container">
            <div class="row">
                <div class="col-lg-3 col-md-4 mb-4">
                     <div class="shop__sidebar">
                        <h5>Danh mục</h5>
                        <ul class="category-list">
                            <li><a class="category-btn ${empty maDM_active ? 'active' : ''}" href="<c:url value='/ShopServlet'/>">Tất cả</a></li>
                            <c:forEach items="${listDM}" var="dm">
                                <li><a class="category-btn ${maDM_active == dm.maDM ? 'active' : ''}" href="<c:url value='/ShopServlet?maDM=${dm.maDM}'/>">${dm.tenDM}</a></li>
                            </c:forEach>
                        </ul>
                        
                        <h5 class="mt-4">Kích cỡ</h5>
                        <ul class="size-list size-radio">
                            <li><label><input type="radio" name="size-filter" value="" ${empty maKC_active ? 'checked' : ''}/> Tất cả</label></li>
                            <c:forEach items="${listKC}" var="kc">
                                <li><label><input type="radio" name="size-filter" value="${kc.maKC}" ${maKC_active == kc.maKC ? 'checked' : ''}/> ${kc.tenKichCo}</label></li>
                            </c:forEach>
                        </ul>
                        
                        <h5 class="mt-4">Khoảng giá</h5>
                        <div>
                            <input id="priceMin" type="number" placeholder="Từ" style="width:45%; display:inline-block; border:1px solid #ddd; padding:5px;" value="${param.priceMin}"/> - 
                            <input id="priceMax" type="number" placeholder="Đến" style="width:45%; display:inline-block; border:1px solid #ddd; padding:5px;" value="${param.priceMax}"/>
                            <button id="priceApply" class="btn btn-sm btn-danger mt-2 w-100">Áp dụng</button>
                        </div>
                    </div>
                </div>

                <div class="col-lg-9 col-md-8">
                    <div class="shop__product__option d-flex justify-content-between align-items-center mb-4">
                        <p class="mb-0">Hiển thị <strong><c:out value="${fn:length(listSP)}"/></strong> / <strong>${totalProducts}</strong> sản phẩm</p>
                        <div class="dropdown">
                            <button class="btn btn-light dropdown-toggle" type="button" id="sortDropdown" data-bs-toggle="dropdown">
                                Sắp xếp: ${empty sort_active ? 'Mới nhất' : (sort_active == 'price_asc' ? 'Giá tăng dần' : 'Giá giảm dần')}
                            </button>
                            <ul class="dropdown-menu">
                                <li><a class="dropdown-item sort-option" data-val="" href="#">Mới nhất</a></li>
                                <li><a class="dropdown-item sort-option" data-val="price_asc" href="#">Giá tăng dần</a></li>
                                <li><a class="dropdown-item sort-option" data-val="price_desc" href="#">Giá giảm dần</a></li>
                            </ul>
                        </div>
                    </div>

                    <div class="row g-4">
                        <c:forEach items="${listSP}" var="sp">
                            <div class="col-lg-4 col-md-6 col-sm-6">
                                <div class="product__item">
                                    <div class="product__item__pic">
                                        <img src="${pageContext.request.contextPath}/img/product/${sp.hinhAnh}" alt="${sp.tenSP}" />
                                        
                                        <a href="javascript:void(0);" onclick="openQuickView(${sp.maSP})" class="cart-icon-btn" title="Thêm vào giỏ">
                                            <i class="fa fa-shopping-cart"></i>
                                        </a>

                                        <a href="ShopDetailsServlet?maSP=${sp.maSP}" class="view-detail-btn custom-detail-btn">
                                            Xem chi tiết
                                        </a>
                                    </div>
                                    <div class="product__item__text mt-2 text-center">
                                        <h6 class="text-truncate"><a href="ShopDetailsServlet?maSP=${sp.maSP}" class="text-dark text-decoration-none">${sp.tenSP}</a></h6>
                                        <p class="text-danger fw-bold"><fmt:formatNumber value="${sp.giaCoBan}" type="number" /> VNĐ</p>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                        <c:if test="${empty listSP}">
                            <div class="col-12 text-center py-5"><p class="text-muted">Không tìm thấy sản phẩm phù hợp.</p></div>
                        </c:if>
                    </div>

                    <div class="row mt-5">
                        <div class="col-12">
                            <nav>
                                <ul class="pagination justify-content-center">
                                    <c:if test="${currentPage > 1}">
                                        <li class="page-item"><a class="page-link text-dark" href="?page=${currentPage-1}&maDM=${maDM_active}&sort=${sort_active}">«</a></li>
                                    </c:if>
                                    <c:forEach var="p" begin="1" end="${totalPages}">
                                        <li class="page-item ${currentPage == p ? 'active' : ''}"><a class="page-link ${currentPage == p ? 'bg-danger border-danger' : 'text-dark'}" href="?page=${p}&maDM=${maDM_active}&sort=${sort_active}">${p}</a></li>
                                    </c:forEach>
                                    <c:if test="${currentPage < totalPages}">
                                        <li class="page-item"><a class="page-link text-dark" href="?page=${currentPage+1}&maDM=${maDM_active}&sort=${sort_active}">»</a></li>
                                    </c:if>
                                </ul>
                            </nav>
                        </div>
                    </div>
                </div> 
            </div>
        </div>
    </section>

    <jsp:include page="footer.jsp" />

    <div class="modal fade" id="quickViewModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header border-0">
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body pb-5 pt-0 px-4">
                    <div class="row align-items-center">
                        <div class="col-lg-6"><img id="qv-image" src="" class="img-fluid rounded"></div>
                        <div class="col-lg-6">
                            <h3 id="qv-name" class="fw-bold mb-3 text-dark"></h3>
                            <h4 class="text-danger fw-bold mb-4"><span id="qv-price"></span> VNĐ</h4>
                            
                            <form id="addToCartForm" onsubmit="addToCartAjax(event)">
                                <input type="hidden" name="isAjax" value="true">
                                <div class="mb-4">
                                    <span class="fw-bold d-block mb-2 small text-uppercase text-muted">Kích cỡ:</span>
                                    <div id="qv-sizes" class="d-flex flex-wrap gap-2"></div>
                                    <div id="size-error" class="text-danger small mt-1" style="display:none;">Vui lòng chọn kích cỡ</div>
                                </div>
                                <div class="d-flex gap-3">
                                    <div class="input-group qv-quantity-control" style="width: 130px;">
                                        <button class="btn btn-outline-secondary" type="button" onclick="updateQty(-1)">-</button>
                                        <input type="number" name="soLuong" id="qv-quantity" value="1" min="1" class="form-control text-center fw-bold" readonly>
                                        <button class="btn btn-outline-secondary" type="button" onclick="updateQty(1)">+</button>
                                    </div>
                                    <button type="submit" class="btn btn-danger fw-bold px-4 flex-grow-1">THÊM VÀO GIỎ</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <script>
        const formatter = new Intl.NumberFormat('vi-VN');

        // Hàm tăng giảm số lượng
        function updateQty(change) {
            let qtyInput = document.getElementById('qv-quantity');
            let currentVal = parseInt(qtyInput.value);
            if (!isNaN(currentVal)) {
                let newVal = currentVal + change;
                if (newVal < 1) newVal = 1;
                qtyInput.value = newVal;
            }
        }

        // Hàm mở Modal QuickView
        function openQuickView(maSP) {
            $.ajax({
                url: 'GetQuickViewServlet', type: 'GET', data: { maSP: maSP },
                success: function(data) {
                    $('#qv-name').text(data.tenSP);
                    $('#qv-price').text(formatter.format(data.giaCoBan));
                    $('#qv-image').attr('src', 'img/product/' + data.hinhAnh);
                    
                    let sizeHtml = '';
                    if (data.sizes && data.sizes.length > 0) {
                        data.sizes.forEach((s, index) => {
                            let disabled = s.soLuongTon <= 0 ? 'disabled' : '';
                            let opacityClass = s.soLuongTon <= 0 ? 'opacity-50' : '';
                            sizeHtml += '<input type="radio" class="btn-check" name="maCTSP" id="size-' + s.maCTSP + '" value="' + s.maCTSP + '" ' + disabled + '>' +
                                      '<label class="btn btn-outline-dark ' + opacityClass + '" for="size-' + s.maCTSP + '" style="min-width:60px;">' + s.tenKichCo + '</label>';
                        });
                    } else { 
                        sizeHtml = '<span class="text-muted">Hết hàng</span>'; 
                    }
                    
                    $('#qv-sizes').html(sizeHtml);
                    $('#qv-quantity').val(1);
                    $('#size-error').hide();
                    new bootstrap.Modal(document.getElementById('quickViewModal')).show();
                },
                error: function() { 
                    Swal.fire('Lỗi', 'Không tải được dữ liệu', 'error');
                }
            });
        }

        // Hàm thêm vào giỏ hàng Ajax (Đã sửa để update số lượng trên Header)
        function addToCartAjax(event) {
            event.preventDefault();
            
            // Kiểm tra đã chọn size chưa
            if (!$('input[name="maCTSP"]:checked').val()) { 
                $('#size-error').show(); 
                return; 
            }
            $('#size-error').hide();

            // Gửi request Ajax
            $.ajax({
                url: 'ThemGioHangServlet', 
                type: 'POST', 
                data: $('#addToCartForm').serialize(),
                success: function(response) {
                    // Ẩn modal
                    bootstrap.Modal.getInstance(document.getElementById('quickViewModal')).hide();
                    
                    if (response.status === 'success') {
                        // 1. Thông báo thành công
                        Swal.fire({ 
                            icon: 'success', 
                            title: 'Thành công', 
                            text: response.message, 
                            showConfirmButton: false, 
                            timer: 1500 
                        });
                        
                        // 2. CẬP NHẬT HEADER CART COUNT (QUAN TRỌNG)
                        var cartBadge = $('.header__nav__option a[href*="GioHangServlet"] span');
                        if (cartBadge.length > 0) {
                            cartBadge.text(response.newCartCount);
                        } else {
                            // Nếu chưa có badge thì reload để nó hiện ra
                             if (response.newCartCount > 0) {
                                 location.reload();
                             }
                        }

                    } else if (response.status === 'login_required') {
                        Swal.fire({ 
                            icon: 'warning', 
                            title: 'Đăng nhập', 
                            text: 'Bạn cần đăng nhập để mua hàng', 
                            confirmButtonText: 'Đi tới đăng nhập' 
                        }).then((r)=>{ 
                            if(r.isConfirmed) window.location.href='login.jsp'; 
                        });
                    } else { 
                        Swal.fire('Lỗi', response.message, 'error'); 
                    }
                },
                error: function() {
                    Swal.fire('Lỗi', 'Không thể kết nối tới server', 'error');
                }
            });
        }
        
        // Logic cho bộ lọc và sắp xếp
        (function(){
            function buildUrl(params) {
                const url = new URL(window.location.href);
                Object.keys(params).forEach(k=>{ 
                    if(params[k]) url.searchParams.set(k, params[k]); 
                    else url.searchParams.delete(k); 
                });
                return url.toString();
            }
            
            document.querySelectorAll('.sort-option').forEach(el=>{ 
                el.addEventListener('click', function(){ 
                    window.location.href = buildUrl({page:1, sort:this.dataset.val}); 
                }); 
            });
            
            document.querySelectorAll('input[name="size-filter"]').forEach(r=>{ 
                r.addEventListener('change', function(){ 
                    window.location.href = buildUrl({page:1, maKC:this.value}); 
                }); 
            });
            
            document.getElementById('priceApply').addEventListener('click', function(){ 
                window.location.href = buildUrl({ 
                    page:1, 
                    priceMin:document.getElementById('priceMin').value, 
                    priceMax:document.getElementById('priceMax').value 
                }); 
            });
        })();
    </script>
</body>
</html>