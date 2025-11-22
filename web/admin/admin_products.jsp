<%@page import="model.NhanVien, model.DanhMuc, model.SanPham, java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    Object userObj = session.getAttribute("user");
    Integer role = (Integer) session.getAttribute("role");
    if (userObj == null || role == null || role != 2 || !(userObj instanceof NhanVien)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return; 
    }
    List<SanPham> listSP = (List<SanPham>) request.getAttribute("listSP");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Sản phẩm | Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.11.5/css/dataTables.bootstrap5.min.css">
    
    <style>
        .product-img-thumb {
            width: 60px; height: 60px; 
            object-fit: cover; 
            border-radius: 10px; 
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .table td { vertical-align: middle; }
        .btn-add-new {
            background: linear-gradient(45deg, #4e73df, #224abe);
            color: white;
            border: none;
            box-shadow: 0 4px 10px rgba(78, 115, 223, 0.4);
        }
        .btn-add-new:hover { color: white; transform: translateY(-2px); }
    </style>
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        
        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show mb-4" role="alert">
                <i class="fas fa-info-circle me-2"></i> ${sessionScope.message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("message"); session.removeAttribute("messageType"); %>
        </c:if>

        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title">Danh sách sản phẩm</h2>
                <p class="text-muted mb-0">Quản lý kho hàng và thông tin sản phẩm</p>
            </div>
            <button class="btn btn-add-new px-4 py-2 rounded-pill fw-bold" data-bs-toggle="modal" data-bs-target="#addProductModal">
                <i class="fas fa-plus me-2"></i> Thêm mới
            </button>
        </div>

        <div class="card shadow-sm border-0">
            <div class="card-body">
                <div class="table-responsive">
                    <table id="productTable" class="table table-hover mb-0" style="width:100%">
                        <thead class="bg-light text-secondary small text-uppercase">
                            <tr>
                                <th class="ps-3" style="width: 80px;">Hình ảnh</th>
                                <th>Tên sản phẩm</th>
                                <th>Danh mục</th>
                                <th>Giá bán</th>
                                <th>Nhà CC</th>
                                <th class="text-center">Lượt xem</th>
                                <th class="text-end pe-3">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listSP}" var="sp">
                                <tr>
                                    <td class="ps-3">
                                        <img src="<c:url value='/img/product/${sp.hinhAnh}'/>" 
                                             class="product-img-thumb" 
                                             onerror="this.src='https://via.placeholder.com/60'">
                                    </td>
                                    <td>
                                        <div class="fw-bold text-dark">${sp.tenSP}</div>
                                        <small class="text-muted">ID: #${sp.maSP}</small>
                                    </td>
                                    <td>
                                        <span class="badge bg-info bg-opacity-10 text-info border border-info">
                                            DM: ${sp.maDM}
                                        </span>
                                    </td>
                                    <td class="fw-bold text-success">
                                        <fmt:formatNumber value="${sp.giaCoBan}" type="number" /> ₫
                                    </td>
                                    <td>${sp.maNCC}</td>
                                    <td class="text-center">
                                        <span class="text-muted"><i class="far fa-eye"></i> ${sp.luotXem}</span>
                                    </td>
                                    <td class="text-end pe-3">
                                        <a href="<c:url value='/QuanLySanPhamServlet?action=edit&id=${sp.maSP}'/>" 
                                           class="btn btn-sm btn-light text-primary me-1" title="Chỉnh sửa">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <a href="<c:url value='/QuanLySanPhamServlet?action=delete&id=${sp.maSP}'/>" 
                                           class="btn btn-sm btn-light text-danger" 
                                           onclick="return confirm('Bạn chắc chắn muốn xóa sản phẩm này?');" title="Xóa">
                                            <i class="fas fa-trash-alt"></i>
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="addProductModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header bg-light">
                    <h5 class="modal-title fw-bold text-primary"><i class="fas fa-box-open me-2"></i>Thêm Sản Phẩm Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="QuanLySanPhamServlet" method="POST">
                    <div class="modal-body p-4">
                        <input type="hidden" name="action" value="add">
                        
                        <div class="row g-3">
                            <div class="col-md-8">
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-uppercase text-muted">Tên sản phẩm</label>
                                    <input type="text" name="tenSP" class="form-control" required>
                                </div>
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label small fw-bold text-uppercase text-muted">Danh mục</label>
                                        <select name="maDM" class="form-select">
                                            <c:forEach items="${listDM}" var="dm">
                                                <option value="${dm.maDM}">${dm.tenDM}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label small fw-bold text-uppercase text-muted">Nhà cung cấp</label>
                                        <input type="text" name="maNCC" class="form-control" placeholder="VD: Adidas">
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-uppercase text-muted">Mô tả</label>
                                    <textarea name="moTa" class="form-control" rows="4"></textarea>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-uppercase text-muted">Giá bán (VNĐ)</label>
                                    <div class="input-group">
                                        <input type="number" name="giaCoBan" class="form-control fw-bold text-success" step="1000" min="0" required>
                                        <span class="input-group-text">₫</span>
                                    </div>
                                </div>
                                
                                <div class="mb-3">
                                    <label class="form-label small fw-bold text-uppercase text-muted">File Ảnh (Tên)</label>
                                    <input type="text" name="hinhAnh" id="hinhAnhInput" class="form-control mb-2" placeholder="product.jpg" required>
                                    
                                    <div class="border rounded bg-light d-flex justify-content-center align-items-center" 
                                         style="height: 180px; overflow: hidden;">
                                        <img id="imagePreview" src="#" alt="Preview" 
                                             style="max-width: 100%; max-height: 100%; display: none;">
                                        <span id="previewText" class="text-muted small"><i class="fas fa-image me-1"></i> Preview</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-light" data-bs-dismiss="modal">Hủy bỏ</button>
                        <button type="submit" class="btn btn-primary px-4 fw-bold"><i class="fas fa-save me-2"></i> Lưu dữ liệu</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script src="https://cdn.datatables.net/1.11.5/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.11.5/js/dataTables.bootstrap5.min.js"></script>
    
    <script>
        $(document).ready(function() {
            // Kích hoạt DataTables cho bảng (tìm kiếm + phân trang tự động)
            $('#productTable').DataTable({
                "language": {
                    "url": "//cdn.datatables.net/plug-ins/1.11.5/i18n/vi.json"
                },
                "pageLength": 10,
                "lengthMenu": [5, 10, 25, 50]
            });

            // Preview ảnh
            const contextPath = "${pageContext.request.contextPath}";
            $('#hinhAnhInput').on('input', function() {
                const fileName = $(this).val();
                if (fileName) {
                    const imageUrl = contextPath + '/img/product/' + fileName;
                    $('#imagePreview').attr('src', imageUrl).show();
                    $('#previewText').hide();
                } else {
                    $('#imagePreview').hide();
                    $('#previewText').show();
                }
            });
        });
    </script>
</body>
</html>