<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Thống kê & Báo cáo | Shoe Shop Quản trị</title>

    <!-- Custom fonts for this template-->
    <link href="${pageContext.request.contextPath}/assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">
    <link href="https://fonts.googleapis.com/css?family=Nunito:200,200i,300,300i,400,400i,600,600i,700,700i,800,800i,900,900i" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5" rel="stylesheet">
    <style>
        .card-stat {
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }
        .card-stat:hover {
            transform: translateY(-3px);
            box-shadow: 0 0.5rem 1.5rem rgba(0, 0, 0, 0.15) !important;
        }
        .badge-rank {
            width: 26px;
            height: 26px;
            line-height: 26px;
            text-align: center;
            border-radius: 50%;
            display: inline-block;
            font-weight: bold;
            font-size: 13px;
        }
        .rank-1 { background-color: #ffd700; color: #856404; }
        .rank-2 { background-color: #c0c0c0; color: #383d41; }
        .rank-3 { background-color: #cd7f32; color: #ffffff; }
        .rank-other { background-color: #e9ecef; color: #495057; }
        .chart-area {
            position: relative;
            height: 320px;
            width: 100%;
        }
        .chart-pie {
            position: relative;
            height: 320px;
            width: 100%;
        }
    </style>
</head>

<body id="page-top">

    <!-- Page Wrapper -->
    <div id="wrapper">

        <!-- Sidebar -->
        <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

        <!-- Content Wrapper -->
        <div id="content-wrapper" class="d-flex flex-column">

            <!-- Main Content -->
            <div id="content">

                <!-- Topbar Header -->
                <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

                <!-- Begin Page Content -->
                <div class="container-fluid pt-4">
                    <c:if test="${not empty msgSuccess}">
                        <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                            <i class="fas fa-check-circle mr-2"></i>${msgSuccess}
                            <button type="button" class="close" data-dismiss="alert">&times;</button>
                        </div>
                    </c:if>
                    <c:if test="${not empty msgError}">
                        <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                            <i class="fas fa-exclamation-triangle mr-2"></i>${msgError}
                            <button type="button" class="close" data-dismiss="alert">&times;</button>
                        </div>
                    </c:if>

                    <!-- Page Heading -->
                    <div class="d-flex flex-wrap align-items-center justify-content-between mb-4" style="gap: 12px;">
                        <div>
                            <h1 class="h4 mb-1 font-weight-bold" style="color: var(--dx-fg);">
                                <i class="fas fa-chart-line text-primary mr-2"></i>Báo Cáo & Thống Kê Kinh Doanh
                            </h1>
                            <p class="text-muted small mb-0">Theo dõi doanh thu, lợi nhuận, sản phẩm bán chạy/chậm và hiệu suất nhân viên</p>
                        </div>
                        <div class="d-flex flex-wrap align-items-center" style="gap: 8px;">
                            <!-- Bộ lọc ngày đồng nhất 1 tông Indigo -->
                            <div class="btn-group shadow-sm" role="group">
                                <a href="${pageContext.request.contextPath}/admin/dashboard?days=7"
                                   class="btn btn-sm text-nowrap ${currentDaysFilter eq 7 ? 'btn-primary' : 'dx-btn-neutral'}">
                                    7 ngày
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/dashboard?days=30"
                                   class="btn btn-sm text-nowrap ${currentDaysFilter eq 30 ? 'btn-primary' : 'dx-btn-neutral'}">
                                    30 ngày
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/dashboard?days=365"
                                   class="btn btn-sm text-nowrap ${currentDaysFilter eq 365 ? 'btn-primary' : 'dx-btn-neutral'}">
                                    Năm nay
                                </a>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/dashboard?days=${currentDaysFilter}&format=xlsx"
                               class="btn btn-sm dx-btn-neutral text-nowrap">
                                <i class="fas fa-file-excel fa-sm mr-1 text-primary"></i>Xuất Excel
                            </a>
                            <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" class="d-inline m-0"
                                  onsubmit="var btn=this.querySelector('button[type=submit]'); btn.disabled=true; btn.innerHTML='<i class=\'fas fa-spinner fa-spin fa-sm mr-1\'></i>Đang gửi...';">
                                <input type="hidden" name="days" value="${currentDaysFilter}">
                                <button type="submit"
                                        class="btn btn-sm btn-primary text-nowrap"
                                        title="Tự động gửi báo cáo về email tất cả tài khoản Admin/Quản lý">
                                    <i class="fas fa-envelope fa-sm mr-1"></i>Gửi email
                                </button>
                            </form>
                            <button onclick="printDashboard()" class="btn btn-sm dx-btn-neutral text-nowrap">
                                <i class="fas fa-print fa-sm mr-1 text-muted"></i>In báo cáo
                            </button>
                        </div>
                    </div>

                    <!-- Content Row - 4 KPI Summary Cards (Đồng nhất 1 tông Indigo chuẩn DropX) -->
                    <div class="row">

                        <!-- Card: Doanh thu hôm nay -->
                        <div class="col-xl-3 col-md-6 mb-4">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Doanh thu hôm nay
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.doanhThuHomNay}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                            <div class="small text-muted mt-1 text-nowrap">
                                                <strong>${summary.donHangHomNay}</strong> hóa đơn &bull; <strong class="text-primary">${summary.soDoiGiayBanHomNay} đôi</strong>
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-calendar-day"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Card: Doanh thu tháng này -->
                        <div class="col-xl-3 col-md-6 mb-4">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Doanh thu tháng này
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.doanhThuThangNay}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                            <div class="small text-muted mt-1 text-nowrap">
                                                Tổng thu: <fmt:formatNumber value="${summary.tongDoanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-wallet"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Card: Lợi nhuận gộp -->
                        <div class="col-xl-3 col-md-6 mb-4">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Lợi nhuận gộp
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.tongLoiNhuan}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                            <div class="small text-muted mt-1 text-nowrap">
                                                Tỷ suất: <span class="badge" style="background: var(--dx-primary-50); color: var(--dx-primary);">${summary.tySuatLoiNhuan}%</span>
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-chart-pie"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Card: Tồn kho toàn hệ thống -->
                        <div class="col-xl-3 col-md-6 mb-4">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Tồn kho hệ thống
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                ${summary.tongTonKho} <small class="text-muted font-weight-normal">đôi còn tồn</small>
                                            </div>
                                            <div class="small text-muted mt-1 text-nowrap">
                                                Trị giá: <strong style="color: var(--dx-fg);"><fmt:formatNumber value="${summary.giaTriTonKho}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫</strong>
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-boxes"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>

                    <!-- Content Row - 2 Biểu đồ Chart.js -->
                    <div class="row">

                        <!-- Biểu đồ Doanh thu & Lợi nhuận (Area / Bar Chart) -->
                        <div class="col-xl-8 col-lg-7 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex flex-row align-items-center justify-content-between bg-white">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-chart-area mr-1"></i> Biểu Đồ Doanh Thu, Lợi Nhuận & Số Đôi Bán Mỗi Ngày
                                    </h6>
                                    <span class="badge badge-light border text-muted">Dữ liệu thực tế</span>
                                </div>
                                <div class="card-body">
                                    <div class="chart-area">
                                        <canvas id="revenueChart"></canvas>
                                    </div>
                                    <hr>
                                    <div class="small text-muted text-center">
                                        <span class="mr-3"><i class="fas fa-circle" style="color: #dc2626;"></i> Doanh thu thực tế (₫)</span>
                                        <span class="mr-3"><i class="fas fa-circle" style="color: #fca5a5;"></i> Lợi nhuận gộp (₫)</span>
                                        <span><i class="fas fa-circle" style="color: #374151;"></i> Số đôi giày bán (trục phải)</span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Biểu đồ Tỷ trọng doanh số theo nhân viên (Doughnut Chart) -->
                        <div class="col-xl-4 col-lg-5 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex flex-row align-items-center justify-content-between bg-white">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-user-friends mr-1"></i> Đóng Góp Doanh Số Nhân Viên
                                    </h6>
                                </div>
                                <div class="card-body">
                                    <div class="chart-pie pt-2 pb-2">
                                        <canvas id="employeePieChart"></canvas>
                                    </div>
                                    <hr>
                                    <div class="text-center small text-muted">
                                        Tỷ lệ % doanh số đóng góp của từng nhân sự bán hàng
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>

                    <!-- Content Row - Bảng Thống Kê Số Đôi Giày Bán Mỗi Ngày -->
                    <div class="row">
                        <div class="col-12 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex flex-row align-items-center justify-content-between bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-calendar-check mr-2 text-primary"></i> Thống Kê Số Đôi Giày Bán Mỗi Ngày & Chi Tiết Doanh Thu
                                    </h6>
                                    <span class="badge badge-primary px-2 py-1 font-weight-normal">
                                        <i class="fas fa-clock mr-1"></i> ${currentDaysFilter} ngày gần nhất
                                    </span>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover table-striped align-items-center mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th class="text-center" style="width: 60px;">STT</th>
                                                    <th><i class="far fa-calendar-alt mr-1"></i> Ngày bán</th>
                                                    <th class="text-center"><i class="fas fa-shoe-prints mr-1 text-warning"></i> Số đôi giày đã bán</th>
                                                    <th class="text-center"><i class="fas fa-receipt mr-1 text-info"></i> Số hóa đơn</th>
                                                    <th class="text-right"><i class="fas fa-coins mr-1 text-primary"></i> Doanh thu (VNĐ)</th>
                                                    <th class="text-right"><i class="fas fa-boxes mr-1 text-secondary"></i> Giá vốn (VNĐ)</th>
                                                    <th class="text-right"><i class="fas fa-chart-line mr-1 text-success"></i> Lợi nhuận gộp</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty revenueChartData}">
                                                        <c:forEach var="item" items="${revenueChartData}" varStatus="st">
                                                            <tr>
                                                                <td class="text-center font-weight-bold text-muted">${st.count}</td>
                                                                <td class="font-weight-bold text-dark">${item.thoiGian}</td>
                                                                <td class="text-center">
                                                                    <span class="badge badge-warning text-dark px-3 py-2 font-weight-bold" style="font-size: 13px;">
                                                                        <i class="fas fa-shoe-prints mr-1"></i> ${item.soLuongBan} đôi
                                                                    </span>
                                                                </td>
                                                                <td class="text-center font-weight-bold text-secondary">
                                                                    ${item.soDonHang} đơn
                                                                </td>
                                                                <td class="text-right font-weight-bold text-primary">
                                                                    <fmt:formatNumber value="${item.doanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-right text-muted font-weight-semibold">
                                                                    <fmt:formatNumber value="${item.giaVon}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-right font-weight-bold text-success">
                                                                    <fmt:formatNumber value="${item.loiNhuan}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="7" class="text-center py-4 text-muted">
                                                                Chưa ghi nhận dữ liệu bán hàng trong khoảng thời gian này.
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Content Row - Sản phẩm bán chạy & Bán chậm -->
                    <div class="row">

                        <!-- Bảng: Top sản phẩm bán chạy -->
                        <div class="col-xl-6 col-lg-12 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex align-items-center justify-content-between bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-success">
                                        <i class="fas fa-fire mr-1 text-danger"></i> Top Sản Phẩm Bán Chạy Nhất
                                    </h6>
                                    <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-sm btn-outline-success font-weight-bold">
                                        Xem tất cả <i class="fas fa-arrow-right ml-1"></i>
                                    </a>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover align-items-center mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th class="text-center" style="width: 50px;">Hạng</th>
                                                    <th>Sản phẩm</th>
                                                    <th class="text-center">Đã bán</th>
                                                    <th class="text-center">Còn tồn kho</th>
                                                    <th class="text-right">Doanh thu</th>
                                                    <th class="text-right">Lợi nhuận</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty topSellingProducts}">
                                                        <c:forEach var="p" items="${topSellingProducts}" varStatus="status">
                                                            <tr>
                                                                <td class="text-center align-middle">
                                                                    <span class="badge-rank ${status.index == 0 ? 'rank-1' : (status.index == 1 ? 'rank-2' : (status.index == 2 ? 'rank-3' : 'rank-other'))}">
                                                                        ${status.index + 1}
                                                                    </span>
                                                                </td>
                                                                <td class="align-middle">
                                                                    <div class="font-weight-bold text-dark">${p.tenSP}</div>
                                                                    <small class="text-muted">${p.maSP} &bull; ${p.thuongHieu}</small>
                                                                </td>
                                                                <td class="text-center align-middle font-weight-bold text-primary">
                                                                    ${p.tongDaBan} đôi
                                                                </td>
                                                                <td class="text-center align-middle font-weight-bold text-warning">
                                                                    <span class="badge badge-light border border-warning text-dark px-2 py-1">
                                                                        ${p.tonKhoHienTai} đôi
                                                                    </span>
                                                                </td>
                                                                <td class="text-right align-middle font-weight-bold text-dark">
                                                                    <fmt:formatNumber value="${p.tongDoanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-right align-middle font-weight-bold text-success">
                                                                    +<fmt:formatNumber value="${p.loiNhuan}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="6" class="text-center text-muted py-4">
                                                                <i class="fas fa-inbox fa-2x mb-2 d-block"></i> Chưa có dữ liệu giao dịch bán hàng
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Bảng: Top sản phẩm bán chậm (Cần xả hàng / Khuyến mãi) -->
                        <div class="col-xl-6 col-lg-12 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex align-items-center justify-content-between bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-warning">
                                        <i class="fas fa-hourglass-half mr-1 text-warning"></i> Sản Phẩm Bán Chậm (Cần Xả Kho)
                                    </h6>
                                    <a href="${pageContext.request.contextPath}/admin/vouchers" class="btn btn-sm btn-outline-warning font-weight-bold">
                                        <i class="fas fa-tag mr-1"></i> Tạo Voucher kích cầu
                                    </a>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover align-items-center mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th>Sản phẩm</th>
                                                    <th class="text-center">Đã bán</th>
                                                    <th class="text-center">Tồn kho</th>
                                                    <th class="text-right">Giá bán</th>
                                                    <th>Đánh giá / Khuyến nghị</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty slowSellingProducts}">
                                                        <c:forEach var="p" items="${slowSellingProducts}">
                                                            <tr>
                                                                <td class="align-middle">
                                                                    <div class="font-weight-bold text-dark">${p.tenSP}</div>
                                                                    <small class="text-muted">${p.maSP} &bull; ${p.thuongHieu}</small>
                                                                </td>
                                                                <td class="text-center align-middle">
                                                                    <span class="badge ${p.tongDaBan == 0 ? 'badge-danger' : 'badge-secondary'} px-2 py-1">
                                                                        ${p.tongDaBan} đôi
                                                                    </span>
                                                                </td>
                                                                <td class="text-center align-middle font-weight-bold text-warning">
                                                                    ${p.tonKhoHienTai} đôi
                                                                </td>
                                                                <td class="text-right align-middle">
                                                                    <fmt:formatNumber value="${p.giaBanHienTai}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="align-middle">
                                                                    <span class="small font-weight-bold ${p.tongDaBan == 0 ? 'text-danger' : 'text-warning'}">
                                                                        <i class="fas fa-exclamation-circle mr-1"></i>${p.danhGia}
                                                                    </span>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="5" class="text-center text-muted py-4">
                                                                Không có sản phẩm nào ứ đọng tồn kho
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>

                    <!-- Content Row - Doanh số nhân viên & Cảnh báo tồn kho -->
                    <div class="row">

                        <!-- Bảng: Doanh thu theo nhân viên -->
                        <div class="col-xl-6 col-lg-12 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex align-items-center justify-content-between bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-user-check mr-1 text-primary"></i> Hiệu Suất Bán Hàng Nhân Viên
                                    </h6>
                                    <a href="${pageContext.request.contextPath}/admin/employees" class="btn btn-sm btn-outline-primary font-weight-bold">
                                        Quản lý nhân sự
                                    </a>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover align-items-center mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th>Nhân viên</th>
                                                    <th class="text-center">Số hóa đơn</th>
                                                    <th class="text-right">Tổng doanh số</th>
                                                    <th style="width: 140px;">Tỷ trọng</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty employeeRevenues}">
                                                        <c:forEach var="emp" items="${employeeRevenues}">
                                                            <tr>
                                                                <td class="align-middle">
                                                                    <div class="font-weight-bold text-dark">${emp.hoTen}</div>
                                                                    <small class="badge badge-secondary">${emp.maNhanVien}</small>
                                                                </td>
                                                                <td class="text-center align-middle font-weight-bold text-dark">
                                                                    ${emp.soHoaDon} đơn
                                                                </td>
                                                                <td class="text-right align-middle font-weight-bold text-primary">
                                                                    <fmt:formatNumber value="${emp.tongDoanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="align-middle">
                                                                    <div class="d-flex align-items-center">
                                                                        <span class="mr-2 small font-weight-bold">${emp.tyLeDongGop}%</span>
                                                                        <div class="progress flex-grow-1" style="height: 6px;">
                                                                            <div class="progress-bar bg-primary" role="progressbar" style="width: ${emp.tyLeDongGop}%;"></div>
                                                                        </div>
                                                                    </div>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="4" class="text-center text-muted py-4">Chưa có giao dịch nào được ghi nhận</td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Bảng: Cảnh báo hàng tồn kho sắp hết -->
                        <div class="col-xl-6 col-lg-12 mb-4">
                            <div class="card shadow mb-4">
                                <div class="card-header py-3 d-flex align-items-center justify-content-between bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-danger">
                                        <i class="fas fa-exclamation-triangle mr-1 text-danger"></i> Cảnh Báo Sản Phẩm Sắp Hết Hàng (&le; 15 đôi)
                                    </h6>
                                    <a href="${pageContext.request.contextPath}/admin/inventory" class="btn btn-sm btn-outline-danger font-weight-bold">
                                        <i class="fas fa-plus-circle mr-1"></i> Nhập thêm kho
                                    </a>
                                </div>
                                <div class="card-body p-0">
                                    <div class="table-responsive">
                                        <table class="table table-hover align-items-center mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th>Phiên bản sản phẩm</th>
                                                    <th class="text-center">Màu &bull; Size</th>
                                                    <th class="text-center">Còn lại</th>
                                                    <th class="text-right">Giá bán</th>
                                                    <th class="text-center">Tình trạng</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty inventoryAlerts}">
                                                        <c:forEach var="item" items="${inventoryAlerts}">
                                                            <tr>
                                                                <td class="align-middle">
                                                                    <div class="font-weight-bold text-dark">${item.tenSP}</div>
                                                                    <small class="text-muted">Mã: ${item.maSP}</small>
                                                                </td>
                                                                <td class="text-center align-middle">
                                                                    <span class="badge badge-light border">${item.mauSac}</span>
                                                                    <span class="badge badge-light border">Size ${item.kichCo}</span>
                                                                </td>
                                                                <td class="text-center align-middle font-weight-bold text-danger" style="font-size: 15px;">
                                                                    ${item.soLuongTon}
                                                                </td>
                                                                <td class="text-right align-middle">
                                                                    <fmt:formatNumber value="${item.giaBan}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-center align-middle">
                                                                    <span class="badge ${item.soLuongTon <= 5 ? 'badge-danger' : 'badge-warning'} px-2 py-1">
                                                                        ${item.mucDo}
                                                                    </span>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr>
                                                            <td colspan="5" class="text-center text-success py-4">
                                                                <i class="fas fa-check-circle fa-2x mb-2 d-block"></i> Tất cả sản phẩm trong kho đều có số lượng an toàn!
                                                            </td>
                                                        </tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>

                </div>
                <!-- /.container-fluid -->

            </div>
            <!-- End of Main Content -->

            <!-- Footer -->
            <jsp:include page="/WEB-INF/views/admin/layout/footer.jsp"/>

        </div>
        <!-- End of Content Wrapper -->

    </div>
    <!-- End of Page Wrapper -->

    <!-- Scroll to Top Button-->
    <a class="scroll-to-top rounded" href="#page-top">
        <i class="fas fa-angle-up"></i>
    </a>

    <!-- Bootstrap core JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/vendor/bootstrap/js/bootstrap.bundle.min.js"></script>

    <!-- Core plugin JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery-easing/jquery.easing.min.js"></script>

    <!-- SB Admin 2 scripts -->
    <script src="${pageContext.request.contextPath}/assets/js/sb-admin-2.min.js"></script>

    <!-- Chart.js plugin -->
    <script src="${pageContext.request.contextPath}/assets/vendor/chart.js/Chart.min.js"></script>

    <!-- Script khởi tạo biểu đồ -->
    <script>
        function printDashboard() {
            const originalTitle = document.title;
            document.title = 'Bao-cao-thong-ke-Shoe-Shop';
            window.print();
            document.title = originalTitle;
        }

        // Thiết lập font chữ & màu sắc chuẩn DropX Admin cho Chart.js
        Chart.defaults.global.defaultFontFamily = 'Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif';
        Chart.defaults.global.defaultFontColor = '#6b7280';

        function numberFormat(number) {
            return new Intl.NumberFormat('vi-VN').format(number) + ' đ';
        }

        // 1. Biểu đồ Doanh thu, Lợi nhuận & Số đôi giày bán mỗi ngày (Dual Axis)
        var chartLabels = ${chartLabelsJson};
        var chartRevenues = ${chartRevenuesJson};
        var chartProfits = ${chartProfitsJson};
        var chartQuantities = ${chartQuantitiesJson};

        var ctxRevenue = document.getElementById("revenueChart").getContext('2d');
        var revenueChart = new Chart(ctxRevenue, {
            type: 'bar',
            data: {
                labels: chartLabels.length > 0 ? chartLabels : ["Chưa có dữ liệu"],
                datasets: [
                    {
                        label: "Doanh thu",
                        backgroundColor: "#dc2626",
                        hoverBackgroundColor: "#b91c1c",
                        borderColor: "#dc2626",
                        data: chartRevenues.length > 0 ? chartRevenues : [0],
                        maxBarThickness: 32,
                        yAxisID: 'y-axis-currency',
                        order: 2
                    },
                    {
                        label: "Lợi nhuận gộp",
                        backgroundColor: "#fca5a5",
                        hoverBackgroundColor: "#f87171",
                        borderColor: "#fca5a5",
                        data: chartProfits.length > 0 ? chartProfits : [0],
                        maxBarThickness: 32,
                        yAxisID: 'y-axis-currency',
                        order: 3
                    },
                    {
                        label: "Số đôi giày bán (đôi)",
                        type: 'line',
                        borderColor: '#374151',
                        backgroundColor: 'rgba(55, 65, 81, 0.12)',
                        pointBackgroundColor: '#374151',
                        pointBorderColor: '#ffffff',
                        pointHoverBackgroundColor: '#ffffff',
                        pointHoverBorderColor: '#374151',
                        pointRadius: 5,
                        pointHoverRadius: 7,
                        borderWidth: 3,
                        fill: false,
                        data: chartQuantities.length > 0 ? chartQuantities : [0],
                        yAxisID: 'y-axis-quantity',
                        order: 1
                    }
                ]
            },
            options: {
                maintainAspectRatio: false,
                layout: {
                    padding: { left: 10, right: 25, top: 25, bottom: 0 }
                },
                scales: {
                    xAxes: [{
                        gridLines: { display: false, drawBorder: false },
                        ticks: { maxTicksLimit: 12 }
                    }],
                    yAxes: [
                        {
                            id: 'y-axis-currency',
                            position: 'left',
                            ticks: {
                                min: 0,
                                maxTicksLimit: 6,
                                padding: 10,
                                callback: function(value) { return numberFormat(value); }
                            },
                            gridLines: {
                                color: "rgb(234, 236, 244)",
                                zeroLineColor: "rgb(234, 236, 244)",
                                drawBorder: false,
                                borderDash: [2],
                                zeroLineBorderDash: [2]
                            }
                        },
                        {
                            id: 'y-axis-quantity',
                            position: 'right',
                            gridLines: { display: false },
                            ticks: {
                                min: 0,
                                maxTicksLimit: 5,
                                padding: 10,
                                callback: function(value) { return value + ' đôi'; }
                            }
                        }
                    ]
                },
                legend: { display: true, position: 'top' },
                tooltips: {
                    titleMarginBottom: 10,
                    titleFontColor: '#6e707e',
                    titleFontSize: 14,
                    backgroundColor: "rgb(255,255,255)",
                    bodyFontColor: "#858796",
                    borderColor: '#dddfeb',
                    borderWidth: 1,
                    xPadding: 15,
                    yPadding: 15,
                    displayColors: true,
                    caretPadding: 10,
                    callbacks: {
                        label: function(tooltipItem, chart) {
                            var datasetLabel = chart.datasets[tooltipItem.datasetIndex].label || '';
                            if (tooltipItem.datasetIndex === 2) {
                                return datasetLabel + ': ' + tooltipItem.yLabel + ' đôi';
                            }
                            return datasetLabel + ': ' + numberFormat(tooltipItem.yLabel);
                        }
                    }
                }
            }
        });

        // 2. Biểu đồ tròn Nhân viên
        var empLabels = ${empLabelsJson};
        var empRevenues = ${empRevenuesJson};

        var colorPalette = ['#dc2626', '#fca5a5', '#374151', '#f87171', '#991b1b', '#fecaca', '#6b7280', '#ef4444'];

        var ctxEmp = document.getElementById("employeePieChart").getContext('2d');
        var empPieChart = new Chart(ctxEmp, {
            type: 'doughnut',
            data: {
                labels: empLabels.length > 0 ? empLabels : ["Chưa có dữ liệu"],
                datasets: [{
                    data: empRevenues.length > 0 ? empRevenues : [1],
                    backgroundColor: colorPalette.slice(0, empLabels.length > 0 ? empLabels.length : 1),
                    hoverBorderColor: "rgba(234, 236, 244, 1)"
                }]
            },
            options: {
                maintainAspectRatio: false,
                tooltips: {
                    backgroundColor: "rgb(255,255,255)",
                    bodyFontColor: "#858796",
                    borderColor: '#dddfeb',
                    borderWidth: 1,
                    xPadding: 15,
                    yPadding: 15,
                    displayColors: false,
                    caretPadding: 10,
                    callbacks: {
                        label: function(tooltipItem, data) {
                            var label = data.labels[tooltipItem.index] || '';
                            var val = data.datasets[0].data[tooltipItem.index];
                            return label + ': ' + numberFormat(val);
                        }
                    }
                },
                legend: { display: true, position: 'bottom' },
                cutoutPercentage: 70
            }
        });
    </script>

</body>

</html>
