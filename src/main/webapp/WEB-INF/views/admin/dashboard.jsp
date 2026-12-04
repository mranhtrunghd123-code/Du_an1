<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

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
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css" rel="stylesheet">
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
            height: 280px;
            width: 100%;
        }
        .chart-empty {
            position: absolute;
            inset: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #8792a2;
            font-size: .9rem;
            pointer-events: none;
        }
        .dashboard-filter {
            border: 1px solid #e6eaf2;
            border-radius: .75rem;
            background: #fff;
            box-shadow: 0 .15rem .8rem rgba(31, 45, 61, .05);
        }
        .dashboard-filter label {
            color: #5b6472;
            font-size: .78rem;
            font-weight: 700;
            margin-bottom: .35rem;
        }
        .dashboard-filter .form-control,
        .dash-date-display[readonly] {
            height: 38px;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background: #ffffff !important;
            background-color: #ffffff !important;
            color: #111827 !important;
            font-size: 13px;
        }
        .dash-date-input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .dash-date-input-wrap .dash-date-display {
            padding-right: 30px;
            cursor: pointer;
        }
        .dash-date-icon {
            position: absolute;
            right: 10px;
            color: #6b7280;
            font-size: 13px;
            pointer-events: none;
        }
        .dash-date-input-wrap:focus-within .dash-date-icon {
            color: #dc2626;
        }
        .dashboard-filter .select2-container {
            width: 100% !important;
        }
        .dashboard-filter .select2-container .select2-selection--single {
            height: 38px !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background-color: #ffffff !important;
            display: flex !important;
            align-items: center;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .dashboard-filter .select2-container--default.select2-container--open .select2-selection--single,
        .dashboard-filter .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
            outline: none;
        }
        .dashboard-filter .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 36px !important;
            padding-left: 11px !important;
            padding-right: 26px !important;
            color: #111827 !important;
            font-size: 13px !important;
        }
        .dashboard-filter .select2-container--default .select2-selection--single .select2-selection__placeholder {
            color: #4b5563 !important;
        }
        .dashboard-filter .select2-container--default .select2-selection--single .select2-selection__clear {
            margin-right: 18px;
            color: #9ca3af;
            font-size: 15px;
        }
        .dashboard-filter .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 36px !important;
            right: 6px !important;
        }
        .select2-dropdown {
            border: 1px solid #dc2626 !important;
            border-radius: 8px !important;
            box-shadow: 0 10px 26px rgba(15, 23, 42, 0.14) !important;
            overflow: hidden;
            z-index: 1090 !important;
        }
        .select2-dropdown.select2-dropdown--below {
            margin-top: -38px !important;
        }
        .select2-search--dropdown {
            padding: 0 !important;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }
        .select2-container--default .select2-search--dropdown .select2-search__field {
            border: none !important;
            border-radius: 0 !important;
            height: 37px !important;
            padding: 0 11px !important;
            font-size: 13px !important;
            color: #111827 !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-results__option {
            font-size: 12.5px !important;
            padding: 7px 11px !important;
        }
        .select2-container--default .select2-results__option--highlighted.select2-results__option--selectable {
            background-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .select2-container--default .select2-results__option--selected {
            background-color: #fef2f2 !important;
            color: #dc2626 !important;
            font-weight: 600;
        }
        /* Crimson Flatpickr Calendar */
        .flatpickr-calendar {
            width: auto !important;
            box-sizing: content-box !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 12px !important;
            box-shadow: 0 14px 32px rgba(15, 23, 42, 0.16) !important;
            margin-top: 8px !important;
            padding: 8px 10px 10px !important;
            font-family: inherit !important;
            z-index: 1095 !important;
        }
        .flatpickr-calendar::before,
        .flatpickr-calendar::after {
            display: none !important;
        }
        .flatpickr-day {
            border-radius: 8px !important;
            font-size: 13px !important;
            font-weight: 500;
            height: 34px !important;
            line-height: 34px !important;
        }
        .flatpickr-day:hover {
            background: #fef2f2 !important;
            border-color: #fecaca !important;
            color: #dc2626 !important;
        }
        .flatpickr-day.today {
            border-color: #dc2626 !important;
            color: #dc2626 !important;
            font-weight: 700;
        }
        .flatpickr-day.selected,
        .flatpickr-day.startRange,
        .flatpickr-day.endRange,
        .flatpickr-day.selected:hover,
        .flatpickr-day.startRange:hover,
        .flatpickr-day.endRange:hover {
            background: #dc2626 !important;
            border-color: #dc2626 !important;
            color: #ffffff !important;
            font-weight: 700;
        }
        .flatpickr-day.inRange {
            background: #fee2e2 !important;
            border-color: #fee2e2 !important;
            color: #991b1b !important;
            box-shadow: -5px 0 0 #fee2e2, 5px 0 0 #fee2e2 !important;
            border-radius: 0 !important;
        }
        .flatpickr-day.startRange {
            border-radius: 8px 0 0 8px !important;
        }
        .flatpickr-day.endRange {
            border-radius: 0 8px 8px 0 !important;
        }
        .flatpickr-day.startRange.endRange {
            border-radius: 8px !important;
        }
        /* KPI compact fit at 1280px */
        .card-stat .dx-kpi-icon {
            width: 34px;
            height: 34px;
            font-size: 14px;
        }
        .card-stat .h5 {
            font-size: 1.02rem !important;
        }
        /* Full-width Overview Cards (Employee Revenue & Product Overview) */
        .dash-ov-card {
            background: #ffffff;
            border: 1px solid #cbd5e1 !important;
            border-radius: 14px !important;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.05) !important;
            margin-bottom: 18px;
            overflow: hidden;
        }
        .dash-ov-header {
            padding: 13px 18px;
            border-bottom: 1px solid #cbd5e1;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #ffffff;
        }
        .dash-ov-filters {
            padding: 12px 18px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            flex-wrap: wrap;
            align-items: flex-end;
            gap: 10px;
            background: #ffffff;
        }
        .dash-ov-search-pill {
            display: flex;
            align-items: center;
            height: 36px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            overflow: hidden;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .dash-ov-search-pill:focus-within {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .dash-ov-search-pill i {
            padding: 0 8px 0 11px;
            color: #9ca3af;
            font-size: 13px;
        }
        .dash-ov-search-pill:focus-within i {
            color: #dc2626;
        }
        .dash-ov-search-pill input {
            flex: 1;
            min-width: 0;
            height: 100%;
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
            background: transparent;
            padding: 0 10px 0 2px;
            font-size: 13px;
            color: #111827;
        }
        .dash-ov-filters .select2-container {
            width: 100% !important;
        }
        .dash-ov-filters .select2-container--default .select2-selection--single {
            height: 36px !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background: #ffffff !important;
            display: flex !important;
            align-items: center;
        }
        .dash-ov-filters .select2-container--default.select2-container--open .select2-selection--single,
        .dash-ov-filters .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
        }
        .dash-ov-filters .select2-container--default .select2-selection--single .select2-selection__rendered {
            line-height: 34px !important;
            font-size: 13px !important;
            color: #111827 !important;
            padding-left: 10px !important;
        }
        .dash-ov-filters .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 34px !important;
            right: 6px !important;
        }
        .dash-ov-table thead th {
            background: #f8fafc !important;
            color: #374151 !important;
            font-size: 11.5px !important;
            font-weight: 700 !important;
            border-bottom: 1px solid #cbd5e1 !important;
            padding: 11px 14px !important;
            white-space: nowrap;
        }
        .dash-ov-table tbody td {
            padding: 12px 14px !important;
            font-size: 13px;
            border-bottom: 1px solid #e2e8f0 !important;
            vertical-align: middle;
        }
        .dash-ov-footer {
            padding: 12px 18px;
            border-top: 1px solid #e2e8f0;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #ffffff;
        }
        .dash-ov-footer select.form-select,
        #empOvPageSize,
        #prodOvPageSize {
            outline: none !important;
            box-shadow: none !important;
            border: 1px solid #cbd5e1 !important;
        }
        .dash-ov-footer select.form-select:focus,
        .dash-ov-footer select.form-select:focus-visible,
        #empOvPageSize:focus,
        #empOvPageSize:focus-visible,
        #prodOvPageSize:focus,
        #prodOvPageSize:focus-visible {
            outline: none !important;
            border-color: #94a3b8 !important;
            box-shadow: none !important;
        }
        .dash-ov-pg-btn {
            min-width: 32px;
            height: 32px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            color: #374151;
            font-size: 12.5px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0 8px;
            cursor: pointer;
        }
        .dash-ov-pg-btn.active {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .dash-ov-pg-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
        }
        .dashboard-table-card {
            border: 1px solid #e8ebf2;
            border-radius: .75rem;
            overflow: hidden;
            box-shadow: 0 .2rem .9rem rgba(31, 45, 61, .06) !important;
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
                            <p class="text-muted small mb-0">Theo dõi doanh thu, lợi nhuận theo thương hiệu, sản phẩm bán chạy/chậm và hiệu suất nhân viên</p>
                        </div>
                        <div class="d-flex flex-wrap align-items-center" style="gap: 8px;">
                            <a href="${pageContext.request.contextPath}/admin/dashboard?fromDate=${fromDateFilter}&amp;toDate=${toDateFilter}&amp;brandId=${selectedBrandId}&amp;overviewPeriod=${overviewPeriodFilter}&amp;datePreset=${datePresetFilter}&amp;chartYear=${chartYearFilter}&amp;format=xlsx"
                               class="btn btn-sm dx-btn-neutral text-nowrap">
                                <i class="fas fa-file-excel fa-sm mr-1 text-primary"></i>Xuất Excel
                            </a>
                            <form action="${pageContext.request.contextPath}/admin/dashboard" method="post" class="d-inline m-0"
                                  onsubmit="var btn=this.querySelector('button[type=submit]'); btn.disabled=true; btn.innerHTML='<i class=\'fas fa-spinner fa-spin fa-sm mr-1\'></i>Đang gửi...';">
                                <input type="hidden" name="days" value="${currentDaysFilter}">
                                <input type="hidden" name="fromDate" value="${fromDateFilter}">
                                <input type="hidden" name="toDate" value="${toDateFilter}">
                                <input type="hidden" name="brandId" value="${selectedBrandId}">
                                <input type="hidden" name="chartYear" value="${chartYearFilter}">
                                <input type="hidden" name="overviewPeriod" value="${overviewPeriodFilter}">
                                <input type="hidden" name="datePreset" value="${datePresetFilter}">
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

                    <c:if test="${not empty error}">
                        <div class="alert alert-danger shadow-sm" role="alert">${error}</div>
                    </c:if>
                    <c:if test="${not empty filterError}">
                        <div class="alert alert-warning shadow-sm" role="alert">${filterError}</div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/admin/dashboard" method="get"
                          class="dashboard-filter p-3 p-lg-4 mb-4" id="dashboardFilter">
                        <div class="d-flex flex-wrap align-items-center justify-content-between mb-3" style="gap: 10px;">
                            <div class="font-weight-bold text-dark">
                                <i class="fas fa-filter mr-2 text-primary"></i>Bộ lọc tổng quan
                            </div>
                            <div class="d-flex flex-wrap" style="gap: 6px;">
                                <button type="button" class="btn btn-sm ${datePresetFilter eq 'today' ? 'btn-primary active' : 'btn-outline-secondary'}"
                                        aria-pressed="${datePresetFilter eq 'today'}" onclick="applyDashboardPreset('today')">Hôm nay</button>
                                <button type="button" class="btn btn-sm ${datePresetFilter eq 'last7' ? 'btn-primary active' : 'btn-outline-secondary'}"
                                        aria-pressed="${datePresetFilter eq 'last7'}" onclick="applyDashboardPreset('last7')">7 ngày qua</button>
                                <button type="button" class="btn btn-sm ${datePresetFilter eq 'thisMonth' ? 'btn-primary active' : 'btn-outline-secondary'}"
                                        aria-pressed="${datePresetFilter eq 'thisMonth'}" onclick="applyDashboardPreset('thisMonth')">Tháng này</button>
                                <button type="button" class="btn btn-sm ${datePresetFilter eq 'lastMonth' ? 'btn-primary active' : 'btn-outline-secondary'}"
                                        aria-pressed="${datePresetFilter eq 'lastMonth'}" onclick="applyDashboardPreset('lastMonth')">Tháng trước</button>
                                <button type="button" class="btn btn-sm ${datePresetFilter eq 'thisYear' ? 'btn-primary active' : 'btn-outline-secondary'}"
                                        aria-pressed="${datePresetFilter eq 'thisYear'}" onclick="applyDashboardPreset('thisYear')">Năm này</button>
                            </div>
                        </div>
                        <div class="row align-items-end position-relative" id="dashDateRangeGroup">
                            <input type="text" id="dashDateAnchor" style="position: absolute; left: 12px; bottom: 0; width: 1px; height: 38px; opacity: 0; pointer-events: none; border: 0; padding: 0;" tabindex="-1" aria-hidden="true">
                            <input type="hidden" id="fromDate" name="fromDate" value="${fromDateFilter}">
                            <input type="hidden" id="toDate" name="toDate" value="${toDateFilter}">
                            <div class="col-xl-2 col-md-6 mb-3 mb-xl-0">
                                <label for="fromDateDisplay">Từ ngày</label>
                                <div class="dash-date-input-wrap">
                                    <input type="text" id="fromDateDisplay" class="form-control dash-date-display" placeholder="dd/mm/yyyy" readonly>
                                    <i class="fas fa-calendar-alt dash-date-icon"></i>
                                </div>
                            </div>
                            <div class="col-xl-2 col-md-6 mb-3 mb-xl-0">
                                <label for="toDateDisplay">Đến ngày</label>
                                <div class="dash-date-input-wrap">
                                    <input type="text" id="toDateDisplay" class="form-control dash-date-display" placeholder="dd/mm/yyyy" readonly>
                                    <i class="fas fa-calendar-alt dash-date-icon"></i>
                                </div>
                            </div>
                            <div class="col-xl-2 col-md-6 mb-3 mb-xl-0">
                                <label for="overviewPeriod">Tổng quan</label>
                                <select id="overviewPeriod" name="overviewPeriod" class="form-control dashboard-period-select"
                                        data-placeholder="Tổng quan" data-search-placeholder="Nhập kiểu xem..."
                                        onchange="applyDashboardPeriod(this.value)">
                                    <option value="day" ${overviewPeriodFilter eq 'day' ? 'selected' : ''}>Theo ngày</option>
                                    <option value="week" ${overviewPeriodFilter eq 'week' ? 'selected' : ''}>Theo tuần</option>
                                    <option value="month" ${overviewPeriodFilter eq 'month' ? 'selected' : ''}>Theo tháng</option>
                                </select>
                            </div>
                            <div class="col-xl-3 col-md-6 mb-3 mb-xl-0">
                                <label for="brandId">Thương hiệu</label>
                                <select name="brandId" id="brandId" class="form-control dashboard-brand-select"
                                        data-placeholder="Tất cả thương hiệu" data-search-placeholder="Nhập thương hiệu...">
                                    <option value=""></option>
                                    <c:forEach var="brand" items="${brands}">
                                        <option value="${brand.thuongHieuID}"
                                                ${selectedBrandId eq brand.thuongHieuID ? 'selected' : ''}>
                                            <c:out value="${brand.tenThuongHieu}"/> (<c:out value="${brand.maThuongHieu}"/>)
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-xl-3 col-md-6 d-flex mb-3 mb-xl-0" style="gap:8px;">
                                <button type="submit" class="btn btn-primary flex-grow-1">
                                    <i class="fas fa-filter mr-1"></i>Lọc
                                </button>
                                <a href="${pageContext.request.contextPath}/admin/dashboard"
                                   class="btn dx-btn-neutral text-nowrap" title="Xóa bộ lọc" aria-label="Đặt lại bộ lọc">
                                    <i class="fas fa-undo mr-1"></i>Đặt lại
                                </a>
                            </div>
                        </div>
                        <input type="hidden" name="chartYear" value="${chartYearFilter}">
                        <input type="hidden" name="datePreset" id="datePreset" value="${datePresetFilter}">
                        <div class="small text-muted mt-1">Để trống ngày để xem số liệu hôm nay.</div>
                    </form>

                    <!-- KPI cards -->
                    <div class="row">
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Tổng doanh thu
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.tongDoanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-coins"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Tiền mặt
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.doanhThuTienMat}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-money-bill-wave"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Chuyển khoản
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                <fmt:formatNumber value="${summary.doanhThuChuyenKhoan}" type="currency" currencySymbol="" maxFractionDigits="0"/>&nbsp;₫
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-university"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">
                                                Số đơn hàng
                                            </div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                ${summary.tongDonHang}
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-receipt"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">Sản phẩm đã bán</div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                ${summary.soSanPhamDaBan} <small class="text-muted font-weight-normal">đôi</small>
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-shoe-prints"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-2 col-md-4 col-sm-6 mb-3">
                            <div class="card border-left-primary h-100 card-stat">
                                <div class="card-body py-3 px-3">
                                    <div class="d-flex align-items-center justify-content-between">
                                        <div class="pr-2" style="min-width: 0;">
                                            <div class="text-xs font-weight-bold text-primary text-uppercase mb-1">Khách hàng mới</div>
                                            <div class="h5 mb-0 font-weight-bold text-nowrap" style="color: var(--dx-fg); font-size: 1.15rem;">
                                                ${summary.khachHangMoi}
                                            </div>
                                        </div>
                                        <span class="dx-kpi-icon"><i class="fas fa-user-plus"></i></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Doanh thu theo tháng và hiệu quả thương hiệu -->
                    <div class="row">
                        <div class="col-xl-7 col-lg-7 mb-4">
                            <div class="card dashboard-table-card h-100">
                                <div class="card-header py-3 d-flex flex-wrap align-items-center justify-content-between bg-white" style="gap: 10px;">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-chart-line mr-1"></i> Doanh thu theo tháng
                                    </h6>
                                    <div class="d-flex align-items-center" style="gap: 8px;">
                                        <form action="${pageContext.request.contextPath}/admin/dashboard" method="get" class="m-0">
                                            <input type="hidden" name="fromDate" value="${fromDateFilter}">
                                            <input type="hidden" name="toDate" value="${toDateFilter}">
                                            <input type="hidden" name="brandId" value="${selectedBrandId}">
                                            <input type="hidden" name="overviewPeriod" value="${overviewPeriodFilter}">
                                            <input type="hidden" name="datePreset" value="${datePresetFilter}">
                                            <label for="chartYear" class="sr-only">Năm thống kê biểu đồ</label>
                                            <select name="chartYear" id="chartYear" class="form-control form-control-sm"
                                                    onchange="this.form.submit()" aria-label="Năm thống kê biểu đồ">
                                                <c:forEach begin="2000" end="${currentYear}" var="yearOption">
                                                    <option value="${yearOption}" ${chartYearFilter == yearOption ? 'selected' : ''}>
                                                        ${yearOption}
                                                    </option>
                                                </c:forEach>
                                            </select>
                                        </form>
                                        <div class="btn-group btn-group-sm" role="group" aria-label="Kiểu biểu đồ doanh thu">
                                            <button type="button" class="btn btn-primary" id="monthlyBarButton"
                                                    onclick="setMonthlyChartType('bar')">Cột</button>
                                            <button type="button" class="btn btn-outline-primary" id="monthlyLineButton"
                                                    onclick="setMonthlyChartType('line')">Đường</button>
                                        </div>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div class="chart-area">
                                        <canvas id="monthlyRevenueChart"></canvas>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-5 col-lg-5 mb-4">
                            <div class="card dashboard-table-card h-100">
                                <div class="card-header py-3 d-flex flex-wrap align-items-center justify-content-between bg-white" style="gap: 8px;">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-tags mr-1"></i> Hiệu quả theo thương hiệu
                                    </h6>
                                    <div class="d-flex align-items-center" style="gap: 8px;">
                                        <div class="btn-group btn-group-sm" role="group" aria-label="Kiểu biểu đồ thương hiệu">
                                            <button type="button" class="btn btn-primary" id="brandPieButton"
                                                    onclick="setBrandChartType('pie')">Tròn</button>
                                            <button type="button" class="btn btn-outline-primary" id="brandLineButton"
                                                    onclick="setBrandChartType('line')">Đường</button>
                                        </div>
                                        <select id="brandMetric" class="form-control form-control-sm" style="width: auto;"
                                                aria-label="Chỉ số hiệu quả thương hiệu">
                                            <option value="profit">Theo lợi nhuận</option>
                                            <option value="revenue">Theo doanh thu</option>
                                            <option value="quantity">Theo số lượng</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div class="chart-area">
                                        <canvas id="brandPerformanceChart"></canvas>
                                        <c:if test="${empty brandPerformance}">
                                            <div class="chart-empty">Chưa có thương hiệu để thống kê</div>
                                        </c:if>
                                    </div>
                                    <div class="small text-muted text-center mt-2">
                                        Khoảng thời gian: <c:choose><c:when test="${empty fromDateFilter}">Hôm nay</c:when><c:otherwise>${fromDateFilter} – ${toDateFilter}</c:otherwise></c:choose>
                                    </div>
                                    <div id="brandPieProfitNote" class="small text-muted text-center mt-1" style="display: none;">
                                        Biểu đồ tròn thể hiện độ lớn lợi nhuận; giá trị âm vẫn có dấu trong chú giải.
                                    </div>
                                    <div class="table-responsive mt-3">
                                        <table class="table table-sm table-hover mb-0">
                                            <thead class="thead-light">
                                                <tr>
                                                    <th>Thương hiệu</th>
                                                    <th class="text-right">Lợi nhuận</th>
                                                    <th class="text-right">Doanh thu</th>
                                                    <th class="text-right">Đã bán</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:choose>
                                                    <c:when test="${not empty brandPerformance}">
                                                        <c:forEach var="brandStat" items="${brandPerformance}">
                                                            <tr>
                                                                <td class="font-weight-bold"><c:out value="${brandStat.thuongHieu}"/></td>
                                                                <td class="text-right">
                                                                    <fmt:formatNumber value="${brandStat.loiNhuan}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-right">
                                                                    <fmt:formatNumber value="${brandStat.doanhThu}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                                </td>
                                                                <td class="text-right">${brandStat.soLuongBan}</td>
                                                            </tr>
                                                        </c:forEach>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <tr><td colspan="4" class="text-center text-muted">Chưa có thông số trong khoảng thời gian này.</td></tr>
                                                    </c:otherwise>
                                                </c:choose>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Chi tiết doanh thu theo kỳ -->
                    <div class="row">
                        <div class="col-12 mb-4">
                            <div class="card dashboard-table-card">
                                <div class="card-header py-3 bg-white border-bottom">
                                    <h6 class="m-0 font-weight-bold text-primary">
                                        <i class="fas fa-calendar-check mr-2"></i> Chi tiết doanh thu theo kỳ
                                    </h6>
                                </div>
                                <div class="card-body pb-2">
                                    <div class="row">
                                        <div class="col-xl-3 col-md-6 mb-3">
                                            <div class="p-3 rounded border-left-primary bg-light h-100">
                                                <div class="small text-muted text-uppercase font-weight-bold">Hôm nay</div>
                                                <div class="h5 mb-0 mt-2 font-weight-bold text-primary">
                                                    <fmt:formatNumber value="${summary.doanhThuHomNay}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-xl-3 col-md-6 mb-3">
                                            <div class="p-3 rounded border-left-success bg-light h-100">
                                                <div class="small text-muted text-uppercase font-weight-bold">Tuần này</div>
                                                <div class="h5 mb-0 mt-2 font-weight-bold text-success">
                                                    <fmt:formatNumber value="${summary.doanhThuTuanNay}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-xl-3 col-md-6 mb-3">
                                            <div class="p-3 rounded border-left-warning bg-light h-100">
                                                <div class="small text-muted text-uppercase font-weight-bold">Tháng này</div>
                                                <div class="h5 mb-0 mt-2 font-weight-bold text-warning">
                                                    <fmt:formatNumber value="${summary.doanhThuThangNay}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                </div>
                                            </div>
                                        </div>
                                        <div class="col-xl-3 col-md-6 mb-3">
                                            <div class="p-3 rounded border-left-info bg-light h-100">
                                                <div class="small text-muted text-uppercase font-weight-bold">Năm này</div>
                                                <div class="h5 mb-0 mt-2 font-weight-bold text-info">
                                                    <fmt:formatNumber value="${summary.doanhThuNamNay}" type="currency" currencySymbol="" maxFractionDigits="0"/> đ
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- TỔNG QUAN DOANH THU NHÂN VIÊN -->
                    <div class="dash-ov-card" id="empOverviewCard">
                        <div class="dash-ov-header">
                            <div class="d-flex align-items-center" style="gap: 8px;">
                                <i class="fas fa-users text-danger"></i>
                                <span class="font-weight-bold text-dark" style="font-size: 14.5px;">Tổng quan doanh thu nhân viên</span>
                                <span class="badge rounded-pill" id="empOvCountBadge" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-size: 11.5px; padding: 4px 10px;">
                                    ${not empty employeeRevenues ? fn:length(employeeRevenues) : 0} nhân viên
                                </span>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/dashboard?fromDate=${fromDateFilter}&amp;toDate=${toDateFilter}&amp;brandId=${selectedBrandId}&amp;overviewPeriod=${overviewPeriodFilter}&amp;datePreset=${datePresetFilter}&amp;chartYear=${chartYearFilter}&amp;format=xlsx&amp;section=employees"
                               class="btn btn-sm btn-outline-danger font-weight-semibold" style="border-radius: 8px; border-color: #fecaca;">
                                <i class="fas fa-file-excel mr-1"></i> Xuất Excel
                            </a>
                        </div>
                        <div class="dash-ov-filters">
                            <div class="flex-grow-1" style="min-width: 220px;">
                                <label class="small font-weight-bold text-muted mb-1 d-block">Tìm nhân viên</label>
                                <div class="dash-ov-search-pill">
                                    <i class="fas fa-search"></i>
                                    <input type="text" id="empOvSearch" placeholder="Mã hoặc tên nhân viên" oninput="renderEmpOverview(true)">
                                </div>
                            </div>
                            <div style="width: 240px; max-width: 100%;">
                                <label class="small font-weight-bold text-muted mb-1 d-block">Sắp xếp</label>
                                <select id="empOvSort" class="form-control dash-ov-select2" data-search-placeholder="Nhập kiểu sắp xếp..." onchange="renderEmpOverview(true)">
                                    <option value="rev_desc">Doanh thu cao nhất</option>
                                    <option value="rev_asc">Doanh thu thấp nhất</option>
                                    <option value="ord_desc">Nhiều đơn hàng nhất</option>
                                    <option value="share_desc">Tỷ trọng cao nhất</option>
                                </select>
                            </div>
                            <button type="button" onclick="resetEmpOverview()" class="btn btn-outline-secondary d-inline-flex align-items-center" style="height: 36px; border-radius: 8px; border-color: #cbd5e1; font-size: 13px;">
                                <i class="fas fa-sync-alt mr-1"></i> Reset
                            </button>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover align-items-center mb-0 dash-ov-table" id="empOverviewTable">
                                <thead>
                                    <tr>
                                        <th class="text-center" style="width: 60px;">STT</th>
                                        <th style="width: 140px;">Mã nhân viên</th>
                                        <th>Nhân viên</th>
                                        <th class="text-center" style="width: 120px;">Đơn hàng</th>
                                        <th class="text-center" style="width: 130px;">Tỷ trọng</th>
                                        <th class="text-right" style="width: 160px;">Doanh thu</th>
                                    </tr>
                                </thead>
                                <tbody id="empOvTbody">
                                    <c:forEach var="emp" items="${employeeRevenues}" varStatus="loop">
                                        <tr class="emp-ov-row"
                                            data-code="${emp.maNhanVien}"
                                            data-name="${emp.hoTen}"
                                            data-orders="${emp.soHoaDon}"
                                            data-share="${emp.tyLeDongGop}"
                                            data-rev="${emp.tongDoanhThu}">
                                            <td class="text-center text-muted font-weight-bold emp-ov-stt">${loop.index + 1}</td>
                                            <td>
                                                <span class="badge bg-light text-dark border px-2 py-1" style="border-radius: 6px; font-weight: 600;">${emp.maNhanVien}</span>
                                            </td>
                                            <td>
                                                <div class="d-flex align-items-center" style="gap: 10px;">
                                                    <div class="d-inline-flex align-items-center justify-content-center rounded" style="width: 34px; height: 34px; background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;">
                                                        <i class="fas fa-user-tie" style="font-size: 13px;"></i>
                                                    </div>
                                                    <div>
                                                        <div class="font-weight-bold text-dark">${emp.hoTen}</div>
                                                        <small class="text-muted">${emp.adminRole ? 'Quản lý' : 'Nhân viên bán hàng'}</small>
                                                    </div>
                                                </div>
                                            </td>
                                            <td class="text-center font-weight-bold text-dark">${emp.soHoaDon}</td>
                                            <td class="text-center font-weight-semibold text-muted">${emp.tyLeDongGop}%</td>
                                            <td class="text-right font-weight-bold text-dark">
                                                <fmt:formatNumber value="${emp.tongDoanhThu}" type="number" maxFractionDigits="0"/> đ
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty employeeRevenues}">
                                        <tr class="emp-ov-empty">
                                            <td colspan="6" class="text-center text-muted py-4">Chưa có giao dịch nhân viên nào trong khoảng thời gian này</td>
                                        </tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                        <div class="dash-ov-footer">
                            <div class="d-flex align-items-center" style="gap: 8px;">
                                <select id="empOvPageSize" class="form-select form-select-sm" style="width: 74px; height: 32px; padding: 0 26px 0 12px !important; font-size: 13px; font-weight: 600; color: #111827; border-color: #cbd5e1; border-radius: 8px;" onchange="renderEmpOverview(true)">
                                    <option value="5" selected>5</option>
                                    <option value="10">10</option>
                                    <option value="20">20</option>
                                </select>
                                <span class="small text-muted" id="empOvSummary"></span>
                            </div>
                            <div class="d-flex align-items-center" id="empOvPagination" style="gap: 4px;"></div>
                        </div>
                    </div>

                    <!-- TỔNG QUAN SẢN PHẨM -->
                    <div class="dash-ov-card" id="prodOverviewCard">
                        <div class="dash-ov-header">
                            <div class="d-flex align-items-center" style="gap: 8px;">
                                <i class="fas fa-box-open text-danger"></i>
                                <span class="font-weight-bold text-dark" style="font-size: 14.5px;">Tổng quan sản phẩm</span>
                                <span class="badge rounded-pill" id="prodOvCountBadge" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-size: 11.5px; padding: 4px 10px;">0 sản phẩm</span>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/dashboard?fromDate=${fromDateFilter}&amp;toDate=${toDateFilter}&amp;brandId=${selectedBrandId}&amp;overviewPeriod=${overviewPeriodFilter}&amp;datePreset=${datePresetFilter}&amp;chartYear=${chartYearFilter}&amp;format=xlsx&amp;section=products"
                               class="btn btn-sm btn-outline-danger font-weight-semibold" style="border-radius: 8px; border-color: #fecaca;">
                                <i class="fas fa-file-excel mr-1"></i> Xuất Excel
                            </a>
                        </div>
                        <div class="dash-ov-filters">
                            <div class="flex-grow-1" style="min-width: 220px;">
                                <label class="small font-weight-bold text-muted mb-1 d-block">Lọc trong bảng</label>
                                <div class="dash-ov-search-pill">
                                    <i class="fas fa-search"></i>
                                    <input type="text" id="prodOvSearch" placeholder="Mã, tên hoặc thương hiệu" oninput="renderProdOverview(true)">
                                </div>
                            </div>
                            <div style="width: 190px; max-width: 100%;">
                                <label class="small font-weight-bold text-muted mb-1 d-block">Tồn kho</label>
                                <select id="prodOvStock" class="form-control dash-ov-select2" data-placeholder="Tất cả tồn kho" data-search-placeholder="Nhập trạng thái kho..." onchange="renderProdOverview(true)">
                                    <option value="">Tất cả tồn kho</option>
                                    <option value="in_stock">Còn hàng (&gt; 0)</option>
                                    <option value="low_stock">Sắp hết (&le; 5)</option>
                                    <option value="out_stock">Hết hàng (0)</option>
                                </select>
                            </div>
                            <div style="width: 210px; max-width: 100%;">
                                <label class="small font-weight-bold text-muted mb-1 d-block">Sắp xếp</label>
                                <select id="prodOvSort" class="form-control dash-ov-select2" data-search-placeholder="Nhập kiểu sắp xếp..." onchange="renderProdOverview(true)">
                                    <option value="sold_desc">Bán chạy nhất</option>
                                    <option value="sold_asc">Bán chậm nhất</option>
                                    <option value="rev_desc">Doanh thu cao nhất</option>
                                    <option value="stock_asc">Tồn kho thấp nhất</option>
                                </select>
                            </div>
                            <button type="button" onclick="resetProdOverview()" class="btn btn-outline-secondary d-inline-flex align-items-center" style="height: 36px; border-radius: 8px; border-color: #cbd5e1; font-size: 13px;">
                                <i class="fas fa-sync-alt mr-1"></i> Reset
                            </button>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover align-items-center mb-0 dash-ov-table" id="prodOverviewTable">
                                <thead>
                                    <tr>
                                        <th class="text-center" style="width: 60px;">STT</th>
                                        <th style="width: 130px;">Mã sản phẩm</th>
                                        <th>Tên sản phẩm</th>
                                        <th style="width: 150px;">Thương hiệu</th>
                                        <th class="text-center" style="width: 110px;">Đã bán</th>
                                        <th class="text-right" style="width: 160px;">Doanh thu</th>
                                        <th class="text-center" style="width: 120px;">Tồn kho</th>
                                    </tr>
                                </thead>
                                <tbody id="prodOvTbody">
                                    <c:forEach var="p" items="${topSellingProducts}">
                                        <tr class="prod-ov-row"
                                            data-code="${p.maSP}"
                                            data-name="${p.tenSP}"
                                            data-brand="${p.thuongHieu}"
                                            data-sold="${p.tongDaBan}"
                                            data-rev="${p.tongDoanhThu}"
                                            data-stock="${p.tonKhoHienTai}">
                                            <td class="text-center text-muted font-weight-bold prod-ov-stt"></td>
                                            <td><span class="badge bg-light text-dark border px-2 py-1" style="border-radius: 6px; font-weight: 600;">${p.maSP}</span></td>
                                            <td class="font-weight-bold text-dark">${p.tenSP}</td>
                                            <td class="text-muted">${p.thuongHieu}</td>
                                            <td class="text-center font-weight-bold text-dark">${p.tongDaBan}</td>
                                            <td class="text-right font-weight-bold text-danger"><fmt:formatNumber value="${p.tongDoanhThu}" type="number" maxFractionDigits="0"/> đ</td>
                                            <td class="text-center"><span class="badge ${p.tonKhoHienTai <= 5 ? 'badge-danger' : 'badge-light border'} px-2 py-1">${p.tonKhoHienTai}</span></td>
                                        </tr>
                                    </c:forEach>
                                    <c:forEach var="sp" items="${slowSellingProducts}">
                                        <tr class="prod-ov-row"
                                            data-code="${sp.maSP}"
                                            data-name="${sp.tenSP}"
                                            data-brand="${sp.thuongHieu}"
                                            data-sold="${sp.tongDaBan}"
                                            data-rev="0"
                                            data-stock="${sp.tonKhoHienTai}">
                                            <td class="text-center text-muted font-weight-bold prod-ov-stt"></td>
                                            <td><span class="badge bg-light text-dark border px-2 py-1" style="border-radius: 6px; font-weight: 600;">${sp.maSP}</span></td>
                                            <td class="font-weight-bold text-dark">${sp.tenSP}</td>
                                            <td class="text-muted">${sp.thuongHieu}</td>
                                            <td class="text-center font-weight-bold text-dark">${sp.tongDaBan}</td>
                                            <td class="text-right font-weight-bold text-muted">0 đ</td>
                                            <td class="text-center"><span class="badge ${sp.tonKhoHienTai <= 5 ? 'badge-danger' : 'badge-light border'} px-2 py-1">${sp.tonKhoHienTai}</span></td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                        <div class="dash-ov-footer">
                            <div class="d-flex align-items-center" style="gap: 8px;">
                                <select id="prodOvPageSize" class="form-select form-select-sm" style="width: 74px; height: 32px; padding: 0 26px 0 12px !important; font-size: 13px; font-weight: 600; color: #111827; border-color: #cbd5e1; border-radius: 8px;" onchange="renderProdOverview(true)">
                                    <option value="5" selected>5</option>
                                    <option value="10">10</option>
                                    <option value="20">20</option>
                                </select>
                                <span class="small text-muted" id="prodOvSummary"></span>
                            </div>
                            <div class="d-flex align-items-center" id="prodOvPagination" style="gap: 4px;"></div>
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
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <!-- Script khởi tạo biểu đồ -->
    <script>
        function printDashboard() {
            const originalTitle = document.title;
            document.title = 'Bao-cao-thong-ke-Shoe-Shop';
            window.print();
            document.title = originalTitle;
        }

        function toDateInputValue(date) {
            var year = date.getFullYear();
            var month = String(date.getMonth() + 1).padStart(2, '0');
            var day = String(date.getDate()).padStart(2, '0');
            return year + '-' + month + '-' + day;
        }

        function submitDashboardFilters() {
            var form = document.getElementById('dashboardFilter');
            if (form.requestSubmit) {
                form.requestSubmit();
            } else {
                form.submit();
            }
        }

        function applyDashboardPeriod(period) {
            var today = new Date();
            var fromDate = new Date(today.getFullYear(), today.getMonth(), today.getDate());
            var toDate = new Date(fromDate);
            if (period === 'week') {
                fromDate.setDate(fromDate.getDate() - 6);
            } else if (period === 'month') {
                fromDate = new Date(today.getFullYear(), today.getMonth(), 1);
            }
            document.getElementById('fromDate').value = toDateInputValue(fromDate);
            document.getElementById('toDate').value = toDateInputValue(toDate);
            document.getElementById('datePreset').value =
                period === 'week' ? 'last7' : (period === 'month' ? 'thisMonth' : 'today');
            submitDashboardFilters();
        }

        function applyDashboardPreset(preset) {
            var today = new Date();
            var fromDate = new Date(today.getFullYear(), today.getMonth(), today.getDate());
            var toDate = new Date(fromDate);
            var period = 'day';

            if (preset === 'last7') {
                fromDate.setDate(fromDate.getDate() - 6);
                period = 'week';
            } else if (preset === 'thisMonth') {
                fromDate = new Date(today.getFullYear(), today.getMonth(), 1);
                period = 'month';
            } else if (preset === 'lastMonth') {
                toDate = new Date(today.getFullYear(), today.getMonth(), 0);
                fromDate = new Date(toDate.getFullYear(), toDate.getMonth(), 1);
                period = 'month';
            } else if (preset === 'thisYear') {
                fromDate = new Date(today.getFullYear(), 0, 1);
                period = 'month';
            }

            document.getElementById('fromDate').value = toDateInputValue(fromDate);
            document.getElementById('toDate').value = toDateInputValue(toDate);
            document.getElementById('overviewPeriod').value = period;
            document.getElementById('datePreset').value = preset;
            submitDashboardFilters();
        }

        ['fromDate', 'toDate'].forEach(function(id) {
            document.getElementById(id).addEventListener('change', function() {
                document.getElementById('datePreset').value = 'custom';
            });
        });

        // Thiết lập font chữ & màu sắc chuẩn DropX Admin cho Chart.js
        Chart.defaults.global.defaultFontFamily = 'Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif';
        Chart.defaults.global.defaultFontColor = '#6b7280';

        function numberFormat(number) {
            return new Intl.NumberFormat('vi-VN').format(number) + ' đ';
        }

        var monthlyLabels = ${monthlyLabelsJson};
        var monthlyRevenues = ${monthlyRevenuesJson};
        var monthlyRevenueChart;

        function setMonthlyChartType(type) {
            if (monthlyRevenueChart) {
                monthlyRevenueChart.destroy();
            }
            monthlyRevenueChart = new Chart(document.getElementById("monthlyRevenueChart").getContext('2d'), {
                type: type,
                data: {
                    labels: monthlyLabels,
                    datasets: [{
                        label: "Doanh thu",
                        data: monthlyRevenues,
                        backgroundColor: type === 'line' ? "rgba(59, 91, 219, .12)" : "rgba(59, 91, 219, .78)",
                        hoverBackgroundColor: "#304fc4",
                        borderColor: "#3b5bdb",
                        borderWidth: type === 'line' ? 3 : 1,
                        pointBackgroundColor: "#3b5bdb",
                        pointRadius: type === 'line' ? 3 : 0,
                        fill: type === 'line',
                        maxBarThickness: 30
                    }]
                },
                options: {
                    maintainAspectRatio: false,
                    scales: {
                        xAxes: [{
                            gridLines: { display: false, drawBorder: false }
                        }],
                        yAxes: [{
                            ticks: {
                                beginAtZero: true,
                                maxTicksLimit: 6,
                                padding: 8,
                                callback: function(value) {
                                    return value >= 1000000
                                        ? (value / 1000000).toLocaleString('vi-VN') + ' tr'
                                        : new Intl.NumberFormat('vi-VN').format(value);
                                }
                            },
                            gridLines: {
                                color: "rgba(148, 163, 184, .18)",
                                drawBorder: false
                            }
                        }]
                    },
                    legend: { display: false },
                    tooltips: {
                        backgroundColor: "#1f2937",
                        xPadding: 12,
                        yPadding: 10,
                        callbacks: {
                            label: function(tooltipItem) {
                                return 'Doanh thu: ' + numberFormat(tooltipItem.yLabel);
                            }
                        }
                    }
                }
            });
            document.getElementById('monthlyBarButton').className =
                type === 'bar' ? 'btn btn-primary' : 'btn btn-outline-primary';
            document.getElementById('monthlyLineButton').className =
                type === 'line' ? 'btn btn-primary' : 'btn btn-outline-primary';
        }

        setMonthlyChartType('bar');

        var brandLabels = ${brandLabelsJson};
        var brandProfits = ${brandProfitsJson};
        var brandRevenues = ${brandRevenuesJson};
        var brandQuantities = ${brandQuantitiesJson};
        var brandColors = ['#3b5bdb', '#20a779', '#f59f00', '#e64980', '#7950f2', '#0ca678', '#748ffc'];
        var brandMetric = document.getElementById('brandMetric');
        var brandPerformanceChart;
        var brandChartType = 'pie';

        function getBrandMetricData() {
            if (brandMetric.value === 'revenue') {
                return brandRevenues;
            }
            if (brandMetric.value === 'quantity') {
                return brandQuantities;
            }
            return brandProfits;
        }

        function formatBrandMetric(value) {
            return brandMetric.value === 'quantity'
                ? new Intl.NumberFormat('vi-VN').format(value) + ' đôi'
                : numberFormat(value);
        }

        function setBrandChartType(type) {
            brandChartType = type;
            if (brandPerformanceChart) {
                brandPerformanceChart.destroy();
            }
            var metricData = getBrandMetricData();
            var chartData = type === 'pie' && brandMetric.value === 'profit'
                ? metricData.map(function(value) { return Math.abs(value); })
                : metricData;
            document.getElementById('brandPieProfitNote').style.display =
                type === 'pie' && brandMetric.value === 'profit'
                    && brandProfits.some(function(value) { return value < 0; })
                    ? 'block'
                    : 'none';
            brandPerformanceChart = new Chart(document.getElementById("brandPerformanceChart").getContext('2d'), {
                type: type,
                data: {
                    labels: brandLabels,
                    datasets: [{
                        label: brandMetric.options[brandMetric.selectedIndex].text,
                        data: chartData,
                        backgroundColor: type === 'pie'
                            ? brandLabels.map(function(_, index) {
                                return brandColors[index % brandColors.length];
                            })
                            : "rgba(59, 91, 219, .18)",
                        borderColor: type === 'pie' ? "#fff" : "#3b5bdb",
                        borderWidth: type === 'pie' ? 2 : 3,
                        pointBackgroundColor: "#3b5bdb",
                        pointRadius: 3,
                        fill: type === 'line',
                        lineTension: .25
                    }]
                },
                options: {
                    maintainAspectRatio: false,
                    scales: type === 'line' ? {
                        xAxes: [{
                            gridLines: { display: false, drawBorder: false }
                        }],
                        yAxes: [{
                            ticks: {
                                beginAtZero: true,
                                callback: function(value) {
                                    return brandMetric.value === 'quantity'
                                        ? new Intl.NumberFormat('vi-VN').format(value)
                                        : (Math.abs(value) >= 1000000
                                            ? (value / 1000000).toLocaleString('vi-VN') + ' tr'
                                            : new Intl.NumberFormat('vi-VN').format(value));
                                }
                            },
                            gridLines: { color: "rgba(148, 163, 184, .18)", drawBorder: false }
                        }]
                    } : {},
                    legend: type === 'pie' ? {
                        display: true,
                        position: 'bottom',
                        labels: { boxWidth: 10, padding: 12, fontSize: 10 }
                    } : { display: false },
                    tooltips: {
                        backgroundColor: "#1f2937",
                        callbacks: {
                            label: function(tooltipItem, data) {
                                var index = tooltipItem.index;
                                var value = metricData[index];
                                return (data.labels[index] || '') + ': ' + formatBrandMetric(value);
                            }
                        }
                    }
                }
            });
            document.getElementById('brandPieButton').className =
                type === 'pie' ? 'btn btn-primary' : 'btn btn-outline-primary';
            document.getElementById('brandLineButton').className =
                type === 'line' ? 'btn btn-primary' : 'btn btn-outline-primary';
        }

        setBrandChartType('pie');

        brandMetric.addEventListener('change', function() {
            setBrandChartType(brandChartType);
        });

        function stripVietnameseAccents(str) {
            return (str || '').toString().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase();
        }

        if (window.jQuery && jQuery.fn && jQuery.fn.select2) {
            jQuery('.dashboard-brand-select, .dashboard-period-select, .dash-ov-select2').each(function() {
                var $el = jQuery(this);
                var isBrand = $el.hasClass('dashboard-brand-select');
                $el.select2({
                    width: '100%',
                    placeholder: $el.data('placeholder') || '',
                    allowClear: isBrand,
                    language: {
                        noResults: function() { return 'Không tìm thấy kết quả'; }
                    },
                    matcher: function(params, data) {
                        if (jQuery.trim(params.term) === '') return data;
                        if (typeof data.text === 'undefined' || (!data.id && data.id !== '')) return null;
                        if (stripVietnameseAccents(data.text).indexOf(stripVietnameseAccents(params.term)) > -1) {
                            return data;
                        }
                        return null;
                    }
                }).on('select2:open', function() {
                    var hint = $el.data('search-placeholder') || 'Tìm kiếm...';
                    setTimeout(function() {
                        var field = document.querySelector('.select2-container--open .select2-search__field');
                        if (field) field.setAttribute('placeholder', hint);
                    }, 0);
                });
            });
        }

        // Deduplicate & paginate Tổng quan doanh thu nhân viên & Tổng quan sản phẩm
        var empOvPage = 1;
        var prodOvPage = 1;

        function buildPaginationButtons(containerId, curPage, totalPages, onGo) {
            var wrap = document.getElementById(containerId);
            if (!wrap) return;
            wrap.innerHTML = '';
            function addBtn(label, page, disabled, active) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'dash-ov-pg-btn' + (active ? ' active' : '');
                btn.textContent = label;
                btn.disabled = !!disabled;
                if (!disabled && !active) {
                    btn.onclick = function() { onGo(page); };
                }
                wrap.appendChild(btn);
            }
            addBtn('«', 1, curPage <= 1, false);
            addBtn('‹', curPage - 1, curPage <= 1, false);
            for (var p = 1; p <= totalPages; p++) {
                if (totalPages <= 5 || p === 1 || p === totalPages || Math.abs(p - curPage) <= 1) {
                    addBtn(String(p), p, false, p === curPage);
                } else if (p === 2 && curPage > 3) {
                    addBtn('...', p, true, false);
                } else if (p === totalPages - 1 && curPage < totalPages - 2) {
                    addBtn('...', p, true, false);
                }
            }
            addBtn('›', curPage + 1, curPage >= totalPages, false);
            addBtn('»', totalPages, curPage >= totalPages, false);
        }

        window.renderEmpOverview = function(resetPage) {
            if (resetPage) empOvPage = 1;
            var tbody = document.getElementById('empOvTbody');
            if (!tbody) return;
            var rows = Array.prototype.slice.call(tbody.querySelectorAll('tr.emp-ov-row'));
            var kw = stripVietnameseAccents((document.getElementById('empOvSearch').value || '').trim());
            var sortVal = (document.getElementById('empOvSort').value || 'rev_desc');
            var pageSize = parseInt(document.getElementById('empOvPageSize').value || '5', 10) || 5;

            var filtered = rows.filter(function(r) {
                var code = stripVietnameseAccents(r.getAttribute('data-code'));
                var name = stripVietnameseAccents(r.getAttribute('data-name'));
                return !kw || code.indexOf(kw) > -1 || name.indexOf(kw) > -1;
            });

            filtered.sort(function(a, b) {
                var ra = parseFloat(a.getAttribute('data-rev') || '0') || 0;
                var rb = parseFloat(b.getAttribute('data-rev') || '0') || 0;
                var oa = parseInt(a.getAttribute('data-orders') || '0', 10) || 0;
                var ob = parseInt(b.getAttribute('data-orders') || '0', 10) || 0;
                var sa = parseFloat(a.getAttribute('data-share') || '0') || 0;
                var sb = parseFloat(b.getAttribute('data-share') || '0') || 0;
                if (sortVal === 'rev_asc') return ra - rb;
                if (sortVal === 'ord_desc') return ob - oa;
                if (sortVal === 'share_desc') return sb - sa;
                return rb - ra;
            });

            rows.forEach(function(r) { r.style.display = 'none'; });
            filtered.forEach(function(r) { tbody.appendChild(r); });

            var total = filtered.length;
            var totalPages = Math.max(1, Math.ceil(total / pageSize));
            if (empOvPage > totalPages) empOvPage = totalPages;
            var start = (empOvPage - 1) * pageSize;
            var end = Math.min(total, start + pageSize);

            for (var i = start; i < end; i++) {
                filtered[i].style.display = '';
                var stt = filtered[i].querySelector('.emp-ov-stt');
                if (stt) stt.textContent = String(i + 1);
            }

            var badge = document.getElementById('empOvCountBadge');
            if (badge) badge.textContent = total + ' nhân viên';
            var summary = document.getElementById('empOvSummary');
            if (summary) summary.textContent = total === 0 ? '0 nhân viên' : ('Hiển thị ' + (start + 1) + '–' + end + ' / ' + total + ' nhân viên');

            buildPaginationButtons('empOvPagination', empOvPage, totalPages, function(p) {
                empOvPage = p;
                renderEmpOverview(false);
            });
        };

        window.resetEmpOverview = function() {
            document.getElementById('empOvSearch').value = '';
            document.getElementById('empOvSort').value = 'rev_desc';
            if (window.jQuery && jQuery.fn.select2) jQuery('#empOvSort').trigger('change.select2');
            renderEmpOverview(true);
        };

        // Deduplicate product rows by data-code on init
        (function deduplicateProdRows() {
            var tbody = document.getElementById('prodOvTbody');
            if (!tbody) return;
            var seen = {};
            Array.prototype.slice.call(tbody.querySelectorAll('tr.prod-ov-row')).forEach(function(r) {
                var code = (r.getAttribute('data-code') || '').trim();
                if (seen[code]) {
                    r.parentNode.removeChild(r);
                } else {
                    seen[code] = true;
                }
            });
        })();

        window.renderProdOverview = function(resetPage) {
            if (resetPage) prodOvPage = 1;
            var tbody = document.getElementById('prodOvTbody');
            if (!tbody) return;
            var rows = Array.prototype.slice.call(tbody.querySelectorAll('tr.prod-ov-row'));
            var kw = stripVietnameseAccents((document.getElementById('prodOvSearch').value || '').trim());
            var stockFilter = (document.getElementById('prodOvStock').value || '').trim();
            var sortVal = (document.getElementById('prodOvSort').value || 'sold_desc');
            var pageSize = parseInt(document.getElementById('prodOvPageSize').value || '5', 10) || 5;

            var filtered = rows.filter(function(r) {
                var code = stripVietnameseAccents(r.getAttribute('data-code'));
                var name = stripVietnameseAccents(r.getAttribute('data-name'));
                var brand = stripVietnameseAccents(r.getAttribute('data-brand'));
                var stock = parseInt(r.getAttribute('data-stock') || '0', 10) || 0;
                if (kw && code.indexOf(kw) === -1 && name.indexOf(kw) === -1 && brand.indexOf(kw) === -1) return false;
                if (stockFilter === 'in_stock' && !(stock > 0)) return false;
                if (stockFilter === 'low_stock' && !(stock > 0 && stock <= 5)) return false;
                if (stockFilter === 'out_stock' && stock !== 0) return false;
                return true;
            });

            filtered.sort(function(a, b) {
                var sa = parseInt(a.getAttribute('data-sold') || '0', 10) || 0;
                var sb = parseInt(b.getAttribute('data-sold') || '0', 10) || 0;
                var ra = parseFloat(a.getAttribute('data-rev') || '0') || 0;
                var rb = parseFloat(b.getAttribute('data-rev') || '0') || 0;
                var ta = parseInt(a.getAttribute('data-stock') || '0', 10) || 0;
                var tb = parseInt(b.getAttribute('data-stock') || '0', 10) || 0;
                if (sortVal === 'sold_asc') return sa - sb;
                if (sortVal === 'rev_desc') return rb - ra;
                if (sortVal === 'stock_asc') return ta - tb;
                return sb - sa;
            });

            rows.forEach(function(r) { r.style.display = 'none'; });
            filtered.forEach(function(r) { tbody.appendChild(r); });

            var total = filtered.length;
            var totalPages = Math.max(1, Math.ceil(total / pageSize));
            if (prodOvPage > totalPages) prodOvPage = totalPages;
            var start = (prodOvPage - 1) * pageSize;
            var end = Math.min(total, start + pageSize);

            for (var i = start; i < end; i++) {
                filtered[i].style.display = '';
                var stt = filtered[i].querySelector('.prod-ov-stt');
                if (stt) stt.textContent = String(i + 1);
            }

            var badge = document.getElementById('prodOvCountBadge');
            if (badge) badge.textContent = total + ' sản phẩm';
            var summary = document.getElementById('prodOvSummary');
            if (summary) summary.textContent = total === 0 ? '0 sản phẩm' : ('Hiển thị ' + (start + 1) + '–' + end + ' / ' + total + ' sản phẩm');

            buildPaginationButtons('prodOvPagination', prodOvPage, totalPages, function(p) {
                prodOvPage = p;
                renderProdOverview(false);
            });
        };

        window.resetProdOverview = function() {
            document.getElementById('prodOvSearch').value = '';
            document.getElementById('prodOvStock').value = '';
            document.getElementById('prodOvSort').value = 'sold_desc';
            if (window.jQuery && jQuery.fn.select2) {
                jQuery('#prodOvStock, #prodOvSort').trigger('change.select2');
            }
            renderProdOverview(true);
        };

        renderEmpOverview(true);
        renderProdOverview(true);
    </script>
    <script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
    <script>
        (function() {
            if (!window.flatpickr) return;
            var fromHidden = document.getElementById('fromDate');
            var toHidden = document.getElementById('toDate');
            var fromDisplay = document.getElementById('fromDateDisplay');
            var toDisplay = document.getElementById('toDateDisplay');
            var anchor = document.getElementById('dashDateAnchor');
            if (!fromHidden || !toHidden || !fromDisplay || !toDisplay || !anchor) return;

            function fmtDisp(d) {
                if (!d) return '';
                return String(d.getDate()).padStart(2, '0') + '/' + String(d.getMonth() + 1).padStart(2, '0') + '/' + d.getFullYear();
            }
            function fmtIso(d) {
                if (!d) return '';
                return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
            }
            function parseIso(str) {
                if (!str || !/^\d{4}-\d{2}-\d{2}$/.test(str)) return null;
                var p = str.split('-');
                return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]));
            }

            var initDates = [];
            var d1 = parseIso(fromHidden.value);
            var d2 = parseIso(toHidden.value);
            if (d1) { initDates.push(d1); fromDisplay.value = fmtDisp(d1); }
            if (d2) { initDates.push(d2); toDisplay.value = fmtDisp(d2); }

            var fp = flatpickr(anchor, {
                mode: 'range',
                dateFormat: 'd/m/Y',
                defaultDate: initDates,
                positionElement: fromDisplay,
                locale: {
                    firstDayOfWeek: 1,
                    weekdays: {
                        shorthand: ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'],
                        longhand: ['Chủ Nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy']
                    },
                    months: {
                        shorthand: ['Th1', 'Th2', 'Th3', 'Th4', 'Th5', 'Th6', 'Th7', 'Th8', 'Th9', 'Th10', 'Th11', 'Th12'],
                        longhand: ['Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6', 'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12']
                    },
                    rangeSeparator: ' – '
                },
                onChange: function(selectedDates) {
                    var start = selectedDates[0] || null;
                    var end = selectedDates[1] || null;
                    fromDisplay.value = start ? fmtDisp(start) : '';
                    toDisplay.value = end ? fmtDisp(end) : '';
                    fromHidden.value = start ? fmtIso(start) : '';
                    toHidden.value = end ? fmtIso(end) : '';
                    var presetEl = document.getElementById('datePreset');
                    if (presetEl) presetEl.value = 'custom';
                }
            });

            fromDisplay.addEventListener('click', function() { fp.open(); });
            toDisplay.addEventListener('click', function() { fp.open(); });
        })();
    </script>

</body>

</html>
