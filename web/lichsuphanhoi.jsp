<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử hỗ trợ | Male-Fashion</title>
    
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/font-awesome.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/style.css'/>">
    
    <style>
        .support-card {
            border: 1px solid #eee; border-radius: 8px; margin-bottom: 20px; overflow: hidden;
        }
        .support-header {
            background: #f8f9fa; padding: 15px; border-bottom: 1px solid #eee;
            display: flex; justify-content: space-between; align-items: center;
        }
        .support-body { padding: 20px; }
        .admin-reply {
            background-color: #e8f4fd; padding: 15px; border-radius: 8px; margin-top: 15px;
            border-left: 4px solid #0d6efd;
        }
        .status-wait { color: #d63384; font-weight: bold; font-size: 0.9rem; }
        .status-done { color: #198754; font-weight: bold; font-size: 0.9rem; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="container py-5">
        <div class="row mb-4">
            <div class="col-12">
                <h3>Lịch sử yêu cầu hỗ trợ</h3>
                <p class="text-muted">Danh sách các câu hỏi bạn đã gửi và phản hồi từ quản trị viên.</p>
            </div>
        </div>

        <div class="row">
            <div class="col-lg-8 offset-lg-2">
                <c:if test="${empty listLienHe}">
                    <div class="text-center py-5">
                        <img src="<c:url value='/img/icon/search.png'/>" width="80" style="opacity: 0.5">
                        <p class="mt-3">Bạn chưa gửi yêu cầu hỗ trợ nào.</p>
                        <a href="contact.jsp" class="primary-btn mt-2">Gửi câu hỏi mới</a>
                    </div>
                </c:if>

                <c:forEach items="${listLienHe}" var="lh">
                    <div class="support-card shadow-sm">
                        <div class="support-header">
                            <div>
                                <strong><i class="fa fa-clock-o"></i> <fmt:formatDate value="${lh.ngayGui}" pattern="dd/MM/yyyy HH:mm"/></strong>
                            </div>
                            <div>
                                <c:choose>
                                    <c:when test="${lh.trangThai == 2}">
                                        <span class="status-done"><i class="fa fa-check-circle"></i> Đã trả lời</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="status-wait"><i class="fa fa-hourglass-half"></i> Chờ phản hồi</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <div class="support-body">
                            <p class="mb-2"><strong>Câu hỏi của bạn:</strong></p>
                            <p class="text-muted fst-italic">"${lh.noiDung}"</p>

                            <c:if test="${not empty lh.traLoi}">
                                <div class="admin-reply">
                                    <div class="d-flex align-items-center mb-2">
                                        <img src="<c:url value='/img/icon/user.png'/>" width="24" class="me-2">
                                        <strong>Admin phản hồi:</strong>
                                    </div>
                                    <div>${lh.traLoi}</div>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>

    <jsp:include page="footer.jsp" />
    <script src="<c:url value='/js/jquery-3.3.1.min.js'/>"></script>
    <script src="<c:url value='/js/bootstrap.min.js'/>"></script>
    <script src="<c:url value='/js/main.js'/>"></script>
</body>
</html>