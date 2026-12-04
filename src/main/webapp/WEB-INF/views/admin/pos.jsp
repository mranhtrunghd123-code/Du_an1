<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bán Hàng POS | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
    <!-- Thư viện quét mã QR / Barcode bằng Camera HTML5 -->
    <script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
    <style>
        html, body {
            height: 100vh;
            overflow: hidden;
            margin: 0;
            padding: 0;
            background-color: #ffffff;
        }
        .pos-wrapper {
            height: 100vh;
            display: flex;
            overflow: hidden;
        }
        .pos-body-content {
            flex: 1;
            min-width: 0;
            display: flex;
            flex-direction: column;
            height: 100vh;
            overflow: hidden;
            background-color: #ffffff;
        }
        .topbar {
            margin-bottom: 0 !important;
            flex-shrink: 0;
        }
        .pos-main-container {
            flex: 1;
            min-height: 0;
            overflow: hidden;
            padding: 12px 16px;
        }

        /* CARD CHUNG POS */
        .pos-card {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 14px;
            box-shadow: 0 1px 3px rgba(15, 23, 42, 0.06), 0 1px 2px -1px rgba(15, 23, 42, 0.04);
        }

        /* CỘT TRÁI */
        .left-panel {
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 12px;
            overflow: hidden;
        }
        .pending-card {
            flex-shrink: 0;
            padding: 12px 16px;
        }
        .btn-add-pending {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            color: #111827;
            font-weight: 600;
            font-size: 13px;
            border-radius: 10px;
            padding: 7px 14px;
            transition: all 0.15s ease;
        }
        .btn-add-pending:hover {
            background: #fef2f2;
            border-color: #fecaca;
            color: #dc2626;
        }
        .pending-count-pill {
            background: #f3f4f6;
            color: #4b5563;
            font-size: 12px;
            font-weight: 600;
            padding: 5px 12px;
            border-radius: 999px;
        }
        .pos-invoice-tab {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 9px 16px;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            border: 1px solid #e5e7eb;
            background: #ffffff;
            color: #374151;
            white-space: nowrap;
            transition: all 0.15s ease;
        }
        .pos-invoice-tab:hover {
            border-color: #fecaca;
            background: #fff8f8;
            color: #111827;
        }
        .pos-invoice-tab.active {
            background: #fef2f2;
            border-color: #fca5a5;
            color: #111827;
            box-shadow: 0 1px 2px rgba(220, 38, 38, 0.08);
        }
        .pos-unpaid-row {
            margin-top: 10px;
            padding-top: 10px;
            border-top: 1px dashed #fecaca;
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .pos-invoice-tab-unpaid {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 7px 14px;
            border-radius: 10px;
            font-size: 12.5px;
            font-weight: 700;
            text-decoration: none;
            border: 1.5px solid #ef4444;
            background: #fef2f2;
            color: #dc2626;
            white-space: nowrap;
            transition: all 0.15s ease;
        }
        .pos-invoice-tab-unpaid:hover {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .pos-invoice-tab-unpaid .unpaid-sp-badge {
            background: #dc2626;
            color: #ffffff;
            font-size: 11px;
            font-weight: 700;
            padding: 1px 7px;
            border-radius: 999px;
        }
        .pos-invoice-tab-unpaid:hover .unpaid-sp-badge {
            background: #ffffff;
            color: #dc2626;
        }

        /* GIỎ HÀNG */
        .cart-card {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .cart-card-header {
            padding: 14px 18px;
            border-bottom: 1px solid #cbd5e1;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-shrink: 0;
        }
        .cart-count-badge {
            background: #fef2f2;
            color: #dc2626;
            font-size: 12px;
            font-weight: 600;
            padding: 4px 10px;
            border-radius: 999px;
        }
        .btn-pos-qr-icon {
            width: 38px;
            height: 38px;
            border-radius: 10px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #374151;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            transition: all 0.15s ease;
        }
        .btn-pos-qr-icon:hover {
            border-color: #dc2626;
            color: #dc2626;
            background: #fef2f2;
        }
        .btn-pos-select-product {
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
            border-radius: 10px;
            padding: 7px 16px;
            font-size: 13.5px;
            font-weight: 600;
            transition: all 0.15s ease;
        }
        .btn-pos-select-product:hover {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .cart-card .table-responsive {
            flex: 1;
            overflow-y: auto;
            overflow-x: auto;
            padding: 12px 14px 14px;
        }
        .pos-cart-table-box {
            border: 1px solid #cbd5e1;
            border-radius: 14px;
            overflow: hidden;
            background: #ffffff;
        }
        .pos-cart-table {
            width: 100%;
            table-layout: fixed;
            margin-bottom: 0;
        }
        .pos-cart-table thead th {
            background: #f4f6f9 !important;
            color: #374151 !important;
            font-size: 12px !important;
            font-weight: 600 !important;
            text-transform: none !important;
            letter-spacing: 0 !important;
            border-bottom: 1px solid #cbd5e1 !important;
            padding: 11px 6px !important;
            white-space: nowrap;
        }
        .pos-cart-table tbody td {
            padding: 12px 6px !important;
            border-bottom: 1px solid #e2e8f0 !important;
            font-size: 12.5px;
            color: #1f2937;
            vertical-align: middle;
        }
        .pos-cart-table tbody tr:last-child td {
            border-bottom: none !important;
        }
        .cart-thumb-wrap {
            position: relative;
            width: 40px;
            height: 36px;
            flex-shrink: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .cart-discount-pill {
            position: absolute;
            top: -5px;
            left: -4px;
            background: #ef4444;
            color: #ffffff;
            font-size: 8.5px;
            font-weight: 700;
            padding: 1px 5px;
            border-radius: 999px;
            line-height: 1.3;
            box-shadow: 0 1px 3px rgba(239, 68, 68, 0.35);
            z-index: 2;
        }
        .qty-stepper {
            display: inline-flex;
            align-items: center;
            gap: 3px;
            background: transparent;
        }
        .qty-stepper button {
            border: 1px solid #f1f5f9;
            background: #f8fafc;
            color: #6b7280;
            width: 24px;
            height: 26px;
            border-radius: 6px;
            font-weight: 600;
            font-size: 13px;
            line-height: 1;
            padding: 0;
            transition: all 0.12s;
        }
        .qty-stepper button:hover {
            background: #fef2f2;
            border-color: #fecaca;
            color: #dc2626;
        }
        .qty-stepper input {
            width: 34px;
            height: 26px;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            background: #ffffff;
            text-align: center;
            font-size: 12.5px;
            font-weight: 600;
            color: #111827;
            padding: 0;
            outline: none;
            -moz-appearance: textfield;
        }
        .qty-stepper input::-webkit-outer-spin-button,
        .qty-stepper input::-webkit-inner-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }
        .btn-cart-edit-circle {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            border: none;
            background: #f3f4f6;
            color: #6b7280;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12.5px;
            transition: all 0.15s ease;
        }
        .btn-cart-edit-circle:hover {
            background: #fef2f2;
            color: #dc2626;
        }
        .btn-cart-del-icon {
            width: 26px;
            height: 28px;
            border: none;
            background: transparent;
            color: #9ca3af;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            transition: color 0.15s ease;
        }
        .btn-cart-del-icon:hover {
            color: #dc2626;
        }

        /* MODAL CHỌN SẢN PHẨM ĐỒNG BỘ TYPE BẢNG & PHÂN TRANG */
        .pos-modal-filter-row {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 8px;
            margin-bottom: 14px;
        }
        .pos-search-pill {
            display: flex;
            align-items: center;
            height: 36px;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            background-color: #ffffff;
            padding: 0 12px;
            gap: 8px;
            flex: 1 1 200px;
            min-width: 185px;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .pos-search-pill:focus-within {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .pos-search-pill i {
            color: #9ca3af;
            font-size: 13.5px;
            flex-shrink: 0;
        }
        .pos-search-pill:focus-within i {
            color: #dc2626;
        }
        .pos-search-pill input {
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
            background: transparent !important;
            width: 100%;
            height: 100%;
            padding: 0 !important;
            font-size: 12.5px;
            color: #111827;
        }
        .pos-modal-filter-row .form-select {
            height: 36px;
            font-size: 12.5px;
            border-radius: 10px;
            border-color: #e5e7eb;
            background-color: #ffffff;
        }
        /* SELECT2 CHO BỘ LỌC MODAL SẢN PHẨM (ĐỒNG NHẤT TÔNG ĐỎ CRIMSON) */
        .pos-modal-filter-row .select2-container--default .select2-selection--single {
            height: 36px !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 10px !important;
            background-color: #ffffff !important;
            display: flex !important;
            align-items: center;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .pos-modal-filter-row .select2-container--default.select2-container--open .select2-selection--single,
        .pos-modal-filter-row .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #dc2626 !important;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14) !important;
            outline: none;
        }
        .pos-modal-filter-row .select2-container--default .select2-selection--single .select2-selection__rendered {
            color: #1f2937 !important;
            font-size: 12.5px !important;
            line-height: 34px !important;
            padding-left: 11px !important;
            padding-right: 26px !important;
        }
        .pos-modal-filter-row .select2-container--default .select2-selection--single .select2-selection__placeholder {
            color: #4b5563 !important;
        }
        .pos-modal-filter-row .select2-container--default .select2-selection--single .select2-selection__clear {
            margin-right: 18px;
            color: #9ca3af;
            font-size: 15px;
        }
        .pos-modal-filter-row .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 34px !important;
            right: 6px !important;
        }
        .select2-dropdown {
            border: 1px solid #dc2626 !important;
            border-radius: 10px !important;
            box-shadow: 0 12px 26px -6px rgba(15, 23, 42, 0.16) !important;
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
            height: 35px !important;
            padding: 0 11px !important;
            font-size: 12.5px !important;
            color: #111827 !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-results__option {
            font-size: 12.5px !important;
            padding: 7px 11px !important;
        }
        .select2-container--default .select2-results__option--highlighted.select2-results__option--selectable {
            background-color: #fef2f2 !important;
            color: #dc2626 !important;
            font-weight: 600;
        }
        .select2-container--default .select2-results__option--selected {
            background-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .pos-modal-page-btn {
            min-width: 30px;
            height: 30px;
            padding: 0 8px;
            border-radius: 8px;
            border: 1px solid #e5e7eb;
            background: #ffffff;
            color: #374151;
            font-size: 12px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.12s ease;
        }
        .pos-modal-page-btn:hover:not(:disabled) {
            background: #fef2f2;
            border-color: #fecaca;
            color: #dc2626;
        }
        .pos-modal-page-btn.active {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .pos-modal-page-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
        }

        /* CỘT PHẢI */
        .right-panel {
            height: 100%;
            overflow-y: auto;
            padding-right: 2px;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        .btn-pos-add-cust {
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            border-radius: 10px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #dc2626;
            font-size: 16px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.15s ease;
        }
        .btn-pos-add-cust:hover {
            background: #dc2626;
            color: #ffffff;
            border-color: #dc2626;
        }

        /* VOUCHER ACTIVE BOX (XANH LÁ NHẠT NHƯ ẢNH MẪU) */
        .pos-voucher-active {
            background: #ecfdf5;
            border: 1px solid #a7f3d0;
            border-radius: 10px;
            padding: 9px 12px;
        }

        /* RADIO CHỌN HÌNH THỨC THANH TOÁN (LUÔN 1 HÀNG NGANG) */
        .pos-radio-group {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 4px;
            flex-wrap: nowrap;
        }
        .pos-radio-option {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            cursor: pointer;
            font-size: 12px;
            font-weight: 500;
            color: #374151;
            margin: 0;
            white-space: nowrap;
            user-select: none;
        }
        .pos-radio-option input[type="radio"] {
            appearance: none;
            -webkit-appearance: none;
            width: 15px;
            height: 15px;
            flex-shrink: 0;
            border-radius: 50%;
            border: 1.8px solid #d1d5db;
            background: #ffffff;
            display: inline-grid;
            place-content: center;
            margin: 0;
            cursor: pointer;
            transition: all 0.15s ease;
        }
        .pos-radio-option input[type="radio"]::before {
            content: "";
            width: 7px;
            height: 7px;
            border-radius: 50%;
            transform: scale(0);
            transition: transform 0.12s ease;
            background: #dc2626;
        }
        .pos-radio-option input[type="radio"]:checked {
            border-color: #dc2626;
            background: #fef2f2;
        }
        .pos-radio-option input[type="radio"]:checked::before {
            transform: scale(1);
        }
        .pos-radio-option:has(input:checked) {
            color: #111827;
            font-weight: 600;
        }

        /* KHỐI NHẬP THANH TOÁN GỌN SẠCH */
        .box-cash {
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
        }
        .box-qr {
            border: 1px solid #fecaca;
            background: #fffafa;
            border-radius: 12px;
        }
        .box-combo {
            border: 1px solid #cbd5e1;
            background: #f9fafb;
            border-radius: 12px;
        }
        .qr-code-wrapper {
            border: 2px solid #fecaca !important;
            background: #ffffff;
            box-shadow: 0 3px 10px rgba(220, 38, 38, 0.08);
            transition: transform 0.2s ease;
        }
        .qr-code-wrapper:hover {
            transform: scale(1.02);
        }
        .btn-quick-cash {
            font-size: 10.5px;
            padding: 2px 6px;
            font-weight: 600;
            border-radius: 999px;
            border: 1px solid #e5e7eb;
            background: #ffffff;
            color: #374151;
        }
        .btn-quick-cash:hover {
            background: #fef2f2;
            border-color: #fecaca;
            color: #dc2626;
        }

        /* NÚT CHÂN CARD HỦY / THANH TOÁN */
        .btn-pos-cancel {
            background: #e5e7eb;
            border: none;
            color: #374151;
            font-weight: 600;
            font-size: 13px;
            border-radius: 10px;
            padding: 9px 8px;
            height: 40px;
            white-space: nowrap;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: background 0.15s ease;
        }
        .btn-pos-cancel:hover {
            background: #d1d5db;
            color: #111827;
        }
        .btn-pos-pay {
            background: #dc2626 !important;
            border: none !important;
            color: #ffffff !important;
            font-weight: 600;
            font-size: 13px;
            border-radius: 10px;
            padding: 9px 8px;
            height: 40px;
            white-space: nowrap;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 4px 12px rgba(220, 38, 38, 0.22);
            transition: background 0.15s ease;
        }
        .btn-pos-pay:hover:not(:disabled) {
            background: #b91c1c !important;
        }
        .btn-pos-pay:disabled {
            background: #9ca3af !important;
            box-shadow: none;
        }

        .receipt-preview-box { font-family: 'Courier New', Courier, monospace, Arial; font-size: 13px; color: #000; background: #fff; border: 1px solid #ccc; box-shadow: 0 2px 8px rgba(0,0,0,0.1); border-radius: 8px; }
        .receipt-divider { border-top: 1px dashed #000; margin: 8px 0; }

        /* TÌM KIẾM KHÁCH HÀNG INLINE AUTOCOMPLETE (CHUẨN ẢNH MẪU 2 DÒNG) */
        .pos-cust-combobox {
            position: relative;
            flex: 1;
            min-width: 0;
        }
        .pos-cust-input {
            width: 100%;
            height: 36px;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            background: #f9fafb;
            padding: 0 32px 0 12px;
            font-size: 13px;
            font-weight: 500;
            color: #111827;
            outline: none;
            transition: border-color 0.15s ease, box-shadow 0.15s ease, background-color 0.15s ease;
        }
        .pos-cust-input::placeholder {
            color: #6b7280;
            font-weight: 400;
        }
        .pos-cust-input:focus {
            background: #ffffff;
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.12);
        }
        .pos-cust-clear-btn {
            position: absolute;
            right: 8px;
            top: 50%;
            transform: translateY(-50%);
            width: 22px;
            height: 22px;
            border: none;
            border-radius: 50%;
            background: transparent;
            color: #9ca3af;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
            cursor: pointer;
            padding: 0;
            transition: all 0.12s ease;
        }
        .pos-cust-clear-btn:hover {
            background: #fef2f2;
            color: #dc2626;
        }
        .pos-cust-dropdown {
            position: absolute;
            top: calc(100% + 6px);
            left: 0;
            right: -44px;
            background: #ffffff;
            border: 1px solid #cbd5e1;
            border-radius: 12px;
            box-shadow: 0 14px 32px -6px rgba(15, 23, 42, 0.16);
            max-height: 320px;
            overflow-y: auto;
            z-index: 1070;
            padding: 6px;
            display: none;
        }
        .pos-cust-dropdown.show {
            display: block;
        }
        .pos-cust-option {
            padding: 9px 12px;
            border-radius: 9px;
            cursor: pointer;
            transition: background-color 0.12s ease;
        }
        .pos-cust-option:hover,
        .pos-cust-option.focused {
            background: #fef2f2;
        }
        .pos-cust-option.selected {
            background: #fef2f2;
        }
        .pos-cust-option-name {
            font-size: 13px;
            font-weight: 600;
            color: #111827;
            line-height: 1.3;
        }
        .pos-cust-option.selected .pos-cust-option-name,
        .pos-cust-option:hover .pos-cust-option-name {
            color: #dc2626;
        }
        .pos-cust-option-sub {
            font-size: 11.5px;
            color: #6b7280;
            margin-top: 2px;
            line-height: 1.25;
        }
        .pos-cust-empty {
            padding: 14px 12px;
            text-align: center;
            font-size: 12.5px;
            color: #9ca3af;
        }

        /* Tùy chỉnh thanh cuộn nội bộ mượt mà */
        ::-webkit-scrollbar { width: 5px; height: 5px; }
        ::-webkit-scrollbar-thumb { background: #d1d5db; border-radius: 4px; }
        ::-webkit-scrollbar-thumb:hover { background: #9ca3af; }
    </style>
</head>
<body>

<!-- ÁNH XẠ ID PHƯƠNG THỨC TIỀN MẶT (PT01) VÀ VIETQR (QR) -->
<c:set var="cashId" value="1"/>
<c:set var="qrId" value="3"/>
<c:forEach items="${paymentMethods}" var="m">
    <c:if test="${m.maPhuongThuc == 'PT01'}"><c:set var="cashId" value="${m.phuongThucID}"/></c:if>
    <c:if test="${m.maPhuongThuc == 'QR'}"><c:set var="qrId" value="${m.phuongThucID}"/></c:if>
</c:forEach>

<div class="pos-wrapper">
    <!-- SIDEBAR -->
    <c:choose>
        <c:when test="${sessionScope.role == 'NV'}"><jsp:include page="/WEB-INF/views/employee/layout/sidebar.jsp"/></c:when>
        <c:otherwise><jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/></c:otherwise>
    </c:choose>

    <!-- MAIN BODY -->
    <div class="pos-body-content">
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger alert-dismissible fade show m-2 mb-0 py-2 shadow-sm" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i> ${sessionScope.errorMessage}
                <button type="button" class="btn-close py-2" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="errorMessage" scope="session"/>
        </c:if>
        <c:if test="${not empty sessionScope.successMessage}">
            <div class="alert alert-success alert-dismissible fade show m-2 mb-0 py-2 shadow-sm" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i> ${sessionScope.successMessage}
                <button type="button" class="btn-close py-2" data-bs-dismiss="alert"></button>
            </div>
            <c:remove var="successMessage" scope="session"/>
        </c:if>

        <main class="pos-main-container">
            <c:if test="${empty currentInvoice}">
                <div class="card border-0 shadow-sm text-center py-5">
                    <div class="card-body">
                        <i class="bi bi-receipt-cutoff fs-1 text-muted mb-3 d-block"></i>
                        <h5 class="fw-bold text-secondary">Chưa có hóa đơn nào được chọn</h5>
                        <p class="text-muted">Vui lòng bấm vào nút <strong>"Tạo hóa đơn mới"</strong> ở góc trên bên phải để bắt đầu bán hàng tại quầy.</p>
                        <form action="${posUrl}" method="post" class="d-inline-block">
                            <input type="hidden" name="action" value="create_invoice">
                            <button class="btn btn-primary fw-bold"><i class="bi bi-plus-circle me-1"></i> Bắt đầu tạo hóa đơn mới</button>
                        </form>
                    </div>
                </div>
            </c:if>

            <c:if test="${not empty currentInvoice}">
                <div class="row g-3 h-100">
                    <!-- ================= CỘT TRÁI (HÓA ĐƠN CHỜ + GIỎ HÀNG RỘNG) ================= -->
                    <div class="col-12 col-xl-8 h-100">
                        <div class="left-panel">
                            <!-- CARD 1: HÓA ĐƠN CHỜ -->
                            <div class="pos-card pending-card">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <form action="${posUrl}" method="post" class="m-0" onsubmit="return checkPendingInvoiceLimit(${fn:length(pendingInvoices)})">
                                        <input type="hidden" name="action" value="create_invoice">
                                        <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                        <button type="submit" class="btn-add-pending">
                                            <i class="bi bi-plus-lg me-1"></i> Thêm hóa đơn chờ
                                        </button>
                                    </form>
                                    <span class="pending-count-pill" style="${fn:length(pendingInvoices) >= 5 ? 'background: #fef2f2; color: #dc2626; border: 1px solid #fecaca;' : ''}">
                                        ${fn:length(pendingInvoices)}/5 hóa đơn
                                    </span>
                                </div>
                                <div class="d-flex gap-2 overflow-auto pb-1 align-items-center">
                                    <c:forEach items="${pendingInvoices}" var="inv">
                                        <c:set var="pCount" value="${pendingItemCounts[inv.hoaDonID] != null ? pendingItemCounts[inv.hoaDonID] : 0}"/>
                                        <c:if test="${inv.hoaDonID == currentInvoice.hoaDonID or pCount == 0}">
                                            <a href="${posUrl}?id=${inv.hoaDonID}" class="pos-invoice-tab ${currentInvoice.hoaDonID == inv.hoaDonID ? 'active' : ''}">
                                                <span>${inv.maHoaDon}</span>
                                                <c:choose>
                                                    <c:when test="${currentInvoice.hoaDonID == inv.hoaDonID}">
                                                        <span class="text-muted fw-normal" style="font-size: 12px;">(${fn:length(invoiceDetails)}SP)</span>
                                                    </c:when>
                                                    <c:when test="${inv.trangThai == 'Thanh toán một phần'}">
                                                        <span class="badge bg-warning-subtle text-warning-emphasis ms-1" style="font-size: 10px;">1 phần</span>
                                                    </c:when>
                                                </c:choose>
                                            </a>
                                        </c:if>
                                    </c:forEach>
                                </div>

                                <!-- HÀNG DƯỚI: HÓA ĐƠN CHƯA THANH TOÁN NHƯNG ĐÃ CÓ SẢN PHẨM (BÁO ĐỎ KHI CHUYỂN SANG ĐƠN KHÁC) -->
                                <c:if test="${hasOtherUnpaidWithItems}">
                                    <div class="pos-unpaid-row">
                                        <span class="text-danger fw-semibold d-inline-flex align-items-center" style="font-size: 11.5px;">
                                            <i class="bi bi-exclamation-triangle-fill me-1"></i>Chưa thanh toán:
                                        </span>
                                        <c:forEach items="${pendingInvoices}" var="inv">
                                            <c:set var="pCount" value="${pendingItemCounts[inv.hoaDonID] != null ? pendingItemCounts[inv.hoaDonID] : 0}"/>
                                            <c:if test="${inv.hoaDonID != currentInvoice.hoaDonID and pCount > 0}">
                                                <a href="${posUrl}?id=${inv.hoaDonID}" class="pos-invoice-tab-unpaid" title="Hóa đơn chưa thanh toán đang có ${pCount} sản phẩm — Bấm để xử lý">
                                                    <i class="bi bi-dot fs-5 lh-1" style="margin: 0 -4px;"></i>
                                                    <span>${inv.maHoaDon}</span>
                                                    <span class="unpaid-sp-badge">${pCount} SP</span>
                                                </a>
                                            </c:if>
                                        </c:forEach>
                                    </div>
                                </c:if>
                            </div>

                            <!-- CARD 2: GIỎ HÀNG CHIẾM TRỌN CHIỀU CAO -->
                            <div class="pos-card cart-card">
                                <div class="cart-card-header">
                                    <div class="d-flex align-items-center gap-2 flex-wrap">
                                        <h6 class="fw-bold mb-0 text-dark" style="font-size: 15.5px;">Giỏ hàng</h6>
                                        <span class="cart-count-badge">${fn:length(invoiceDetails)} sản phẩm</span>
                                        <c:if test="${currentInvoice.trangThai == 'Thanh toán một phần'}">
                                            <span class="badge bg-warning-subtle text-warning-emphasis" style="font-size: 11px;">
                                                <i class="bi bi-hourglass-split me-1"></i>Thanh toán 1 phần
                                            </span>
                                        </c:if>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <button type="button" class="btn-pos-qr-icon"
                                                onclick="openProductQrScanner()"
                                                title="Quét mã QR / Barcode sản phẩm để thêm nhanh vào giỏ">
                                            <i class="bi bi-qr-code-scan"></i>
                                        </button>
                                        <button type="button" class="btn-pos-select-product"
                                                data-bs-toggle="modal" data-bs-target="#selectProductModal">
                                            <i class="bi bi-plus-lg me-1"></i> Chọn sản phẩm
                                        </button>
                                    </div>
                                </div>

                                <div class="table-responsive">
                                    <fmt:setLocale value="vi_VN"/>
                                    <c:choose>
                                        <c:when test="${not empty invoiceDetails}">
                                            <div class="pos-cart-table-box">
                                                <table class="table table-hover align-middle pos-cart-table">
                                                    <thead class="sticky-top">
                                                        <tr>
                                                            <th class="text-center" style="width: 5%;">STT</th>
                                                            <th class="text-center" style="width: 14%;">Mã sản phẩm</th>
                                                            <th class="text-center" style="width: 23%;">Tên sản phẩm</th>
                                                            <th class="text-center" style="width: 10%;">Màu sắc</th>
                                                            <th class="text-center" style="width: 8%;">Kích cỡ</th>
                                                            <th class="text-center" style="width: 15%;">Số lượng</th>
                                                            <th class="text-center" style="width: 14%;">Đơn giá</th>
                                                            <th class="text-center" style="width: 11%;">Thao tác</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <c:forEach items="${invoiceDetails}" var="d" varStatus="st">
                                                            <%-- Chỉ hiển thị % giảm & giá gốc gạch ngang khi bản thân sản phẩm có giá ưu đãi riêng (không tự quy đổi % ảo từ voucher hóa đơn) --%>
                                                            <c:set var="origUnitPrice" value="${d.donGia}"/>
                                                            <c:set var="finalUnitPrice" value="${d.donGia}"/>
                                                            <c:set var="discPct" value="0"/>
                                                            <c:if test="${d.sanPhamChiTiet.giaBan != null and d.sanPhamChiTiet.giaBan > d.donGia}">
                                                                <c:set var="origUnitPrice" value="${d.sanPhamChiTiet.giaBan}"/>
                                                                <c:set var="finalUnitPrice" value="${d.donGia}"/>
                                                                <c:set var="discPct" value="${((origUnitPrice - finalUnitPrice) * 100) / origUnitPrice}"/>
                                                            </c:if>
                                                            <tr>
                                                                <td class="text-center text-muted fw-medium">${st.count}</td>
                                                                <td class="text-center fw-medium text-secondary text-nowrap">${d.sanPhamChiTiet.sanPham.maSP}</td>
                                                                <td class="text-start">
                                                                    <div class="d-flex align-items-center justify-content-start gap-2 mx-auto" style="width: 100%; max-width: 175px;">
                                                                        <div class="cart-thumb-wrap" style="width: 36px; height: 36px;">
                                                                            <c:if test="${discPct > 0}">
                                                                                <span class="cart-discount-pill">-<fmt:formatNumber value="${discPct}" maxFractionDigits="0"/>%</span>
                                                                            </c:if>
                                                                            <c:choose>
                                                                                <c:when test="${not empty d.sanPhamChiTiet.sanPham.hinhAnh}">
                                                                                    <img src="${pageContext.request.contextPath}/uploads/products/${d.sanPhamChiTiet.sanPham.hinhAnh}"
                                                                                         alt="${d.sanPhamChiTiet.sanPham.tenSP}"
                                                                                         style="width: 36px; height: 36px; object-fit: cover; border-radius: 8px; border: 1px solid #f1f5f9;">
                                                                                </c:when>
                                                                                <c:otherwise>
                                                                                    <div class="d-inline-flex align-items-center justify-content-center rounded-2"
                                                                                         style="width: 36px; height: 36px; background: #fef2f2; color: #dc2626;">
                                                                                        <i class="bi bi-bag-fill" style="font-size: 14px;"></i>
                                                                                    </div>
                                                                                </c:otherwise>
                                                                            </c:choose>
                                                                        </div>
                                                                        <div class="fw-semibold text-dark text-truncate text-start" style="line-height: 1.3; min-width: 0; flex: 1;" title="${d.sanPhamChiTiet.sanPham.tenSP}">
                                                                            ${d.sanPhamChiTiet.sanPham.tenSP}
                                                                        </div>
                                                                    </div>
                                                                </td>
                                                                <td class="text-center text-nowrap">${d.sanPhamChiTiet.mauSac.tenMau}</td>
                                                                <td class="text-center text-nowrap">${d.sanPhamChiTiet.kichCo.tenKichCo}</td>
                                                                <td class="text-center">
                                                                    <form action="${posUrl}" method="post" class="m-0 d-inline-block" onsubmit="return validateCartQtyForm(this)">
                                                                        <input type="hidden" name="action" value="update_quantity">
                                                                        <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                                                        <input type="hidden" name="spctId" value="${d.sanPhamChiTiet.spctID}">
                                                                        <div class="qty-stepper">
                                                                            <button type="button" onclick="adjustCartQty(this, -1)" title="Giảm số lượng">−</button>
                                                                            <input type="number" name="quantity" value="${d.soLuong}" min="1" max="${d.sanPhamChiTiet.soLuongTon + d.soLuong}" data-prev="${d.soLuong}" onchange="validateAndSubmitCartQty(this)">
                                                                            <button type="button" onclick="adjustCartQty(this, 1)" title="Tăng số lượng">+</button>
                                                                        </div>
                                                                    </form>
                                                                </td>
                                                                <td class="text-center text-nowrap">
                                                                    <div class="fw-bold" style="color: #dc2626; font-size: 12.5px; line-height: 1.3;">
                                                                        <fmt:formatNumber value="${finalUnitPrice}" type="number" maxFractionDigits="0"/> ₫
                                                                    </div>
                                                                    <c:if test="${discPct > 0}">
                                                                        <div class="text-muted text-decoration-line-through" style="font-size: 11px; line-height: 1.2;">
                                                                            <fmt:formatNumber value="${origUnitPrice}" type="number" maxFractionDigits="0"/> ₫
                                                                        </div>
                                                                    </c:if>
                                                                </td>
                                                                <td class="text-center text-nowrap">
                                                                    <div class="d-inline-flex align-items-center gap-1">
                                                                        <button type="button" class="btn-cart-edit-circle"
                                                                                onclick="openEditCartItemModal(${d.sanPhamChiTiet.spctID}, '${fn:escapeXml(d.sanPhamChiTiet.sanPham.tenSP)}', '${fn:escapeXml(d.sanPhamChiTiet.mauSac.tenMau)}', '${fn:escapeXml(d.sanPhamChiTiet.kichCo.tenKichCo)}', ${d.soLuong}, ${d.sanPhamChiTiet.soLuongTon + d.soLuong})"
                                                                                title="Sửa số lượng">
                                                                            <i class="bi bi-pencil"></i>
                                                                        </button>
                                                                        <form action="${posUrl}" method="post" class="m-0 d-inline-block" onsubmit="return confirm('Xóa sản phẩm này khỏi giỏ?');">
                                                                            <input type="hidden" name="action" value="remove_product">
                                                                            <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                                                            <input type="hidden" name="spctId" value="${d.sanPhamChiTiet.spctID}">
                                                                            <button type="submit" class="btn-cart-del-icon" title="Xóa khỏi giỏ">
                                                                                <i class="bi bi-trash"></i>
                                                                            </button>
                                                                        </form>
                                                                    </div>
                                                                </td>
                                                            </tr>
                                                        </c:forEach>
                                                    </tbody>
                                                </table>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="h-100 d-flex flex-column align-items-center justify-content-center text-center py-5 text-muted">
                                                <i class="bi bi-cart3 mb-2" style="font-size: 40px; color: #d1d5db;"></i>
                                                <div class="fw-semibold text-secondary" style="font-size: 14px;">Giỏ hàng đang trống</div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- ================= CỘT PHẢI (KHÁCH HÀNG & THÔNG TIN ĐƠN HÀNG) ================= -->
                    <div class="col-12 col-xl-4 h-100">
                        <div class="right-panel">
                            <!-- CARD 1: KHÁCH HÀNG (GÕ TÌM TRỰC TIẾP 2 DÒNG, MẶC ĐỊNH KHÁCH HÀNG VÃNG LAI) -->
                            <div class="pos-card px-3 py-2">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <span class="fw-bold text-dark" style="font-size: 14px;">Khách hàng</span>
                                    <c:if test="${empty currentInvoice.khachHang}">
                                        <span class="badge rounded-pill" style="background: #f3f4f6; color: #6b7280; font-size: 10.5px; font-weight: 500;">Mặc định: Vãng lai</span>
                                    </c:if>
                                </div>
                                <div class="d-flex align-items-center gap-2">
                                    <form action="${posUrl}" method="post" class="m-0 pos-cust-combobox" id="posCustomerForm">
                                        <input type="hidden" name="action" value="select_customer">
                                        <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                        <input type="hidden" name="paymentMode" id="posCustomerPaymentMode" value="${param.mode}">
                                        <input type="hidden" name="customerId" id="posCustomerIdInput" value="${not empty currentInvoice.khachHang ? currentInvoice.khachHang.khachHangID : ''}">

                                        <input type="text"
                                               id="posCustomerSearchInput"
                                               class="pos-cust-input"
                                               autocomplete="off"
                                               placeholder="Nhập tên hoặc số điện thoại khách hàng"
                                               value="<c:if test='${not empty currentInvoice.khachHang}'>${fn:escapeXml(currentInvoice.khachHang.hoTen)}<c:if test='${not empty currentInvoice.khachHang.soDienThoai}'> - ${fn:escapeXml(currentInvoice.khachHang.soDienThoai)}</c:if></c:if>"
                                               data-saved-label="<c:if test='${not empty currentInvoice.khachHang}'>${fn:escapeXml(currentInvoice.khachHang.hoTen)}<c:if test='${not empty currentInvoice.khachHang.soDienThoai}'> - ${fn:escapeXml(currentInvoice.khachHang.soDienThoai)}</c:if></c:if>">

                                        <c:if test="${not empty currentInvoice.khachHang}">
                                            <button type="button" id="posCustClearBtn" class="pos-cust-clear-btn" onclick="selectPosCustomer('')" title="Bỏ chọn khách hàng">
                                                <i class="bi bi-x-lg"></i>
                                            </button>
                                        </c:if>

                                        <div id="posCustomerDropdown" class="pos-cust-dropdown">
                                            <c:forEach items="${customers}" var="c">
                                                <div class="pos-cust-option ${currentInvoice.khachHang.khachHangID == c.khachHangID ? 'selected' : ''}"
                                                     data-id="${c.khachHangID}"
                                                     data-search="${fn:escapeXml(c.hoTen)} ${fn:escapeXml(c.soDienThoai)} ${fn:escapeXml(c.email)}"
                                                     onmousedown="event.preventDefault(); selectPosCustomer('${c.khachHangID}');">
                                                    <div class="pos-cust-option-name">${c.hoTen}</div>
                                                    <div class="pos-cust-option-sub">
                                                        <c:choose>
                                                            <c:when test="${not empty c.soDienThoai and not empty c.email}">${c.soDienThoai} - ${c.email}</c:when>
                                                            <c:when test="${not empty c.soDienThoai}">${c.soDienThoai}</c:when>
                                                            <c:when test="${not empty c.email}">${c.email}</c:when>
                                                            <c:otherwise>Chưa cập nhật SĐT / Email</c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </div>
                                            </c:forEach>
                                            <div id="posCustEmptyMsg" class="pos-cust-empty d-none">
                                                Không tìm thấy khách hàng phù hợp
                                            </div>
                                        </div>
                                    </form>
                                    <button type="button" class="btn-pos-add-cust" data-bs-toggle="modal" data-bs-target="#quickAddCustModal" title="Thêm nhanh khách hàng">
                                        <i class="bi bi-plus-lg"></i>
                                    </button>
                                </div>
                            </div>

                            <!-- CARD 2: THÔNG TIN ĐƠN HÀNG & THANH TOÁN -->
                            <div class="pos-card p-3">
                                <div class="d-flex justify-content-between align-items-center mb-2">
                                    <h6 class="fw-bold text-dark mb-0" style="font-size: 14px;">Thông tin đơn hàng</h6>
                                </div>

                                <!-- KHỐI VOUCHER TỰ ĐỘNG (ÁP DỤNG VOUCHER CÓ LỢI NHẤT CHO KHÁCH HÀNG) -->
                                <c:choose>
                                    <c:when test="${not empty currentInvoice.phieuGiamGia}">
                                        <div class="pos-voucher-active mb-2">
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <span class="fw-semibold text-success" style="font-size: 12px;">
                                                    <i class="bi bi-check-circle me-1"></i>Đang áp dụng voucher tốt nhất
                                                </span>
                                                <form action="${posUrl}" method="post" class="m-0" onsubmit="syncVoucherFormMode(this)">
                                                    <input type="hidden" name="action" value="remove_voucher">
                                                    <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                                    <input type="hidden" name="paymentMode" value="${param.mode}">
                                                    <button type="submit" class="btn btn-sm p-0 border-0 text-success" title="Không dùng voucher này">
                                                        <i class="bi bi-x-lg" style="font-size: 12px;"></i>
                                                    </button>
                                                </form>
                                            </div>
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <strong class="font-monospace text-dark" style="font-size: 12.5px;">${currentInvoice.phieuGiamGia.maPhieu}</strong>
                                                <span class="badge" style="background: #d1fae5; color: #059669; font-size: 10.5px;">
                                                    <c:choose>
                                                        <c:when test="${currentInvoice.phieuGiamGia.loaiGiam == 'PERCENT'}"><fmt:formatNumber value="${currentInvoice.phieuGiamGia.giaTriGiam}" maxFractionDigits="0"/>%</c:when>
                                                        <c:otherwise>-<fmt:formatNumber value="${currentInvoice.phieuGiamGia.giaTriGiam}" type="number" maxFractionDigits="0"/>₫</c:otherwise>
                                                    </c:choose>
                                                </span>
                                            </div>
                                            <div class="d-flex justify-content-between align-items-center" style="font-size: 11.5px;">
                                                <span class="text-muted">Giá trị giảm:</span>
                                                <strong class="text-success">-<fmt:formatNumber value="${currentInvoice.tienGiam}" type="number" maxFractionDigits="0"/> ₫</strong>
                                            </div>
                                        </div>
                                    </c:when>
                                    <c:when test="${not empty invoiceDetails and not empty bestAvailableVoucher}">
                                        <form action="${posUrl}" method="post" class="m-0 mb-2" onsubmit="syncVoucherFormMode(this)">
                                            <input type="hidden" name="action" value="apply_best_voucher">
                                            <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                            <input type="hidden" name="paymentMode" value="${param.mode}">
                                            <button type="submit" class="btn btn-sm w-100 d-flex justify-content-between align-items-center px-3 py-2"
                                                    style="background: #f0fdf4; border: 1px dashed #86efac; color: #15803d; border-radius: 10px; font-size: 12px;">
                                                <span><i class="bi bi-stars me-1"></i>Áp dụng voucher tốt nhất: <strong>${bestAvailableVoucher.maPhieu}</strong></span>
                                                <span class="fw-bold">-<fmt:formatNumber value="${bestAvailableDiscount}" type="number" maxFractionDigits="0"/> ₫</span>
                                            </button>
                                        </form>
                                    </c:when>
                                </c:choose>

                                <c:if test="${not empty invoiceDetails and not empty upsellVoucher}">
                                    <div class="mb-2 px-2 py-1" style="background: #fffbeb; border: 1px solid #fde68a; border-radius: 9px; font-size: 11.5px; line-height: 1.35; color: #374151;">
                                        <i class="bi bi-lightbulb-fill text-warning me-1"></i>
                                        Mua thêm <strong style="color: #d97706;"><fmt:formatNumber value="${upsellMissingAmount}" type="number" maxFractionDigits="0"/> ₫</strong>
                                        để dùng mã <strong class="font-monospace" style="color: #dc2626;">${upsellVoucher.maPhieu}</strong>
                                        (giảm <strong class="text-dark"><fmt:formatNumber value="${upsellPotentialDiscount}" type="number" maxFractionDigits="0"/> ₫</strong>)
                                        — <strong style="color: #059669;">lợi hơn <fmt:formatNumber value="${upsellExtraBenefit}" type="number" maxFractionDigits="0"/> ₫</strong>
                                    </div>
                                </c:if>

                                <!-- TỔNG KẾT TIỀN HÓA ĐƠN (CHỈ HIỆN KHI ĐÃ CÓ SẢN PHẨM TRONG ĐƠN) -->
                                <c:if test="${not empty invoiceDetails}">
                                    <div class="mb-2 pb-2 border-bottom" style="font-size: 12.5px;">
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <span class="text-muted">Tổng tiền hàng (${fn:length(invoiceDetails)} sản phẩm):</span>
                                            <span class="fw-semibold text-dark text-nowrap"><fmt:formatNumber value="${currentInvoice.tienHang}" type="number"/> ₫</span>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <span class="text-muted">Tiền giảm</span>
                                            <span class="text-success fw-semibold text-nowrap">-<fmt:formatNumber value="${currentInvoice.tienGiam}" type="number"/> ₫</span>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center pt-1 border-top">
                                            <span class="fw-bold text-dark" style="font-size: 13.5px;">Khách cần trả</span>
                                            <span class="fw-bold text-dark text-nowrap" style="font-size: 16px;"><fmt:formatNumber value="${currentInvoice.tongTien}" type="number"/> ₫</span>
                                        </div>
                                        <c:if test="${not empty currentPayments}">
                                            <div class="d-flex justify-content-between pt-1 mt-1 border-top text-success fw-semibold" style="font-size: 12px;">
                                                <span>Đã thanh toán:</span>
                                                <span><fmt:formatNumber value="${totalPaid}" type="number"/> ₫</span>
                                            </div>
                                            <div class="d-flex justify-content-between text-danger fw-bold" style="font-size: 12px;">
                                                <span>Còn thiếu:</span>
                                                <span><fmt:formatNumber value="${remainingAmount}" type="number"/> ₫</span>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:if>

                                <!-- SCRIPT CHỐNG CHỚP/NHẢY CHẾ ĐỘ THANH TOÁN -->
                                <script id="earlyModeScript">
                                    (function() {
                                        try {
                                            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
                                            const urlParams = new URLSearchParams(window.location.search);
                                            const urlMode = urlParams.get('mode');
                                            const savedMode = urlMode
                                                              || (invId && sessionStorage.getItem('pos_active_payment_mode_' + invId))
                                                              || sessionStorage.getItem('pos_active_payment_mode')
                                                              || 'CASH';
                                            window.earlyMode = savedMode;
                                            if (savedMode === 'QR' || savedMode === 'COMBO') {
                                                document.write('<style id="earlyModeStyle">' +
                                                    '#cashBox { display: none !important; }' +
                                                    '#qrBox { display: ' + (savedMode === 'QR' ? 'block' : 'none') + ' !important; }' +
                                                    '#comboPaymentBox { display: ' + (savedMode === 'COMBO' ? 'block' : 'none') + ' !important; }' +
                                                '</style>');
                                            }
                                        } catch(e) {}
                                    })();
                                </script>

                                <!-- HÌNH THỨC THANH TOÁN (3 RADIO BUTTON NGANG NHƯ ẢNH MẪU) -->
                                <div class="mb-2">
                                    <div class="text-muted mb-1" style="font-size: 12px; font-weight: 500;">Hình thức thanh toán</div>
                                    <div class="pos-radio-group">
                                        <label class="pos-radio-option" for="radioCash">
                                            <input type="radio" name="posPayMode" id="radioCash" value="CASH" checked onchange="setMode('CASH')">
                                            <span>Tiền mặt</span>
                                        </label>
                                        <label class="pos-radio-option" for="radioQr">
                                            <input type="radio" name="posPayMode" id="radioQr" value="QR" onchange="setMode('QR', true)">
                                            <span>Chuyển khoản</span>
                                        </label>
                                        <label class="pos-radio-option" for="radioCombo">
                                            <input type="radio" name="posPayMode" id="radioCombo" value="COMBO" onchange="setMode('COMBO')">
                                            <span>Kết hợp</span>
                                        </label>
                                    </div>
                                </div>

                                <!-- ================= 1. KHỐI TIỀN MẶT (PT01) ================= -->
                                <div id="cashBox" class="mb-2">
                                    <label class="form-label text-muted mb-1" style="font-size: 12px;">Khách thanh toán</label>
                                    <input type="number" id="cashInput" class="form-control fw-semibold mb-1"
                                           style="height: 34px; border-radius: 9px; font-size: 13.5px;"
                                           placeholder="Nhập số tiền khách đưa"
                                           value="${remainingAmount.longValue()}" oninput="calcChange()">
                                    <div class="d-flex flex-wrap gap-1 mb-1">
                                        <button type="button" class="btn-quick-cash" onclick="setExactCash()">Đúng tiền</button>
                                        <button type="button" class="btn-quick-cash" onclick="addCash(100000)">+100k</button>
                                        <button type="button" class="btn-quick-cash" onclick="addCash(200000)">+200k</button>
                                        <button type="button" class="btn-quick-cash" onclick="setCashVal(500000)">500k</button>
                                        <button type="button" class="btn-quick-cash" onclick="setCashVal(1000000)">1Tr</button>
                                        <button type="button" class="btn-quick-cash" onclick="setCashVal(2000000)">2Tr</button>
                                    </div>
                                    <div class="d-flex justify-content-between align-items-center pt-1 border-top" style="font-size: 12.5px;">
                                        <span class="text-muted">Tiền thừa trả khách</span>
                                        <span class="fw-bold text-dark" id="changeText">0 ₫</span>
                                    </div>
                                </div>

                                <!-- ================= 2. KHỐI QUÉT MÃ QR (QR - VIETQR) ================= -->
                                <c:set var="bankBin" value="970436"/>
                                <c:set var="bankShort" value="VCB"/>
                                <c:set var="bankAccNo" value="9374103939"/>
                                <c:set var="bankAccName" value="PHAN NGOC TRUNG"/>
                                <c:set var="bankFullName" value="Vietcombank (Ngân hàng TMCP Ngoại thương Việt Nam)"/>

                                <c:if test="${not empty bankAccountNo}"><c:set var="bankAccNo" value="${bankAccountNo}"/></c:if>
                                <c:if test="${not empty bankAccountName}"><c:set var="bankAccName" value="${bankAccountName}"/></c:if>
                                <c:if test="${not empty bankName}"><c:set var="bankFullName" value="${bankName}"/></c:if>
                                <c:if test="${not empty bankShortName}"><c:set var="bankShort" value="${bankShortName}"/></c:if>
                                <c:choose>
                                    <c:when test="${bankShort eq 'VCB' || bankShort eq 'VIETCOMBANK'}"><c:set var="bankBin" value="970436"/></c:when>
                                    <c:when test="${bankShort eq 'MB' || bankShort eq 'MBBANK'}"><c:set var="bankBin" value="970422"/></c:when>
                                    <c:when test="${bankShort eq 'TCB' || bankShort eq 'TECHCOMBANK'}"><c:set var="bankBin" value="970407"/></c:when>
                                    <c:when test="${bankShort eq 'CTG' || bankShort eq 'VIETINBANK'}"><c:set var="bankBin" value="970415"/></c:when>
                                    <c:when test="${bankShort eq 'BIDV'}"><c:set var="bankBin" value="970418"/></c:when>
                                    <c:otherwise><c:set var="bankBin" value="970436"/></c:otherwise>
                                </c:choose>

                                <c:set var="qrFinalAmount" value="${remainingAmount.longValue() > 0 ? remainingAmount.longValue() : currentInvoice.tongTien.longValue()}"/>

                                <div id="qrBox" class="mb-2 d-none">
                                    <c:if test="${not empty invoiceDetails}">
                                        <div class="d-flex align-items-center justify-content-between px-3 py-2 rounded-3 mb-2"
                                             style="background: #fff8f8; border: 1px solid #fecaca; font-size: 12.5px;">
                                            <span class="text-muted">Số tiền chuyển khoản</span>
                                            <strong class="text-danger" id="qrAmountDisplay">
                                                <fmt:formatNumber value="${remainingAmount}" type="number"/> ₫
                                            </strong>
                                        </div>
                                        <button type="button" id="btnGenerateQr"
                                                class="btn w-100 fw-semibold d-flex align-items-center justify-content-center gap-2"
                                                style="background: #fef2f2; color: #dc2626; border: 1.5px solid #fca5a5; border-radius: 10px; font-size: 12.5px; padding: 8px 12px;"
                                                onclick="generateAndShowQrModal('QR')">
                                            <i class="bi bi-qr-code-scan"></i>
                                            <span>Xem mã QR thanh toán</span>
                                        </button>
                                    </c:if>
                                </div>

                                <!-- ================= 3. KHỐI THANH TOÁN KẾT HỢP (TIỀN MẶT + QR) ================= -->
                                <div id="comboPaymentBox" class="p-2 box-combo mb-2 d-none">
                                    <div class="d-flex justify-content-between align-items-center mb-2 pb-1 border-bottom">
                                        <span class="fw-bold text-dark" style="font-size: 11.5px;"><i class="bi bi-layers-half text-danger me-1"></i>KẾT HỢP (TIỀN MẶT + QR)</span>
                                        <span class="badge" style="background: #fef2f2; color: #dc2626; font-size: 9.5px;">Tự động chia tiền</span>
                                    </div>

                                    <div class="row g-2">
                                        <!-- CỘT TRÁI: Tiền mặt -->
                                        <div class="col-6">
                                            <div class="p-2 rounded-3 border bg-white h-100">
                                                <div class="d-flex justify-content-between align-items-center mb-1">
                                                    <span class="fw-bold text-dark" style="font-size: 10.5px;">1. Tiền mặt</span>
                                                    <span class="text-muted" style="font-size: 9px;" id="comboCashBadge">50%</span>
                                                </div>
                                                <input type="number" id="comboCashInput" class="form-control form-control-sm fw-bold text-end py-0 mb-1" style="font-size: 12px; height: 28px;" value="0" oninput="calcCombo()">
                                                <div class="d-flex flex-wrap gap-1 mb-1">
                                                    <button type="button" class="btn-quick-cash py-0 px-1" style="font-size: 9px;" onclick="setComboCashPercent(50)">50%</button>
                                                    <button type="button" class="btn-quick-cash py-0 px-1" style="font-size: 9px;" onclick="setComboCashVal(100000)">100k</button>
                                                    <button type="button" class="btn-quick-cash py-0 px-1" style="font-size: 9px;" onclick="setComboCashVal(200000)">200k</button>
                                                    <button type="button" class="btn-quick-cash py-0 px-1" style="font-size: 9px;" onclick="setComboCashVal(500000)">500k</button>
                                                    <button type="button" class="btn-quick-cash py-0 px-1" style="font-size: 9px;" onclick="setComboCashVal(1000000)">1Tr</button>
                                                </div>
                                                <div class="d-flex justify-content-between" style="font-size: 10.5px;">
                                                    <span class="text-muted">Tiền thừa:</span>
                                                    <strong class="text-success" id="comboCashChangeText">0 ₫</strong>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- CỘT PHẢI: Chuyển khoản còn lại + Nút Sinh mã QR -->
                                        <div class="col-6">
                                            <div class="p-2 rounded-3 border bg-white h-100 d-flex flex-column justify-content-between text-center">
                                                <div class="d-flex justify-content-between align-items-center mb-1">
                                                    <span class="fw-bold text-dark" style="font-size: 10.5px;">2. Chuyển khoản</span>
                                                    <span class="badge bg-danger-subtle text-danger" style="font-size: 8.5px;" id="comboQrBadge">Còn lại</span>
                                                </div>
                                                <div class="my-1">
                                                    <div class="text-muted" style="font-size: 10px;">Số tiền cần quét QR:</div>
                                                    <div class="fw-bold text-danger" style="font-size: 14px;" id="comboQrAmountDisplay">0 ₫</div>
                                                </div>
                                                <button type="button" id="btnGenerateComboQr"
                                                        class="btn btn-sm w-100 fw-semibold d-flex align-items-center justify-content-center gap-1"
                                                        style="background: #fef2f2; color: #dc2626; border: 1.5px solid #fca5a5; border-radius: 8px; font-size: 11px; padding: 6px 8px;"
                                                        onclick="generateAndShowQrModal('COMBO')">
                                                    <i class="bi bi-qr-code-scan"></i>
                                                    <span>Sinh mã QR</span>
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- TỔNG KẾT INLINE -->
                                    <div class="mt-2 px-2 py-1 rounded bg-white border d-flex justify-content-between align-items-center" style="font-size: 10.5px;">
                                        <span class="text-muted">TM: <strong class="text-dark" id="comboSummaryCashText">0 ₫</strong></span>
                                        <span class="text-muted">QR: <strong class="text-danger" id="comboSummaryQrText">0 ₫</strong></span>
                                        <span class="fw-bold">Tổng: <span class="text-danger" id="comboSummaryTotalText">0 ₫</span></span>
                                    </div>
                                </div>

                                <!-- GHI CHÚ THANH TOÁN -->
                                <div class="mb-2">
                                    <label for="orderNote" class="form-label text-muted mb-1" style="font-size: 12px;">Ghi chú thanh toán</label>
                                    <textarea id="orderNote" rows="1" class="form-control" style="font-size: 12px; border-radius: 9px; resize: none; height: 34px; padding-top: 6px;" placeholder="Ghi chú thêm nếu cần"></textarea>
                                </div>

                                <!-- 2 NÚT CHÂN CARD SONG SONG (HỦY HÓA ĐƠN | THANH TOÁN) -->
                                <div class="row g-2 mt-3">
                                    <div class="col-6">
                                        <button type="button" class="btn-pos-cancel w-100" data-bs-toggle="modal" data-bs-target="#cancelModal">
                                            Hủy hóa đơn
                                        </button>
                                    </div>
                                    <div class="col-6">
                                        <button type="button" id="payBtn" class="btn-pos-pay w-100"
                                                onclick="openConfirmPaymentModal()" ${empty invoiceDetails ? 'disabled' : ''}>
                                            Thanh toán
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:if>
        </main>
    </div>
</div>

<!-- ============================================================== -->
<!-- MODAL SỬA NHANH SỐ LƯỢNG SẢN PHẨM TRONG GIỎ HÀNG               -->
<!-- ============================================================== -->
<c:if test="${not empty currentInvoice}">
    <div class="modal fade" id="editCartItemModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" style="max-width: 400px;">
            <div class="modal-content border-0 shadow-lg" style="border-radius: 14px;">
                <form action="${posUrl}" method="post" onsubmit="return validateEditCartForm(this)">
                    <input type="hidden" name="action" value="update_quantity">
                    <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                    <input type="hidden" name="spctId" id="editCartSpctId" value="">
                    <div class="modal-header bg-white py-3 px-4 border-bottom">
                        <h6 class="modal-title fw-bold text-dark mb-0">
                            <i class="bi bi-pencil-square text-danger me-2"></i>Cập nhật sản phẩm trong giỏ
                        </h6>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body px-4 py-3">
                        <div class="p-2 rounded-3 bg-light border mb-3">
                            <div class="fw-bold text-dark" id="editCartProdName">--</div>
                            <small class="text-muted" id="editCartProdVariant">--</small>
                        </div>
                        <div class="mb-1">
                            <label for="editCartQtyInput" class="form-label small fw-semibold text-dark">Số lượng mua</label>
                            <input type="number" name="quantity" id="editCartQtyInput" class="form-control fw-bold text-center" min="1" required>
                            <div class="form-text" id="editCartMaxStockHint">Tối đa theo tồn kho</div>
                        </div>
                    </div>
                    <div class="modal-footer bg-white py-2 px-4 border-top">
                        <button type="button" class="btn btn-light btn-sm px-3 fw-semibold" data-bs-dismiss="modal">Hủy</button>
                        <button type="submit" class="btn btn-danger btn-sm px-4 fw-semibold">Lưu thay đổi</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<!-- ============================================================== -->
<!-- MODAL CHỌN SẢN PHẨM TỪ KHO (ĐỒNG BỘ TYPE BẢNG, BỘ LỌC & PHÂN TRANG) -->
<!-- ============================================================== -->
<c:if test="${not empty currentInvoice}">
    <div class="modal fade" id="selectProductModal" tabindex="-1" aria-labelledby="selectProductModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius: 16px; overflow: hidden; height: 590px; max-height: 88vh; display: flex; flex-direction: column;">
                <div class="modal-header bg-white py-3 px-4 border-bottom flex-shrink-0">
                    <div class="d-flex align-items-center gap-2">
                        <span class="d-inline-flex align-items-center justify-content-center rounded-3"
                              style="width: 34px; height: 34px; background: #fef2f2; color: #dc2626;">
                            <i class="bi bi-boxes"></i>
                        </span>
                        <div>
                            <h6 class="modal-title fw-bold text-dark mb-0" id="selectProductModalLabel">Danh sách sản phẩm</h6>
                            <small class="text-muted">Hóa đơn: <strong>${currentInvoice.maHoaDon}</strong></small>
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <button type="button" class="btn btn-outline-danger btn-sm fw-semibold px-3"
                                style="border-radius: 9px; height: 34px;"
                                data-bs-dismiss="modal" onclick="setTimeout(() => openProductQrScanner(), 200)">
                            <i class="bi bi-qr-code-scan me-1"></i> Quét mã QR
                        </button>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                </div>

                <div class="modal-body px-4 py-3 d-flex flex-column" style="flex: 1 1 auto; min-height: 0; overflow: hidden;">
                    <!-- THANH TÌM KIẾM LIỀN MẠCH & BỘ LỌC SELECT2 ĐA TRƯỜNG -->
                    <div class="pos-modal-filter-row flex-shrink-0">
                        <div class="pos-search-pill">
                            <i class="bi bi-search"></i>
                            <input type="text" id="modalProductSearch"
                                   placeholder="Tìm kiếm mã, tên sản phẩm..."
                                   oninput="applyModalProductFilters(true)">
                        </div>
                        <select id="modalFilterBrand" class="form-select modal-select2" style="width: 150px;" data-placeholder="Thương hiệu" data-search-placeholder="Nhập thương hiệu..." onchange="applyModalProductFilters(true)">
                            <option value=""></option>
                        </select>
                        <select id="modalFilterCategory" class="form-select modal-select2" style="width: 140px;" data-placeholder="Thể loại" data-search-placeholder="Nhập thể loại..." onchange="applyModalProductFilters(true)">
                            <option value=""></option>
                        </select>
                        <select id="modalFilterColor" class="form-select modal-select2" style="width: 120px;" data-placeholder="Màu sắc" data-search-placeholder="Nhập màu sắc..." onchange="applyModalProductFilters(true)">
                            <option value=""></option>
                        </select>
                        <select id="modalFilterSize" class="form-select modal-select2" style="width: 112px;" data-placeholder="Kích cỡ" data-search-placeholder="Nhập size..." onchange="applyModalProductFilters(true)">
                            <option value=""></option>
                        </select>
                        <select id="modalFilterPrice" class="form-select modal-select2" style="width: 142px;" data-placeholder="Mức giá" data-search-placeholder="Nhập mức giá..." onchange="applyModalProductFilters(true)">
                            <option value=""></option>
                            <option value="0-1000000">Dưới 1 triệu</option>
                            <option value="1000000-2000000">1 - 2 triệu</option>
                            <option value="2000000-5000000">2 - 5 triệu</option>
                            <option value="5000000-999999999">Trên 5 triệu</option>
                        </select>
                        <button type="button" class="btn btn-light border fw-semibold text-secondary px-3"
                                style="height: 36px; border-radius: 10px; font-size: 12.5px;"
                                onclick="resetModalProductFilters()">
                            <i class="bi bi-arrow-clockwise me-1"></i>Làm mới
                        </button>
                    </div>

                    <!-- BẢNG SẢN PHẨM CÙNG 1 TYPE ĐỒNG BỘ VỚI BẢNG GIỎ HÀNG -->
                    <div class="pos-cart-table-box d-flex flex-column" style="flex: 1 1 auto; min-height: 0;">
                        <div class="table-responsive" style="flex: 1 1 auto; min-height: 0; overflow-y: auto; padding: 0;">
                            <table class="table table-hover align-middle pos-cart-table" id="modalProductTable" style="table-layout: fixed;">
                                <thead class="sticky-top">
                                    <tr>
                                        <th class="text-center" style="width: 6%;">STT</th>
                                        <th class="text-center" style="width: 11%;">Mã sản phẩm</th>
                                        <th class="text-start ps-3" style="width: 22%;">Tên sản phẩm</th>
                                        <th class="text-center" style="width: 9%;">Màu sắc</th>
                                        <th class="text-center" style="width: 7%;">Kích cỡ</th>
                                        <th class="text-center" style="width: 9%;">Ảnh</th>
                                        <th class="text-center" style="width: 9%;">Số lượng</th>
                                        <th class="text-center" style="width: 14%;">Giá bán</th>
                                        <th class="text-center" style="width: 13%;">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${availableProducts}" var="p" varStatus="st">
                                        <tr class="modal-product-row"
                                            data-brand="${fn:escapeXml(p.sanPham.thuongHieu != null ? p.sanPham.thuongHieu.tenThuongHieu : '')}"
                                            data-category="${fn:escapeXml(p.sanPham.mucDich != null ? p.sanPham.mucDich.tenMucDich : '')}"
                                            data-color="${fn:escapeXml(p.mauSac != null ? p.mauSac.tenMau : '')}"
                                            data-size="${fn:escapeXml(p.kichCo != null ? p.kichCo.tenKichCo : '')}"
                                            data-price="${p.giaBan != null ? p.giaBan.longValue() : 0}"
                                            data-search="${fn:escapeXml(p.sanPham.maSP)} ${fn:escapeXml(p.sanPham.tenSP)} ${fn:escapeXml(p.sanPham.thuongHieu != null ? p.sanPham.thuongHieu.tenThuongHieu : '')} ${fn:escapeXml(p.sanPham.mucDich != null ? p.sanPham.mucDich.tenMucDich : '')} ${fn:escapeXml(p.mauSac != null ? p.mauSac.tenMau : '')} ${fn:escapeXml(p.kichCo != null ? p.kichCo.tenKichCo : '')}">
                                            <td class="text-center text-muted fw-medium modal-stt-cell">${st.count}</td>
                                            <td class="text-center fw-medium text-secondary text-nowrap">${p.sanPham.maSP}</td>
                                            <td class="text-start ps-3">
                                                <div class="fw-semibold text-dark text-truncate" title="${p.sanPham.tenSP}">${p.sanPham.tenSP}</div>
                                                <c:if test="${p.sanPham.thuongHieu != null}">
                                                    <div class="text-muted" style="font-size: 11px;">${p.sanPham.thuongHieu.tenThuongHieu}</div>
                                                </c:if>
                                            </td>
                                            <td class="text-center text-nowrap">${p.mauSac.tenMau}</td>
                                            <td class="text-center text-nowrap">${p.kichCo.tenKichCo}</td>
                                            <td class="text-center">
                                                <c:choose>
                                                    <c:when test="${not empty p.sanPham.hinhAnh}">
                                                        <img src="${pageContext.request.contextPath}/uploads/products/${p.sanPham.hinhAnh}"
                                                             alt="${p.sanPham.tenSP}"
                                                             style="width: 38px; height: 38px; object-fit: cover; border-radius: 8px; border: 1px solid #f1f5f9;">
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="d-inline-flex align-items-center justify-content-center rounded-2"
                                                             style="width: 38px; height: 38px; background: #fef2f2; color: #dc2626;">
                                                            <i class="bi bi-bag-fill" style="font-size: 14px;"></i>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td class="text-center">
                                                <span class="badge ${p.soLuongTon > 0 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}">${p.soLuongTon}</span>
                                            </td>
                                            <td class="text-center text-danger fw-bold text-nowrap">
                                                <fmt:formatNumber value="${p.giaBan}" type="number" maxFractionDigits="0"/> ₫
                                            </td>
                                            <td class="text-center">
                                                <c:choose>
                                                    <c:when test="${p.soLuongTon > 0}">
                                                        <form action="${posUrl}" method="post" class="m-0">
                                                            <input type="hidden" name="action" value="add_product">
                                                            <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                                            <input type="hidden" name="spctId" value="${p.spctID}">
                                                            <input type="hidden" name="quantity" value="1">
                                                            <button type="submit" class="btn btn-sm fw-semibold px-3"
                                                                    style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; border-radius: 8px; font-size: 12px;">
                                                                <i class="bi bi-plus-lg me-1"></i>Thêm
                                                            </button>
                                                        </form>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <button type="button" class="btn btn-sm btn-outline-secondary px-2" style="font-size: 12px; border-radius: 8px;"
                                                                onclick="showOutOfStockWarning('${fn:escapeXml(p.sanPham.tenSP)} - ${p.mauSac.tenMau} Sz ${p.kichCo.tenKichCo}')">
                                                            Hết hàng
                                                        </button>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <tr id="modalProductEmptyRow" class="d-none">
                                        <td colspan="9" class="text-center py-4 text-muted">
                                            <i class="bi bi-inbox fs-4 d-block mb-1"></i>Không tìm thấy sản phẩm phù hợp với bộ lọc.
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- CHÂN MODAL: CHỌN SỐ SẢN PHẨM / TRANG & PHÂN TRANG -->
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mt-3 pt-2 flex-shrink-0">
                        <div class="d-flex align-items-center gap-2">
                            <select id="modalPageSize" class="form-select form-select-sm" style="width: 74px; height: 32px; border-radius: 8px; font-size: 12.5px;" onchange="applyModalProductFilters(true)">
                                <option value="5" selected>5</option>
                                <option value="10">10</option>
                                <option value="20">20</option>
                                <option value="50">50</option>
                            </select>
                            <span class="text-muted small" id="modalProductSummary" style="font-size: 12.5px;">Hiển thị 0 sản phẩm</span>
                        </div>
                        <div id="modalPaginationBtns" class="d-flex align-items-center gap-1"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</c:if>

<!-- ============================================================== -->
<!-- MODAL BƯỚC XÁC NHẬN THANH TOÁN (CHỈ HIỆN CÓ / KHÔNG GỌN ĐẸP)  -->
<!-- ============================================================== -->
<div class="modal fade" id="confirmPaymentModal" tabindex="-1" data-bs-backdrop="static" aria-labelledby="confirmPaymentModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 380px;">
        <div class="modal-content border-0 shadow-lg" style="border-radius: 18px;">
            <div class="modal-body px-4 py-4 text-center">
                <div class="d-inline-flex align-items-center justify-content-center rounded-circle mb-3"
                     style="width: 66px; height: 66px; border: 2.5px solid #dc2626; color: #dc2626; font-size: 32px; font-weight: 700;">
                    ?
                </div>
                <h5 class="fw-bold text-dark mb-2" id="confirmPaymentModalLabel">Xác nhận</h5>
                <p class="text-muted mb-4" style="font-size: 13.5px; line-height: 1.5;">
                    Bạn có chắc chắn muốn thanh toán đơn hàng này không?
                </p>
                <div class="d-flex justify-content-center gap-2">
                    <button type="button" class="btn btn-light border px-4 fw-semibold" data-bs-dismiss="modal"
                            style="border-radius: 999px; min-width: 108px; height: 38px;">
                        Không
                    </button>
                    <button type="button" class="btn btn-danger px-4 fw-semibold shadow-sm" id="btnExecutePayment"
                            onclick="executePaymentSubmit()"
                            style="border-radius: 999px; min-width: 108px; height: 38px; background: #dc2626; border-color: #dc2626;">
                        Có
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- FORM ẨN DÙNG ĐỂ SUBMIT DỮ LIỆU THANH TOÁN -->
<c:if test="${not empty currentInvoice}">
    <form action="${posUrl}" method="post" id="payForm" class="d-none">
        <input type="hidden" name="action" id="payFormAction" value="pay">
        <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
        <input type="hidden" name="paymentMethodId" id="payMethodId" value="${cashId}">
        <input type="hidden" name="payAmount" id="payFormAmount" value="${remainingAmount}">
        <input type="hidden" name="cashGiven" id="payFormCashGiven" value="${remainingAmount}">
        <input type="hidden" name="transactionCode" id="payFormTxnCode" value="">
        <input type="hidden" name="note" id="payFormNote" value="">
        <!-- CÁC TRƯỜNG DÀNH RIÊNG CHO THANH TOÁN KẾT HỢP (COMBO) -->
        <input type="hidden" name="comboCashAmount" id="payFormComboCashAmount" value="0">
        <input type="hidden" name="comboCashGiven" id="payFormComboCashGiven" value="0">
        <input type="hidden" name="comboQrAmount" id="payFormComboQrAmount" value="0">
        <input type="hidden" name="cashMethodId" id="payFormCashMethodId" value="${cashId}">
        <input type="hidden" name="qrMethodId" id="payFormQrMethodId" value="${qrId}">
        <input type="hidden" name="senderBank" id="payFormSenderBank" value="">
        <input type="hidden" name="senderName" id="payFormSenderName" value="">
    </form>
</c:if>

<!-- ============================================================== -->
<!-- POPUP CHI TIẾT HÓA ĐƠN & IN TẠI CHỖ / GỬI GMAIL (SUCCESS MODAL)-->
<!-- ============================================================== -->
<c:if test="${not empty lastPaidInvoice}">
    <div class="modal fade" id="successModal" tabindex="-1" data-bs-backdrop="static" data-bs-keyboard="false" aria-labelledby="successModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content shadow-lg border-0">
                <div class="modal-header bg-success text-white py-2">
                    <h5 class="modal-title fw-bold" id="successModalLabel">
                        <i class="bi bi-check-circle-fill me-2"></i> Thanh toán thành công - Hóa đơn ${lastPaidInvoice.maHoaDon}
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4 bg-light">
                    <div class="row">
                        <!-- Cột Trái: Khung Hóa Đơn Xem Trước (Printable Receipt Area) -->
                        <div class="col-lg-7 mb-3 mb-lg-0">
                            <div id="printableReceiptArea" class="receipt-preview-box p-3 mx-auto" style="max-width: 400px;">
                                <div class="text-center fw-bold fs-6">SHOE SHOP - RUNMAX</div>
                                <div class="text-center text-muted" style="font-size: 11px;">123 Cầu Giấy, Hà Nội | Hotline: 0988.888.999</div>
                                <div class="receipt-divider"></div>

                                <div class="text-center fw-bold fs-6">HÓA ĐƠN BÁN HÀNG</div>
                                <div class="text-center">Mã HĐ: <strong>${lastPaidInvoice.maHoaDon}</strong></div>
                                <div class="text-center text-muted" style="font-size: 11px;">Thời gian: ${lastPaidInvoice.ngayTao}</div>
                                <div class="receipt-divider"></div>

                                <div><strong>Thu ngân:</strong> ${lastPaidInvoice.nhanVien != null ? lastPaidInvoice.nhanVien.hoTen : 'Nhân viên'}</div>
                                <div><strong>Khách hàng:</strong> ${lastPaidInvoice.khachHang != null ? lastPaidInvoice.khachHang.hoTen : 'Khách hàng vãng lai'}</div>
                                <c:if test="${not empty lastPaidInvoice.khachHang.soDienThoai}">
                                    <div><strong>SĐT:</strong> ${lastPaidInvoice.khachHang.soDienThoai}</div>
                                </c:if>
                                <div class="receipt-divider"></div>

                                <table style="width: 100%; border-collapse: collapse; margin: 6px 0; font-size: 12px;">
                                    <thead>
                                        <tr style="border-bottom: 1px dashed #666;">
                                            <th style="text-align: left;">Sản phẩm</th>
                                            <th style="text-align: center; width: 35px;">SL</th>
                                            <th style="text-align: right; width: 75px;">Đ.Giá</th>
                                            <th style="text-align: right; width: 85px;">T.Tiền</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${lastPaidDetails}" var="d">
                                            <tr>
                                                <td colspan="4" class="fw-bold pt-1">${d.sanPhamChiTiet.sanPham.tenSP}</td>
                                            </tr>
                                            <tr style="border-bottom: 1px dotted #ccc;">
                                                <td style="font-size: 11px; color: #555;">Màu: ${d.sanPhamChiTiet.mauSac.tenMau} - Sz: ${d.sanPhamChiTiet.kichCo.tenKichCo}</td>
                                                <td style="text-align: center;">${d.soLuong}</td>
                                                <td style="text-align: right;"><fmt:formatNumber value="${d.donGia}" type="number"/></td>
                                                <td style="text-align: right; font-weight: bold;"><fmt:formatNumber value="${d.thanhTien}" type="number"/></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>

                                <div class="receipt-divider"></div>

                                <table style="width: 100%; font-size: 13px;">
                                    <tr>
                                        <td>Tiền hàng:</td>
                                        <td style="text-align: right; font-weight: bold;"><fmt:formatNumber value="${lastPaidInvoice.tienHang}" type="number"/> ₫</td>
                                    </tr>
                                    <tr>
                                        <td>Giảm voucher:</td>
                                        <td style="text-align: right; font-weight: bold; color: #dc3545;">- <fmt:formatNumber value="${lastPaidInvoice.tienGiam}" type="number"/> ₫</td>
                                    </tr>
                                    <tr style="font-size: 14px;">
                                        <td class="fw-bold">TỔNG CỘNG:</td>
                                        <td style="text-align: right; font-weight: bold; font-size: 15px;"><fmt:formatNumber value="${lastPaidInvoice.tongTien}" type="number"/> ₫</td>
                                    </tr>
                                </table>

                                <div class="receipt-divider"></div>

                                <c:forEach items="${lastPaidPayments}" var="p">
                                    <div style="font-size: 12px; margin-bottom: 2px;">
                                        <strong>PTTT:</strong> ${p.phuongThuc.tenPhuongThuc} - Thu: <strong><fmt:formatNumber value="${p.soTien}" type="number"/> ₫</strong>
                                        <c:if test="${not empty p.tienKhachDua and p.tienKhachDua > p.soTien}">
                                            <span class="text-muted">(Đưa: <fmt:formatNumber value="${p.tienKhachDua}" type="number"/> ₫, Thừa: <fmt:formatNumber value="${p.tienThua}" type="number"/> ₫)</span>
                                        </c:if>
                                        <c:if test="${not empty p.maGiaoDich}">
                                            <div class="text-muted" style="font-size: 11px;">Mã GD: <strong>${p.maGiaoDich}</strong></div>
                                        </c:if>
                                        <c:if test="${not empty p.ghiChu}">
                                            <div class="text-muted" style="font-size: 11px;">Đối soát: ${p.ghiChu}</div>
                                        </c:if>
                                    </div>
                                </c:forEach>

                                <div class="receipt-divider"></div>
                                <div class="text-center fw-bold" style="font-size: 12px;">CẢM ƠN QUÝ KHÁCH VÀ HẸN GẶP LẠI!</div>
                                <div class="text-center text-muted" style="font-size: 10px;">Đổi trả trong vòng 7 ngày kèm hóa đơn còn nguyên tem mác.</div>
                            </div>
                        </div>

                        <!-- Cột Phải: In PDF & Gửi Gmail -->
                        <div class="col-lg-5 d-flex flex-column justify-content-between">
                            <div>
                                <div class="alert alert-success d-flex align-items-center mb-3">
                                    <i class="bi bi-check-circle-fill fs-3 me-2 text-success"></i>
                                    <div>
                                        <div class="fw-bold">Giao dịch đã hoàn tất!</div>
                                        <small class="text-muted">Hóa đơn đã được chốt và trừ tồn kho đúng 1 lần.</small>
                                    </div>
                                </div>

                                <!-- XEM HÓA ĐƠN CHI TIẾT -->
                                <div class="card border-0 shadow-sm mb-3">
                                    <div class="card-header bg-white py-2">
                                        <h6 class="mb-0 fw-bold text-primary">
                                            <i class="bi bi-receipt me-1"></i> Hóa đơn chi tiết
                                        </h6>
                                    </div>
                                    <div class="card-body p-3">
                                        <p class="small text-muted mb-2">Xem đầy đủ thông tin khách hàng, thanh toán và danh sách sản phẩm của hóa đơn <strong>#${lastPaidInvoice.maHoaDon}</strong>:</p>
                                        <a href="${pageContext.request.contextPath}${(sessionScope.role == 'NV' || sessionScope.role == 'STAFF') ? '/nhan-vien/invoices' : '/admin/invoices'}?action=view&id=${lastPaidInvoice.hoaDonID}"
                                           class="btn btn-outline-primary w-100 fw-bold py-2">
                                            <i class="bi bi-eye-fill me-1"></i> Xem hóa đơn chi tiết
                                        </a>
                                    </div>
                                </div>

                                <!-- IN HÓA ĐƠN & LƯU PDF TẠI CHỖ -->
                                <div class="card border-0 shadow-sm mb-3">
                                    <div class="card-header bg-white py-2">
                                        <h6 class="mb-0 fw-bold text-dark">
                                            <i class="bi bi-printer me-1"></i> In hóa đơn & Lưu PDF
                                        </h6>
                                    </div>
                                    <div class="card-body p-3">
                                        <p class="small text-muted mb-2">In trực tiếp ra máy in nhiệt hoặc chọn <strong>"Save as PDF"</strong>:</p>
                                        <button type="button" class="btn btn-primary w-100 fw-bold py-2 shadow-sm" onclick="printReceiptAtPlace()">
                                            <i class="bi bi-printer-fill me-1"></i> In Hóa Đơn / Lưu PDF
                                        </button>
                                    </div>
                                </div>
                            </div>

                            <div class="text-end mt-2">
                                <button type="button" class="btn btn-secondary w-100 fw-bold" data-bs-dismiss="modal">
                                    <i class="bi bi-x-circle me-1"></i> Đóng & Tiếp tục bán hàng
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</c:if>

<!-- MODAL PHÓNG TO MÃ QR THANH TOÁN GỌN VỪA MÀN HÌNH + ĐẾM NGƯỢC 4 PHÚT -->
<div class="modal fade" id="qrPaymentZoomModal" tabindex="-1" aria-labelledby="qrPaymentZoomModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 390px;">
        <div class="modal-content border-0 shadow-lg overflow-hidden" style="border-radius: 16px;">
            <div class="modal-header text-white py-2 px-3 border-0" style="background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);">
                <h6 class="modal-title fw-bold mb-0 d-flex align-items-center" id="qrPaymentZoomModalLabel" style="font-size: 14px;">
                    <i class="bi bi-qr-code-scan me-2"></i> QUÉT MÃ VIETQR THANH TOÁN
                </h6>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body px-3 py-2 text-center" style="background: linear-gradient(180deg, #fff8f8 0%, #ffffff 100%);">
                <!-- THANH THỜI GIAN SINH MÃ 4 PHÚT Ở TRÊN -->
                <div id="qrCountdownBanner"
                     class="d-flex align-items-center justify-content-between px-3 py-1 rounded-3 mb-2"
                     style="background: #fef2f2; border: 1px solid #fecaca; font-size: 12px;">
                    <span class="text-danger fw-medium">
                        <i class="bi bi-clock-history me-1"></i>Thời gian hiệu lực mã QR
                    </span>
                    <span class="badge bg-danger text-white font-monospace px-2 py-1" id="qrCountdownText" style="font-size: 12px;">04:00</span>
                </div>

                <!-- NHÃN CHẾ ĐỘ & SỐ TIỀN -->
                <div class="mb-1">
                    <span class="badge rounded-pill px-2 py-1" id="qrZoomModeBadge" style="background-color: #f3f4f6; color: #4b5563; font-size: 10.5px;">
                        <i class="bi bi-lightning-charge-fill text-warning me-1"></i>Quét bằng ứng dụng Ngân hàng / Ví điện tử
                    </span>
                </div>
                <div class="fs-4 fw-bold text-danger mb-2" id="qrZoomAmountText" style="line-height: 1.2;">0 ₫</div>

                <!-- ẢNH MÃ QR GỌN SẮC NÉT (180x180) + OVERLAY KHI HẾT HẠN -->
                <div class="position-relative d-inline-block p-2 bg-white rounded-4 shadow-sm mb-2" style="border: 2px solid #fecaca;">
                    <img id="qrZoomImg" src="" alt="VietQR Payment" style="width: 180px; height: 180px; object-fit: contain; display: block;">
                    <div id="qrExpiredOverlay"
                         class="position-absolute top-0 start-0 w-100 h-100 rounded-4 d-none flex-column align-items-center justify-content-center p-2"
                         style="background: rgba(255, 255, 255, 0.94); backdrop-filter: blur(2px);">
                        <i class="bi bi-clock-fill text-danger fs-4 mb-1"></i>
                        <div class="fw-bold text-danger mb-2" style="font-size: 12px;">Mã QR đã hết hạn (4 phút)</div>
                        <button type="button" class="btn btn-danger btn-sm fw-semibold px-3" style="font-size: 11.5px; border-radius: 8px;" onclick="regenerateCurrentQr()">
                            <i class="bi bi-arrow-clockwise me-1"></i>Sinh lại mã QR
                        </button>
                    </div>
                </div>

                <!-- THÔNG TIN CHUYỂN KHOẢN GỌN 4 DÒNG -->
                <div class="bg-white p-2 rounded-3 border text-start" style="font-size: 11.5px;">
                    <div class="d-flex justify-content-between align-items-center mb-1 pb-1 border-bottom">
                        <span class="text-muted">Ngân hàng:</span>
                        <strong class="text-dark text-truncate text-end" style="max-width: 220px;">${bankShort} — Vietcombank</strong>
                    </div>
                    <div class="d-flex justify-content-between align-items-center mb-1">
                        <span class="text-muted">Số tài khoản:</span>
                        <div class="d-flex align-items-center gap-1">
                            <strong class="font-monospace text-dark">${bankAccNo}</strong>
                            <button type="button" class="btn btn-sm py-0 px-1 border-0 text-danger"
                                    onclick="copyText('${bankAccNo}', 'Đã sao chép Số tài khoản!')" title="Sao chép STK">
                                <i class="bi bi-copy"></i>
                            </button>
                        </div>
                    </div>
                    <div class="d-flex justify-content-between align-items-center mb-1">
                        <span class="text-muted">Chủ tài khoản:</span>
                        <strong class="font-monospace text-uppercase text-dark">${bankAccName}</strong>
                    </div>
                    <div class="d-flex justify-content-between align-items-center">
                        <span class="text-muted">Nội dung CK:</span>
                        <div class="d-flex align-items-center gap-1">
                            <strong class="font-monospace text-danger">${currentInvoice.maHoaDon}</strong>
                            <button type="button" class="btn btn-sm py-0 px-1 border-0 text-danger"
                                    onclick="copyText('${currentInvoice.maHoaDon}', 'Đã sao chép Nội dung CK!')" title="Sao chép Nội dung">
                                <i class="bi bi-copy"></i>
                            </button>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer bg-white py-2 px-3 d-flex justify-content-between border-top">
                <button type="button" class="btn btn-outline-secondary btn-sm px-3" data-bs-dismiss="modal">
                    <i class="bi bi-x-lg me-1"></i>Đóng
                </button>
                <button type="button" id="btnConfirmFromQrZoom" class="btn btn-sm fw-bold text-white px-3" style="background-color: #dc2626;"
                        onclick="confirmPaymentFromQrZoom()" ${empty invoiceDetails ? 'disabled' : ''}>
                    <i class="bi bi-check-circle-fill me-1"></i>Thanh toán
                </button>
            </div>
        </div>
    </div>
</div>

<!-- MODAL THÊM KHÁCH HÀNG NHANH -->
<div class="modal fade" id="quickAddCustModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 420px;">
        <div class="modal-content border-0 shadow-lg" style="border-radius: 14px;">
            <form action="${posUrl}" method="post" onsubmit="return validateQuickAddCustomerForm(this)" novalidate>
                <input type="hidden" name="action" value="quick_add_customer"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                <div class="modal-header bg-white py-3 px-4 border-bottom"><h6 class="modal-title fw-bold mb-0">Thêm nhanh khách hàng</h6><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body px-4 py-3">
                    <div id="quickCustErrorAlert" class="alert alert-danger py-2 px-3 small d-none mb-3"></div>
                    <div class="mb-2"><label class="form-label small fw-semibold">Họ tên <span class="text-danger">*</span></label><input type="text" name="customerName" class="form-control form-control-sm" placeholder="Nhập họ tên khách hàng..." required></div>
                    <div class="mb-2"><label class="form-label small fw-semibold">Số điện thoại</label><input type="tel" name="customerPhone" class="form-control form-control-sm" placeholder="VD: 0912345678"></div>
                    <div><label class="form-label small fw-semibold">Email</label><input type="email" name="customerEmail" class="form-control form-control-sm" placeholder="VD: example@gmail.com"></div>
                </div>
                <div class="modal-footer bg-white py-2 px-4 border-top"><button type="button" class="btn btn-light border btn-sm px-3" data-bs-dismiss="modal">Đóng</button><button type="submit" class="btn btn-danger btn-sm px-4 fw-semibold">Lưu khách hàng</button></div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL XÁC NHẬN HỦY ĐƠN -->
<div class="modal fade" id="cancelModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 420px;">
        <div class="modal-content border-0 shadow-lg" style="border-radius: 14px;">
            <form action="${posUrl}" method="post" onsubmit="return validateCancelInvoiceForm(this)" novalidate>
                <input type="hidden" name="action" value="cancel_invoice"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                <div class="modal-header bg-danger text-white py-2 px-4"><h6 class="modal-title fw-bold mb-0">Xác nhận hủy hóa đơn</h6><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
                <div class="modal-body px-4 py-3">
                    <p class="text-danger small mb-2">Tồn kho của các sản phẩm trong hóa đơn sẽ được hoàn lại đầy đủ.</p>
                    <div id="cancelInvoiceErrorAlert" class="alert alert-danger py-2 px-3 small d-none mb-2"></div>
                    <textarea name="cancelReason" rows="3" class="form-control form-control-sm" placeholder="Nhập lý do hủy hóa đơn (tối thiểu 3 ký tự)..." required></textarea>
                </div>
                <div class="modal-footer bg-white py-2 px-4 border-top"><button type="button" class="btn btn-light border btn-sm px-3" data-bs-dismiss="modal">Đóng</button><button type="submit" class="btn btn-danger btn-sm px-4 fw-semibold">Xác nhận Hủy</button></div>
            </form>
        </div>
    </div>
</div>

<!-- ============================================================== -->
<!-- MODAL QUÉT MÃ QR / MÃ VẠCH BIẾN THỂ SẢN PHẨM                  -->
<!-- ============================================================== -->
<div class="modal fade" id="scanProductQrModal" tabindex="-1" aria-labelledby="scanProductQrModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content shadow-lg border-0">
            <div class="modal-header bg-dark text-white py-2">
                <h5 class="modal-title fw-bold fs-6" id="scanProductQrModalLabel">
                    <i class="bi bi-qr-code-scan me-2 text-warning"></i> Quét mã QR Biến thể sản phẩm
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close" onclick="stopProductQrScanner()"></button>
            </div>
            <div class="modal-body p-3">
                <ul class="nav nav-pills nav-fill mb-3" id="scanTab" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active py-1 small fw-bold" id="cam-tab" data-bs-toggle="pill" data-bs-target="#cam-pane" type="button" role="tab" onclick="startProductQrScanner()">
                            <i class="bi bi-camera me-1"></i> Camera Quét
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link py-1 small fw-bold" id="manual-tab" data-bs-toggle="pill" data-bs-target="#manual-pane" type="button" role="tab" onclick="focusManualInput()">
                            <i class="bi bi-upc-scan me-1"></i> Bắn mã / Nhập mã
                        </button>
                    </li>
                </ul>

                <div class="tab-content" id="scanTabContent">
                    <!-- Tab 1: Camera Scanner -->
                    <div class="tab-pane fade show active" id="cam-pane" role="tabpanel">
                        <div id="productQrReader" style="width: 100%; border-radius: 8px; overflow: hidden;" class="border bg-dark mb-2"></div>
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="small text-muted" style="font-size: 11px;"><i class="bi bi-info-circle me-1"></i> Hướng camera vào mã QR của biến thể</span>
                            <button type="button" class="btn btn-outline-secondary btn-sm py-0" style="font-size: 11px;" onclick="restartProductQrScanner()">
                                <i class="bi bi-arrow-clockwise me-1"></i> Quét lại
                            </button>
                        </div>
                    </div>

                    <!-- Tab 2: Manual / Barcode input -->
                    <div class="tab-pane fade" id="manual-pane" role="tabpanel">
                        <label class="form-label small fw-bold mb-1">Mã biến thể / Súng bắn barcode:</label>
                        <div class="input-group mb-2">
                            <span class="input-group-text bg-light"><i class="bi bi-upc-scan fs-5"></i></span>
                            <input type="text" id="barcodeManualInput" class="form-control form-control-lg fw-bold text-primary"
                                   placeholder="Quét súng barcode hoặc gõ: SPCT_10_..., SP011-CT10, 10, SP011..."
                                   autocomplete="off"
                                   onkeydown="if(event.key==='Enter'||event.keyCode===13){event.preventDefault();submitManualVariantScan();}">
                            <button type="button" class="btn btn-primary fw-bold px-3" onclick="submitManualVariantScan()">
                                <i class="bi bi-search me-1"></i> Tìm & Thêm
                            </button>
                        </div>
                        <div class="d-flex justify-content-between align-items-center text-muted small" style="font-size: 11px;">
                            <span>Hỗ trợ: Mã QR (<code>SPCT_10_SP011-CT10</code>), mã SKU (<code>SP011-CT10</code>), ID biến thể (<code>10</code>, <code>#10</code>), hoặc mã SP (<code>SP011</code>).</span>
                            <button type="button" class="btn btn-link btn-sm py-0 text-decoration-none" onclick="document.getElementById('barcodeManualInput').value='';document.getElementById('barcodeManualInput').focus();">Xóa trắng</button>
                        </div>
                    </div>
                </div>

                <!-- Khu vực thông báo kết quả quét / Cảnh báo hết hàng tồn kho -->
                <div id="scanAlertArea" class="mt-3"></div>
            </div>
            <div class="modal-footer py-2 bg-light">
                <button type="button" class="btn btn-secondary btn-sm px-3" data-bs-dismiss="modal" onclick="stopProductQrScanner()">
                    <i class="bi bi-x-circle me-1"></i> Đóng
                </button>
            </div>
        </div>
    </div>
</div>

<!-- FORM ẨN ĐỂ THÊM SẢN PHẨM SAU KHI QUÉT QR THÀNH CÔNG -->
<c:if test="${not empty currentInvoice}">
    <form action="${posUrl}" method="post" id="hiddenScanAddForm" class="d-none">
        <input type="hidden" name="action" value="add_product">
        <input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
        <input type="hidden" name="spctId" id="hiddenScanSpctId" value="">
        <input type="hidden" name="quantity" id="hiddenScanQty" value="1">
    </form>
</c:if>

<script src="${pageContext.request.contextPath}/assets/vendor/jquery/jquery.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // DANH SÁCH BIẾN THỂ SẢN PHẨM KHẢ DỤNG TẠI QUẦY (ĐỂ CHECK TỒN KHO KHI QUÉT QR)
    const POS_PRODUCTS = [
        <c:forEach items="${not empty allActiveVariants ? allActiveVariants : availableProducts}" var="p" varStatus="st">
        {
            id: ${p.spctID},
            productId: ${p.sanPham != null ? p.sanPham.sanPhamID : 0},
            productCode: '${fn:escapeXml(p.sanPham != null ? p.sanPham.maSP : "")}',
            sku: '${fn:escapeXml(p.sanPham != null ? p.sanPham.maSP : "")}-CT${p.spctID}',
            fullCode: 'SPCT_${p.spctID}_${fn:escapeXml(p.sanPham != null ? p.sanPham.maSP : "")}-CT${p.spctID}',
            productName: '${fn:escapeXml(p.sanPham != null ? p.sanPham.tenSP : "")}',
            color: '${fn:escapeXml(p.mauSac != null ? p.mauSac.tenMau : "")}',
            size: '${fn:escapeXml(p.kichCo != null ? p.kichCo.tenKichCo : "")}',
            sole: '${fn:escapeXml(p.deGiay != null ? p.deGiay.tenDeGiay : "")}',
            price: ${p.giaBan != null ? p.giaBan : 0},
            stock: ${p.soLuongTon != null ? p.soLuongTon : 0}
        }<c:if test="${!st.last}">,</c:if>
        </c:forEach>
    ];

    // BIẾN TRẠNG THÁI TOÀN CỤC (CASH, QR HOẶC COMBO)
    var mode = 'CASH';              // Mặc định Tiền mặt ('CASH', 'QR', 'COMBO')
    var isSplitMode = false;        // Mặc định Thanh toán toàn bộ
    var html5QrScanner = null;      // Đối tượng máy quét camera
    window.mode = mode;
    
    const cashId = '${cashId}';
    const qrId = '${qrId}';
    const totalRemaining = parseFloat('${remainingAmount != null ? remainingAmount : (currentInvoice != null ? currentInvoice.tongTien : 0)}') || 0;

    // LẤY SỐ TIỀN CẦN THANH TOÁN
    function getTargetAmount() {
        if (isSplitMode) {
            const splitVal = parseFloat(document.getElementById('splitPayInput').value) || 0;
            return Math.min(splitVal, totalRemaining);
        }
        return totalRemaining;
    }

    // CHUYỂN ĐỔI CHẾ ĐỘ SPLIT PAYMENT
    function toggleSplitPaymentMode() {
        isSplitMode = document.getElementById('splitPaySwitch').checked;
        const splitBox = document.getElementById('splitAmountBox');

        if (isSplitMode) {
            splitBox.classList.remove('d-none');
        } else {
            splitBox.classList.add('d-none');
            const splitInput = document.getElementById('splitPayInput');
            if (splitInput) splitInput.value = Math.round(totalRemaining);
        }
        syncPaymentAmount();
    }

    // ĐỒNG BỘ CÁC SỐ TIỀN TRÊN GIAO DIỆN
    function syncPaymentAmount() {
        const target = getTargetAmount();
        const formatted = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(target);

        const qrDisp = document.getElementById('qrAmountDisplay');
        if (qrDisp) qrDisp.innerText = formatted;
        const qrVer = document.getElementById('qrVerifiedAmount');
        if (qrVer) qrVer.innerText = formatted;

        if (mode === 'CASH') {
            const cashInput = document.getElementById('cashInput');
            if (cashInput && (parseFloat(cashInput.value) || 0) < target) {
                cashInput.value = Math.round(target);
            }
            calcChange();
        } else if (mode === 'COMBO') {
            calcCombo();
        }

        // KHÔNG tự động sinh mã QR sẵn — chỉ sinh khi thu ngân bấm nút "Sinh mã QR"
        updatePayButton();
    }

    // TẠO CHUỖI VIETQR CHUẨN NAPAS EMVCO TRÊN TRÌNH DUYỆT (100% QUÉT ĐƯỢC MỌI APP NGÂN HÀNG)
    function buildClientVietQrEmvCo(bin, accountNo, amount, memo) {
        function pad2(n) { return (n < 10 ? '0' : '') + n; }
        const cleanBin = bin || '970436';
        const cleanAcc = accountNo || '9374103939';
        const cleanMemo = (memo || 'THANH TOAN').trim();

        const guid = '0010A000000727';
        const subBin = '00' + pad2(cleanBin.length) + cleanBin;
        const subAcc = '01' + pad2(cleanAcc.length) + cleanAcc;
        const beneficiary = subBin + subAcc;
        const sub01 = '01' + pad2(beneficiary.length) + beneficiary;
        const sub02 = '0208QRIBFTTA';
        const tag38Val = guid + sub01 + sub02;
        const tag38 = '38' + pad2(tag38Val.length) + tag38Val;

        const amtStr = String(Math.round(amount));
        const tag54 = (amount > 0) ? ('54' + pad2(amtStr.length) + amtStr) : '';
        const tag62Val = '08' + pad2(cleanMemo.length) + cleanMemo;
        const tag62 = '62' + pad2(tag62Val.length) + tag62Val;

        const raw = '000201' + '010212' + tag38 + '5303704' + tag54 + '5802VN' + tag62 + '6304';

        let crc = 0xFFFF;
        for (let i = 0; i < raw.length; i++) {
            const b = raw.charCodeAt(i);
            for (let j = 0; j < 8; j++) {
                const bit = ((b >> (7 - j) & 1) === 1);
                const c15 = ((crc >> 15 & 1) === 1);
                crc <<= 1;
                if (c15 ^ bit) {
                    crc ^= 0x1021;
                }
            }
        }
        crc &= 0xFFFF;
        let hex = crc.toString(16).toUpperCase();
        while (hex.length < 4) hex = '0' + hex;
        return raw + hex;
    }

    // XÁC NHẬN ĐỐI SOÁT CHUYỂN KHOẢN QR
    function toggleQrVerification(checked) {
        const badge = document.getElementById('qrStatusBadge');
        if (checked) {
            badge.className = 'badge bg-success text-white';
            badge.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền';
        } else {
            badge.className = 'badge bg-warning-subtle text-dark border border-warning';
            badge.innerHTML = '<i class="bi bi-hourglass-split me-1"></i> Chờ đối soát';
        }
    }

    // MỞ MODAL SỬA NHANH SẢN PHẨM TRONG GIỎ
    function openEditCartItemModal(spctId, prodName, colorName, sizeName, currentQty, maxQty) {
        const idEl = document.getElementById('editCartSpctId');
        const nameEl = document.getElementById('editCartProdName');
        const varEl = document.getElementById('editCartProdVariant');
        const qtyEl = document.getElementById('editCartQtyInput');
        const hintEl = document.getElementById('editCartMaxStockHint');
        if (!idEl || !qtyEl) return;

        idEl.value = spctId;
        if (nameEl) nameEl.textContent = prodName || '';
        if (varEl) varEl.textContent = 'Màu sắc: ' + (colorName || '--') + '  •  Kích cỡ: ' + (sizeName || '--');
        qtyEl.value = currentQty || 1;
        if (maxQty && maxQty > 0) {
            qtyEl.max = maxQty;
            if (hintEl) hintEl.textContent = 'Tồn kho khả dụng tối đa: ' + maxQty + ' đôi';
        }
        const modalEl = document.getElementById('editCartItemModal');
        if (modalEl) new bootstrap.Modal(modalEl).show();
    }

    // VALIDATE SỐ LƯỢNG GIỎ HÀNG
    function validateCartQtyForm(form) {
        const input = form ? form.querySelector('input[name="quantity"]') : null;
        if (!input) return true;
        const val = parseInt(input.value, 10);
        const max = parseInt(input.getAttribute('max'), 10);
        const prev = parseInt(input.getAttribute('data-prev'), 10) || 1;
        if (isNaN(val) || val < 1) {
            displayToast('Số lượng sản phẩm phải từ 1 trở lên!', 'warning');
            input.value = prev;
            return false;
        }
        if (!isNaN(max) && max > 0 && val > max) {
            displayToast('Số lượng vượt quá tồn kho khả dụng (tối đa ' + max + ' đôi)!', 'warning');
            input.value = max;
            return false;
        }
        return true;
    }

    function validateAndSubmitCartQty(input) {
        if (!input || !input.form) return;
        if (validateCartQtyForm(input.form)) {
            input.form.submit();
        }
    }

    function validateEditCartForm(form) {
        const input = document.getElementById('editCartQtyInput');
        if (!input) return true;
        const val = parseInt(input.value, 10);
        const max = parseInt(input.max, 10);
        if (isNaN(val) || val < 1) {
            displayToast('Số lượng mua phải lớn hơn hoặc bằng 1!', 'warning');
            input.focus();
            return false;
        }
        if (!isNaN(max) && max > 0 && val > max) {
            displayToast('Số lượng vượt quá tồn kho tối đa (' + max + ' đôi)!', 'warning');
            input.value = max;
            input.focus();
            return false;
        }
        return true;
    }

    function validateQuickAddCustomerForm(form) {
        const alertEl = document.getElementById('quickCustErrorAlert');
        const showErr = (msg) => {
            if (alertEl) {
                alertEl.textContent = msg;
                alertEl.classList.remove('d-none');
            } else {
                displayToast(msg, 'warning');
            }
        };
        if (alertEl) alertEl.classList.add('d-none');

        const name = (form.customerName?.value || '').trim();
        const phone = (form.customerPhone?.value || '').trim();
        const email = (form.customerEmail?.value || '').trim();

        if (name.length < 2) {
            showErr('Vui lòng nhập họ tên khách hàng (tối thiểu 2 ký tự).');
            form.customerName?.focus();
            return false;
        }
        if (phone && !/^0\d{8,10}$/.test(phone)) {
            showErr('Số điện thoại không hợp lệ (cần 9–11 chữ số, bắt đầu bằng 0).');
            form.customerPhone?.focus();
            return false;
        }
        if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
            showErr('Địa chỉ email không đúng định dạng.');
            form.customerEmail?.focus();
            return false;
        }
        return true;
    }

    function validateCancelInvoiceForm(form) {
        const alertEl = document.getElementById('cancelInvoiceErrorAlert');
        const reason = (form.cancelReason?.value || '').trim();
        if (alertEl) alertEl.classList.add('d-none');
        if (reason.length < 3) {
            if (alertEl) {
                alertEl.textContent = 'Vui lòng nhập lý do hủy hóa đơn (tối thiểu 3 ký tự).';
                alertEl.classList.remove('d-none');
            }
            form.cancelReason?.focus();
            return false;
        }
        return true;
    }

    // TĂNG / GIẢM SỐ LƯỢNG TRONG GIỎ HÀNG
    function adjustCartQty(btn, delta) {
        const stepper = btn.closest('.qty-stepper');
        if (!stepper) return;
        const input = stepper.querySelector('input[name="quantity"]');
        if (!input) return;
        const max = parseInt(input.getAttribute('max'), 10);
        let nextVal = (parseInt(input.value, 10) || 1) + delta;
        if (nextVal < 1) {
            displayToast('Số lượng tối thiểu là 1!', 'warning');
            return;
        }
        if (!isNaN(max) && max > 0 && nextVal > max) {
            displayToast('Đã đạt tối đa tồn kho (' + max + ' đôi)!', 'warning');
            return;
        }
        input.value = nextVal;
        if (input.form) input.form.submit();
    }

    // BỘ LỌC ĐA TRƯỜNG + SỐ THỨ TỰ + PHÂN TRANG TRONG MODAL DANH SÁCH SẢN PHẨM
    let modalCurrentPage = 1;

    function stripVietnameseAccents(str) {
        return (str || '')
            .toLowerCase()
            .normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .replace(/đ/g, 'd');
    }

    function populateModalProductFilterOptions() {
        const rows = Array.from(document.querySelectorAll('#modalProductTable tbody tr.modal-product-row'));
        const fillSelect = (selectId, attr) => {
            const sel = document.getElementById(selectId);
            if (!sel) return;
            const firstOpt = sel.options[0];
            const values = Array.from(new Set(rows.map(r => (r.getAttribute(attr) || '').trim()).filter(Boolean)))
                .sort((a, b) => a.localeCompare(b, 'vi', { numeric: true }));
            sel.innerHTML = '';
            if (firstOpt) sel.appendChild(firstOpt);
            values.forEach(v => {
                const opt = document.createElement('option');
                opt.value = v;
                opt.textContent = v;
                sel.appendChild(opt);
            });
        };
        fillSelect('modalFilterBrand', 'data-brand');
        fillSelect('modalFilterCategory', 'data-category');
        fillSelect('modalFilterColor', 'data-color');
        fillSelect('modalFilterSize', 'data-size');
    }

    function initModalFilterSelect2() {
        if (!window.jQuery || !jQuery.fn.select2) return;
        const $modal = jQuery('#selectProductModal');
        jQuery('#selectProductModal select.modal-select2').each(function() {
            const $el = jQuery(this);
            if ($el.hasClass('select2-hidden-accessible')) {
                $el.select2('destroy');
            }
            $el.select2({
                dropdownParent: $modal,
                width: 'style',
                placeholder: $el.data('placeholder') || '',
                allowClear: true,
                language: {
                    noResults: () => 'Không tìm thấy'
                },
                matcher: function(params, data) {
                    if (!params.term || params.term.trim() === '') return data;
                    if (typeof data.text === 'undefined' || !data.id) return null;
                    if (stripVietnameseAccents(data.text).indexOf(stripVietnameseAccents(params.term.trim())) > -1) {
                        return data;
                    }
                    return null;
                }
            }).on('select2:open', function() {
                const hint = $el.data('search-placeholder') || 'Tìm kiếm...';
                setTimeout(function() {
                    const field = document.querySelector('.select2-container--open .select2-search__field');
                    if (field) field.setAttribute('placeholder', hint);
                }, 0);
            });
        });
    }

    function resetModalProductFilters() {
        const s = document.getElementById('modalProductSearch');
        if (s) s.value = '';
        ['modalFilterBrand', 'modalFilterCategory', 'modalFilterColor', 'modalFilterSize', 'modalFilterPrice'].forEach(id => {
            const el = document.getElementById(id);
            if (el) {
                el.value = '';
                if (window.jQuery && jQuery.fn.select2) {
                    jQuery(el).trigger('change.select2');
                }
            }
        });
        applyModalProductFilters(true);
    }

    function goToModalProductPage(page) {
        modalCurrentPage = page;
        applyModalProductFilters(false);
    }

    function applyModalProductFilters(resetPage) {
        if (resetPage) modalCurrentPage = 1;
        const rows = Array.from(document.querySelectorAll('#modalProductTable tbody tr.modal-product-row'));
        if (!rows.length) return;

        const q = stripVietnameseAccents((document.getElementById('modalProductSearch')?.value || '').trim());
        const fBrand = document.getElementById('modalFilterBrand')?.value || '';
        const fCat = document.getElementById('modalFilterCategory')?.value || '';
        const fColor = document.getElementById('modalFilterColor')?.value || '';
        const fSize = document.getElementById('modalFilterSize')?.value || '';
        const fPrice = document.getElementById('modalFilterPrice')?.value || '';
        const pageSize = parseInt(document.getElementById('modalPageSize')?.value || '5', 10) || 5;

        let minPrice = 0, maxPrice = Number.MAX_SAFE_INTEGER;
        if (fPrice && fPrice.includes('-')) {
            const parts = fPrice.split('-');
            minPrice = parseFloat(parts[0]) || 0;
            maxPrice = parseFloat(parts[1]) || Number.MAX_SAFE_INTEGER;
        }

        const matched = [];
        rows.forEach(tr => {
            const hay = stripVietnameseAccents(tr.getAttribute('data-search') || '');
            const b = tr.getAttribute('data-brand') || '';
            const c = tr.getAttribute('data-category') || '';
            const col = tr.getAttribute('data-color') || '';
            const sz = tr.getAttribute('data-size') || '';
            const pr = parseFloat(tr.getAttribute('data-price') || '0') || 0;

            const ok = (!q || hay.includes(q))
                && (!fBrand || b === fBrand)
                && (!fCat || c === fCat)
                && (!fColor || col === fColor)
                && (!fSize || sz === fSize)
                && (!fPrice || (pr >= minPrice && pr <= maxPrice));

            if (ok) {
                matched.push(tr);
            } else {
                tr.style.display = 'none';
            }
        });

        const total = matched.length;
        const totalPages = Math.max(1, Math.ceil(total / pageSize));
        if (modalCurrentPage > totalPages) modalCurrentPage = totalPages;
        if (modalCurrentPage < 1) modalCurrentPage = 1;

        const startIdx = (modalCurrentPage - 1) * pageSize;
        const endIdx = Math.min(startIdx + pageSize, total);

        matched.forEach((tr, idx) => {
            if (idx >= startIdx && idx < endIdx) {
                tr.style.display = '';
                const sttEl = tr.querySelector('.modal-stt-cell');
                if (sttEl) sttEl.textContent = String(idx + 1);
            } else {
                tr.style.display = 'none';
            }
        });

        const emptyRow = document.getElementById('modalProductEmptyRow');
        if (emptyRow) emptyRow.classList.toggle('d-none', total > 0);

        const summaryEl = document.getElementById('modalProductSummary');
        if (summaryEl) {
            summaryEl.textContent = total === 0
                ? 'Không có sản phẩm nào'
                : ('Hiển thị ' + (startIdx + 1) + '–' + endIdx + ' / ' + total + ' sản phẩm');
        }

        renderModalPaginationButtons(totalPages);
    }

    function renderModalPaginationButtons(totalPages) {
        const container = document.getElementById('modalPaginationBtns');
        if (!container) return;
        container.innerHTML = '';

        const makeBtn = (label, page, disabled, active) => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'pos-modal-page-btn' + (active ? ' active' : '');
            btn.innerHTML = label;
            btn.disabled = !!disabled;
            if (!disabled && !active) {
                btn.onclick = () => goToModalProductPage(page);
            }
            return btn;
        };

        container.appendChild(makeBtn('&laquo;', 1, modalCurrentPage <= 1, false));
        container.appendChild(makeBtn('&lsaquo;', modalCurrentPage - 1, modalCurrentPage <= 1, false));

        const maxVisible = 5;
        let startP = Math.max(1, modalCurrentPage - 2);
        let endP = Math.min(totalPages, startP + maxVisible - 1);
        if (endP - startP < maxVisible - 1) startP = Math.max(1, endP - maxVisible + 1);

        for (let p = startP; p <= endP; p++) {
            container.appendChild(makeBtn(String(p), p, false, p === modalCurrentPage));
        }

        container.appendChild(makeBtn('&rsaquo;', modalCurrentPage + 1, modalCurrentPage >= totalPages, false));
        container.appendChild(makeBtn('&raquo;', totalPages, modalCurrentPage >= totalPages, false));
    }

    // CHUYỂN 3 HÌNH THỨC THANH TOÁN (RADIO): TIỀN MẶT (CASH), CHUYỂN KHOẢN (QR), KẾT HỢP (COMBO)
    function setMode(newMode, autoOpenQr) {
        mode = newMode;
        window.mode = newMode;
        window.earlyMode = newMode;
        const earlyStyle = document.getElementById('earlyModeStyle');
        if (earlyStyle) earlyStyle.remove();

        try {
            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
            sessionStorage.setItem('pos_active_payment_mode', newMode);
            if (invId) {
                sessionStorage.setItem('pos_active_payment_mode_' + invId, newMode);
            }
        } catch(e) {}

        // Ẩn tất cả các box
        const cashBox = document.getElementById('cashBox');
        const qrBox = document.getElementById('qrBox');
        const comboBox = document.getElementById('comboPaymentBox');
        if (cashBox) cashBox.classList.add('d-none');
        if (qrBox) qrBox.classList.add('d-none');
        if (comboBox) comboBox.classList.add('d-none');

        // Đồng bộ trạng thái radio button
        const rCash = document.getElementById('radioCash');
        const rQr = document.getElementById('radioQr');
        const rCombo = document.getElementById('radioCombo');
        if (rCash) rCash.checked = (mode === 'CASH');
        if (rQr) rQr.checked = (mode === 'QR');
        if (rCombo) rCombo.checked = (mode === 'COMBO');

        if (mode === 'CASH') {
            if (cashBox) cashBox.classList.remove('d-none');
        } else if (mode === 'QR') {
            if (qrBox) qrBox.classList.remove('d-none');
        } else if (mode === 'COMBO') {
            if (comboBox) comboBox.classList.remove('d-none');
            // Tự động điền tên khách hàng nếu chưa có
            const currentCustName = '${not empty currentInvoice.khachHang ? fn:escapeXml(currentInvoice.khachHang.hoTen) : "Khách hàng vãng lai"}';
            const comboSenderInp = document.getElementById('comboSenderName');
            if (comboSenderInp && (!comboSenderInp.value || comboSenderInp.value.trim() === '')) {
                comboSenderInp.value = currentCustName;
            }
            // Khởi tạo số tiền mặt mặc định là 50% nếu chưa nhập
            const cashInp = document.getElementById('comboCashInput');
            if (cashInp && (!cashInp.value || parseFloat(cashInp.value) === 0)) {
                setComboCashPercent(50);
            } else {
                calcCombo();
            }
        }

        syncPaymentAmount();

        // Khi người dùng bấm chọn "Chuyển khoản" -> tự động sinh mã QR & hiển thị giữa màn hình
        if (mode === 'QR' && autoOpenQr === true && getTargetAmount() > 0) {
            generateAndShowQrModal('QR');
        }
    }

    // TÍNH TIỀN THỪA TIỀN MẶT
    function calcChange() {
        const cashInp = document.getElementById('cashInput');
        const el = document.getElementById('changeText');
        if (!cashInp || !el) return;
        const needed = getTargetAmount();
        const paid = parseFloat(cashInp.value) || 0;
        const diff = paid - needed;

        if (diff >= 0) {
            el.innerText = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(diff);
            el.className = 'fw-bold text-success';
        } else {
            el.innerText = 'Chưa đủ tiền (Thiếu ' + new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Math.abs(diff)) + ')';
            el.className = 'fw-bold text-danger';
        }
        updatePayButton();
    }

    function setExactCash() {
        document.getElementById('cashInput').value = Math.round(getTargetAmount());
        calcChange();
    }
    function addCash(val) {
        const current = parseFloat(document.getElementById('cashInput').value) || 0;
        document.getElementById('cashInput').value = current + val;
        calcChange();
    }
    function setCashVal(val) {
        document.getElementById('cashInput').value = val;
        calcChange();
    }

    // ================= XỬ LÝ THANH TOÁN KẾT HỢP (COMBO) =================
    function setComboCashPercent(pct) {
        const needed = getTargetAmount();
        const cashAmt = Math.round(needed * (pct / 100));
        const cashInp = document.getElementById('comboCashInput');
        if (cashInp) cashInp.value = cashAmt;
        calcCombo();
    }

    function setComboCashVal(val) {
        const cashInp = document.getElementById('comboCashInput');
        if (cashInp) cashInp.value = val;
        calcCombo();
    }

    function calcCombo() {
        const comboCashInp = document.getElementById('comboCashInput');
        if (!comboCashInp) return;
        const needed = getTargetAmount();
        const cashGiven = parseFloat(comboCashInp.value) || 0;

        let cashAmount = 0;
        let cashChange = 0;
        let qrAmount = 0;

        if (cashGiven >= needed) {
            cashAmount = needed;
            cashChange = cashGiven - needed;
            qrAmount = 0;
        } else {
            cashAmount = Math.max(0, cashGiven);
            cashChange = 0;
            qrAmount = Math.max(0, needed - cashAmount);
        }

        // Cập nhật text hiển thị
        const fmt = (num) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(num);

        const changeEl = document.getElementById('comboCashChangeText');
        if (changeEl) changeEl.innerText = fmt(cashChange);

        const qrAmountEl = document.getElementById('comboQrAmountDisplay');
        if (qrAmountEl) qrAmountEl.innerText = fmt(qrAmount);

        const verifiedEl = document.getElementById('comboVerifiedAmount');
        if (verifiedEl) verifiedEl.innerText = fmt(qrAmount);

        const sumCash = document.getElementById('comboSummaryCashText');
        if (sumCash) sumCash.innerText = fmt(cashAmount);

        const sumQr = document.getElementById('comboSummaryQrText');
        if (sumQr) sumQr.innerText = fmt(qrAmount);

        const sumTot = document.getElementById('comboSummaryTotalText');
        if (sumTot) sumTot.innerText = fmt(needed);

        // KHÔNG tự động sinh mã QR sẵn — thu ngân bấm nút "Sinh mã QR" để tạo & hiển thị lên màn hình
        const comboGenBtn = document.getElementById('btnGenerateComboQr');
        if (comboGenBtn) {
            comboGenBtn.disabled = (qrAmount <= 0);
        }

        updatePayButton();
    }

    // ĐỒNG BỘ TÊN NÚT "THANH TOÁN" CHO CẢ 3 PHƯƠNG THỨC
    function updatePayButton() {
        const btn = document.getElementById('payBtn');
        if (!btn) return;

        const needed = getTargetAmount();
        if (needed <= 0) {
            btn.disabled = true;
            btn.className = 'btn-pos-pay w-100';
            btn.style.backgroundColor = '';
            btn.innerHTML = 'Thanh toán';
            return;
        }

        if (mode === 'CASH') {
            const paid = parseFloat(document.getElementById('cashInput').value) || 0;
            if (paid < needed) {
                btn.disabled = true;
                btn.className = 'btn-pos-pay w-100';
                btn.style.backgroundColor = '';
                btn.innerHTML = 'Tiền chưa đủ';
                return;
            }
        }

        btn.disabled = false;
        btn.className = 'btn-pos-pay w-100';
        btn.style.backgroundColor = '';
        btn.innerHTML = 'Thanh toán';
    }

    // BƯỚC 1: KHI BẤM "THANH TOÁN", XÁC NHẬN LẠI PHIẾU GIẢM GIÁ RỒI MỚI HIỂN THỊ MODAL XÁC NHẬN (CÓ / KHÔNG)
    async function openConfirmPaymentModal() {
        const needed = getTargetAmount();
        if (needed <= 0) {
            displayToast('Vui lòng thêm sản phẩm vào giỏ hàng trước khi thanh toán!', 'warning');
            return;
        }

        if (mode === 'CASH') {
            const paid = parseFloat(document.getElementById('cashInput').value) || 0;
            if (paid < needed) {
                displayToast('Số tiền khách đưa chưa đủ để thanh toán!', 'warning');
                return;
            }
        }

        const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
        if (invId) {
            try {
                const res = await fetch('${pageContext.request.contextPath}/admin/pos?action=check_voucher&invoiceId=' + encodeURIComponent(invId), {
                    cache: 'no-store'
                });
                if (res.ok) {
                    const data = await res.json();
                    if (data && data.valid === false) {
                        displayToast(data.message || 'Phiếu giảm giá hết hạn!', 'danger');
                        window.location.href = '${pageContext.request.contextPath}/admin/pos?id=' + encodeURIComponent(invId);
                        return;
                    }
                }
            } catch (e) {}
        }

        const confirmModal = new bootstrap.Modal(document.getElementById('confirmPaymentModal'));
        confirmModal.show();
    }

    // BƯỚC 2: KHI NGƯỜI DÙNG BẤM "ĐỒNG Ý THANH TOÁN" TRONG MODAL XÁC NHẬN
    function executePaymentSubmit() {
        const needed = getTargetAmount();
        const formAction = document.getElementById('payFormAction');
        const formMethodId = document.getElementById('payMethodId');
        const formAmount = document.getElementById('payFormAmount');
        const formCashGiven = document.getElementById('payFormCashGiven');
        const formTxnCode = document.getElementById('payFormTxnCode');
        const formNote = document.getElementById('payFormNote');
        const userNote = document.getElementById('orderNote').value.trim();

        if (mode === 'COMBO') {
            formAction.value = 'pay_combo';
            formAmount.value = needed;

            const cashGiven = parseFloat(document.getElementById('comboCashInput').value) || 0;
            let cashAmt = 0;
            let qrAmt = 0;
            if (cashGiven >= needed) {
                cashAmt = needed;
                qrAmt = 0;
            } else {
                cashAmt = Math.max(0, cashGiven);
                qrAmt = Math.max(0, needed - cashAmt);
            }

            document.getElementById('payFormComboCashAmount').value = cashAmt;
            document.getElementById('payFormComboCashGiven').value = cashGiven;
            document.getElementById('payFormComboQrAmount').value = qrAmt;
            document.getElementById('payFormCashMethodId').value = cashId;
            document.getElementById('payFormQrMethodId').value = qrId;

            const cBank = document.getElementById('comboSenderBank')?.value || 'Vietcombank';
            const cName = document.getElementById('comboSenderName')?.value?.trim() || '${not empty currentInvoice.khachHang ? fn:escapeXml(currentInvoice.khachHang.hoTen) : "Khách hàng vãng lai"}';
            const cTxn = document.getElementById('comboTxnCode')?.value?.trim() || ('FT' + '${currentInvoice.maHoaDon}');

            document.getElementById('payFormSenderBank').value = cBank;
            document.getElementById('payFormSenderName').value = cName;
            document.getElementById('payFormTxnCode').value = cTxn;

            let comboFullNote = 'Kết hợp: Tiền mặt (' + new Intl.NumberFormat('vi-VN').format(cashAmt) + 'đ) + QR (' + new Intl.NumberFormat('vi-VN').format(qrAmt) + 'đ)';
            if (userNote) comboFullNote += ' | ' + userNote;
            formNote.value = comboFullNote;
        } else {
            if (isSplitMode && needed < totalRemaining) {
                formAction.value = 'add_partial_payment';
            } else {
                formAction.value = 'pay';
            }

            formAmount.value = needed;

            if (mode === 'CASH') {
                formMethodId.value = cashId;
                const paid = parseFloat(document.getElementById('cashInput').value) || 0;
                formCashGiven.value = paid;
                formTxnCode.value = '';
                formNote.value = userNote;
            } else if (mode === 'QR') {
                formMethodId.value = qrId;
                formCashGiven.value = needed;

                const sTxn = document.getElementById('qrTxn')?.value?.trim() || ('FT' + '${currentInvoice.maHoaDon}');
                formTxnCode.value = sTxn;
                let fullNote = 'Chuyển khoản VietQR';
                if (userNote) {
                    fullNote += ' | ' + userNote;
                }
                formNote.value = fullNote;
            }
        }

        const btn = document.getElementById('btnExecutePayment');
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span> Đang xử lý giao dịch...';

        document.getElementById('payForm').submit();
    }

    // ================= XỬ LÝ QUÉT MÃ QR BIẾN THỂ SẢN PHẨM =================
    function openProductQrScanner() {
        const modalEl = document.getElementById('scanProductQrModal');
        if (!modalEl) return;
        const modal = new bootstrap.Modal(modalEl);
        modal.show();

        document.getElementById('scanAlertArea').innerHTML = '';
        setTimeout(() => {
            startProductQrScanner();
        }, 400);
    }

    function startProductQrScanner() {
        const readerEl = document.getElementById('productQrReader');
        if (!readerEl) return;

        if (typeof Html5QrcodeScanner === 'undefined') {
            readerEl.innerHTML = '<div class="alert alert-warning m-2 p-2 small">Đang tải thư viện camera... Vui lòng chuyển sang tab "Bắn mã / Nhập mã".</div>';
            return;
        }

        if (html5QrScanner) {
            try { html5QrScanner.clear(); } catch(e) {}
        }

        readerEl.innerHTML = '';
        html5QrScanner = new Html5QrcodeScanner(
            "productQrReader",
            { fps: 10, qrbox: { width: 220, height: 220 } },
            false
        );
        html5QrScanner.render(onScanSuccess, onScanFailure);
    }

    function onScanSuccess(decodedText, decodedResult) {
        processScannedVariant(decodedText);
    }

    function onScanFailure(error) {
        // Không spam log khi chưa nhận diện được frame
    }

    function stopProductQrScanner() {
        if (html5QrScanner) {
            try { html5QrScanner.clear(); } catch(e) {}
            html5QrScanner = null;
        }
    }

    function restartProductQrScanner() {
        document.getElementById('scanAlertArea').innerHTML = '';
        startProductQrScanner();
    }

    function focusManualInput() {
        setTimeout(() => {
            const inp = document.getElementById('barcodeManualInput');
            if (inp) {
                inp.focus();
                inp.select();
            }
        }, 300);
    }

    function submitManualVariantScan() {
        const inp = document.getElementById('barcodeManualInput');
        if (!inp) return;
        const val = inp.value.trim();
        if (!val) {
            displayToast('Vui lòng nhập mã biến thể hoặc quét mã barcode!', 'warning');
            inp.focus();
            return;
        }
        processScannedVariant(val);
    }

    // TÌM BIẾN THỂ THEO MÃ (QR / SKU / ID / MÃ SP)
    function findVariantByCode(rawCode) {
        if (!rawCode) return null;
        const code = String(rawCode).trim();
        const upper = code.toUpperCase();

        // 1. Khớp chính xác theo fullCode hoặc sku
        let v = POS_PRODUCTS.find(p => p.fullCode && p.fullCode.toUpperCase() === upper);
        if (v) return v;

        v = POS_PRODUCTS.find(p => p.sku && p.sku.toUpperCase() === upper);
        if (v) return v;

        // 2. Định dạng chuẩn từ trang quản lý chi tiết: SPCT_{spctId}_{sku} (ví dụ: SPCT_10_SP011-CT10 hoặc SPCT_10)
        const mSpctUnderscore = upper.match(/SPCT_(\d+)/i);
        if (mSpctUnderscore) {
            const targetId = parseInt(mSpctUnderscore[1]);
            v = POS_PRODUCTS.find(p => p.id === targetId);
            if (v) return v;
        }

        // 3. Định dạng SPCT-id hoặc CT-id hoặc #id (ví dụ: SPCT10, CT10, #10)
        const mCt = upper.match(/(?:SPCT|CT|#)(\d+)/i);
        if (mCt) {
            const targetId = parseInt(mCt[1]);
            v = POS_PRODUCTS.find(p => p.id === targetId);
            if (v) return v;
        }

        // 4. Nếu mã thuần số (ví dụ gõ hoặc bắn: 10, 11)
        if (/^\d+$/.test(code)) {
            const targetId = parseInt(code);
            v = POS_PRODUCTS.find(p => p.id === targetId);
            if (v) return v;
        }

        // 5. Kiểm tra nếu mã là JSON (ví dụ: {"spctId": 10} hoặc {"id": 10})
        try {
            if (code.startsWith('{') && code.endsWith('}')) {
                const parsed = JSON.parse(code);
                const targetId = parseInt(parsed.spctId || parsed.id || parsed.variantId);
                if (targetId) {
                    v = POS_PRODUCTS.find(p => p.id === targetId);
                    if (v) return v;
                }
            }
        } catch(e) {}

        // 6. Tách theo các ký tự phân tách (_, -, |, /, :, khoảng trắng)
        const tokens = upper.split(/[_\-|/:\s]+/);
        for (const t of tokens) {
            if (!t) continue;
            if (/^\d+$/.test(t)) {
                const targetId = parseInt(t);
                v = POS_PRODUCTS.find(p => p.id === targetId);
                if (v) return v;
            }
            const mSubCt = t.match(/^(?:SPCT|CT)?(\d+)$/i);
            if (mSubCt) {
                const targetId = parseInt(mSubCt[1]);
                v = POS_PRODUCTS.find(p => p.id === targetId);
                if (v) return v;
            }
            v = POS_PRODUCTS.find(p => p.sku && p.sku.toUpperCase() === t);
            if (v) return v;
        }

        // 7. Tìm theo mã sản phẩm chính (VD: SP011, SP002...)
        const matchedByProduct = POS_PRODUCTS.filter(p => p.productCode && p.productCode.toUpperCase() === upper);
        if (matchedByProduct.length === 1) {
            return matchedByProduct[0];
        } else if (matchedByProduct.length > 1) {
            return { isMultiple: true, list: matchedByProduct, productCode: upper };
        }

        return null;
    }

    // XỬ LÝ NỘI DUNG MÃ QR VÀ KIỂM TRA TỒN KHO BIẾN THỂ
    function processScannedVariant(code) {
        if (!code) return;
        code = String(code).trim();

        const alertArea = document.getElementById('scanAlertArea');
        const result = findVariantByCode(code);

        // KHÔNG TÌM THẤY BIẾN THỂ NÀO
        if (!result) {
            if (alertArea) {
                alertArea.innerHTML = '<div class="alert alert-danger py-2 mb-0 shadow-sm">' +
                    '<i class="bi bi-exclamation-triangle-fill me-1"></i> Không tìm thấy biến thể sản phẩm với mã: <strong>' + escapeHtml(code) + '</strong> trong kho bán hàng!' +
                    '<div class="small mt-1 text-muted">Vui lòng kiểm tra lại mã biến thể hoặc bấm nút "+ Chọn sản phẩm".</div>' +
                    '</div>';
            }
            displayToast('Không tìm thấy sản phẩm với mã: ' + code, 'danger');
            return;
        }

        // NẾU TÌM THẤY NHIỀU BIẾN THỂ CỦA CÙNG 1 SẢN PHẨM (KHI QUÉT MÃ SẢN PHẨM NHƯ SP011)
        if (result.isMultiple) {
            let html = '<div class="alert alert-info py-2 mb-0 shadow-sm">';
            html += '<div class="fw-bold mb-1 text-primary"><i class="bi bi-info-circle me-1"></i> Tìm thấy ' + result.list.length + ' biến thể của mã SP <strong>' + escapeHtml(result.productCode) + '</strong>:</div>';
            html += '<div class="list-group list-group-flush border rounded bg-white mt-2" style="max-height: 180px; overflow-y: auto;">';
            result.list.forEach(v => {
                const isStock = v.stock > 0;
                const fmtPrice = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(v.price);
                html += '<div class="list-group-item d-flex justify-content-between align-items-center py-2 px-2">';
                html += '<div>';
                html += '<span class="fw-bold">' + escapeHtml(v.color) + ' - Sz ' + escapeHtml(v.size) + '</span> ';
                html += '<small class="text-muted">(' + escapeHtml(v.sku) + ')</small><br>';
                html += '<span class="small text-danger fw-bold">' + fmtPrice + '</span> | ';
                html += '<span class="badge ' + (isStock ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger') + '">Tồn: ' + v.stock + '</span>';
                html += '</div>';
                if (isStock) {
                    html += '<button type="button" class="btn btn-sm btn-primary py-1 px-2" onclick="selectVariantAndAdd(' + v.id + ')"><i class="bi bi-plus-lg me-1"></i>Thêm</button>';
                } else {
                    html += '<button type="button" class="btn btn-sm btn-outline-danger py-1 px-2" onclick="showOutOfStockWarning(\'' + escapeHtml(v.productName + ' - ' + v.color + ' Sz ' + v.size) + '\')"><i class="bi bi-slash-circle me-1"></i>Hết hàng</button>';
                }
                html += '</div>';
            });
            html += '</div></div>';
            if (alertArea) alertArea.innerHTML = html;
            return;
        }

        const found = result;
        const infoText = found.productName + ' (' + found.color + ' - Sz ' + found.size + ')';

        // KIỂM TRA SỐ LƯỢNG TỒN KHO CỦA BIẾN THỂ ĐƯỢC CHỌN
        if (found.stock <= 0) {
            // HẾT HÀNG TỒN KHO -> BÁO LỖI VÀ CHẶN LẠI!
            if (alertArea) {
                alertArea.innerHTML = '<div class="alert alert-danger py-3 mb-0 shadow border border-danger text-center">' +
                    '<div class="fs-5 fw-bold text-danger mb-1"><i class="bi bi-slash-circle-fill me-2"></i> KHÔNG CÒN HÀNG TỒN KHO!</div>' +
                    '<div>Biến thể <strong>' + escapeHtml(infoText) + '</strong> hiện có số lượng tồn: <span class="badge bg-danger fs-6">0 đôi</span>.</div>' +
                    '<div class="small text-muted mt-1">Sản phẩm đã hết hàng trong kho, không thể thêm vào giỏ hàng!</div>' +
                    '</div>';
            }
            showOutOfStockWarning(infoText);
            return;
        }

        // CÒN HÀNG TỒN KHO -> HIỂN THỊ THÔNG TIN BIẾN THỂ & NÚT THÊM VÀO GIỎ HÀNG
        const formattedPrice = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(found.price);
        if (alertArea) {
            let cardHtml = '<div class="card border border-success shadow mt-2">' +
                '<div class="card-header bg-success text-white py-1 px-3 d-flex justify-content-between align-items-center">' +
                    '<span class="fw-bold small"><i class="bi bi-check-circle-fill me-1"></i> TÌM THẤY BIẾN THỂ CÒN HÀNG</span>' +
                    '<span class="badge bg-white text-success fw-bold">Tồn: ' + found.stock + ' đôi</span>' +
                '</div>' +
                '<div class="card-body p-2 bg-light">' +
                    '<div class="d-flex justify-content-between align-items-start mb-2">' +
                        '<div>' +
                            '<h6 class="fw-bold mb-0 text-dark">' + escapeHtml(found.productName) + '</h6>' +
                            '<div class="small text-muted">' + escapeHtml(found.productCode) + ' | ' + escapeHtml(found.color) + ' - Sz ' + escapeHtml(found.size) + (found.sole ? (' - ' + escapeHtml(found.sole)) : '') + '</div>' +
                            '<div class="small text-primary font-monospace">Mã: ' + escapeHtml(found.sku) + '</div>' +
                        '</div>' +
                        '<div class="text-end">' +
                            '<div class="fw-bold fs-6 text-danger">' + formattedPrice + '</div>' +
                        '</div>' +
                    '</div>' +
                    '<div class="d-flex align-items-center gap-2 pt-2 border-top bg-white p-2 rounded">' +
                        '<label class="small fw-bold text-secondary mb-0 text-nowrap">Số lượng:</label>' +
                        '<div class="input-group input-group-sm" style="width: 105px;">' +
                            '<button type="button" class="btn btn-outline-secondary py-0 px-2" onclick="changeScanQty(-1, ' + found.stock + ')">-</button>' +
                            '<input type="number" id="scanVariantQty" class="form-control text-center fw-bold py-0" value="1" min="1" max="' + found.stock + '" style="height: 28px;">' +
                            '<button type="button" class="btn btn-outline-secondary py-0 px-2" onclick="changeScanQty(1, ' + found.stock + ')">+</button>' +
                        '</div>' +
                        '<button type="button" id="btnConfirmAddScan" class="btn btn-success btn-sm flex-grow-1 fw-bold py-1 shadow" onclick="confirmAddScannedProduct(' + found.id + ')">' +
                            '<i class="bi bi-cart-plus-fill me-1 fs-6 align-middle"></i> THÊM VÀO GIỎ HÀNG' +
                        '</button>' +
                    '</div>' +
                '</div>' +
            '</div>';
            alertArea.innerHTML = cardHtml;
        }

        displayToast('Đã tìm thấy: ' + infoText + ' (Tồn: ' + found.stock + ')', 'success');
    }

    function changeScanQty(delta, maxStock) {
        const inp = document.getElementById('scanVariantQty');
        if (!inp) return;
        let val = (parseInt(inp.value) || 1) + delta;
        if (val < 1) val = 1;
        if (maxStock && val > maxStock) val = maxStock;
        inp.value = val;
    }

    function confirmAddScannedProduct(spctId) {
        const qtyInput = document.getElementById('scanVariantQty');
        const qty = qtyInput ? (parseInt(qtyInput.value) || 1) : 1;
        stopProductQrScanner();
        const hiddenId = document.getElementById('hiddenScanSpctId');
        const hiddenQty = document.getElementById('hiddenScanQty');
        const hiddenForm = document.getElementById('hiddenScanAddForm');
        if (hiddenId && hiddenForm) {
            hiddenId.value = spctId;
            if (hiddenQty) hiddenQty.value = qty;
            hiddenForm.submit();
        }
    }

    function selectVariantAndAdd(spctId) {
        confirmAddScannedProduct(spctId);
    }

    function showOutOfStockWarning(productInfo) {
        displayToast('⚠️ BIẾN THỂ ĐÃ HẾT HÀNG TỒN KHO: ' + productInfo + ' (Tồn: 0). Không thể thêm vào giỏ hàng!', 'danger');
    }

    function escapeHtml(text) {
        if (!text) return '';
        return String(text).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    // SAO CHÉP CLIPBOARD
    function copyText(text, msg) {
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(text).then(() => {
                displayToast(msg, 'success');
            }).catch(() => fallbackCopy(text, msg));
        } else {
            fallbackCopy(text, msg);
        }
    }
    function fallbackCopy(text, msg) {
        const temp = document.createElement('textarea');
        temp.value = text;
        document.body.appendChild(temp);
        temp.select();
        try {
            document.execCommand('copy');
            displayToast(msg, 'success');
        } catch (e) {
            displayToast('Không thể sao chép!', 'warning');
        }
        document.body.removeChild(temp);
    }

    function displayToast(message, type) {
        try {
            if (typeof window.showAppToast === 'function' && window.showAppToast !== displayToast) {
                window.showAppToast(message, type || 'success');
            }
        } catch(e) {}
    }

    // IN HÓA ĐƠN TẠI CHỖ
    function printReceiptAtPlace() {
        var receiptEl = document.getElementById('printableReceiptArea');
        if (!receiptEl) {
            displayToast('Không tìm thấy nội dung hóa đơn để in!', 'warning');
            return;
        }

        var printFrame = document.getElementById('receiptPrintFrame');
        if (!printFrame) {
            printFrame = document.createElement('iframe');
            printFrame.id = 'receiptPrintFrame';
            printFrame.style.position = 'fixed';
            printFrame.style.right = '0';
            printFrame.style.bottom = '0';
            printFrame.style.width = '0';
            printFrame.style.height = '0';
            printFrame.style.border = '0';
            document.body.appendChild(printFrame);
        }

        var doc = printFrame.contentWindow.document;
        doc.open();
        doc.write('<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Hóa đơn bán hàng</title>');
        doc.write('<style>');
        doc.write('body { font-family: "Courier New", Courier, monospace, Arial, sans-serif; font-size: 13px; color: #000; margin: 0; padding: 15px; }');
        doc.write('.text-center { text-align: center; }');
        doc.write('.text-end { text-align: right; }');
        doc.write('.fw-bold { font-weight: bold; }');
        doc.write('.receipt-divider { border-top: 1px dashed #000; margin: 8px 0; }');
        doc.write('table { width: 100%; border-collapse: collapse; margin: 8px 0; font-size: 12px; }');
        doc.write('table th, table td { padding: 4px 2px; }');
        doc.write('@media print { body { padding: 0; } }');
        doc.write('</style></head><body>');
        doc.write(receiptEl.innerHTML);
        doc.write('</body></html>');
        doc.close();

        setTimeout(function() {
            printFrame.contentWindow.focus();
            printFrame.contentWindow.print();
        }, 250);
    }

    // GỬI HÓA ĐƠN QUA GMAIL
    function sendInvoiceGmail() {
        var emailInput = document.getElementById('receiptEmail');
        var email = emailInput ? emailInput.value.trim() : '';
        if (!email) {
            displayToast('Vui lòng nhập địa chỉ Gmail nhận hóa đơn!', 'warning');
            if (emailInput) emailInput.focus();
            return;
        }

        var btn = document.getElementById('btnSendEmail');
        var originalHtml = btn.innerHTML;
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span> Đang gửi email...';

        var formData = new URLSearchParams();
        formData.append('action', 'send_invoice_email');
        formData.append('invoiceId', '${lastPaidInvoice.hoaDonID}');
        formData.append('email', email);

        fetch('${posUrl}', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: formData.toString()
        })
        .then(res => res.json())
        .then(data => {
            btn.disabled = false;
            btn.innerHTML = originalHtml;
            if (data.success) {
                displayToast(data.message || 'Đã gửi hóa đơn điện tử về Gmail thành công!', 'success');
            } else {
                displayToast(data.message || 'Không thể gửi email. Vui lòng thử lại!', 'danger');
            }
        })
        .catch(err => {
            btn.disabled = false;
            btn.innerHTML = originalHtml;
            displayToast('Lỗi kết nối khi gửi email hóa đơn. Vui lòng kiểm tra lại!', 'danger');
        });
    }

    function selectPosVoucher(code) {
        if (!code) return;
        const input = document.getElementById('posVoucherInput');
        const form = document.getElementById('posVoucherForm');
        const modeInput = document.getElementById('posVoucherPaymentMode');
        if (input && form) {
            try {
                const curMode = window.mode || window.earlyMode || 'CASH';
                if (modeInput) modeInput.value = curMode;
                const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
                sessionStorage.setItem('pos_active_payment_mode', curMode);
                if (invId) sessionStorage.setItem('pos_active_payment_mode_' + invId, curMode);
            } catch(e) {}
            input.value = code;
            form.submit();
        }
    }

    // SINH MÃ QR THEO YÊU CẦU & HIỂN THỊ GỌN GIỮA MÀN HÌNH + ĐẾM NGƯỢC 4 PHÚT
    let qrZoomModalInstance = null;
    let qrCountdownInterval = null;
    let qrRemainingSeconds = 240; // 4 phút
    let lastQrSourceMode = 'QR';

    function stopQrCountdown() {
        if (qrCountdownInterval) {
            clearInterval(qrCountdownInterval);
            qrCountdownInterval = null;
        }
    }

    function formatQrClock(sec) {
        const m = Math.floor(sec / 60);
        const s = sec % 60;
        return (m < 10 ? '0' : '') + m + ':' + (s < 10 ? '0' : '') + s;
    }

    function startQrCountdown() {
        stopQrCountdown();
        qrRemainingSeconds = 240; // 4 phút
        const timerEl = document.getElementById('qrCountdownText');
        const bannerEl = document.getElementById('qrCountdownBanner');
        const overlayEl = document.getElementById('qrExpiredOverlay');
        const confirmBtn = document.getElementById('btnConfirmFromQrZoom');

        if (overlayEl) {
            overlayEl.classList.add('d-none');
            overlayEl.classList.remove('d-flex');
        }
        if (confirmBtn) confirmBtn.disabled = false;
        if (timerEl) {
            timerEl.textContent = formatQrClock(qrRemainingSeconds);
            timerEl.className = 'badge bg-danger text-white font-monospace px-2 py-1';
        }
        if (bannerEl) {
            bannerEl.style.background = '#fef2f2';
            bannerEl.style.borderColor = '#fecaca';
        }

        qrCountdownInterval = setInterval(() => {
            qrRemainingSeconds--;
            if (qrRemainingSeconds <= 0) {
                stopQrCountdown();
                if (timerEl) {
                    timerEl.textContent = '00:00';
                    timerEl.className = 'badge bg-secondary text-white font-monospace px-2 py-1';
                }
                if (overlayEl) {
                    overlayEl.classList.remove('d-none');
                    overlayEl.classList.add('d-flex');
                }
                if (confirmBtn) confirmBtn.disabled = true;
                return;
            }
            if (timerEl) timerEl.textContent = formatQrClock(qrRemainingSeconds);
            if (qrRemainingSeconds <= 60 && bannerEl) {
                bannerEl.style.background = '#fffbeb';
                bannerEl.style.borderColor = '#fcd34d';
            }
        }, 1000);
    }

    function regenerateCurrentQr() {
        generateAndShowQrModal(lastQrSourceMode || 'QR');
    }

    function generateAndShowQrModal(sourceMode) {
        lastQrSourceMode = sourceMode || 'QR';
        const modalEl = document.getElementById('qrPaymentZoomModal');
        const zoomImg = document.getElementById('qrZoomImg');
        const zoomAmount = document.getElementById('qrZoomAmountText');
        const zoomBadge = document.getElementById('qrZoomModeBadge');
        if (!modalEl || !zoomImg) return;

        const needed = typeof getTargetAmount === 'function' ? getTargetAmount() : 0;
        let qrAmount = 0;

        if (sourceMode === 'COMBO') {
            const cashGiven = parseFloat(document.getElementById('comboCashInput')?.value) || 0;
            qrAmount = Math.max(0, needed - cashGiven);
            if (qrAmount <= 0) {
                displayToast('Khách đã thanh toán đủ bằng tiền mặt, không cần sinh mã QR!', 'info');
                return;
            }
            if (zoomBadge) {
                zoomBadge.innerHTML = '<i class="bi bi-layers-half me-1"></i>Thanh toán kết hợp — Phần chuyển khoản QR';
            }
            const btnCombo = document.getElementById('btnGenerateComboQr');
            if (btnCombo) {
                btnCombo.innerHTML = '<i class="bi bi-qr-code-scan"></i><span>Xem lại mã QR</span>';
            }
        } else {
            qrAmount = Math.max(0, needed);
            if (qrAmount <= 0) {
                displayToast('Vui lòng thêm sản phẩm vào giỏ hàng trước khi sinh mã QR!', 'warning');
                return;
            }
            if (zoomBadge) {
                zoomBadge.innerHTML = '<i class="bi bi-lightning-charge-fill text-warning me-1"></i>Quét bằng ứng dụng Ngân hàng / Ví điện tử';
            }
            const btnQr = document.getElementById('btnGenerateQr');
            if (btnQr) {
                btnQr.innerHTML = '<i class="bi bi-qr-code-scan"></i><span>Đã sinh mã QR — Bấm để xem lại</span>';
            }
        }

        // Sinh URL VietQR động ngay tại thời điểm bấm nút
        const accName = encodeURIComponent('${bankAccName}');
        const content = encodeURIComponent('${currentInvoice.maHoaDon}');
        const bin = '${bankBin}';
        const accNo = '${bankAccNo}';
        const amt = Math.round(qrAmount);
        const memo = '${currentInvoice.maHoaDon}';

        zoomImg.onerror = function() {
            this.onerror = null;
            const emvco = buildClientVietQrEmvCo(bin, accNo, amt, memo);
            this.src = 'https://api.qrserver.com/v1/create-qr-code/?size=240x240&data=' + encodeURIComponent(emvco);
        };
        zoomImg.src = 'https://img.vietqr.io/image/' + bin + '-' + accNo + '-qr_only.png?amount=' + amt + '&addInfo=' + content + '&accountName=' + accName;

        if (zoomAmount) {
            zoomAmount.textContent = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(amt);
        }

        // Khởi chạy đếm ngược 4 phút (04:00)
        startQrCountdown();

        if (!qrZoomModalInstance) {
            qrZoomModalInstance = new bootstrap.Modal(modalEl);
            modalEl.addEventListener('hidden.bs.modal', stopQrCountdown);
        }
        qrZoomModalInstance.show();
    }

    function openQrZoomModal(sourceMode) {
        generateAndShowQrModal(sourceMode);
    }

    function confirmPaymentFromQrZoom() {
        if (window.mode === 'QR') {
            const chk = document.getElementById('qrCheckVerified');
            if (chk && !chk.checked) {
                chk.checked = true;
                if (typeof toggleQrVerification === 'function') toggleQrVerification(true);
            }
        } else if (window.mode === 'COMBO') {
            const chk = document.getElementById('comboCheckVerified');
            if (chk) chk.checked = true;
        }
        if (qrZoomModalInstance) {
            qrZoomModalInstance.hide();
        }
        setTimeout(() => {
            if (typeof openConfirmPaymentModal === 'function') {
                openConfirmPaymentModal();
            }
        }, 200);
    }

    function syncVoucherFormMode(form) {
        try {
            const curMode = window.mode || window.earlyMode || 'CASH';
            const modeInput = form ? form.querySelector('input[name="paymentMode"]') : null;
            if (modeInput) modeInput.value = curMode;
            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
            sessionStorage.setItem('pos_active_payment_mode', curMode);
            if (invId) sessionStorage.setItem('pos_active_payment_mode_' + invId, curMode);
        } catch(e) {}
    }

    function submitPosCustomerForm(sel) {
        try {
            const curMode = window.mode || window.earlyMode || 'CASH';
            const modeInput = document.getElementById('posCustomerPaymentMode');
            if (modeInput) modeInput.value = curMode;
            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
            sessionStorage.setItem('pos_active_payment_mode', curMode);
            if (invId) sessionStorage.setItem('pos_active_payment_mode_' + invId, curMode);
        } catch(e) {}
        if (sel && sel.form) sel.form.submit();
    }

    // KIỂM TRA GIỚI HẠN TỐI ĐA 5 HÓA ĐƠN CHỜ
    function checkPendingInvoiceLimit(currentCount) {
        if (currentCount >= 5) {
            displayToast('Vượt quá số lượng hóa đơn chờ (tối đa 5 hóa đơn)! Vui lòng thanh toán hoặc hủy bớt hóa đơn chờ.', 'warning');
            return false;
        }
        return true;
    }

    // CHỌN KHÁCH HÀNG TỪ COMBOBOX TÌM KIẾM INLINE
    function selectPosCustomer(customerId) {
        const form = document.getElementById('posCustomerForm');
        const idInput = document.getElementById('posCustomerIdInput');
        if (!form || !idInput) return;
        idInput.value = customerId || '';
        try {
            const curMode = window.mode || window.earlyMode || 'CASH';
            const modeInput = document.getElementById('posCustomerPaymentMode');
            if (modeInput) modeInput.value = curMode;
            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
            sessionStorage.setItem('pos_active_payment_mode', curMode);
            if (invId) sessionStorage.setItem('pos_active_payment_mode_' + invId, curMode);
        } catch(e) {}
        form.submit();
    }

    document.addEventListener('DOMContentLoaded', () => {
        // KHỞI TẠO Ô TÌM KIẾM KHÁCH HÀNG TRỰC TIẾP (2 DÒNG TÊN + SĐT/EMAIL, TÌM KHÔNG DẤU)
        const custInput = document.getElementById('posCustomerSearchInput');
        const custDropdown = document.getElementById('posCustomerDropdown');
        const custEmptyMsg = document.getElementById('posCustEmptyMsg');

        if (custInput && custDropdown) {
            const stripVN = (str) => (str || '')
                .toLowerCase()
                .normalize('NFD')
                .replace(/[\u0300-\u036f]/g, '')
                .replace(/đ/g, 'd');

            const allOptions = Array.from(custDropdown.querySelectorAll('.pos-cust-option'));
            let focusedIdx = -1;

            const getVisibleOptions = () => allOptions.filter(el => el.style.display !== 'none');

            const updateFocus = (newIdx) => {
                const visible = getVisibleOptions();
                allOptions.forEach(el => el.classList.remove('focused'));
                if (!visible.length) { focusedIdx = -1; return; }
                focusedIdx = Math.max(0, Math.min(newIdx, visible.length - 1));
                visible[focusedIdx].classList.add('focused');
                visible[focusedIdx].scrollIntoView({ block: 'nearest' });
            };

            const filterCustOptions = (rawTerm) => {
                const q = stripVN((rawTerm || '').trim());
                let visibleCount = 0;
                allOptions.forEach(el => {
                    const haystack = stripVN(el.getAttribute('data-search') || el.textContent);
                    const match = !q || haystack.includes(q);
                    el.style.display = match ? '' : 'none';
                    if (match) visibleCount++;
                });
                if (custEmptyMsg) {
                    custEmptyMsg.classList.toggle('d-none', visibleCount > 0);
                }
                focusedIdx = -1;
                allOptions.forEach(el => el.classList.remove('focused'));
            };

            const openDropdown = (showAll) => {
                filterCustOptions(showAll ? '' : custInput.value);
                custDropdown.classList.add('show');
            };

            const closeDropdown = () => {
                custDropdown.classList.remove('show');
                const savedLabel = custInput.getAttribute('data-saved-label') || '';
                custInput.value = savedLabel;
            };

            custInput.addEventListener('focus', () => {
                // Nếu đang có khách đã chọn, bôi đen toàn bộ để gõ tìm mới ngay, đồng thời mở full danh sách
                if (custInput.value) {
                    custInput.select();
                }
                openDropdown(true);
            });

            custInput.addEventListener('click', () => {
                if (!custDropdown.classList.contains('show')) {
                    openDropdown(true);
                }
            });

            custInput.addEventListener('input', () => {
                custDropdown.classList.add('show');
                filterCustOptions(custInput.value);
            });

            custInput.addEventListener('keydown', (e) => {
                if (e.key === 'ArrowDown') {
                    e.preventDefault();
                    if (!custDropdown.classList.contains('show')) openDropdown(false);
                    updateFocus(focusedIdx + 1);
                } else if (e.key === 'ArrowUp') {
                    e.preventDefault();
                    updateFocus(focusedIdx - 1);
                } else if (e.key === 'Enter') {
                    e.preventDefault();
                    const visible = getVisibleOptions();
                    const target = (focusedIdx >= 0 && visible[focusedIdx]) ? visible[focusedIdx] : visible[0];
                    if (target) {
                        selectPosCustomer(target.getAttribute('data-id') || '');
                    }
                } else if (e.key === 'Escape') {
                    closeDropdown();
                    custInput.blur();
                }
            });

            document.addEventListener('mousedown', (e) => {
                const wrapper = document.getElementById('posCustomerForm');
                if (wrapper && !wrapper.contains(e.target) && custDropdown.classList.contains('show')) {
                    closeDropdown();
                }
            });
        }

        // Khởi tạo bộ lọc Select2 & phân trang cho modal Danh sách sản phẩm
        populateModalProductFilterOptions();
        initModalFilterSelect2();
        applyModalProductFilters(true);

        let initialMode = window.earlyMode || 'CASH';
        try {
            const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
            const urlParams = new URLSearchParams(window.location.search);
            const urlMode = urlParams.get('mode');
            const savedMode = urlMode 
                              || (invId && sessionStorage.getItem('pos_active_payment_mode_' + invId)) 
                              || sessionStorage.getItem('pos_active_payment_mode');
            if (savedMode === 'CASH' || savedMode === 'QR' || savedMode === 'COMBO') {
                initialMode = savedMode;
            }
        } catch(e) {}
        setMode(initialMode);

        // Đảm bảo khi bấm Áp hoặc Hủy voucher thì lưu lại mode hiện tại vào sessionStorage & hidden input
        const posVoucherForm = document.getElementById('posVoucherForm');
        if (posVoucherForm) {
            posVoucherForm.addEventListener('submit', () => {
                try {
                    const curMode = window.mode || window.earlyMode || 'CASH';
                    const modeInput = document.getElementById('posVoucherPaymentMode');
                    if (modeInput) modeInput.value = curMode;
                    const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
                    sessionStorage.setItem('pos_active_payment_mode', curMode);
                    if (invId) sessionStorage.setItem('pos_active_payment_mode_' + invId, curMode);
                } catch(e) {}
            });
        }

        // Mở popup thành công nếu vừa thanh toán xong
        const successModalEl = document.getElementById('successModal');
        if (successModalEl) {
            new bootstrap.Modal(successModalEl).show();
            // Đặt lại trạng thái sau khi đã hoàn tất thanh toán hóa đơn
            try {
                const invId = '${currentInvoice != null ? currentInvoice.hoaDonID : ""}';
                if (invId) sessionStorage.removeItem('pos_active_payment_mode_' + invId);
                sessionStorage.removeItem('pos_active_payment_mode');
            } catch(e) {}
        }
    });
</script>
</body>
</html>
