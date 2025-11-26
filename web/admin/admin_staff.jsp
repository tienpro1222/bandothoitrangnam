<%@page import="model.NhanVien"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<%
    // Kiểm tra đăng nhập (Bảo mật)
    if (session.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Nhân sự</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
    
    <style>
        /* CSS cho icon con mắt */
        .toggle-password {
            cursor: pointer;
            z-index: 10;
        }
        /* CSS cho ô mật khẩu trong bảng để nhìn giống text thường */
        .table-password-input {
            background: transparent;
            border: none;
            outline: none;
            box-shadow: none;
            color: #6c757d; /* Màu xám text-muted */
            width: 100px;
            text-align: center;
        }
        .table-password-input:focus {
            background: transparent;
            box-shadow: none;
        }
    </style>
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h2 class="page-title m-0 fw-bold">👔 Quản lý Nhân sự</h2>
                <p class="text-muted m-0">Danh sách quản trị viên và nhân viên cửa hàng</p>
            </div>
            <button type="button" class="btn btn-primary shadow-sm" data-toggle="modal" data-target="#addStaffModal">
                <i class="fas fa-plus me-2"></i>Thêm nhân viên
            </button>
        </div>

        <c:if test="${not empty sessionScope.message}">
            <div class="alert alert-${sessionScope.messageType} alert-dismissible fade show shadow-sm" role="alert">
                <i class="fas fa-info-circle me-2"></i>${sessionScope.message}
                <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <% session.removeAttribute("message");
               session.removeAttribute("messageType"); %>
        </c:if>

        <div class="card shadow-sm border-0">
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="bg-light text-uppercase text-muted small">
                            <tr>
                                <th class="ps-4">Nhân viên</th>
                                <th>Liên hệ (Email)</th>
                                <th class="text-center">Vai trò</th>
                                <th class="text-center">Mật khẩu</th>
                                <th class="text-end pe-4">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${listNV}" var="nv">
                                <tr>
                                    <td class="ps-4">
                                        <div class="d-flex align-items-center">
                                            <div class="avatar-circle me-3" style="width: 40px; height: 40px; font-size: 1rem; background: #e2e8f0; color: #475569;">
                                                ${nv.hoTen.substring(0,1)}
                                            </div>
                                            <div>
                                                <div class="fw-bold text-dark">${nv.hoTen}</div>
                                                <small class="text-muted">Mã: ${nv.maNV}</small>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="text-muted">${nv.email}</td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${nv.role == 2}">
                                                <span class="badge bg-danger"><i class="fas fa-crown me-1"></i>Quản trị viên</span>
                                            </c:when>
                                            <c:when test="${nv.role == 1}">
                                                <span class="badge bg-primary"><i class="fas fa-user-tie me-1"></i>Nhân viên</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary">Khác</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    
                                    <td class="text-center">
                                        <div class="d-flex justify-content-center align-items-center">
                                            <input type="password" 
                                                   class="table-password-input" 
                                                   value="${nv.password}" 
                                                   id="pass-${nv.maNV}" 
                                                   readonly>
                                            
                                            <span class="toggle-password ms-2 text-muted" toggle="#pass-${nv.maNV}" title="Hiện/Ẩn">
                                                <i class="fas fa-eye"></i>
                                            </span>
                                        </div>
                                    </td>

                                    <td class="text-end pe-4">
                                        <button type="button" class="btn btn-light btn-sm text-primary shadow-sm me-2 btn-edit"
                                                data-toggle="modal" data-target="#editStaffModal"
                                                data-id="${nv.maNV}"
                                                data-name="${nv.hoTen}"
                                                data-email="${nv.email}"
                                                data-role="${nv.role}">
                                            <i class="fas fa-edit"></i>
                                        </button>

                                        <a href="QuanLyNhanVienServlet?action=delete&id=${nv.maNV}" 
                                           class="btn btn-light btn-sm text-danger shadow-sm" 
                                           onclick="return confirm('Bạn có chắc muốn xóa nhân viên [${nv.hoTen}] không?');" 
                                           title="Xóa">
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

    <div class="modal fade" id="addStaffModal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
            <div class="modal-content border-0 shadow-lg">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Thêm nhân viên mới</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                        <span aria-hidden="true">&times;</span>
                    </button>
                </div>
                <div class="modal-body p-4">
                    <form action="QuanLyNhanVienServlet" method="POST">
                        <input type="hidden" name="action" value="add">
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Mã Nhân Viên (*)</label>
                            <input type="text" name="maNV" class="form-control" placeholder="Ví dụ: nv99" required>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Họ và Tên</label>
                            <input type="text" name="hoTen" class="form-control" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Email (*)</label>
                            <input type="email" name="email" class="form-control" required>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Mật khẩu</label>
                                <div class="input-group">
                                    <input type="password" name="matKhau" class="form-control" id="addPassInput" required>
                                    <div class="input-group-append">
                                        <span class="input-group-text toggle-password" toggle="#addPassInput">
                                            <i class="fas fa-eye"></i>
                                        </span>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Vai trò</label>
                                <select name="role" class="form-select form-control">
                                    <option value="1">Nhân viên</option>
                                    <option value="2">Quản trị viên (Admin)</option>
                                </select>
                            </div>
                        </div>

                        <div class="d-grid mt-3">
                            <button type="submit" class="btn btn-primary fw-bold py-2 btn-block">
                                <i class="fas fa-save me-2"></i>Lưu Nhân Viên
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="modal fade" id="editStaffModal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
            <div class="modal-content border-0 shadow-lg">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Cập nhật thông tin</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                        <span aria-hidden="true">&times;</span>
                    </button>
                </div>
                <div class="modal-body p-4">
                    <form action="QuanLyNhanVienServlet" method="POST">
                        <input type="hidden" name="action" value="update">
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Mã Nhân Viên</label>
                            <input type="text" name="maNV" class="form-control bg-light" readonly>
                        </div>
                        
                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Họ và Tên</label>
                            <input type="text" name="hoTen" class="form-control" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label text-muted small fw-bold text-uppercase">Email</label>
                            <input type="email" name="email" class="form-control" required>
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Mật khẩu mới</label>
                                <div class="input-group">
                                    <input type="password" name="matKhau" class="form-control" id="editPassInput" placeholder="(Để trống nếu ko đổi)">
                                    <div class="input-group-append">
                                        <span class="input-group-text toggle-password" toggle="#editPassInput">
                                            <i class="fas fa-eye"></i>
                                        </span>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-6 mb-3">
                                <label class="form-label text-muted small fw-bold text-uppercase">Vai trò</label>
                                <select name="role" class="form-select form-control">
                                    <option value="1">Nhân viên</option>
                                    <option value="2">Quản trị viên (Admin)</option>
                                </select>
                            </div>
                        </div>

                        <div class="d-grid mt-3">
                            <button type="submit" class="btn btn-success fw-bold py-2 btn-block">
                                <i class="fas fa-save me-2"></i>Lưu Thay Đổi
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>

    <script>
        $(document).ready(function() {
            // 1. Xử lý nút Sửa (Điền dữ liệu vào modal)
            $('.btn-edit').click(function() {
                var id = $(this).data('id');
                var name = $(this).data('name');
                var email = $(this).data('email');
                var role = $(this).data('role');

                $('#editStaffModal input[name="maNV"]').val(id);
                $('#editStaffModal input[name="hoTen"]').val(name);
                $('#editStaffModal input[name="email"]').val(email);
                $('#editStaffModal select[name="role"]').val(role);
                $('#editStaffModal input[name="matKhau"]').val('');
            });

            // 2. Xử lý nút Ẩn/Hiện mật khẩu (Dùng chung cho cả Bảng và Modal)
            // Sử dụng sự kiện delegate 'on' để đảm bảo hoạt động tốt ngay cả khi DOM thay đổi
            $(document).on('click', '.toggle-password', function() {
                // Tìm input dựa trên thuộc tính 'toggle' của nút bấm
                var inputSelector = $(this).attr("toggle");
                var input = $(inputSelector);
                var icon = $(this).find("i");
                
                if (input.attr("type") === "password") {
                    input.attr("type", "text");
                    icon.removeClass("fa-eye").addClass("fa-eye-slash"); // Đổi icon thành mắt chéo
                } else {
                    input.attr("type", "password");
                    icon.removeClass("fa-eye-slash").addClass("fa-eye"); // Đổi lại icon mắt thường
                }
            });
        });
    </script>
</body>
</html>