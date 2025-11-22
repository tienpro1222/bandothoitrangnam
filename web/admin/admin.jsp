<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%
    Object userObj = session.getAttribute("user");
    Integer role = (Integer) session.getAttribute("role");
    if (userObj == null || role == null || (role != 2 && role != 1)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard | FashionMen</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="<c:url value='/css/bootstrap.min.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/adminstyle.css'/>">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>

    <jsp:include page="admin_sidebar.jsp" />
    
    <div class="main-content">
        <div class="page-header">
            <h2 class="page-title">Dashboard</h2>
            <div class="text-muted"><%= new java.text.SimpleDateFormat("dd 'tháng' MM, yyyy").format(new java.util.Date()) %></div>
        </div>

        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="card card-stat bg-primary-gradient h-100 p-3">
                    <div class="position-relative">
                        <h6 class="opacity-75 text-uppercase">Doanh thu tổng</h6>
                        <h2 class="fw-bold mt-2"><fmt:formatNumber value="${tongDoanhThu}" type="number" /> đ</h2>
                        <i class="fas fa-wallet icon-bg"></i>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-stat bg-success-gradient h-100 p-3">
                    <div class="position-relative">
                        <h6 class="opacity-75 text-uppercase">Đơn hàng</h6>
                        <h2 class="fw-bold mt-2">${tongSoDonHang}</h2>
                        <i class="fas fa-shopping-bag icon-bg"></i>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card card-stat bg-warning-gradient h-100 p-3">
                    <div class="position-relative">
                        <h6 class="opacity-75 text-uppercase">Khách hàng</h6>
                        <h2 class="fw-bold mt-2">${tongSoKhachHang}</h2>
                        <i class="fas fa-users icon-bg"></i>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-lg-8">
                <div class="card mb-4 shadow-sm">
                    <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
                        <h5 class="m-0 fw-bold text-dark"><i class="fas fa-chart-bar text-primary me-2"></i>Doanh thu</h5>
                        <div class="btn-group btn-group-sm" role="group">
                            <button type="button" class="btn btn-outline-primary active" onclick="updateRevenueChart('day', this)">7 Ngày</button>
                            <button type="button" class="btn btn-outline-primary" onclick="updateRevenueChart('month', this)">Tháng</button>
                            <button type="button" class="btn btn-outline-primary" onclick="updateRevenueChart('quarter', this)">Quý</button>
                        </div>
                    </div>
                    <div class="card-body">
                        <div style="height: 300px;"><canvas id="revenueChart"></canvas></div>
                    </div>
                </div>

                <div class="card shadow-sm">
                    <div class="card-header bg-white py-3">
                        <h5 class="m-0 fw-bold text-dark"><i class="fas fa-trophy text-warning me-2"></i>Top 5 Sản Phẩm Bán Chạy</h5>
                    </div>
                    <div class="card-body">
                        <div style="height: 250px;"><canvas id="topProductChart"></canvas></div>
                    </div>
                </div>
            </div>

            <div class="col-lg-4">
                <div class="card h-100 shadow-sm">
                    <div class="card-header bg-white py-3">
                        <h5 class="m-0 fw-bold text-dark"><i class="fas fa-adjust text-success me-2"></i>Tình trạng đơn hàng</h5>
                    </div>
                    <div class="card-body d-flex flex-column justify-content-center align-items-center">
                        <div style="height: 280px; width: 100%;"><canvas id="orderStatusChart"></canvas></div>
                        <div class="mt-3 text-center text-muted small fst-italic">
                            Tỷ lệ đơn hàng theo trạng thái xử lý hiện tại.
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>

    <script>
        // --- Dữ liệu từ Server ---
        const rawDataDay = {
            labels: [<c:forEach items="${dataDoanhThu}" var="i">'${i.ngay}',</c:forEach>],
            data: [<c:forEach items="${dataDoanhThu}" var="i">${i.tongDoanhThu},</c:forEach>]
        };
        const rawDataMonth = {
            labels: [<c:forEach items="${dataDoanhThuThang}" var="i">'${i.ngay}',</c:forEach>],
            data: [<c:forEach items="${dataDoanhThuThang}" var="i">${i.tongDoanhThu},</c:forEach>]
        };
        const rawDataQuarter = {
            labels: [<c:forEach items="${dataDoanhThuQuy}" var="i">'${i.ngay}',</c:forEach>],
            data: [<c:forEach items="${dataDoanhThuQuy}" var="i">${i.tongDoanhThu},</c:forEach>]
        };

        // Dữ liệu Top sản phẩm
        const topProductLabels = [<c:forEach items="${topSanPham}" var="p">'${p.tenSP}',</c:forEach>];
        const topProductData = [<c:forEach items="${topSanPham}" var="p">${p.soLuongBan},</c:forEach>];

        // Dữ liệu Trạng thái đơn hàng
        const statusLabels = [<c:forEach items="${dataTrangThai}" var="s">'${s.ngay}',</c:forEach>]; // Ngay o day la TenTrangThai
        const statusData = [<c:forEach items="${dataTrangThai}" var="s">${s.tongDoanhThu},</c:forEach>]; // tongDoanhThu o day la SoLuong

        // --- 1. Biểu đồ DOANH THU (Bar Chart) ---
        let revenueChartCtx = document.getElementById('revenueChart').getContext('2d');
        let revenueChart = new Chart(revenueChartCtx, {
            type: 'bar', // Dạng cột
            data: {
                labels: rawDataDay.labels,
                datasets: [{
                    label: 'Doanh thu',
                    data: rawDataDay.data,
                    backgroundColor: '#4e73df',
                    borderRadius: 5, // Bo góc cột
                    barPercentage: 0.6
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    y: { 
                        beginAtZero: true,
                        ticks: { callback: function(value) { return new Intl.NumberFormat('vi-VN', { notation: "compact" }).format(value) + 'đ'; } }
                    },
                    x: { grid: { display: false } }
                }
            }
        });

        function updateRevenueChart(type, btn) {
            // Active button style
            document.querySelectorAll('.btn-group button').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');

            // Update Data
            if(type === 'day') {
                revenueChart.data.labels = rawDataDay.labels;
                revenueChart.data.datasets[0].data = rawDataDay.data;
            } else if(type === 'month') {
                revenueChart.data.labels = rawDataMonth.labels;
                revenueChart.data.datasets[0].data = rawDataMonth.data;
            } else {
                revenueChart.data.labels = rawDataQuarter.labels;
                revenueChart.data.datasets[0].data = rawDataQuarter.data;
            }
            revenueChart.update();
        }

        // --- 2. Biểu đồ TRẠNG THÁI (Doughnut Chart) ---
        new Chart(document.getElementById('orderStatusChart'), {
            type: 'doughnut',
            data: {
                labels: statusLabels.length > 0 ? statusLabels : ["Chưa có đơn"],
                datasets: [{
                    data: statusData.length > 0 ? statusData : [1],
                    backgroundColor: ['#4e73df', '#1cc88a', '#f6c23e', '#e74a3b', '#858796'],
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { position: 'bottom', labels: { usePointStyle: true, padding: 20 } }
                },
                cutout: '70%', // Độ mỏng của vành khuyên
            }
        });

        // --- 3. Biểu đồ TOP SẢN PHẨM (Horizontal Bar) ---
        new Chart(document.getElementById('topProductChart'), {
            type: 'bar',
            data: {
                labels: topProductLabels,
                datasets: [{
                    label: 'Đã bán',
                    data: topProductData,
                    backgroundColor: 'rgba(28, 200, 138, 0.8)', // Màu xanh lá
                    borderColor: '#1cc88a',
                    borderWidth: 1,
                    borderRadius: 4,
                    barThickness: 20
                }]
            },
            options: {
                indexAxis: 'y', // QUAN TRỌNG: Chuyển thành biểu đồ ngang
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { beginAtZero: true, grid: { display: false } },
                    y: { grid: { display: false } }
                }
            }
        });
    </script>
</body>
</html>