<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Hóa Đơn | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
    <style>
        .inv-card {
            border: 1px solid #cbd5e1 !important;
            border-radius: 14px !important;
            background: #ffffff !important;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.06) !important;
        }
        .inv-table-wrap {
            border-top: 1px solid #cbd5e1;
            border-bottom: 1px solid #cbd5e1;
        }
        .inv-table {
            width: 100%;
            table-layout: fixed;
        }
        .inv-table thead th {
            background: #f8fafc !important;
            color: #374151 !important;
            font-size: 11px !important;
            font-weight: 700 !important;
            letter-spacing: 0.01em !important;
            border-bottom: 1px solid #cbd5e1 !important;
            padding: 10px 7px !important;
            white-space: nowrap;
        }
        .inv-table tbody td {
            padding: 10px 7px !important;
            font-size: 13px;
            color: #1f2937;
            border-bottom: 1px solid #e2e8f0 !important;
            vertical-align: middle;
        }
        .inv-table tbody tr:last-child td {
            border-bottom: none !important;
        }
        .inv-table tbody tr:hover > td {
            background-color: rgba(220, 38, 38, 0.04) !important;
        }
        .inv-code-link {
            color: #dc2626;
            font-weight: 700;
            text-decoration: none;
            white-space: nowrap;
        }
        .inv-code-link:hover {
            color: #b91c1c;
            text-decoration: underline;
        }
        .inv-status-badge {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            padding: 4px 9px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .inv-status-paid {
            background: #ecfdf5;
            color: #059669;
            border: 1px solid #a7f3d0;
        }
        .inv-status-pending {
            background: #fffbeb;
            color: #b45309;
            border: 1px solid #fde68a;
        }
        .inv-status-cancelled {
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
        }
        .inv-actions {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 5px;
        }
        .inv-action-btn {
            width: 28px;
            height: 28px;
            padding: 0;
            border-radius: 7px !important;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #374151;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
            transition: all 0.15s ease;
            text-decoration: none;
        }
        .inv-action-btn:hover {
            background: #fef2f2 !important;
            border-color: #dc2626 !important;
            color: #dc2626 !important;
        }
        .inv-action-btn.inv-action-pos {
            border-color: #fecaca;
            background: #fef2f2;
            color: #dc2626;
        }
        .inv-action-btn.inv-action-pos:hover {
            background: #dc2626 !important;
            border-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .inv-pagination .page-link {
            min-width: 34px;
            height: 34px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            color: #374151;
            font-size: 13px;
            font-weight: 600;
            padding: 0 10px;
        }
        .inv-pagination .page-item.active .page-link {
            background: #dc2626 !important;
            border-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .inv-pagination .page-item.disabled .page-link {
            background: #f8fafc;
            color: #9ca3af;
            border-color: #e2e8f0 !important;
        }
        /* Seamless Search Pill & Select2 Crimson Theme */
        .inv-search-pill {
            display: flex;
            align-items: center;
            height: 36px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            overflow: hidden;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .inv-search-pill:focus-within {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .inv-search-pill-icon {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 0 8px 0 11px;
            color: #9ca3af;
            font-size: 13px;
            background: transparent;
            transition: color 0.15s ease;
        }
        .inv-search-pill:focus-within .inv-search-pill-icon {
            color: #dc2626;
        }
        .inv-search-pill-input {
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
        .inv-filter-row {
            display: flex;
            flex-wrap: nowrap;
            align-items: center;
            gap: 10px;
        }
        @media (max-width: 1199.98px) {
            .inv-filter-row {
                flex-wrap: wrap;
            }
        }
        .inv-filter-row .form-control,
        .inv-top-date,
        .inv-top-date[readonly] {
            height: 36px;
            font-size: 13px;
            border-radius: 8px !important;
            border: 1px solid #cbd5e1 !important;
            padding: 0 10px;
            background: #ffffff !important;
            background-color: #ffffff !important;
            color: #111827 !important;
        }
        .inv-top-date:focus {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
            outline: none;
        }
        .inv-filter-row .select2-container {
            flex: 1 1 135px;
            min-width: 120px;
        }
        .inv-filter-row .inv-search-pill {
            flex: 1.3 1 165px;
            min-width: 150px;
        }
        .inv-filter-row .select2-container--default .select2-selection--single {
            height: 36px;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background-color: #ffffff;
            display: flex;
            align-items: center;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .inv-filter-row .select2-container--default.select2-container--open .select2-selection--single,
        .inv-filter-row .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
            outline: none;
        }
        .inv-filter-row .select2-container--default .select2-selection--single .select2-selection__rendered {
            color: #111827;
            font-size: 13px;
            line-height: 34px;
            padding-left: 10px;
            padding-right: 26px;
        }
        .inv-filter-row .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 34px;
            right: 6px;
        }
        .select2-dropdown {
            border: 1px solid #dc2626 !important;
            border-radius: 8px !important;
            box-shadow: 0 10px 26px rgba(15, 23, 42, 0.14);
            overflow: hidden;
            z-index: 1090 !important;
        }
        .select2-dropdown.select2-dropdown--below {
            margin-top: -36px !important;
        }
        .select2-search--dropdown {
            padding: 0 !important;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }
        .select2-container--default .select2-search--dropdown .select2-search__field {
            border: none !important;
            border-radius: 0 !important;
            height: 35px;
            padding: 0 10px;
            font-size: 13px;
            color: #111827;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-container--default .select2-selection--single .select2-selection__placeholder {
            color: #4b5563;
        }
        .select2-container--default .select2-selection--single .select2-selection__clear {
            margin-right: 18px;
            color: #9ca3af;
            font-size: 15px;
        }
        .select2-container--default .select2-selection--single .select2-selection__clear:hover {
            color: #dc2626;
        }
        .select2-results__option {
            font-size: 12.5px;
            padding: 7px 10px;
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
        /* Custom Crimson Flatpickr Date Range Calendar */
        .inv-date-input-wrap {
            position: relative;
            display: inline-flex;
            align-items: center;
        }
        .inv-date-input-wrap .inv-top-date {
            padding-right: 30px;
            cursor: pointer;
        }
        .inv-date-icon {
            position: absolute;
            right: 10px;
            color: #6b7280;
            font-size: 13px;
            pointer-events: none;
        }
        .inv-date-input-wrap:focus-within .inv-date-icon {
            color: #dc2626;
        }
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
        .flatpickr-months {
            margin-bottom: 6px;
            align-items: center;
        }
        .flatpickr-months .flatpickr-month {
            color: #111827 !important;
            fill: #111827 !important;
            height: 32px !important;
        }
        .flatpickr-current-month {
            font-size: 14px !important;
            font-weight: 700 !important;
            padding-top: 4px !important;
        }
        .flatpickr-months .flatpickr-prev-month,
        .flatpickr-months .flatpickr-next-month {
            top: 8px !important;
            padding: 4px 8px !important;
            border-radius: 7px;
            color: #374151 !important;
            fill: #374151 !important;
        }
        .flatpickr-months .flatpickr-prev-month:hover,
        .flatpickr-months .flatpickr-next-month:hover {
            background: #fef2f2 !important;
            color: #dc2626 !important;
            fill: #dc2626 !important;
        }
        span.flatpickr-weekday {
            color: #6b7280 !important;
            font-weight: 600 !important;
            font-size: 12px !important;
        }
        .flatpickr-day {
            border-radius: 8px !important;
            font-size: 13px !important;
            font-weight: 500;
            color: #1f2937;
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
    </style>
</head>
<body>

<c:set var="isStaff" value="${sessionScope.role == 'NV' || sessionScope.role == 'STAFF'}"/>
<c:set var="baseInvoiceUrl" value="${pageContext.request.contextPath}${isStaff ? '/nhan-vien/invoices' : '/admin/invoices'}"/>
<c:set var="basePosUrl" value="${pageContext.request.contextPath}${isStaff ? '/nhan-vien/pos' : '/admin/pos'}"/>

<div class="d-flex">
    <c:choose>
        <c:when test="${sessionScope.role == 'NV'}">
            <jsp:include page="/WEB-INF/views/employee/layout/sidebar.jsp"/>
        </c:when>
        <c:otherwise>
            <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>
        </c:otherwise>
    </c:choose>

    <div class="flex-grow-1 min-vh-100">
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">

            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-3">
                <div>
                    <h3 class="fw-bold mb-1">Quản lý hóa đơn</h3>
                    <p class="text-secondary mb-0">Theo dõi, tra cứu và xử lý toàn bộ hóa đơn bán hàng.</p>
                </div>
                <div class="d-inline-flex align-items-center gap-2 position-relative" id="invDateRangeGroup">
                    <input type="text" id="dateRangeAnchor" style="position: absolute; left: 0; top: 0; width: 1px; height: 36px; opacity: 0; pointer-events: none; border: 0; padding: 0;" tabindex="-1" aria-hidden="true">
                    <input type="hidden" id="fromDateHidden" name="fromDate" form="invFilterForm" value="${fromDate}">
                    <input type="hidden" id="toDateHidden" name="toDate" form="invFilterForm" value="${toDate}">
                    <div class="inv-date-input-wrap">
                        <input type="text" id="fromDateDisplay" class="form-control inv-top-date" style="width: 132px;" placeholder="Từ ngày" readonly>
                        <i class="bi bi-calendar3 inv-date-icon"></i>
                    </div>
                    <span class="text-muted small fw-semibold">–</span>
                    <div class="inv-date-input-wrap">
                        <input type="text" id="toDateDisplay" class="form-control inv-top-date" style="width: 132px;" placeholder="Đến ngày" readonly>
                        <i class="bi bi-calendar3 inv-date-icon"></i>
                    </div>
                </div>
            </div>

            <!-- BỘ LỌC TÌM KIẾM 1 DÒNG (SELECT2) -->
            <div class="card inv-card mb-3">
                <div class="card-body py-2 px-3">
                    <form id="invFilterForm" action="" method="get" class="inv-filter-row mb-0">
                        <input type="hidden" name="pageSize" value="${pageSize}">
                        <div class="inv-search-pill">
                            <span class="inv-search-pill-icon"><i class="bi bi-search"></i></span>
                            <input type="text" name="search" class="inv-search-pill-input"
                                   placeholder="Mã HĐ, khách, NV..." value="${search}">
                        </div>

                        <select name="status" class="form-select inv-select2" data-placeholder="Trạng thái" data-search-placeholder="Nhập trạng thái...">
                            <option value=""></option>
                            <option value="Chờ thanh toán" ${status == 'Chờ thanh toán' ? 'selected' : ''}>Chờ thanh toán</option>
                            <option value="Đã thanh toán" ${status == 'Đã thanh toán' ? 'selected' : ''}>Đã thanh toán</option>
                            <option value="Đã hủy" ${status == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                        </select>

                        <select name="employeeId" class="form-select inv-select2" data-placeholder="Nhân viên" data-search-placeholder="Nhập nhân viên...">
                            <option value=""></option>
                            <c:forEach items="${employeeList}" var="emp">
                                <option value="${emp.nhanVienID}" ${employeeId == emp.nhanVienID ? 'selected' : ''}>
                                    ${emp.hoTen} (${emp.maNhanVien})
                                </option>
                            </c:forEach>
                        </select>

                        <select name="customerId" class="form-select inv-select2" data-placeholder="Khách hàng" data-search-placeholder="Nhập tên/SĐT khách...">
                            <option value=""></option>
                            <option value="-1" ${customerId == -1 ? 'selected' : ''}>Khách lẻ</option>
                            <c:forEach items="${customerList}" var="cust">
                                <option value="${cust.khachHangID}" ${customerId == cust.khachHangID ? 'selected' : ''}>
                                    ${cust.hoTen} - ${cust.soDienThoai}
                                </option>
                            </c:forEach>
                        </select>

                        <select name="priceRange" class="form-select inv-select2" data-placeholder="Mức tiền" data-search-placeholder="Nhập mức tiền...">
                            <option value=""></option>
                            <option value="lt500k" ${priceRange == 'lt500k' ? 'selected' : ''}>Dưới 500.000 ₫</option>
                            <option value="500k_2m" ${priceRange == '500k_2m' ? 'selected' : ''}>500.000 ₫ – 2.000.000 ₫</option>
                            <option value="2m_5m" ${priceRange == '2m_5m' ? 'selected' : ''}>2.000.000 ₫ – 5.000.000 ₫</option>
                            <option value="gt5m" ${priceRange == 'gt5m' ? 'selected' : ''}>Trên 5.000.000 ₫</option>
                        </select>

                        <button type="submit" class="btn btn-primary fw-semibold d-inline-flex align-items-center justify-content-center" style="height: 36px; width: 70px; flex-shrink: 0; border-radius: 8px; font-size: 13px;">
                            <i class="bi bi-funnel me-1"></i>Lọc
                        </button>
                        <a href="${baseInvoiceUrl}?pageSize=${pageSize}" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center" style="height: 36px; width: 38px; flex-shrink: 0; border-radius: 8px; border-color: #cbd5e1; font-size: 13px;" title="Làm mới">
                            <i class="bi bi-arrow-clockwise"></i>
                        </a>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH HÓA ĐƠN -->
            <div class="card inv-card">
                <div class="card-header bg-white py-2 px-3 d-flex justify-content-between align-items-center">
                    <h6 class="mb-0 fw-bold d-flex align-items-center gap-2">
                        <i class="bi bi-receipt text-danger"></i>
                        <span>Danh sách hóa đơn</span>
                        <span class="badge rounded-pill" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-weight: 600;">${totalItems} kết quả</span>
                    </h6>
                    <a href="${basePosUrl}" class="btn btn-primary fw-bold d-inline-flex align-items-center" style="height: 34px; border-radius: 8px; font-size: 13px;">
                        <i class="bi bi-cart-plus me-1"></i> Bán hàng tại quầy (POS)
                    </a>
                </div>
                <div class="card-body p-0 inv-table-wrap">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0 inv-table">
                            <thead>
                                <tr>
                                    <th class="text-center" style="width: 5%;">STT</th>
                                    <th style="width: 8%;">Mã HĐ</th>
                                    <th style="width: 12%;">Khách hàng</th>
                                    <th style="width: 12%;">Nhân viên</th>
                                    <th style="width: 10%;">Ngày tạo</th>
                                    <th class="text-end" style="width: 10%;">Tiền hàng</th>
                                    <th class="text-end" style="width: 9%;">Tiền giảm</th>
                                    <th class="text-end" style="width: 10%;">Tổng tiền</th>
                                    <th class="text-center" style="width: 13%;">Trạng thái</th>
                                    <th class="text-center" style="width: 11%;">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${invoiceList}" var="inv" varStatus="loop">
                                    <tr>
                                        <td class="text-center text-muted fw-semibold">${(currentPage - 1) * pageSize + loop.index + 1}</td>
                                        <td>
                                            <a href="${baseInvoiceUrl}?action=view&id=${inv.hoaDonID}" class="inv-code-link">
                                                ${inv.maHoaDon}
                                            </a>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty inv.khachHang}">
                                                    <div class="fw-semibold text-nowrap">${inv.khachHang.hoTen}</div>
                                                    <small class="text-muted">${inv.khachHang.soDienThoai}</small>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted">Khách lẻ</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="fw-medium text-nowrap">${inv.nhanVien.hoTen}</div>
                                            <small class="text-muted">${inv.nhanVien.maNhanVien}</small>
                                        </td>
                                        <td class="text-nowrap">
                                            <c:choose>
                                                <c:when test="${not empty inv.ngayTao}">
                                                    <c:set var="rawDt" value="${inv.ngayTao.toString()}"/>
                                                    <c:choose>
                                                        <c:when test="${fn:length(rawDt) >= 16}">
                                                            <div class="fw-medium">${fn:substring(rawDt, 8, 10)}/${fn:substring(rawDt, 5, 7)}/${fn:substring(rawDt, 0, 4)}</div>
                                                            <small class="text-muted">${fn:substring(rawDt, 11, 16)}</small>
                                                        </c:when>
                                                        <c:otherwise>
                                                            ${rawDt}
                                                        </c:otherwise>
                                                    </c:choose>
                                                </c:when>
                                                <c:otherwise>-</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-end text-nowrap">
                                            <fmt:formatNumber value="${inv.tienHang}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-end text-nowrap text-success fw-medium">
                                            <fmt:formatNumber value="${inv.tienGiam}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-end text-nowrap fw-bold text-danger">
                                            <fmt:formatNumber value="${inv.tongTien}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${inv.trangThai == 'Đã thanh toán'}">
                                                    <span class="inv-status-badge inv-status-paid">
                                                        <i class="bi bi-check-circle-fill"></i> Đã thanh toán
                                                    </span>
                                                </c:when>
                                                <c:when test="${inv.trangThai == 'Chờ thanh toán'}">
                                                    <span class="inv-status-badge inv-status-pending">
                                                        <i class="bi bi-hourglass-split"></i> Chờ thanh toán
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="inv-status-badge inv-status-cancelled">
                                                        <i class="bi bi-x-circle-fill"></i> ${inv.trangThai}
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <div class="inv-actions">
                                                <a href="${baseInvoiceUrl}?action=view&id=${inv.hoaDonID}" class="inv-action-btn" title="Xem chi tiết">
                                                    <i class="bi bi-eye"></i>
                                                </a>
                                                <button type="button" onclick="openPrintInvoiceModal(${inv.hoaDonID}, '${inv.maHoaDon}')" class="inv-action-btn" title="In hóa đơn">
                                                    <i class="bi bi-printer"></i>
                                                </button>
                                                <c:if test="${inv.trangThai == 'Chờ thanh toán'}">
                                                    <a href="${basePosUrl}?id=${inv.hoaDonID}" class="inv-action-btn inv-action-pos" title="Tiếp tục bán hàng">
                                                        <i class="bi bi-play-fill"></i>
                                                    </a>
                                                </c:if>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty invoiceList}">
                                    <tr>
                                        <td colspan="10" class="text-center py-5 text-muted">
                                            <i class="bi bi-inbox fs-2 d-block mb-2"></i>
                                            Không có hóa đơn nào phù hợp với điều kiện tìm kiếm.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- PHÂN TRANG -->
                <div class="card-footer bg-white py-3 px-3 d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <div class="d-flex align-items-center gap-2 small text-muted">
                        <form action="" method="get" class="d-inline-flex align-items-center gap-2 mb-0">
                            <input type="hidden" name="search" value="${search}">
                            <input type="hidden" name="status" value="${status}">
                            <input type="hidden" name="employeeId" value="${employeeId}">
                            <input type="hidden" name="customerId" value="${customerId}">
                            <input type="hidden" name="priceRange" value="${priceRange}">
                            <input type="hidden" name="fromDate" value="${fromDate}">
                            <input type="hidden" name="toDate" value="${toDate}">
                            <select name="pageSize" class="form-select form-select-sm" style="width: 72px; border-color: #cbd5e1;" onchange="this.form.submit()">
                                <option value="5" ${pageSize == 5 ? 'selected' : ''}>5</option>
                                <option value="10" ${pageSize == 10 ? 'selected' : ''}>10</option>
                                <option value="20" ${pageSize == 20 ? 'selected' : ''}>20</option>
                            </select>
                        </form>
                        <c:set var="startIdx" value="${totalItems == 0 ? 0 : (currentPage - 1) * pageSize + 1}"/>
                        <c:set var="endIdx" value="${currentPage * pageSize > totalItems ? totalItems : currentPage * pageSize}"/>
                        <span>Hiển thị ${startIdx}–${endIdx} / ${totalItems} hóa đơn</span>
                    </div>

                    <c:set var="filterParams" value="pageSize=${pageSize}&search=${fn:escapeXml(search)}&status=${fn:escapeXml(status)}&employeeId=${employeeId}&customerId=${customerId}&priceRange=${fn:escapeXml(priceRange)}&fromDate=${fn:escapeXml(fromDate)}&toDate=${fn:escapeXml(toDate)}"/>
                    <nav aria-label="Phân trang hóa đơn">
                        <ul class="pagination inv-pagination mb-0" style="gap: 4px;">
                            <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                <a class="page-link" href="?page=1&${filterParams}" title="Trang đầu">&laquo;</a>
                            </li>
                            <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                <a class="page-link" href="?page=${currentPage - 1}&${filterParams}" title="Trang trước">&lsaquo;</a>
                            </li>

                            <c:set var="winStart" value="${currentPage - 1 < 1 ? 1 : currentPage - 1}"/>
                            <c:set var="winEnd" value="${currentPage + 1 > totalPages ? totalPages : currentPage + 1}"/>
                            <c:if test="${currentPage <= 2}">
                                <c:set var="winStart" value="1"/>
                                <c:set var="winEnd" value="${totalPages < 3 ? totalPages : 3}"/>
                            </c:if>
                            <c:if test="${currentPage >= totalPages - 1}">
                                <c:set var="winStart" value="${totalPages - 2 < 1 ? 1 : totalPages - 2}"/>
                                <c:set var="winEnd" value="${totalPages}"/>
                            </c:if>

                            <c:if test="${winStart > 1}">
                                <li class="page-item ${currentPage == 1 ? 'active' : ''}">
                                    <a class="page-link" href="?page=1&${filterParams}">1</a>
                                </li>
                                <c:if test="${winStart > 2}">
                                    <li class="page-item disabled"><span class="page-link">...</span></li>
                                </c:if>
                            </c:if>

                            <c:forEach begin="${winStart}" end="${winEnd}" var="p">
                                <li class="page-item ${currentPage == p ? 'active' : ''}">
                                    <a class="page-link" href="?page=${p}&${filterParams}">${p}</a>
                                </li>
                            </c:forEach>

                            <c:if test="${winEnd < totalPages}">
                                <c:if test="${winEnd < totalPages - 1}">
                                    <li class="page-item disabled"><span class="page-link">...</span></li>
                                </c:if>
                                <li class="page-item ${currentPage == totalPages ? 'active' : ''}">
                                    <a class="page-link" href="?page=${totalPages}&${filterParams}">${totalPages}</a>
                                </li>
                            </c:if>

                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="?page=${currentPage + 1}&${filterParams}" title="Trang sau">&rsaquo;</a>
                            </li>
                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="?page=${totalPages}&${filterParams}" title="Trang cuối">&raquo;</a>
                            </li>
                        </ul>
                    </nav>
                </div>
            </div>

        </main>
    </div>
</div>

<!-- MODAL IN HÓA ĐƠN Ở GIỮA MÀN HÌNH -->
<div class="modal fade" id="printInvoiceModal" tabindex="-1" aria-labelledby="printInvoiceModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 500px;">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-primary text-white py-2 px-3">
                <h6 class="modal-title fw-bold mb-0" id="printInvoiceModalLabel">
                    <i class="bi bi-printer me-2"></i>In hóa đơn <span id="printModalInvoiceCode"></span>
                </h6>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-0 position-relative bg-light" style="height: 70vh; min-height: 460px;">
                <div id="printInvoiceLoading" class="position-absolute top-50 start-50 translate-middle text-center text-muted">
                    <div class="spinner-border text-primary mb-2" role="status"></div>
                    <div class="small">Đang tải hóa đơn...</div>
                </div>
                <iframe id="printInvoiceFrame" src="about:blank"
                        style="width: 100%; height: 100%; border: none; display: block; opacity: 0; transition: opacity 0.2s;"></iframe>
            </div>
            <div class="modal-footer bg-white py-2 px-3 d-flex justify-content-between">
                <button type="button" class="btn btn-outline-secondary btn-sm px-3" data-bs-dismiss="modal">
                    <i class="bi bi-x-lg me-1"></i>Đóng
                </button>
                <button type="button" class="btn btn-primary btn-sm fw-bold px-3" id="btnTriggerPrintInvoice" onclick="triggerPrintInvoiceFrame()">
                    <i class="bi bi-printer-fill me-1"></i>In hóa đơn / Lưu PDF
                </button>
            </div>
        </div>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function stripVietnameseAccents(str) {
        return (str || '').toString().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase();
    }

    document.addEventListener('DOMContentLoaded', function () {
        if (window.jQuery && jQuery.fn && jQuery.fn.select2) {
            jQuery('.inv-select2').each(function () {
                const $el = jQuery(this);
                $el.select2({
                    width: '100%',
                    placeholder: $el.data('placeholder') || '',
                    allowClear: true,
                    language: {
                        noResults: function () { return 'Không tìm thấy kết quả'; }
                    },
                    matcher: function (params, data) {
                        if (jQuery.trim(params.term) === '') return data;
                        if (typeof data.text === 'undefined' || !data.id) return null;
                        if (stripVietnameseAccents(data.text).indexOf(stripVietnameseAccents(params.term)) > -1) {
                            return data;
                        }
                        return null;
                    }
                }).on('select2:open', function () {
                    const hint = $el.data('search-placeholder') || ('Tìm ' + ($el.data('placeholder') || '').toLowerCase() + '...');
                    setTimeout(function () {
                        const field = document.querySelector('.select2-container--open .select2-search__field');
                        if (field) {
                            field.setAttribute('placeholder', hint);
                        }
                    }, 0);
                });
            });
        }
        if (window.flatpickr) {
            const fromHidden = document.getElementById('fromDateHidden');
            const toHidden = document.getElementById('toDateHidden');
            const fromDisplay = document.getElementById('fromDateDisplay');
            const toDisplay = document.getElementById('toDateDisplay');

            function formatDisplayDate(d) {
                if (!d) return '';
                const dd = String(d.getDate()).padStart(2, '0');
                const mm = String(d.getMonth() + 1).padStart(2, '0');
                const yyyy = d.getFullYear();
                return dd + '/' + mm + '/' + yyyy;
            }
            function formatIsoDate(d) {
                if (!d) return '';
                const dd = String(d.getDate()).padStart(2, '0');
                const mm = String(d.getMonth() + 1).padStart(2, '0');
                const yyyy = d.getFullYear();
                return yyyy + '-' + mm + '-' + dd;
            }
            function parseIsoDate(str) {
                if (!str || !/^\d{4}-\d{2}-\d{2}$/.test(str)) return null;
                const p = str.split('-');
                return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]));
            }

            const initDates = [];
            const initFrom = parseIsoDate(fromHidden ? fromHidden.value : '');
            const initTo = parseIsoDate(toHidden ? toHidden.value : '');
            if (initFrom) {
                initDates.push(initFrom);
                if (fromDisplay) fromDisplay.value = formatDisplayDate(initFrom);
            }
            if (initTo) {
                initDates.push(initTo);
                if (toDisplay) toDisplay.value = formatDisplayDate(initTo);
            }

            const dateRangeAnchor = document.getElementById('dateRangeAnchor');
            const fp = flatpickr(dateRangeAnchor, {
                mode: 'range',
                dateFormat: 'd/m/Y',
                defaultDate: initDates,
                positionElement: document.getElementById('invDateRangeGroup'),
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
                onChange: function (selectedDates) {
                    const start = selectedDates[0] || null;
                    const end = selectedDates[1] || null;
                    if (fromDisplay) fromDisplay.value = start ? formatDisplayDate(start) : '';
                    if (toDisplay) toDisplay.value = end ? formatDisplayDate(end) : '';
                    if (fromHidden) fromHidden.value = start ? formatIsoDate(start) : '';
                    if (toHidden) toHidden.value = end ? formatIsoDate(end) : '';
                }
            });

            if (fromDisplay) {
                fromDisplay.addEventListener('click', function () {
                    fp.open();
                });
            }
            if (toDisplay) {
                toDisplay.addEventListener('click', function () {
                    fp.open();
                });
            }
        }
    });
    const baseInvoicePrintUrl = '${baseInvoiceUrl}';
    let printInvoiceModalInstance = null;

    function openPrintInvoiceModal(invoiceId, invoiceCode) {
        const modalEl = document.getElementById('printInvoiceModal');
        const frame = document.getElementById('printInvoiceFrame');
        const loading = document.getElementById('printInvoiceLoading');
        const codeEl = document.getElementById('printModalInvoiceCode');

        if (codeEl) codeEl.textContent = invoiceCode ? ('- ' + invoiceCode) : '';
        if (loading) loading.classList.remove('d-none');
        if (frame) {
            frame.style.opacity = '0';
            frame.src = baseInvoicePrintUrl + '?action=print&id=' + encodeURIComponent(invoiceId) + '&modal=1';
        }

        if (!printInvoiceModalInstance) {
            printInvoiceModalInstance = new bootstrap.Modal(modalEl);
            if (frame) {
                frame.addEventListener('load', onPrintInvoiceLoaded);
            }
            modalEl.addEventListener('hidden.bs.modal', function () {
                if (frame) frame.src = 'about:blank';
            });
        }
        printInvoiceModalInstance.show();
    }

    function onPrintInvoiceLoaded() {
        const frame = document.getElementById('printInvoiceFrame');
        const loading = document.getElementById('printInvoiceLoading');
        if (!frame || frame.src === 'about:blank') return;
        if (loading) loading.classList.add('d-none');
        frame.style.opacity = '1';
    }

    function triggerPrintInvoiceFrame() {
        const frame = document.getElementById('printInvoiceFrame');
        if (frame && frame.contentWindow) {
            frame.contentWindow.focus();
            frame.contentWindow.print();
        }
    }
</script>
</body>
</html>
