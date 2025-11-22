<%-- web/admin/admin_feedback.jsp --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trung Tâm Hỗ Trợ | Admin Dashboard</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
</head>
<body>
    
    <jsp:include page="admin_sidebar.jsp" />

    <div class="main-content">
        
        <div class="page-header">
            <div>
                <h2 class="page-title">Hộp thư hỗ trợ</h2>
                <p class="text-muted mb-0">Quản lý và trả lời các câu hỏi từ khách hàng.</p>
            </div>
            <button onclick="location.reload()" class="btn btn-light text-primary">
                <i class="fas fa-sync-alt me-2"></i> Làm mới
            </button>
        </div>

        <div class="row mb-4">
            <div class="col-md-3">
                <div class="card p-3 d-flex flex-row align-items-center">
                    <div class="rounded-circle bg-primary bg-opacity-10 p-3 text-primary me-3">
                        <i class="fas fa-envelope fa-lg"></i>
                    </div>
                    <div>
                        <h5 class="mb-0 fw-bold">${listLienHe.size()}</h5>
                        <small class="text-muted">Tổng tin nhắn</small>
                    </div>
                </div>
            </div>
            </div>

        <div class="row">
            <div class="col-12">
                <c:if test="${empty listLienHe}">
                    <div class="text-center py-5 text-muted">
                        <i class="fas fa-inbox fa-3x mb-3 opacity-50"></i>
                        <p>Chưa có tin nhắn nào.</p>
                    </div>
                </c:if>

                <c:forEach items="${listLienHe}" var="lh">
                    <div class="card mb-3 ticket-card">
                        <div class="card-body">
                            <div class="d-flex flex-column flex-md-row justify-content-between">
                                <div class="d-flex mb-3 mb-md-0">
                                    <div class="avatar-circle me-3">
                                        ${lh.tenNguoiGui.charAt(0)}
                                    </div>
                                    <div>
                                        <h5 class="fw-bold mb-1 text-dark">${lh.tenNguoiGui}</h5>
                                        <div class="text-muted small mb-2">
                                            <i class="far fa-envelope me-1"></i> ${lh.email} 
                                            <span class="mx-2">•</span> 
                                            <i class="far fa-clock me-1"></i> <fmt:formatDate value="${lh.ngayGui}" pattern="HH:mm dd/MM/yyyy"/>
                                        </div>
                                        
                                        <div class="d-block d-md-none mb-2">
                                            <c:if test="${lh.trangThai == 2}"><span class="badge badge-soft-success">Đã hoàn thành</span></c:if>
                                            <c:if test="${lh.trangThai != 2}"><span class="badge badge-soft-warning">Đang chờ xử lý</span></c:if>
                                        </div>
                                    </div>
                                </div>

                                <div class="d-none d-md-block text-end">
                                    <c:if test="${lh.trangThai == 2}"><span class="badge badge-soft-success px-3 py-2">Đã trả lời <i class="fas fa-check ms-1"></i></span></c:if>
                                    <c:if test="${lh.trangThai != 2}"><span class="badge badge-soft-warning px-3 py-2">Chờ phản hồi <i class="fas fa-clock ms-1"></i></span></c:if>
                                </div>
                            </div>

                            <hr class="my-3 opacity-25">

                            <div class="message-bubble">
                                <p class="mb-0 text-dark">${lh.noiDung}</p>
                            </div>

                            <c:if test="${not empty lh.traLoi}">
                                <div class="message-bubble reply-bubble mt-3 ms-5">
                                    <div class="d-flex align-items-center mb-2">
                                        <i class="fas fa-headset me-2"></i> 
                                        <strong class="text-uppercase small">Admin Support</strong>
                                    </div>
                                    <p class="mb-0">${lh.traLoi}</p>
                                </div>
                            </c:if>

                            <div class="mt-3 text-end">
                                <c:if test="${lh.trangThai != 2}">
                                    <button class="btn btn-primary shadow-sm" data-toggle="modal" data-target="#replyModal${lh.maLienHe}">
                                        <i class="fas fa-reply me-1"></i> Trả lời ngay
                                    </button>
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <div class="modal fade" id="replyModal${lh.maLienHe}" tabindex="-1" role="dialog" aria-hidden="true">
                        <div class="modal-dialog modal-dialog-centered modal-lg">
                            <div class="modal-content">
                                <form action="QuanLyLienHeServlet" method="POST">
                                    <input type="hidden" name="action" value="reply">
                                    <input type="hidden" name="maLienHe" value="${lh.maLienHe}">
                                    
                                    <div class="modal-header">
                                        <h5 class="modal-title fw-bold text-primary"><i class="fas fa-paper-plane me-2"></i>Gửi phản hồi tới ${lh.tenNguoiGui}</h5>
                                        <button type="button" class="close text-muted" data-dismiss="modal" aria-label="Close" style="background:none; border:none; font-size:1.5rem;">
                                            <span aria-hidden="true">&times;</span>
                                        </button>
                                    </div>
                                    
                                    <div class="modal-body">
                                        <div class="mb-4">
                                            <label class="fw-bold text-uppercase small text-muted mb-2">Câu hỏi của khách:</label>
                                            <div class="p-3 bg-light rounded border border-light text-secondary fst-italic">
                                                "${lh.noiDung}"
                                            </div>
                                        </div>
                                        
                                        <div class="form-group">
                                            <label class="fw-bold text-uppercase small text-muted mb-2">Nội dung trả lời:</label>
                                            <textarea name="noiDungTraLoi" class="form-control" rows="6" required placeholder="Nhập câu trả lời chi tiết tại đây..."></textarea>
                                            <small class="text-muted mt-1 d-block text-end">Câu trả lời sẽ được gửi qua email cho khách hàng.</small>
                                        </div>
                                    </div>
                                    
                                    <div class="modal-footer">
                                        <button type="button" class="btn btn-light text-muted" data-dismiss="modal">Hủy bỏ</button>
                                        <button type="submit" class="btn btn-primary px-4">
                                            Gửi đi <i class="fas fa-arrow-right ms-1"></i>
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>

    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
</body>
</html>