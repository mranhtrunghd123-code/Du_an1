<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi Tiết Hóa Đơn ${invoice.maHoaDon} | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
    <style>
        .invd-card {
            background: #ffffff;
            border: 1px solid #cbd5e1 !important;
            border-radius: 14px !important;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.05) !important;
        }
        .invd-card-header {
            padding: 13px 18px;
            border-bottom: 1px solid #cbd5e1;
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: #ffffff;
            border-radius: 14px 14px 0 0;
        }
        .invd-card-title {
            font-size: 14.5px;
            font-weight: 700;
            color: #111827;
            margin: 0;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .invd-avatar-box {
            width: 96px;
            height: 96px;
            border-radius: 12px;
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #94a3b8;
            font-size: 46px;
            flex-shrink: 0;
        }
        .invd-meta-label {
            font-size: 11.5px;
            color: #6b7280;
            margin-bottom: 2px;
        }
        .invd-meta-val {
            font-size: 13px;
            font-weight: 600;
            color: #111827;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .invd-meta-val i {
            color: #dc2626;
            font-size: 13px;
        }
        .invd-ship-row {
            display: grid;
            grid-template-columns: 150px 1fr;
            align-items: center;
            gap: 12px;
            margin-bottom: 10px;
        }
        .invd-ship-row:last-child {
            margin-bottom: 0;
        }
        .invd-ship-label {
            font-size: 13px;
            color: #4b5563;
            font-weight: 500;
        }
        .invd-ship-pill {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 8px 12px;
            font-size: 13px;
            font-weight: 600;
            color: #1f2937;
        }
        .invd-note-box {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 10px 12px;
            font-size: 13px;
            color: #4b5563;
        }
        .invd-summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 13.5px;
            margin-bottom: 8px;
        }
        .invd-action-card {
            border: 1.5px dashed #cbd5e1 !important;
            border-radius: 14px !important;
            background: #ffffff;
            padding: 16px 18px;
        }
        .invd-search-pill {
            display: flex;
            align-items: center;
            height: 34px;
            width: 240px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            overflow: hidden;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .invd-search-pill:focus-within {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .invd-search-pill i {
            padding: 0 8px 0 10px;
            color: #9ca3af;
            font-size: 13px;
        }
        .invd-search-pill:focus-within i {
            color: #dc2626;
        }
        .invd-search-pill input {
            flex: 1;
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
            font-size: 12.5px;
            background: transparent;
            padding-right: 8px;
        }
        .invd-table thead th {
            background: #f8fafc !important;
            color: #374151 !important;
            font-size: 11.5px !important;
            font-weight: 700 !important;
            border-bottom: 1px solid #cbd5e1 !important;
            padding: 10px 12px !important;
            white-space: nowrap;
        }
        .invd-table tbody td {
            padding: 11px 12px !important;
            font-size: 13px;
            border-bottom: 1px solid #e2e8f0 !important;
            vertical-align: middle;
        }
        /* Top bar & Status Stepper */
        .invd-top-bar {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 14px;
            padding: 12px 18px;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
        }
        .invd-back-circle {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #374151;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: all 0.15s ease;
        }
        .invd-back-circle:hover {
            background: #fef2f2;
            border-color: #dc2626;
            color: #dc2626;
        }
        .invd-stepper-wrap {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px 32px 14px;
        }
        .invd-step {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            position: relative;
            z-index: 2;
        }
        .invd-step-circle {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 17px;
            border: 2px solid #cbd5e1;
            background: #ffffff;
            color: #6b7280;
        }
        .invd-step-circle.done {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .invd-step-circle.current {
            background: #ffffff;
            border-color: #dc2626;
            color: #dc2626;
            box-shadow: 0 0 0 4px rgba(220, 38, 38, 0.14);
        }
        .invd-step-line {
            flex: 1;
            max-width: 460px;
            min-width: 120px;
            height: 2.5px;
            background: #cbd5e1;
            margin: 0 10px;
            margin-bottom: 24px;
        }
        .invd-step-line.done {
            background: #dc2626;
        }
        /* Multi-field Select2 Filter Bar in Detail */
        .invd-filter-bar {
            display: flex;
            flex-wrap: nowrap;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            border-bottom: 1px solid #e2e8f0;
            background: #ffffff;
        }
        @media (max-width: 1199.98px) {
            .invd-filter-bar {
                flex-wrap: wrap;
            }
        }
        .invd-filter-bar .invd-search-pill {
            flex: 1.3 1 180px;
            min-width: 150px;
            width: auto;
            height: 36px;
        }
        .invd-filter-bar .select2-container {
            flex: 1 1 130px;
            min-width: 115px;
        }
        .invd-filter-bar .select2-container--default .select2-selection--single {
            height: 36px;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background-color: #ffffff;
            display: flex;
            align-items: center;
        }
        .invd-filter-bar .select2-container--default.select2-container--open .select2-selection--single,
        .invd-filter-bar .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
            outline: none;
        }
        .invd-filter-bar .select2-container--default .select2-selection--single .select2-selection__rendered {
            color: #111827;
            font-size: 13px;
            line-height: 34px;
            padding-left: 10px;
            padding-right: 26px;
        }
        .invd-filter-bar .select2-container--default .select2-selection--single .select2-selection__placeholder {
            color: #4b5563;
        }
        .invd-filter-bar .select2-container--default .select2-selection--single .select2-selection__clear {
            margin-right: 18px;
            color: #9ca3af;
            font-size: 15px;
        }
        .invd-filter-bar .select2-container--default .select2-selection--single .select2-selection__arrow {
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
            height: 35px;
            padding: 0 10px;
            font-size: 13px;
            color: #111827;
            outline: none !important;
            box-shadow: none !important;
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

            <c:set var="invDt" value="${invoice.ngayTao != null ? invoice.ngayTao.toString() : ''}"/>
            <c:set var="invDtFormatted" value="${fn:length(invDt) >= 16 ? fn:substring(invDt, 8, 10).concat('/').concat(fn:substring(invDt, 5, 7)).concat('/').concat(fn:substring(invDt, 0, 4)).concat(' ').concat(fn:substring(invDt, 11, 16)) : invDt}"/>

            <!-- THANH HEADER MÃ HÓA ĐƠN & NHÂN VIÊN HỖ TRỢ -->
            <div class="invd-top-bar mb-3">
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <a href="${baseInvoiceUrl}" class="invd-back-circle" title="Quay lại danh sách">
                        <i class="bi bi-arrow-left"></i>
                    </a>
                    <span class="text-muted small">Mã hóa đơn:</span>
                    <strong class="text-dark">#${invoice.maHoaDon}</strong>
                    <span class="text-muted">|</span>
                    <c:choose>
                        <c:when test="${invoice.trangThai == 'Đã thanh toán'}">
                            <span class="badge rounded-pill px-3 py-1" style="background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0;">Hoàn thành</span>
                        </c:when>
                        <c:when test="${invoice.trangThai == 'Chờ thanh toán'}">
                            <span class="badge rounded-pill px-3 py-1" style="background: #fffbeb; color: #b45309; border: 1px solid #fde68a;">Chờ thanh toán</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge rounded-pill px-3 py-1" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;">${invoice.trangThai}</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="small text-dark">
                    <i class="bi bi-person text-danger me-1"></i>
                    <span class="text-muted">Nhân viên hỗ trợ:</span>
                    <strong>${invoice.nhanVien.hoTen} (${invoice.nhanVien.maNhanVien})</strong>
                </div>
            </div>

            <!-- TRẠNG THÁI HÓA ĐƠN (TIMELINE STEPPER) -->
            <div class="invd-card mb-3">
                <div class="invd-card-header">
                    <h6 class="invd-card-title">
                        <i class="bi bi-calendar2-check text-danger"></i> Trạng thái hóa đơn
                    </h6>
                    <button type="button" class="btn btn-outline-secondary btn-sm d-inline-flex align-items-center gap-1"
                            style="border-color: #cbd5e1; border-radius: 999px; font-size: 12px; padding: 4px 12px;"
                            data-bs-toggle="modal" data-bs-target="#historyModal">
                        <i class="bi bi-clock-history"></i> Lịch sử thao tác
                    </button>
                </div>
                <div class="invd-stepper-wrap">
                    <div class="invd-step">
                        <div class="invd-step-circle done">
                            <i class="bi bi-calendar-event"></i>
                        </div>
                        <div class="small fw-semibold text-dark">Chờ xác nhận</div>
                    </div>
                    <div class="invd-step-line ${invoice.trangThai == 'Đã thanh toán' || invoice.trangThai == 'Đã hủy' ? 'done' : ''}"></div>
                    <div class="invd-step">
                        <c:choose>
                            <c:when test="${invoice.trangThai == 'Đã thanh toán'}">
                                <div class="invd-step-circle current">
                                    <i class="bi bi-check-lg"></i>
                                </div>
                                <div class="small fw-bold text-dark">Hoàn thành</div>
                            </c:when>
                            <c:when test="${invoice.trangThai == 'Đã hủy'}">
                                <div class="invd-step-circle current">
                                    <i class="bi bi-x-lg"></i>
                                </div>
                                <div class="small fw-bold text-danger">Đã hủy</div>
                            </c:when>
                            <c:otherwise>
                                <div class="invd-step-circle">
                                    <i class="bi bi-hourglass-split"></i>
                                </div>
                                <div class="small fw-semibold text-muted">Chờ thanh toán</div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <!-- BỐ CỤC 2 CỘT CHÍNH -->
            <div class="row g-3 mb-3">
                <!-- CỘT TRÁI: THÔNG TIN HÓA ĐƠN + THÔNG TIN KHÁCH HÀNG + THÔNG TIN NHẬN HÀNG -->
                <div class="col-12 col-lg-6 d-flex flex-column gap-3">
                    <!-- CARD 0: THÔNG TIN HÓA ĐƠN -->
                    <div class="invd-card">
                        <div class="invd-card-header">
                            <h6 class="invd-card-title">
                                <i class="bi bi-info-circle text-danger"></i> Thông tin hóa đơn
                            </h6>
                        </div>
                        <div class="p-3">
                            <div class="invd-ship-row mb-0">
                                <div class="invd-ship-label">Tạo lúc</div>
                                <div class="invd-ship-pill d-flex justify-content-between align-items-center">
                                    <span>${invDtFormatted}</span>
                                    <i class="bi bi-calendar3 text-muted"></i>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- CARD 1: THÔNG TIN KHÁCH HÀNG -->
                    <div class="invd-card">
                        <div class="invd-card-header">
                            <h6 class="invd-card-title">
                                <i class="bi bi-person text-danger"></i> Thông tin khách hàng
                            </h6>
                        </div>
                        <div class="p-3">
                            <div class="d-flex flex-column flex-sm-row gap-3 align-items-start">
                                <div class="invd-avatar-box">
                                    <i class="bi bi-person-fill"></i>
                                </div>
                                <div class="row g-3 flex-grow-1 w-100">
                                    <div class="col-6">
                                        <div class="invd-meta-label">Họ và tên</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-person-badge"></i>
                                            <span>${not empty invoice.khachHang ? invoice.khachHang.hoTen : 'Khách vãng lai'}</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="invd-meta-label">Số điện thoại</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-telephone"></i>
                                            <span>${not empty invoice.khachHang && not empty invoice.khachHang.soDienThoai ? invoice.khachHang.soDienThoai : 'Chưa có SĐT'}</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="invd-meta-label">Mã khách hàng</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-upc-scan"></i>
                                            <span>${not empty invoice.khachHang ? invoice.khachHang.maKhachHang : 'Khách vãng lai'}</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="invd-meta-label">Email</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-envelope"></i>
                                            <span class="text-truncate">${not empty invoice.khachHang && not empty invoice.khachHang.email ? invoice.khachHang.email : 'N/A'}</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="invd-meta-label">Nhân viên lập đơn</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-person-check"></i>
                                            <span>${invoice.nhanVien.hoTen} (${invoice.nhanVien.maNhanVien})</span>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="invd-meta-label">Ngày tạo đơn</div>
                                        <div class="invd-meta-val">
                                            <i class="bi bi-calendar3"></i>
                                            <span>
                                                <c:set var="invDt" value="${invoice.ngayTao != null ? invoice.ngayTao.toString() : ''}"/>
                                                <c:choose>
                                                    <c:when test="${fn:length(invDt) >= 16}">${fn:substring(invDt, 8, 10)}/${fn:substring(invDt, 5, 7)}/${fn:substring(invDt, 0, 4)} ${fn:substring(invDt, 11, 16)}</c:when>
                                                    <c:otherwise>${invDt}</c:otherwise>
                                                </c:choose>
                                            </span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- CARD 2: THÔNG TIN NHẬN HÀNG -->
                    <div class="invd-card flex-grow-1">
                        <div class="invd-card-header">
                            <h6 class="invd-card-title">
                                <i class="bi bi-truck text-danger"></i> Thông tin nhận hàng
                            </h6>
                        </div>
                        <div class="p-3">
                            <div class="invd-ship-row">
                                <div class="invd-ship-label">Tên người nhận</div>
                                <div class="invd-ship-pill">${not empty invoice.khachHang ? invoice.khachHang.hoTen : 'Khách vãng lai'}</div>
                            </div>
                            <div class="invd-ship-row">
                                <div class="invd-ship-label">Số điện thoại</div>
                                <div class="invd-ship-pill">${not empty invoice.khachHang && not empty invoice.khachHang.soDienThoai ? invoice.khachHang.soDienThoai : 'Chưa có SĐT'}</div>
                            </div>
                            <div class="invd-ship-row">
                                <div class="invd-ship-label">Địa chỉ nhận hàng</div>
                                <div class="invd-ship-pill">Tại cửa hàng</div>
                            </div>
                            <div class="invd-ship-row">
                                <div class="invd-ship-label">Kênh bán</div>
                                <div>
                                    <span class="badge rounded-pill px-3 py-1" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-size: 12px;">Cửa hàng</span>
                                </div>
                            </div>
                            <div class="invd-ship-row">
                                <div class="invd-ship-label">Phương thức nhận</div>
                                <div class="fw-semibold text-dark" style="font-size: 13px;">Nhận tại quầy</div>
                            </div>
                            <div class="mt-3">
                                <div class="invd-meta-label mb-1">Ghi chú hóa đơn</div>
                                <div class="invd-note-box">${not empty invoice.ghiChu ? invoice.ghiChu : 'Không có ghi chú'}</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- CỘT PHẢI: TỔNG KẾT + LỊCH SỬ THANH TOÁN + THAO TÁC ĐƠN HÀNG -->
                <div class="col-12 col-lg-6 d-flex flex-column gap-3">
                    <!-- CARD 1: TỔNG THANH TOÁN -->
                    <div class="invd-card">
                        <div class="invd-card-header">
                            <h6 class="invd-card-title">
                                <i class="bi bi-credit-card-2-front text-danger"></i> Tổng thanh toán
                            </h6>
                        </div>
                        <div class="p-3">
                            <div class="invd-summary-row">
                                <span class="text-muted">Tổng tiền hàng:</span>
                                <span class="fw-semibold text-dark"><fmt:formatNumber value="${invoice.tienHang}" type="number" maxFractionDigits="0"/> ₫</span>
                            </div>
                            <div class="invd-summary-row">
                                <span class="text-muted">Phiếu giảm giá:</span>
                                <span class="fw-semibold text-dark font-monospace">${not empty invoice.phieuGiamGia ? invoice.phieuGiamGia.maPhieu : 'Không áp dụng'}</span>
                            </div>
                            <div class="invd-summary-row">
                                <span class="text-danger">Giảm giá:</span>
                                <span class="fw-semibold text-danger">- <fmt:formatNumber value="${invoice.tienGiam}" type="number" maxFractionDigits="0"/> ₫</span>
                            </div>
                            <div class="invd-summary-row">
                                <span class="text-muted">Phí vận chuyển:</span>
                                <span class="fw-semibold text-dark">0 ₫</span>
                            </div>
                            <div class="d-flex justify-content-between align-items-center pt-2 mt-2 border-top">
                                <span class="fw-bold text-dark" style="font-size: 15px;">Tổng cộng:</span>
                                <span class="fw-bold text-danger" style="font-size: 18px;"><fmt:formatNumber value="${invoice.tongTien}" type="number" maxFractionDigits="0"/> ₫</span>
                            </div>
                        </div>
                    </div>

                    <!-- CARD 2: LỊCH SỬ THANH TOÁN -->
                    <div class="invd-card">
                        <div class="invd-card-header">
                            <h6 class="invd-card-title">
                                <i class="bi bi-credit-card text-danger"></i> Lịch sử thanh toán
                            </h6>
                        </div>
                        <div class="p-3">
                            <c:choose>
                                <c:when test="${not empty payments}">
                                    <c:forEach items="${payments}" var="p" varStatus="pLoop">
                                        <div class="${!pLoop.last ? 'pb-3 mb-3 border-bottom' : ''}">
                                            <div class="d-flex justify-content-between align-items-start mb-2">
                                                <div>
                                                    <div class="invd-meta-label">Phương thức thanh toán</div>
                                                    <span class="badge rounded-pill px-3 py-1" style="background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0; font-size: 12px;">
                                                        <i class="bi bi-cash-coin me-1"></i>${p.phuongThuc.tenPhuongThuc}
                                                    </span>
                                                </div>
                                                <div class="text-end">
                                                    <div class="invd-meta-label">Tổng tiền</div>
                                                    <div class="fw-bold text-dark" style="font-size: 15px;"><fmt:formatNumber value="${p.soTien}" type="number" maxFractionDigits="0"/> ₫</div>
                                                </div>
                                            </div>
                                            <div class="d-flex justify-content-between align-items-center mb-2">
                                                <div>
                                                    <div class="invd-meta-label">Xác nhận giao dịch</div>
                                                    <div class="small text-dark">
                                                        <i class="bi bi-clock text-muted me-1"></i>Thời gian:
                                                        <c:set var="payDt" value="${p.ngayThanhToan != null ? p.ngayThanhToan.toString() : ''}"/>
                                                        <strong>
                                                            <c:choose>
                                                                <c:when test="${fn:length(payDt) >= 16}">${fn:substring(payDt, 8, 10)}/${fn:substring(payDt, 5, 7)}/${fn:substring(payDt, 0, 4)} ${fn:substring(payDt, 11, 16)}</c:when>
                                                                <c:otherwise>${payDt}</c:otherwise>
                                                            </c:choose>
                                                        </strong>
                                                    </div>
                                                    <div class="small text-dark">
                                                        <i class="bi bi-person text-muted me-1"></i>Người xác nhận: <strong>${not empty p.nhanVienThucHien ? p.nhanVienThucHien : invoice.nhanVien.hoTen}</strong>
                                                    </div>
                                                </div>
                                                <div class="text-end">
                                                    <div class="invd-meta-label">Trạng thái</div>
                                                    <span class="badge rounded-pill px-3 py-1" style="background: #ecfdf5; color: #059669; border: 1px solid #a7f3d0; font-size: 12px;">${p.trangThai}</span>
                                                </div>
                                            </div>
                                            <div>
                                                <div class="invd-meta-label mb-1">Ghi chú thanh toán</div>
                                                <div class="invd-note-box">${not empty p.ghiChu ? p.ghiChu : (not empty p.maGiaoDich ? p.maGiaoDich : 'Không có ghi chú')}</div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <div class="text-center py-3 text-muted small">
                                        <i class="bi bi-wallet2 fs-4 d-block mb-1"></i>
                                        Chưa có giao dịch thanh toán nào.
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <!-- CARD 3: THAO TÁC ĐƠN HÀNG -->
                    <div class="invd-action-card">
                        <div class="text-center text-muted small fw-semibold mb-2">Thao tác đơn hàng</div>
                        <div class="d-grid gap-2">
                            <button type="button" onclick="openPrintInvoiceModal(${invoice.hoaDonID}, '${invoice.maHoaDon}')"
                                    class="btn btn-primary fw-bold py-2" style="border-radius: 10px;">
                                <i class="bi bi-printer me-2"></i> In hóa đơn
                            </button>
                            <c:if test="${invoice.trangThai == 'Chờ thanh toán'}">
                                <a href="${basePosUrl}?id=${invoice.hoaDonID}"
                                   class="btn btn-outline-danger fw-bold py-2" style="border-radius: 10px;">
                                    <i class="bi bi-pencil-square me-2"></i> Tiếp tục xử lý tại quầy (POS)
                                </a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>

            <!-- DANH SÁCH SẢN PHẨM ĐÃ ĐẶT -->
            <div class="invd-card mb-3">
                <div class="invd-card-header flex-wrap gap-2">
                    <h6 class="invd-card-title">
                        <i class="bi bi-grid text-danger"></i> Sản phẩm đã đặt
                        <span class="badge rounded-pill" id="detailProductCountBadge" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;">${fn:length(details)} sản phẩm</span>
                    </h6>
                </div>
                <div class="invd-filter-bar">
                    <div class="invd-search-pill">
                        <i class="bi bi-search"></i>
                        <input type="text" id="detailProductSearch" placeholder="Tìm mã SP, tên SP..." oninput="filterDetailProducts()">
                    </div>
                    <select id="detailFilterBrand" class="form-select invd-select2" data-placeholder="Thương hiệu" data-search-placeholder="Nhập thương hiệu..." onchange="filterDetailProducts()">
                        <option value=""></option>
                    </select>
                    <select id="detailFilterColor" class="form-select invd-select2" data-placeholder="Màu sắc" data-search-placeholder="Nhập màu sắc..." onchange="filterDetailProducts()">
                        <option value=""></option>
                    </select>
                    <select id="detailFilterSize" class="form-select invd-select2" data-placeholder="Kích cỡ" data-search-placeholder="Nhập kích cỡ..." onchange="filterDetailProducts()">
                        <option value=""></option>
                    </select>
                    <select id="detailFilterPrice" class="form-select invd-select2" data-placeholder="Mức giá" data-search-placeholder="Nhập mức giá..." onchange="filterDetailProducts()">
                        <option value=""></option>
                        <option value="lt1m">Dưới 1.000.000 ₫</option>
                        <option value="1m_3m">1.000.000 ₫ – 3.000.000 ₫</option>
                        <option value="gt3m">Trên 3.000.000 ₫</option>
                    </select>
                    <button type="button" onclick="resetDetailProductFilters()" class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center"
                            style="height: 36px; width: 38px; flex-shrink: 0; border-radius: 8px; border-color: #cbd5e1;" title="Làm mới bộ lọc">
                        <i class="bi bi-arrow-clockwise"></i>
                    </button>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0 invd-table" id="detailProductTable">
                        <thead>
                            <tr>
                                <th class="text-center" style="width: 55px;">STT</th>
                                <th style="width: 100px;">Mã SP</th>
                                <th>Tên sản phẩm</th>
                                <th style="width: 110px;">Màu sắc</th>
                                <th class="text-center" style="width: 85px;">Kích cỡ</th>
                                <th class="text-center" style="width: 75px;">Ảnh</th>
                                <th class="text-center" style="width: 90px;">Số lượng</th>
                                <th class="text-end" style="width: 125px;">Đơn giá</th>
                                <th class="text-end" style="width: 135px;">Thành tiền</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${details}" var="d" varStatus="loop">
                                <tr class="detail-prod-row"
                                    data-code="${d.sanPhamChiTiet.sanPham.maSP}"
                                    data-name="${d.sanPhamChiTiet.sanPham.tenSP}"
                                    data-brand="${d.sanPhamChiTiet.sanPham.thuongHieu.tenThuongHieu}"
                                    data-color="${d.sanPhamChiTiet.mauSac.tenMau}"
                                    data-size="${d.sanPhamChiTiet.kichCo.tenKichCo}"
                                    data-price="${d.donGia}">
                                    <td class="text-center text-muted fw-semibold detail-stt-cell">${loop.index + 1}</td>
                                    <td class="fw-bold text-dark">${d.sanPhamChiTiet.sanPham.maSP}</td>
                                    <td>
                                        <div class="fw-semibold text-dark">${d.sanPhamChiTiet.sanPham.tenSP}</div>
                                        <small class="text-muted">${d.sanPhamChiTiet.sanPham.thuongHieu.tenThuongHieu}</small>
                                    </td>
                                    <td>${d.sanPhamChiTiet.mauSac.tenMau}</td>
                                    <td class="text-center">
                                        <span class="badge bg-light text-dark border">${d.sanPhamChiTiet.kichCo.tenKichCo}</span>
                                    </td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${not empty d.sanPhamChiTiet.sanPham.hinhAnh}">
                                                <img src="${pageContext.request.contextPath}/uploads/products/${d.sanPhamChiTiet.sanPham.hinhAnh}"
                                                     alt="${d.sanPhamChiTiet.sanPham.tenSP}"
                                                     style="width: 36px; height: 36px; object-fit: cover; border-radius: 8px; border: 1px solid #cbd5e1;">
                                            </c:when>
                                            <c:otherwise>
                                                <div class="d-inline-flex align-items-center justify-content-center rounded-2"
                                                     style="width: 36px; height: 36px; background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;">
                                                    <i class="bi bi-bag-fill" style="font-size: 14px;"></i>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center fw-bold">${d.soLuong}</td>
                                    <td class="text-end text-nowrap"><fmt:formatNumber value="${d.donGia}" type="number" maxFractionDigits="0"/> ₫</td>
                                    <td class="text-end text-nowrap fw-bold text-danger"><fmt:formatNumber value="${d.thanhTien}" type="number" maxFractionDigits="0"/> ₫</td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty details}">
                                <tr>
                                    <td colspan="9" class="text-center py-4 text-muted">Hóa đơn chưa có sản phẩm nào.</td>
                                </tr>
                            </c:if>
                            <tr id="detailEmptyFilterRow" style="display: none;">
                                <td colspan="9" class="text-center py-4 text-muted">Không tìm thấy sản phẩm nào phù hợp với bộ lọc.</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- MODAL LỊCH SỬ THAO TÁC -->
            <div class="modal fade" id="historyModal" tabindex="-1" aria-hidden="true">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content" style="border-radius: 14px; border: 1px solid #cbd5e1;">
                        <div class="modal-header py-2 px-3 bg-white border-bottom">
                            <h6 class="modal-title fw-bold mb-0">
                                <i class="bi bi-clock-history text-danger me-2"></i>Lịch sử thao tác hóa đơn
                            </h6>
                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                        </div>
                        <div class="modal-body p-3" style="max-height: 360px; overflow-y: auto;">
                            <c:choose>
                                <c:when test="${not empty histories}">
                                    <ul class="list-group list-group-flush">
                                        <c:forEach items="${histories}" var="h">
                                            <li class="list-group-item px-0 py-2 d-flex justify-content-between align-items-center">
                                                <div>
                                                    <div class="fw-semibold text-dark small">${h.hanhDong}</div>
                                                    <small class="text-muted">Người thực hiện: ${h.nguoiThaoTac}</small>
                                                </div>
                                                <small class="text-muted text-nowrap">
                                                    <c:set var="hDt" value="${h.thoiGian != null ? h.thoiGian.toString() : ''}"/>
                                                    <c:choose>
                                                        <c:when test="${fn:length(hDt) >= 16}">${fn:substring(hDt, 8, 10)}/${fn:substring(hDt, 5, 7)}/${fn:substring(hDt, 0, 4)} ${fn:substring(hDt, 11, 16)}</c:when>
                                                        <c:otherwise>${hDt}</c:otherwise>
                                                    </c:choose>
                                                </small>
                                            </li>
                                        </c:forEach>
                                    </ul>
                                </c:when>
                                <c:otherwise>
                                    <div class="text-center py-3 text-muted small">Chưa có lịch sử thao tác nào.</div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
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
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const baseInvoicePrintUrl = '${baseInvoiceUrl}';
    let printInvoiceModalInstance = null;

    function stripVietnameseAccents(str) {
        return (str || '').toString().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D').toLowerCase();
    }

    function populateDetailFilterOptions() {
        const rows = document.querySelectorAll('#detailProductTable tbody tr.detail-prod-row');
        function fillSelect(selectId, attr) {
            const sel = document.getElementById(selectId);
            if (!sel) return;
            const vals = new Set();
            rows.forEach(function (tr) {
                const v = (tr.getAttribute(attr) || '').trim();
                if (v) vals.add(v);
            });
            Array.from(vals).sort().forEach(function (v) {
                const opt = document.createElement('option');
                opt.value = v;
                opt.textContent = v;
                sel.appendChild(opt);
            });
        }
        fillSelect('detailFilterBrand', 'data-brand');
        fillSelect('detailFilterColor', 'data-color');
        fillSelect('detailFilterSize', 'data-size');
    }

    function initDetailFilterSelect2() {
        if (!window.jQuery || !jQuery.fn || !jQuery.fn.select2) return;
        jQuery('.invd-select2').each(function () {
            const $el = jQuery(this);
            $el.select2({
                width: '100%',
                placeholder: $el.data('placeholder') || '',
                allowClear: true,
                language: {
                    noResults: function () { return 'Không tìm thấy'; }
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
                const hint = $el.data('search-placeholder') || 'Tìm kiếm...';
                setTimeout(function () {
                    const field = document.querySelector('.select2-container--open .select2-search__field');
                    if (field) field.setAttribute('placeholder', hint);
                }, 0);
            });
        });
    }

    function filterDetailProducts() {
        const kw = stripVietnameseAccents((document.getElementById('detailProductSearch').value || '').trim());
        const brand = (document.getElementById('detailFilterBrand').value || '').trim();
        const color = (document.getElementById('detailFilterColor').value || '').trim();
        const size = (document.getElementById('detailFilterSize').value || '').trim();
        const priceRange = (document.getElementById('detailFilterPrice').value || '').trim();

        const rows = document.querySelectorAll('#detailProductTable tbody tr.detail-prod-row');
        let visibleCount = 0;
        rows.forEach(function (tr) {
            const code = stripVietnameseAccents(tr.getAttribute('data-code'));
            const name = stripVietnameseAccents(tr.getAttribute('data-name'));
            const rBrand = (tr.getAttribute('data-brand') || '').trim();
            const rColor = (tr.getAttribute('data-color') || '').trim();
            const rSize = (tr.getAttribute('data-size') || '').trim();
            const rPrice = parseFloat(tr.getAttribute('data-price') || '0') || 0;

            let match = true;
            if (kw && code.indexOf(kw) === -1 && name.indexOf(kw) === -1 && stripVietnameseAccents(rBrand).indexOf(kw) === -1) {
                match = false;
            }
            if (match && brand && rBrand !== brand) match = false;
            if (match && color && rColor !== color) match = false;
            if (match && size && rSize !== size) match = false;
            if (match && priceRange) {
                if (priceRange === 'lt1m' && !(rPrice < 1000000)) match = false;
                if (priceRange === '1m_3m' && !(rPrice >= 1000000 && rPrice <= 3000000)) match = false;
                if (priceRange === 'gt3m' && !(rPrice > 3000000)) match = false;
            }

            tr.style.display = match ? '' : 'none';
            if (match) {
                visibleCount++;
                const sttCell = tr.querySelector('.detail-stt-cell');
                if (sttCell) sttCell.textContent = String(visibleCount);
            }
        });

        const emptyRow = document.getElementById('detailEmptyFilterRow');
        if (emptyRow && rows.length > 0) {
            emptyRow.style.display = visibleCount === 0 ? '' : 'none';
        }
        const badge = document.getElementById('detailProductCountBadge');
        if (badge) badge.textContent = visibleCount + ' sản phẩm';
    }

    function resetDetailProductFilters() {
        const s = document.getElementById('detailProductSearch');
        if (s) s.value = '';
        ['detailFilterBrand', 'detailFilterColor', 'detailFilterSize', 'detailFilterPrice'].forEach(function (id) {
            const el = document.getElementById(id);
            if (el) {
                el.value = '';
                if (window.jQuery && jQuery.fn.select2) {
                    jQuery(el).trigger('change.select2');
                }
            }
        });
        filterDetailProducts();
    }

    document.addEventListener('DOMContentLoaded', function () {
        populateDetailFilterOptions();
        initDetailFilterSelect2();
    });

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
