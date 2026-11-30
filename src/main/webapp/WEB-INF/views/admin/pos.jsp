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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
    <!-- Thư viện quét mã QR / Barcode bằng Camera HTML5 -->
    <script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
    <style>
        html, body {
            height: 100vh;
            overflow: hidden;
            margin: 0;
            padding: 0;
            background-color: #f8f9fc;
        }
        .pos-wrapper {
            height: 100vh;
            display: flex;
            overflow: hidden;
        }
        .pos-body-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            height: 100vh;
            overflow: hidden;
        }
        .topbar {
            margin-bottom: 0 !important;
            height: 54px;
            flex-shrink: 0;
        }
        .pos-main-container {
            flex: 1;
            height: calc(100vh - 54px);
            overflow: hidden;
            padding: 8px 12px;
        }
        .pos-tab { border-radius: 6px 6px 0 0; font-weight: 600; white-space: nowrap; font-size: 12px; }
        
        /* CỘT TRÁI */
        .left-panel {
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 8px;
            overflow: hidden;
        }
        .pending-bar {
            flex-shrink: 0;
            padding: 6px 10px;
        }
        .cart-card {
            flex: 0 0 38%;
            max-height: 38%;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .cart-card .table-responsive {
            flex: 1;
            overflow-y: auto;
        }
        .product-card {
            flex: 1;
            min-height: 0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .product-card .table-responsive {
            flex: 1;
            overflow-y: auto;
        }

        /* CỘT PHẢI */
        .right-panel {
            height: 100%;
            overflow-y: auto;
            padding-right: 4px;
            display: flex;
            flex-direction: column;
            gap: 8px;
        }
        .method-tab-btn {
            padding: 10px 8px;
            font-weight: 700;
            font-size: 14px;
            border-radius: 8px;
            border-width: 2px !important;
            border-style: solid !important;
            transition: all 0.2s ease-in-out;
        }
        .method-tab-btn:hover { transform: translateY(-1px); }
        .method-tab-btn.active { box-shadow: 0 3px 8px rgba(0,0,0,0.15); transform: translateY(-1px); }
        /* Đảm bảo nút Tiền mặt luôn có viền xanh lá dù active hay không */
        #tabCash.btn-outline-success, #tabCash:not(.btn-success) { border-color: #198754 !important; }
        #tabQr.btn-outline-secondary { border-color: #6f42c1 !important; color: #6f42c1 !important; }
        #tabCombo.btn-outline-primary { border-color: #0d6efd !important; color: #0d6efd !important; }

        .box-cash {
            border: 2px solid #22c55e;
            background: linear-gradient(135deg, #f0fdf4 0%, #ecfdf5 100%);
            border-radius: 12px;
            box-shadow: 0 2px 10px rgba(16, 185, 129, 0.15);
        }
        .box-qr {
            border: 2px solid #a855f7;
            background: linear-gradient(135deg, #faf5ff 0%, #f5f3ff 100%);
            border-radius: 12px;
            box-shadow: 0 2px 10px rgba(111, 66, 193, 0.15);
        }
        .qr-code-wrapper {
            border: 2px solid #ddd6fe !important;
            background: #ffffff;
            box-shadow: 0 4px 12px rgba(111, 66, 193, 0.12);
            transition: transform 0.2s ease;
        }
        .qr-code-wrapper:hover {
            transform: scale(1.02);
        }
        .btn-quick-cash { font-size: 11px; padding: 3px 6px; font-weight: 600; border-radius: 6px; }

        .receipt-preview-box { font-family: 'Courier New', Courier, monospace, Arial; font-size: 13px; color: #000; background: #fff; border: 1px solid #ccc; box-shadow: 0 2px 8px rgba(0,0,0,0.1); border-radius: 8px; }
        .receipt-divider { border-top: 1px dashed #000; margin: 8px 0; }

        /* Tùy chỉnh thanh cuộn nội bộ mượt mà */
        ::-webkit-scrollbar { width: 5px; height: 5px; }
        ::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 4px; }
        ::-webkit-scrollbar-thumb:hover { background: #94a3b8; }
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
                <div class="row g-2 h-100">
                    <!-- ================= CỘT 1: BÊN TRÁI (GIỎ HÀNG & SẢN PHẨM) ================= -->
                    <div class="col-12 col-xl-7 h-100">
                        <div class="left-panel">
                            <!-- THANH QUẢN LÝ CÁC HÓA ĐƠN CHỜ -->
                            <div class="d-flex justify-content-between align-items-center bg-white rounded shadow-sm pending-bar">
                                <div class="d-flex gap-1 overflow-auto align-items-center" style="max-width: 80%;">
                                    <span class="fw-bold text-secondary text-nowrap small me-1"><i class="bi bi-receipt me-1"></i> Hóa đơn:</span>
                                    <c:forEach items="${pendingInvoices}" var="inv">
                                        <a href="${posUrl}?id=${inv.hoaDonID}" class="btn btn-sm py-1 px-2 ${currentInvoice.hoaDonID == inv.hoaDonID ? 'btn-primary' : 'btn-outline-secondary'} pos-tab">
                                            <i class="bi bi-file-earmark-text me-1"></i> ${inv.maHoaDon}
                                            <c:if test="${inv.trangThai == 'Thanh toán một phần'}">
                                                <span class="badge bg-warning text-dark ms-1" style="font-size: 9px;">1 phần</span>
                                            </c:if>
                                        </a>
                                    </c:forEach>
                                </div>
                                <form action="${posUrl}" method="post" class="m-0">
                                    <input type="hidden" name="action" value="create_invoice">
                                    <button class="btn btn-success btn-sm py-1 fw-bold text-nowrap">
                                        <i class="bi bi-plus-circle me-1"></i> Đơn mới
                                    </button>
                                </form>
                            </div>

                            <!-- KHUNG GIỎ HÀNG -->
                            <div class="card border-0 shadow-sm cart-card">
                                <div class="card-header bg-white py-1 px-3 d-flex justify-content-between align-items-center flex-shrink-0">
                                    <span class="fw-bold text-primary small">
                                        <i class="bi bi-cart3 me-1"></i> Giỏ hàng: <strong>${currentInvoice.maHoaDon}</strong>
                                    </span>
                                    <div>
                                        <c:choose>
                                            <c:when test="${currentInvoice.trangThai == 'Thanh toán một phần'}">
                                                <span class="badge bg-warning text-dark" style="font-size: 10px;"><i class="bi bi-hourglass-split me-1"></i>Thanh toán 1 phần</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-warning-subtle text-warning" style="font-size: 10px;">${currentInvoice.trangThai}</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div class="card-body p-0 table-responsive">
                                    <table class="table table-sm table-hover align-middle mb-0 text-nowrap" style="font-size: 12px;">
                                        <thead class="table-light sticky-top">
                                            <tr>
                                                <th>Sản phẩm</th><th>Màu/Size</th><th class="text-end">Đơn giá</th>
                                                <th class="text-center" style="width: 100px;">SL</th><th class="text-end">Thành tiền</th><th class="text-center">Xóa</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach items="${invoiceDetails}" var="d">
                                                <tr>
                                                    <td><div class="fw-bold">${d.sanPhamChiTiet.sanPham.tenSP}</div><small class="text-muted" style="font-size: 10px;">${d.sanPhamChiTiet.sanPham.maSP}</small></td>
                                                    <td><span class="badge bg-light text-dark border">${d.sanPhamChiTiet.mauSac.tenMau}</span> <span class="badge bg-secondary">Sz ${d.sanPhamChiTiet.kichCo.tenKichCo}</span></td>
                                                    <td class="text-end"><fmt:formatNumber value="${d.donGia}" type="currency" currencySymbol="₫"/></td>
                                                    <td class="text-center">
                                                        <form action="${posUrl}" method="post" class="m-0 d-inline-block">
                                                            <input type="hidden" name="action" value="update_quantity"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                                                            <input type="hidden" name="spctId" value="${d.sanPhamChiTiet.spctID}">
                                                            <input type="number" name="quantity" value="${d.soLuong}" min="1" class="form-control form-control-sm text-center py-0" style="width: 55px; height: 26px;" onchange="this.form.submit()">
                                                        </form>
                                                    </td>
                                                    <td class="text-end fw-bold text-primary"><fmt:formatNumber value="${d.thanhTien}" type="currency" currencySymbol="₫"/></td>
                                                    <td class="text-center">
                                                        <form action="${posUrl}" method="post" class="m-0" onsubmit="return confirm('Xóa sản phẩm này khỏi giỏ?');">
                                                            <input type="hidden" name="action" value="remove_product"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}"><input type="hidden" name="spctId" value="${d.sanPhamChiTiet.spctID}">
                                                            <button class="btn btn-outline-danger btn-sm border-0 py-0 px-1"><i class="bi bi-trash"></i></button>
                                                        </form>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                            <c:if test="${empty invoiceDetails}">
                                                <tr><td colspan="6" class="text-center py-4 text-muted"><i class="bi bi-cart-x fs-4 d-block mb-1"></i>Giỏ hàng đang trống. Chọn sản phẩm bên dưới để thêm vào giỏ.</td></tr>
                                            </c:if>
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- KHUNG DANH SÁCH SẢN PHẨM KHẢ DỤNG -->
                            <div class="card border-0 shadow-sm product-card">
                                <div class="card-header bg-white py-1 px-3 d-flex justify-content-between align-items-center flex-shrink-0">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="fw-bold small"><i class="bi bi-boxes me-1"></i> Danh sách sản phẩm</span>
                                        <!-- NÚT QUÉT MÃ QR SẢN PHẨM -->
                                        <button type="button" class="btn btn-sm btn-dark py-0 px-2 d-flex align-items-center gap-1 shadow-sm"
                                                onclick="openProductQrScanner()" style="height: 28px; font-size: 11px;" title="Quét mã QR / Barcode để thêm vào giỏ">
                                            <i class="bi bi-qr-code-scan"></i> Quét mã QR SP
                                        </button>
                                    </div>
                                    <form action="${posUrl}" method="get" class="d-flex gap-1 m-0">
                                        <input type="hidden" name="id" value="${currentInvoice.hoaDonID}">
                                        <input type="text" name="pKeyword" class="form-control form-control-sm py-0" style="height: 28px; width: 170px;" placeholder="Tìm tên, mã SP..." value="${param.pKeyword}">
                                        <button class="btn btn-sm btn-primary py-0 px-2" style="height: 28px;"><i class="bi bi-search"></i></button>
                                    </form>
                                </div>
                                <div class="card-body p-0 table-responsive">
                                    <table class="table table-sm table-hover align-middle mb-0 text-nowrap" style="font-size: 12px;">
                                        <thead class="table-light sticky-top">
                                            <tr><th>Mã</th><th>Tên sản phẩm</th><th>Màu / Size</th><th class="text-end">Giá bán</th><th class="text-center">Tồn</th><th class="text-center">Thêm</th></tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach items="${availableProducts}" var="p">
                                                <tr>
                                                    <td class="fw-bold">${p.sanPham.maSP}</td>
                                                    <td>${p.sanPham.tenSP}</td>
                                                    <td>${p.mauSac.tenMau} - Sz ${p.kichCo.tenKichCo}</td>
                                                    <td class="text-end text-danger fw-bold"><fmt:formatNumber value="${p.giaBan}" type="currency" currencySymbol="₫"/></td>
                                                    <td class="text-center"><span class="badge ${p.soLuongTon > 0 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}">${p.soLuongTon}</span></td>
                                                    <td class="text-center">
                                                        <c:choose>
                                                            <c:when test="${p.soLuongTon > 0}">
                                                                <form action="${posUrl}" method="post" class="m-0">
                                                                    <input type="hidden" name="action" value="add_product"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}"><input type="hidden" name="spctId" value="${p.spctID}"><input type="hidden" name="quantity" value="1">
                                                                    <button class="btn btn-sm btn-outline-primary py-0 px-2" style="font-size: 11px;"><i class="bi bi-plus-lg"></i> Thêm</button>
                                                                </form>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button type="button" class="btn btn-sm btn-outline-danger py-0 px-2" style="font-size: 11px;"
                                                                        onclick="showOutOfStockWarning('${fn:escapeXml(p.sanPham.tenSP)} - ${p.mauSac.tenMau} Sz ${p.kichCo.tenKichCo}')"
                                                                        title="Sản phẩm đã hết hàng tồn kho">
                                                                    <i class="bi bi-slash-circle me-1"></i>Hết hàng
                                                                </button>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- ================= CỘT 2: BÊN PHẢI (BẢNG GIAO DỊCH THANH TOÁN) ================= -->
                    <div class="col-12 col-xl-5 h-100">
                        <div class="right-panel">
                            <!-- CHỌN KHÁCH HÀNG & PHIẾU GIẢM GIÁ (COMPACT) -->
                            <div class="card border-0 shadow-sm">
                                <div class="card-body p-2">
                                    <div class="row g-2">
                                        <div class="col-7">
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <label class="form-label small fw-bold mb-0" style="font-size: 11px;">Khách hàng:</label>
                                                <button class="btn btn-link btn-sm p-0 text-decoration-none" style="font-size: 11px;" data-bs-toggle="modal" data-bs-target="#quickAddCustModal">+ Thêm nhanh</button>
                                            </div>
                                            <form action="${posUrl}" method="post" class="m-0" id="posCustomerForm">
                                                <input type="hidden" name="action" value="select_customer"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}"><input type="hidden" name="paymentMode" id="posCustomerPaymentMode" value="${param.mode}">
                                                <select name="customerId" class="form-select form-select-sm py-0" style="height: 28px; font-size: 11px;" onchange="submitPosCustomerForm(this)">
                                                    <option value="">-- Khách lẻ (Vãng lai) --</option>
                                                    <c:forEach items="${customers}" var="c">
                                                        <option value="${c.khachHangID}" ${currentInvoice.khachHang.khachHangID == c.khachHangID ? 'selected' : ''}>${c.hoTen} - ${c.soDienThoai}</option>
                                                    </c:forEach>
                                                </select>
                                            </form>
                                        </div>
                                        <div class="col-5">
                                            <div class="d-flex justify-content-between align-items-center mb-1">
                                                <label class="form-label small fw-bold mb-0" style="font-size: 11px;">Mã giảm giá:</label>
                                                <c:if test="${not empty availableVouchers}">
                                                    <div class="dropdown">
                                                        <button class="btn btn-link btn-sm p-0 text-decoration-none dropdown-toggle fw-bold" type="button" data-bs-toggle="dropdown" style="font-size: 10px; color: #e11d48;">
                                                            <i class="bi bi-fire me-1"></i>Mã theo mùa (${availableVouchers.size()})
                                                        </button>
                                                        <ul class="dropdown-menu dropdown-menu-end shadow" style="font-size: 11px; max-height: 220px; overflow-y: auto; min-width: 260px;">
                                                            <li class="dropdown-header py-1 text-uppercase fw-bold" style="font-size: 10px;">Chiến dịch áp dụng được:</li>
                                                            <c:forEach items="${availableVouchers}" var="av">
                                                                <li>
                                                                    <a class="dropdown-item py-1 d-flex justify-content-between align-items-center" href="javascript:void(0)" onclick="selectPosVoucher('${av.maPhieu}')">
                                                                        <div class="text-truncate me-2">
                                                                            <strong class="font-monospace text-primary">${av.maPhieu}</strong>
                                                                            <div class="text-muted" style="font-size: 10px;">${av.tenPhieu}</div>
                                                                        </div>
                                                                        <span class="badge bg-danger">
                                                                            <c:choose>
                                                                                <c:when test="${av.loaiGiam == 'PERCENT'}">-${av.giaTriGiam}%</c:when>
                                                                                <c:otherwise>-<fmt:formatNumber value="${av.giaTriGiam}" type="number"/>₫</c:otherwise>
                                                                            </c:choose>
                                                                        </span>
                                                                    </a>
                                                                </li>
                                                            </c:forEach>
                                                        </ul>
                                                    </div>
                                                </c:if>
                                            </div>
                                            <form action="${posUrl}" method="post" class="d-flex gap-1 m-0" id="posVoucherForm">
                                                <input type="hidden" name="action" value="apply_voucher"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}"><input type="hidden" name="paymentMode" id="posVoucherPaymentMode" value="${param.mode}">
                                                <input type="text" name="voucherCode" id="posVoucherInput" class="form-control form-control-sm text-uppercase py-0" style="height: 28px; font-size: 11px;" placeholder="Voucher..." value="${currentInvoice.phieuGiamGia.maPhieu}">
                                                <button class="btn btn-sm btn-outline-primary py-0 px-2" style="height: 28px; font-size: 11px;">Áp</button>
                                                <c:if test="${not empty currentInvoice.phieuGiamGia}">
                                                    <button formaction="${posUrl}" formmethod="post" name="action" value="remove_voucher" class="btn btn-sm btn-outline-danger py-0 px-1" style="height: 28px;" title="Hủy"><i class="bi bi-x"></i></button>
                                                </c:if>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- BẢNG GIAO DỊCH THANH TOÁN (2 PHƯƠNG THỨC: TIỀN MẶT & QUÉT QR) -->
                            <div class="card border-0 shadow-sm flex-grow-1">
                                <div class="card-header bg-white py-2 px-3 d-flex justify-content-between align-items-center">
                                    <span class="fw-bold text-dark small"><i class="bi bi-wallet2 me-1"></i> Bảng thanh toán hóa đơn</span>
                                    <div class="form-check form-switch m-0" title="Bật nếu khách muốn chia nhỏ thanh toán">
                                        <input class="form-check-input" type="checkbox" id="splitPaySwitch" onchange="toggleSplitPaymentMode()">
                                        <label class="form-check-label small fw-bold text-primary" style="font-size: 11px;" for="splitPaySwitch">Chia nhỏ TT</label>
                                    </div>
                                </div>
                                <div class="card-body p-2">
                                    <!-- TỔNG KẾT TIỀN HÓA ĐƠN -->
                                    <div class="bg-light p-2 rounded mb-2 small" style="font-size: 12px;">
                                        <div class="d-flex justify-content-between mb-1">
                                            <span class="text-muted">Tiền hàng:</span>
                                            <span class="fw-bold"><fmt:formatNumber value="${currentInvoice.tienHang}" type="currency" currencySymbol="₫"/></span>
                                        </div>
                                        <div class="d-flex justify-content-between mb-1">
                                            <span class="text-muted">Giảm voucher:</span>
                                            <span class="text-success fw-bold">- <fmt:formatNumber value="${currentInvoice.tienGiam}" type="currency" currencySymbol="₫"/></span>
                                        </div>
                                        <div class="d-flex justify-content-between pt-1 border-top fs-5 fw-bold">
                                            <span>TỔNG CỘNG:</span>
                                            <span class="text-danger"><fmt:formatNumber value="${currentInvoice.tongTien}" type="currency" currencySymbol="₫"/></span>
                                        </div>
                                        <c:if test="${not empty currentPayments}">
                                            <div class="d-flex justify-content-between pt-1 border-top text-success fw-bold">
                                                <span>Đã thanh toán:</span>
                                                <span><fmt:formatNumber value="${totalPaid}" type="currency" currencySymbol="₫"/></span>
                                            </div>
                                            <div class="d-flex justify-content-between text-danger fw-bold">
                                                <span>Số tiền còn thiếu:</span>
                                                <span><fmt:formatNumber value="${remainingAmount}" type="currency" currencySymbol="₫"/></span>
                                            </div>
                                        </c:if>
                                    </div>

                                    <!-- KHỐI CHIA NHỎ THANH TOÁN (SPLIT PAYMENT) -->
                                    <div id="splitAmountBox" class="p-2 border rounded mb-2 bg-white d-none">
                                        <label class="form-label small fw-bold text-primary mb-1" style="font-size: 11px;">
                                            <i class="bi bi-pie-chart me-1"></i> Số tiền giao dịch đợt này (VNĐ):
                                        </label>
                                        <input type="number" id="splitPayInput" class="form-control form-control-sm fw-bold text-end"
                                               value="${remainingAmount.longValue()}" max="${remainingAmount.longValue()}"
                                               oninput="syncPaymentAmount()">
                                    </div>

                                    <!-- SCRIPT CHỐNG CHỚP/NHẢY TAB THANH TOÁN (EARLY CSS) -->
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
                                                        '#tabCash { background-color: transparent !important; color: #198754 !important; border-color: #198754 !important; }' +
                                                        (savedMode === 'QR' ? '#tabQr { background-color: #6f42c1 !important; color: #fff !important; border-color: #6f42c1 !important; }' : '') +
                                                        (savedMode === 'COMBO' ? '#tabCombo { background-color: #0d6efd !important; color: #fff !important; border-color: #0d6efd !important; }' : '') +
                                                    '</style>');
                                                }
                                            } catch(e) {}
                                        })();
                                    </script>

                                    <!-- 3 TAB PHƯƠNG THỨC THANH TOÁN: TIỀN MẶT, QUÉT MÃ QR, KẾT HỢP (TIỀN MẶT + QR) -->
                                    <div class="row g-1 mb-2">
                                        <div class="col-4">
                                            <button type="button" id="tabCash" class="btn btn-success w-100 method-tab-btn active text-white py-2" onclick="setMode('CASH')" style="font-size: 11px; border-color: #198754;">
                                                <i class="bi bi-cash-stack me-1"></i> Tiền mặt
                                            </button>
                                        </div>
                                        <div class="col-4">
                                            <button type="button" id="tabQr" class="btn btn-outline-secondary w-100 method-tab-btn py-2" style="color: #6f42c1; border-color: #6f42c1; font-size: 11px;" onclick="setMode('QR')">
                                                <i class="bi bi-qr-code-scan me-1"></i> Quét QR
                                            </button>
                                        </div>
                                        <div class="col-4">
                                            <button type="button" id="tabCombo" class="btn btn-outline-primary w-100 method-tab-btn py-2" onclick="setMode('COMBO')" style="font-size: 11px; color: #0d6efd; border-color: #0d6efd;">
                                                <i class="bi bi-layers-half me-1"></i> Kết hợp
                                            </button>
                                        </div>
                                    </div>

                                    <!-- ================= 1. KHỐI TIỀN MẶT (PT01) ================= -->
                                    <div id="cashBox" class="p-2 box-cash mb-2">
                                        <div class="d-flex justify-content-between align-items-center mb-1">
                                            <span class="fw-bold text-success small"><i class="bi bi-cash me-1"></i> TIỀN MẶT</span>
                                            <span class="badge bg-success" style="font-size: 9px;">Tính tiền thừa tự động</span>
                                        </div>
                                        <label class="form-label small fw-bold text-secondary mb-1" style="font-size: 11px;">Tiền khách đưa (VNĐ):</label>
                                        <input type="number" id="cashInput" class="form-control form-control-lg fw-bold text-end mb-1 py-1"
                                               value="${remainingAmount.longValue()}" oninput="calcChange()">
                                        <div class="d-flex flex-wrap gap-1 mb-2">
                                            <button type="button" class="btn btn-outline-secondary btn-quick-cash" onclick="setExactCash()">Đúng số tiền</button>
                                            <button type="button" class="btn btn-outline-secondary btn-quick-cash" onclick="addCash(100000)">+100k</button>
                                            <button type="button" class="btn btn-outline-secondary btn-quick-cash" onclick="addCash(200000)">+200k</button>
                                            <button type="button" class="btn btn-outline-secondary btn-quick-cash" onclick="addCash(500000)">+500k</button>
                                            <button type="button" class="btn btn-outline-primary btn-quick-cash" onclick="setCashVal(500000)">500k</button>
                                            <button type="button" class="btn btn-outline-primary btn-quick-cash" onclick="setCashVal(1000000)">1 Triệu</button>
                                            <button type="button" class="btn btn-outline-primary btn-quick-cash" onclick="setCashVal(2000000)">2 Triệu</button>
                                        </div>
                                        <div class="d-flex justify-content-between align-items-center bg-white p-2 rounded small border">
                                            <span class="text-secondary fw-bold" style="font-size: 11px;">Tiền thừa trả khách:</span>
                                            <span class="fw-bold fs-6 text-success" id="changeText">0 ₫</span>
                                        </div>
                                    </div>

                                    <!-- ================= 2. KHỐI QUÉT MÃ QR (QR - VIETQR) ================= -->
                                    <c:set var="bankBin" value="970436"/>
                                    <c:set var="bankShort" value="VCB"/>
                                    <c:set var="bankAccNo" value="9374103939"/>
                                    <c:set var="bankAccName" value="PHAN NGOC TRUNG"/>
                                    <c:set var="bankFullName" value="Vietcombank (Ngân hàng TMCP Ngoại thương Việt Nam)"/>

                                    <c:if test="${not empty bankAccountNo}">
                                        <c:set var="bankAccNo" value="${bankAccountNo}"/>
                                    </c:if>
                                    <c:if test="${not empty bankAccountName}">
                                        <c:set var="bankAccName" value="${bankAccountName}"/>
                                    </c:if>
                                    <c:if test="${not empty bankName}">
                                        <c:set var="bankFullName" value="${bankName}"/>
                                    </c:if>
                                    <c:if test="${not empty bankShortName}">
                                        <c:set var="bankShort" value="${bankShortName}"/>
                                    </c:if>
                                    <c:choose>
                                        <c:when test="${bankShort eq 'VCB' || bankShort eq 'VIETCOMBANK'}"><c:set var="bankBin" value="970436"/></c:when>
                                        <c:when test="${bankShort eq 'MB' || bankShort eq 'MBBANK'}"><c:set var="bankBin" value="970422"/></c:when>
                                        <c:when test="${bankShort eq 'TCB' || bankShort eq 'TECHCOMBANK'}"><c:set var="bankBin" value="970407"/></c:when>
                                        <c:when test="${bankShort eq 'CTG' || bankShort eq 'VIETINBANK'}"><c:set var="bankBin" value="970415"/></c:when>
                                        <c:when test="${bankShort eq 'BIDV'}"><c:set var="bankBin" value="970418"/></c:when>
                                        <c:otherwise><c:set var="bankBin" value="970436"/></c:otherwise>
                                    </c:choose>

                                    <c:set var="qrFinalAmount" value="${remainingAmount.longValue() > 0 ? remainingAmount.longValue() : currentInvoice.tongTien.longValue()}"/>
                                    <c:set var="resolvedQrUrl" value="https://img.vietqr.io/image/${bankBin}-${bankAccNo}-qr_only.png?amount=${qrFinalAmount}&addInfo=${currentInvoice.maHoaDon}&accountName=PHAN%20NGOC%20TRUNG"/>

                                    <div id="qrBox" class="p-3 box-qr mb-2 d-none">
                                        <div class="d-flex justify-content-between align-items-center mb-2 pb-1 border-bottom" style="border-color: rgba(111,66,193,0.15) !important;">
                                            <span class="fw-bold small d-flex align-items-center" style="color: #6f42c1; font-size: 12px;">
                                                <i class="bi bi-qr-code-scan me-1 fs-6"></i> QUÉT MÃ THANH TOÁN VIETQR
                                            </span>
                                            <span class="badge border" style="font-size: 10px; background-color: #ede9fe; color: #6f42c1; border-color: #ddd6fe !important;">
                                                <i class="bi bi-lightning-charge-fill me-1 text-warning"></i>Tự động điền tiền
                                            </span>
                                        </div>

                                        <div class="row g-2 align-items-center mb-2">
                                            <!-- CỘT TRÁI: KHUNG MÃ QR SẮC NÉT (140x140) -->
                                            <div class="col-auto">
                                                <div class="qr-code-wrapper p-2 rounded-3 text-center d-flex align-items-center justify-content-center" style="width: 140px; height: 140px;">
                                                    <img id="vietQrImg" src="${resolvedQrUrl}"
                                                         alt="VietQR Code" style="width: 124px; height: 124px; object-fit: contain; display: block;"
                                                         onerror="this.onerror=null; this.src='https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=' + encodeURIComponent(buildClientVietQrEmvCo('${bankBin}', '${bankAccNo}', ${qrFinalAmount}, '${currentInvoice.maHoaDon}'));">
                                                </div>
                                                <div class="text-center mt-1 fw-bold" style="font-size: 10px; color: #6f42c1;">
                                                    <i class="bi bi-phone me-1"></i>Quét bằng App Ngân hàng
                                                </div>
                                            </div>

                                            <!-- CỘT PHẢI: CHI TIẾT CHUYỂN KHOẢN & COPY TIỆN DỤNG -->
                                            <div class="col">
                                                <div class="bg-white p-2 rounded-3 border shadow-sm" style="font-size: 11px;">
                                                    <div class="d-flex align-items-center justify-content-between mb-1 pb-1 border-bottom">
                                                        <span class="badge bg-primary text-white" style="font-size: 10px; font-weight: 700;">${bankShort}</span>
                                                        <span class="text-muted text-truncate" style="font-size: 10px; max-width: 110px;">${bankFullName}</span>
                                                    </div>
                                                    <div class="d-flex align-items-center justify-content-between mb-1">
                                                        <span class="text-secondary">STK:</span>
                                                        <div class="d-flex align-items-center gap-1">
                                                            <strong class="text-dark font-monospace" style="font-size: 12px;">${bankAccNo}</strong>
                                                            <button type="button" class="btn btn-outline-secondary btn-sm p-0 px-1 border-0 text-primary" style="font-size: 11px;"
                                                                    onclick="copyText('${bankAccNo}', 'Đã sao chép Số tài khoản!')" title="Sao chép STK">
                                                                <i class="bi bi-copy"></i>
                                                            </button>
                                                        </div>
                                                    </div>
                                                    <div class="d-flex align-items-center justify-content-between mb-1">
                                                        <span class="text-secondary">Chủ TK:</span>
                                                        <strong class="text-dark font-monospace text-uppercase" style="font-size: 11px;">${bankAccName}</strong>
                                                    </div>
                                                    <div class="d-flex align-items-center justify-content-between mb-1">
                                                        <span class="text-secondary">Số tiền:</span>
                                                        <strong class="text-danger fs-6" id="qrAmountDisplay">
                                                            <fmt:formatNumber value="${remainingAmount}" type="currency" currencySymbol="₫"/>
                                                        </strong>
                                                    </div>
                                                    <div class="d-flex align-items-center justify-content-between">
                                                        <span class="text-secondary">Nội dung:</span>
                                                        <div class="d-flex align-items-center gap-1">
                                                            <strong class="text-primary font-monospace" style="font-size: 11px;">${currentInvoice.maHoaDon}</strong>
                                                            <button type="button" class="btn btn-outline-primary btn-sm p-0 px-1 border-0" style="font-size: 11px;"
                                                                    onclick="copyText('${currentInvoice.maHoaDon}', 'Đã sao chép Nội dung CK!')" title="Sao chép Nội dung">
                                                                <i class="bi bi-copy"></i>
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- KHỐI XÁC NHẬN TÀI KHOẢN NGÂN HÀNG CHUYỂN TIỀN (ĐỐI SOÁT GIAO DỊCH THỰC TẾ) -->
                                        <div class="p-2 rounded-3 bg-white border shadow-sm" style="font-size: 11px;">
                                            <div class="d-flex align-items-center justify-content-between mb-2 pb-1 border-bottom">
                                                <span class="fw-bold text-dark"><i class="bi bi-shield-check text-success me-1"></i> Xác nhận tài khoản chuyển tiền:</span>
                                                <span id="qrStatusBadge" class="badge bg-success text-white" style="font-size: 10px;">
                                                    <i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền
                                                </span>
                                            </div>

                                            <div class="row g-2 mb-2">
                                                <div class="col-6">
                                                    <label class="form-label text-muted mb-0" style="font-size: 10px;">Ngân hàng khách chuyển:</label>
                                                    <select id="qrSenderBank" class="form-select form-select-sm py-0 px-2" style="font-size: 11px; height: 26px;">
                                                        <option value="Vietcombank" selected>Vietcombank</option>
                                                        <option value="Techcombank">Techcombank</option>
                                                        <option value="MBBank">MBBank</option>
                                                        <option value="VietinBank">VietinBank</option>
                                                        <option value="BIDV">BIDV</option>
                                                        <option value="ACB">ACB</option>
                                                        <option value="VPBank">VPBank</option>
                                                        <option value="TPBank">TPBank</option>
                                                        <option value="Agribank">Agribank</option>
                                                        <option value="MoMo">Ví MoMo</option>
                                                        <option value="Khác">Ngân hàng khác</option>
                                                    </select>
                                                </div>
                                                <div class="col-6">
                                                    <label class="form-label text-muted mb-0" style="font-size: 10px;">Tên chủ tài khoản người gửi:</label>
                                                    <input type="text" id="qrSenderName" class="form-control form-control-sm py-0 px-2 text-uppercase fw-bold"
                                                           value="${not empty currentInvoice.khachHang ? currentInvoice.khachHang.hoTen : 'Khách lẻ'}"
                                                           style="font-size: 11px; height: 26px;" placeholder="VD: NGUYEN VAN A">
                                                </div>
                                            </div>

                                            <div class="row g-2 mb-2">
                                                <div class="col-12">
                                                    <label class="form-label text-muted mb-0" style="font-size: 10px;">Mã GD ngân hàng / Bút toán (FT...):</label>
                                                    <div class="input-group input-group-sm">
                                                        <span class="input-group-text py-0 px-2 bg-light text-secondary" style="font-size: 10px; height: 26px;">
                                                            <i class="bi bi-hash"></i>
                                                        </span>
                                                        <input type="text" id="qrTxn" class="form-control form-control-sm py-0 font-monospace"
                                                               style="font-size: 11px; height: 26px;" placeholder="Mã FT... trên bill khách gửi" value="FT${currentInvoice.maHoaDon}">
                                                    </div>
                                                </div>
                                            </div>

                                            <div class="form-check form-switch pt-1 mb-0">
                                                <input class="form-check-input" type="checkbox" id="qrCheckVerified" onchange="toggleQrVerification(this.checked)" checked>
                                                <label class="form-check-label text-success fw-bold" for="qrCheckVerified" style="font-size: 10.5px; cursor: pointer;">
                                                    <i class="bi bi-shield-fill-check me-1"></i> Đã nhận được biến động số dư (+<span id="qrVerifiedAmount"><fmt:formatNumber value="${remainingAmount}" type="currency" currencySymbol="₫"/></span>)
                                                </label>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- ================= 3. KHỐI THANH TOÁN KẾT HỢP (TIỀN MẶT + CHUYỂN KHOẢN QR) ================= -->
                                    <div id="comboPaymentBox" class="p-2 mb-2 d-none" style="border: 2px solid #0d6efd; background: linear-gradient(180deg, #f0f4ff 0%, #ffffff 100%); border-radius: 10px; box-shadow: 0 2px 8px rgba(13,110,253,0.12);">
                                        <!-- HEADER -->
                                        <div class="d-flex justify-content-between align-items-center mb-2 pb-1 border-bottom">
                                            <span class="fw-bold text-primary" style="font-size:11px;"><i class="bi bi-layers-half me-1"></i> KẾT HỢP (TIỀN MẶT + QR)</span>
                                            <span class="badge bg-primary-subtle text-primary border border-primary-subtle" style="font-size:9px;">Tự động chia tiền</span>
                                        </div>

                                        <!-- LAYOUT 2 CỘT COMPACT -->
                                        <div class="row g-2">
                                            <!-- CỘT TRÁI: Tiền mặt -->
                                            <div class="col-6">
                                                <div class="p-1 rounded border h-100" style="background:#f0fdf4; border-color:#bbf7d0!important;">
                                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                                        <span class="fw-bold text-success" style="font-size:10px;"><i class="bi bi-cash me-1"></i>1. Tiền mặt</span>
                                                        <span class="badge bg-success-subtle text-success" style="font-size:8.5px;" id="comboCashBadge">50% đơn</span>
                                                    </div>
                                                    <input type="number" id="comboCashInput" class="form-control form-control-sm fw-bold text-end py-0 text-success mb-1" style="font-size:12px; height:28px;" value="0" oninput="calcCombo()">
                                                    <div class="d-flex flex-wrap gap-1 mb-1">
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashPercent(50)">50%Đơn</button>
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashVal(100000)">100k</button>
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashVal(200000)">200k</button>
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashVal(500000)">500k</button>
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashVal(1000000)">1Tr</button>
                                                        <button type="button" class="btn btn-outline-secondary py-0 px-1" style="font-size:9px;" onclick="setComboCashVal(2000000)">2Tr</button>
                                                    </div>
                                                    <div class="d-flex justify-content-between" style="font-size:10px;">
                                                        <span class="text-muted">Tiền thừa:</span>
                                                        <strong class="text-success" id="comboCashChangeText">0 ₫</strong>
                                                    </div>
                                                </div>
                                            </div>

                                            <!-- CỘT PHẢI: QR -->
                                            <div class="col-6">
                                                <div class="p-1 rounded border h-100" style="background:#faf7ff; border-color:#e2d9f3!important;">
                                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                                        <span class="fw-bold" style="color:#6f42c1; font-size:10px;"><i class="bi bi-qr-code me-1"></i>2. Quét QR còn lại</span>
                                                        <span class="badge text-white" style="background:#6f42c1; font-size:8.5px;" id="comboQrBadge">Còn lại</span>
                                                    </div>
                                                    <div class="fs-6 fw-bold text-danger text-center mb-1" id="comboQrAmountDisplay">0 ₫</div>
                                                    <div class="text-center mb-1">
                                                        <div class="d-inline-block p-1 bg-white border rounded shadow-sm">
                                                            <img id="comboVietQrImg" src="" style="width:100px; height:100px; object-fit:contain;" alt="Combo VietQR">
                                                        </div>
                                                    </div>
                                                    <div class="text-center text-muted" style="font-size:9px; line-height:1.3;">
                                                        ${bankName} - <strong>${bankAccountNo}</strong>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>

                                        <!-- ĐỐI SOÁT COMPACT 1 HÀNG -->
                                        <div class="mt-2 p-1 bg-white rounded border" style="font-size:10.5px;">
                                            <div class="fw-bold text-dark mb-1" style="font-size:10px;"><i class="bi bi-shield-check text-success me-1"></i>Đối soát chuyển khoản:</div>
                                            <div class="row g-1 mb-1">
                                                <div class="col-5">
                                                    <select class="form-select form-select-sm py-0" id="comboSenderBank" style="font-size:10px; height:24px;">
                                                        <option value="Vietcombank" selected>Vietcombank</option>
                                                        <option value="Techcombank">Techcombank</option>
                                                        <option value="MBBank">MBBank</option>
                                                        <option value="BIDV">BIDV</option>
                                                        <option value="VietinBank">VietinBank</option>
                                                        <option value="Agribank">Agribank</option>
                                                        <option value="ACB">ACB</option>
                                                        <option value="VPBank">VPBank</option>
                                                        <option value="TPBank">TPBank</option>
                                                        <option value="Ngân hàng khác">Khác</option>
                                                    </select>
                                                </div>
                                                <div class="col-7">
                                                    <input type="text" class="form-control form-control-sm py-0 fw-bold" id="comboSenderName"
                                                           value="${not empty currentInvoice.khachHang ? currentInvoice.khachHang.hoTen : 'Khách lẻ'}"
                                                           placeholder="Tên người gửi" style="font-size:10px; height:24px;">
                                                </div>
                                            </div>
                                            <div class="input-group input-group-sm mb-1" style="height:24px;">
                                                <span class="input-group-text py-0" style="font-size:9.5px; height:24px;">Mã FT</span>
                                                <input type="text" class="form-control py-0" id="comboTxnCode" placeholder="Mã giao dịch ngân hàng" value="FT${currentInvoice.maHoaDon}" style="font-size:10px; height:24px;">
                                            </div>
                                            <div class="form-check form-switch mb-0" style="padding-left:2.2em;">
                                                <input class="form-check-input" type="checkbox" id="comboCheckVerified" checked style="margin-top:2px;">
                                                <label class="form-check-label text-success fw-bold" for="comboCheckVerified" style="font-size:9.5px; cursor:pointer;">
                                                    <i class="bi bi-shield-fill-check me-1"></i>Đã nhận tiền (<span id="comboVerifiedAmount">0 ₫</span>)
                                                </label>
                                            </div>
                                        </div>

                                        <!-- TỔNG KẾT 1 HÀNG INLINE -->
                                        <div class="mt-2 p-1 rounded border d-flex justify-content-between align-items-center" style="background:#f8f9fa; font-size:10.5px;">
                                            <span class="text-muted">Tiền mặt: <strong class="text-success" id="comboSummaryCashText">0 ₫</strong></span>
                                            <span class="text-muted">QR: <strong style="color:#6f42c1;" id="comboSummaryQrText">0 ₫</strong></span>
                                            <span class="fw-bold">Tổng: <span class="text-danger" id="comboSummaryTotalText">0 ₫</span></span>
                                        </div>
                                    </div>

                                    <!-- GHI CHÚ GIAO DỊCH -->
                                    <div class="mb-2">
                                        <input type="text" id="orderNote" class="form-control form-control-sm py-1" style="font-size: 11px;" placeholder="Ghi chú đơn hàng / thanh toán...">
                                    </div>

                                    <!-- NÚT BẤM XÁC NHẬN THANH TOÁN (MỞ MODAL BƯỚC XÁC NHẬN) -->
                                    <div class="d-grid gap-2">
                                        <button type="button" id="payBtn" class="btn btn-success btn-lg fw-bold py-2 shadow"
                                                onclick="openConfirmPaymentModal()" ${empty invoiceDetails ? 'disabled' : ''}>
                                            <i class="bi bi-check-circle-fill me-1"></i> XÁC NHẬN THANH TOÁN
                                        </button>
                                        <button type="button" class="btn btn-outline-danger btn-sm py-1" data-bs-toggle="modal" data-bs-target="#cancelModal">
                                            <i class="bi bi-x-circle me-1"></i> Hủy hóa đơn này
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
<!-- MODAL BƯỚC XÁC NHẬN THANH TOÁN TRƯỚC KHI CHỐT ĐƠN              -->
<!-- ============================================================== -->
<div class="modal fade" id="confirmPaymentModal" tabindex="-1" data-bs-backdrop="static" aria-labelledby="confirmPaymentModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-success text-white py-2">
                <h5 class="modal-title fw-bold" id="confirmPaymentModalLabel">
                    <i class="bi bi-question-circle-fill me-2"></i> Xác nhận thanh toán hóa đơn
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4 bg-light">
                <p class="mb-3 text-center text-secondary">Vui lòng kiểm tra lại thông tin trước khi hoàn tất giao dịch:</p>
                <div class="bg-white p-3 rounded border shadow-sm mb-3">
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Mã hóa đơn:</span>
                        <strong class="text-primary fs-6">${currentInvoice.maHoaDon}</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Khách hàng:</span>
                        <strong>${currentInvoice.khachHang != null ? currentInvoice.khachHang.hoTen : 'Khách lẻ (Vãng lai)'}</strong>
                    </div>
                    <div class="d-flex justify-content-between mb-2">
                        <span class="text-muted">Hình thức thanh toán:</span>
                        <span class="badge bg-primary fs-6" id="confirmMethodText">Tiền mặt</span>
                    </div>
                    <div class="d-flex justify-content-between mb-2 border-top pt-2">
                        <span class="text-muted fw-bold">Số tiền thanh toán:</span>
                        <strong class="text-danger fs-5" id="confirmAmountText">0 ₫</strong>
                    </div>
                    <div id="confirmCashDetails" class="border-top pt-2 mt-2">
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-muted">Tiền khách đưa:</span>
                            <strong class="text-dark" id="confirmGivenText">0 ₫</strong>
                        </div>
                        <div class="d-flex justify-content-between">
                            <span class="text-muted">Tiền thừa trả khách:</span>
                            <strong class="text-success" id="confirmChangeText">0 ₫</strong>
                        </div>
                    </div>

                    <div id="confirmQrDetails" class="border-top pt-2 mt-2 d-none">
                        <div class="bg-light p-2 rounded border mb-2" style="font-size: 12px;">
                            <div class="fw-bold text-primary mb-1"><i class="bi bi-bank me-1"></i> Tài khoản thụ hưởng cửa hàng:</div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Ngân hàng nhận:</span>
                                <strong class="text-dark">${bankName}</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Số TK nhận:</span>
                                <strong class="text-dark font-monospace">${bankAccountNo} (${bankAccountName})</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted">
                                <span>Nội dung chuyển:</span>
                                <strong class="text-primary font-monospace">${currentInvoice.maHoaDon}</strong>
                            </div>
                        </div>

                        <div class="bg-white p-2 rounded border" style="font-size: 12px;">
                            <div class="fw-bold text-dark mb-1"><i class="bi bi-shield-check text-success me-1"></i> Đối soát tài khoản chuyển tiền:</div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Ngân hàng người gửi:</span>
                                <strong class="text-dark" id="confirmSenderBankText">Vietcombank</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Tên người chuyển:</span>
                                <strong class="text-dark" id="confirmSenderNameText">--</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Mã GD / Bút toán:</span>
                                <strong class="text-primary font-monospace" id="confirmTxnCodeText">--</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted">
                                <span>Trạng thái đối soát:</span>
                                <span class="badge bg-success" id="confirmVerifiedStatusText"><i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền vào tài khoản</span>
                            </div>
                        </div>
                    </div>

                    <div id="confirmComboDetails" class="border-top pt-2 mt-2 d-none">
                        <div class="bg-light p-2 rounded border mb-2" style="font-size: 12px;">
                            <div class="fw-bold text-primary mb-1"><i class="bi bi-layers-half me-1"></i> Chi tiết thanh toán kết hợp:</div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Phần tiền mặt:</span>
                                <strong class="text-success" id="confirmComboCashText">0 ₫</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Tiền khách đưa (tiền mặt):</span>
                                <strong class="text-dark" id="confirmComboCashGivenText">0 ₫</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Tiền thừa trả khách:</span>
                                <strong class="text-success" id="confirmComboCashChangeText">0 ₫</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted border-top pt-1">
                                <span>Phần chuyển khoản QR:</span>
                                <strong style="color: #6f42c1;" id="confirmComboQrText">0 ₫</strong>
                            </div>
                        </div>

                        <div class="bg-white p-2 rounded border" style="font-size: 12px;">
                            <div class="fw-bold text-dark mb-1"><i class="bi bi-shield-check text-success me-1"></i> Đối soát chuyển khoản:</div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Ngân hàng chuyển:</span>
                                <strong class="text-dark" id="confirmComboSenderBankText">Vietcombank</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Người chuyển:</span>
                                <strong class="text-dark" id="confirmComboSenderNameText">--</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted mb-1">
                                <span>Mã GD / Bút toán:</span>
                                <strong class="text-primary font-monospace" id="confirmComboTxnCodeText">--</strong>
                            </div>
                            <div class="d-flex justify-content-between text-muted">
                                <span>Trạng thái đối soát:</span>
                                <span class="badge bg-success" id="confirmComboVerifiedStatusText"><i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền vào tài khoản</span>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="alert alert-info py-2 small mb-0 d-flex align-items-center">
                    <i class="bi bi-info-circle-fill fs-5 me-2 text-primary"></i>
                    <div>Sau khi ấn <strong>"Đồng ý thanh toán"</strong>, hệ thống sẽ chốt đơn hàng và chuyển sang màn hình in hóa đơn.</div>
                </div>
            </div>
            <div class="modal-footer py-2 bg-white">
                <button type="button" class="btn btn-secondary px-3" data-bs-dismiss="modal">
                    <i class="bi bi-x-circle me-1"></i> Hủy / Xem lại
                </button>
                <button type="button" class="btn btn-success px-4 fw-bold shadow" id="btnExecutePayment" onclick="executePaymentSubmit()">
                    <i class="bi bi-check-circle-fill me-1"></i> ĐỒNG Ý THANH TOÁN
                </button>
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
                                <div><strong>Khách hàng:</strong> ${lastPaidInvoice.khachHang != null ? lastPaidInvoice.khachHang.hoTen : 'Khách lẻ'}</div>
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

                                <!-- GỬI HÓA ĐƠN QUA GMAIL -->
                                <div class="card border-0 shadow-sm mb-3">
                                    <div class="card-header bg-white py-2">
                                        <h6 class="mb-0 fw-bold text-primary">
                                            <i class="bi bi-envelope-at me-1"></i> Gửi hóa đơn về Gmail
                                        </h6>
                                    </div>
                                    <div class="card-body p-3">
                                        <p class="small text-muted mb-2">Nhập địa chỉ Gmail để gửi hóa đơn điện tử cho khách hàng:</p>
                                        <div class="input-group mb-2">
                                            <span class="input-group-text bg-light"><i class="bi bi-envelope"></i></span>
                                            <input type="email" id="receiptEmail" class="form-control" 
                                                   value="${lastPaidInvoice.khachHang != null ? lastPaidInvoice.khachHang.email : ''}" 
                                                   placeholder="vidu@gmail.com">
                                        </div>
                                        <button type="button" class="btn btn-outline-primary w-100 fw-bold" id="btnSendEmail" onclick="sendInvoiceGmail()">
                                            <i class="bi bi-send-fill me-1"></i> Gửi hóa đơn qua Gmail
                                        </button>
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

<!-- MODAL THÊM KHÁCH HÀNG NHANH -->
<div class="modal fade" id="quickAddCustModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="${posUrl}" method="post">
                <input type="hidden" name="action" value="quick_add_customer"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                <div class="modal-header py-2"><h6 class="modal-title fw-bold">Thêm nhanh khách hàng</h6><button class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body">
                    <div class="mb-2"><label class="form-label small">Họ tên:</label><input type="text" name="customerName" class="form-control form-control-sm" required></div>
                    <div class="mb-2"><label class="form-label small">SĐT:</label><input type="tel" name="customerPhone" class="form-control form-control-sm"></div>
                    <div><label class="form-label small">Email:</label><input type="email" name="customerEmail" class="form-control form-control-sm"></div>
                </div>
                <div class="modal-footer py-1"><button class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Đóng</button><button class="btn btn-primary btn-sm">Lưu</button></div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL XÁC NHẬN HỦY ĐƠN -->
<div class="modal fade" id="cancelModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="${posUrl}" method="post">
                <input type="hidden" name="action" value="cancel_invoice"><input type="hidden" name="invoiceId" value="${currentInvoice.hoaDonID}">
                <div class="modal-header bg-danger text-white py-2"><h6 class="modal-title fw-bold">Xác nhận hủy hóa đơn</h6><button class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
                <div class="modal-body">
                    <p class="text-danger small mb-2">Tồn kho của các sản phẩm trong hóa đơn sẽ được hoàn lại đầy đủ.</p>
                    <textarea name="cancelReason" class="form-control form-control-sm" placeholder="Nhập lý do hủy hóa đơn..." required></textarea>
                </div>
                <div class="modal-footer py-1"><button class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Đóng</button><button class="btn btn-danger btn-sm">Xác nhận Hủy</button></div>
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
                    <li class="nav-item" role="presentation">
                        <button class="nav-link py-1 small fw-bold" id="quick-tab" data-bs-toggle="pill" data-bs-target="#quick-pane" type="button" role="tab">
                            <i class="bi bi-list-check me-1"></i> Danh sách kho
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

                    <!-- Tab 3: Quick list from store -->
                    <div class="tab-pane fade" id="quick-pane" role="tabpanel">
                        <label class="form-label small fw-bold mb-1">Chọn biến thể để kiểm tra tồn kho & thêm vào giỏ:</label>
                        <select id="quickVariantSelect" class="form-select form-select-sm mb-2" onchange="if(this.value){processScannedVariant(this.value);this.value='';}">
                            <option value="">-- Chọn biến thể sản phẩm trong kho --</option>
                            <c:forEach items="${not empty allActiveVariants ? allActiveVariants : availableProducts}" var="p">
                                <option value="${p.spctID}">
                                    ${p.sanPham.maSP} - ${p.sanPham.tenSP} (${p.mauSac.tenMau} - Sz ${p.kichCo.tenKichCo}) [Tồn: ${p.soLuongTon}]
                                </option>
                            </c:forEach>
                        </select>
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

        // Cập nhật URL ảnh VietQR động theo số tiền lần này
        const qrImg = document.getElementById('vietQrImg');
        if (qrImg && target > 0) {
            const accName = encodeURIComponent('${bankAccName}');
            const content = encodeURIComponent('${currentInvoice.maHoaDon}');
            const bin = '${bankBin}';
            const accNo = '${bankAccNo}';
            const amt = Math.round(target);
            const memo = '${currentInvoice.maHoaDon}';

            qrImg.onerror = function() {
                this.onerror = null;
                const emvco = buildClientVietQrEmvCo(bin, accNo, amt, memo);
                this.src = 'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=' + encodeURIComponent(emvco);
            };
            qrImg.src = 'https://img.vietqr.io/image/' + bin + '-' + accNo + '-qr_only.png?amount=' + amt + '&addInfo=' + content + '&accountName=' + accName;
        }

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

    // CHUYỂN TAB 3 PHƯƠNG THỨC THANH TOÁN: TIỀN MẶT (CASH), VIETQR (QR), KẾT HỢP (COMBO)
    function setMode(newMode) {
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
        document.getElementById('cashBox').classList.add('d-none');
        document.getElementById('qrBox').classList.add('d-none');
        const comboBox = document.getElementById('comboPaymentBox');
        if (comboBox) comboBox.classList.add('d-none');

        // Reset style các nút tab
        const tabCashEl = document.getElementById('tabCash');
        tabCashEl.className = 'btn btn-outline-success w-100 method-tab-btn py-2';
        tabCashEl.style.backgroundColor = 'transparent';
        tabCashEl.style.color = '#198754';
        tabCashEl.style.borderColor = '#198754';

        document.getElementById('tabQr').className = 'btn btn-outline-secondary w-100 method-tab-btn py-2';
        document.getElementById('tabQr').style.color = '#6f42c1';
        document.getElementById('tabQr').style.borderColor = '#6f42c1';
        document.getElementById('tabQr').style.backgroundColor = 'transparent';

        const tabCombo = document.getElementById('tabCombo');
        if (tabCombo) {
            tabCombo.className = 'btn btn-outline-primary w-100 method-tab-btn py-2';
            tabCombo.style.backgroundColor = 'transparent';
            tabCombo.style.borderColor = '#0d6efd';
            tabCombo.style.color = '#0d6efd';
        }

        if (mode === 'CASH') {
            document.getElementById('cashBox').classList.remove('d-none');
            const tc = document.getElementById('tabCash');
            tc.className = 'btn btn-success w-100 method-tab-btn active text-white py-2';
            tc.style.backgroundColor = '#198754';
            tc.style.borderColor = '#198754';
            tc.style.color = '#fff';
        } else if (mode === 'QR') {
            document.getElementById('qrBox').classList.remove('d-none');
            document.getElementById('tabQr').className = 'btn w-100 method-tab-btn active text-white py-2';
            document.getElementById('tabQr').style.backgroundColor = '#6f42c1';
            document.getElementById('tabQr').style.borderColor = '#6f42c1';
            document.getElementById('tabQr').style.color = '#fff';
        } else if (mode === 'COMBO') {
            if (comboBox) comboBox.classList.remove('d-none');
            if (tabCombo) {
                tabCombo.className = 'btn btn-primary w-100 method-tab-btn active text-white py-2 shadow-sm';
                tabCombo.style.backgroundColor = '#0d6efd';
                tabCombo.style.borderColor = '#0d6efd';
                tabCombo.style.color = '#ffffff';
            }
            // Tự động điền tên khách hàng nếu chưa có
            const currentCustName = '${not empty currentInvoice.khachHang ? fn:escapeXml(currentInvoice.khachHang.hoTen) : "Khách lẻ"}';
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
    }

    // TÍNH TIỀN THỪA TIỀN MẶT
    function calcChange() {
        const needed = getTargetAmount();
        const paid = parseFloat(document.getElementById('cashInput').value) || 0;
        const diff = paid - needed;
        const el = document.getElementById('changeText');

        if (diff >= 0) {
            el.innerText = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(diff);
            el.className = 'fw-bold fs-6 text-success';
        } else {
            el.innerText = 'Chưa đủ tiền (Thiếu ' + new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(Math.abs(diff)) + ')';
            el.className = 'fw-bold fs-6 text-danger';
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
        const needed = getTargetAmount();
        const cashGiven = parseFloat(document.getElementById('comboCashInput').value) || 0;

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

        // Tạo VietQR cho số tiền còn lại
        const comboQrImg = document.getElementById('comboVietQrImg');
        if (comboQrImg) {
            if (qrAmount > 0) {
                const accName = encodeURIComponent('${bankAccName}');
                const content = encodeURIComponent('${currentInvoice.maHoaDon}');
                const bin = '${bankBin}';
                const accNo = '${bankAccNo}';
                const memo = '${currentInvoice.maHoaDon}';

                comboQrImg.onerror = function() {
                    this.onerror = null;
                    const emvco = buildClientVietQrEmvCo(bin, accNo, qrAmount, memo);
                    this.src = 'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=' + encodeURIComponent(emvco);
                };
                comboQrImg.src = 'https://img.vietqr.io/image/' + bin + '-' + accNo + '-qr_only.png?amount=' + Math.round(qrAmount) + '&addInfo=' + content + '&accountName=' + accName;
                comboQrImg.style.display = 'inline-block';
            } else {
                comboQrImg.style.display = 'none';
            }
        }

        updatePayButton();
    }

    // CẬP NHẬT NÚT XÁC NHẬN THANH TOÁN
    function updatePayButton() {
        const btn = document.getElementById('payBtn');
        if (!btn) return;

        const needed = getTargetAmount();
        if (needed <= 0) {
            btn.disabled = true;
            return;
        }

        if (mode === 'CASH') {
            const paid = parseFloat(document.getElementById('cashInput').value) || 0;
            if (paid < needed) {
                btn.disabled = true;
                btn.className = 'btn btn-secondary btn-lg fw-bold py-2 shadow';
                btn.innerHTML = '<i class="bi bi-exclamation-triangle-fill me-1"></i> TIỀN ĐƯA CHƯA ĐỦ';
                return;
            }
        }

        btn.disabled = false;
        if (mode === 'CASH') {
            btn.className = 'btn btn-success btn-lg fw-bold py-2 shadow text-white';
            btn.style.backgroundColor = '';
            btn.innerHTML = '<i class="bi bi-cash-stack me-1"></i> XÁC NHẬN THANH TOÁN TIỀN MẶT';
        } else if (mode === 'QR') {
            btn.className = 'btn btn-lg fw-bold py-2 shadow text-white';
            btn.style.backgroundColor = '#6f42c1';
            btn.innerHTML = '<i class="bi bi-qr-code me-1"></i> XÁC NHẬN THANH TOÁN VIETQR';
        } else if (mode === 'COMBO') {
            btn.className = 'btn btn-primary btn-lg fw-bold py-2 shadow text-white';
            btn.style.backgroundColor = '#0d6efd';
            btn.innerHTML = '<i class="bi bi-layers-half me-1"></i> XÁC NHẬN THANH TOÁN KẾT HỢP';
        }
    }

    // BƯỚC 1: KHI BẤM "XÁC NHẬN THANH TOÁN", HIỂN THỊ MODAL BƯỚC XÁC NHẬN (CONFIRMATION)
    function openConfirmPaymentModal() {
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

        // Đổ thông tin vào modal xác nhận
        const formattedAmount = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(needed);
        document.getElementById('confirmAmountText').innerText = formattedAmount;

        const methodBadge = document.getElementById('confirmMethodText');
        const cashDetails = document.getElementById('confirmCashDetails');
        const qrDetails = document.getElementById('confirmQrDetails');
        const comboDetails = document.getElementById('confirmComboDetails');

        if (cashDetails) cashDetails.classList.add('d-none');
        if (qrDetails) qrDetails.classList.add('d-none');
        if (comboDetails) comboDetails.classList.add('d-none');

        if (mode === 'CASH') {
            methodBadge.className = 'badge bg-success fs-6';
            methodBadge.style.backgroundColor = '';
            methodBadge.innerHTML = '<i class="bi bi-cash me-1"></i> Tiền mặt';
            cashDetails.classList.remove('d-none');

            const paid = parseFloat(document.getElementById('cashInput').value) || 0;
            const change = paid - needed;
            document.getElementById('confirmGivenText').innerText = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(paid);
            document.getElementById('confirmChangeText').innerText = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(change);
        } else if (mode === 'QR') {
            methodBadge.className = 'badge fs-6 text-white';
            methodBadge.style.backgroundColor = '#6f42c1';
            methodBadge.innerHTML = '<i class="bi bi-qr-code me-1"></i> Quét mã VietQR';
            qrDetails.classList.remove('d-none');

            const sBank = document.getElementById('qrSenderBank').value;
            const sName = document.getElementById('qrSenderName').value.trim() || 'Khách quét QR';
            const sTxn = document.getElementById('qrTxn').value.trim() || ('FT' + '${currentInvoice.maHoaDon}');
            const isVerified = document.getElementById('qrCheckVerified').checked;

            document.getElementById('confirmSenderBankText').innerText = sBank;
            document.getElementById('confirmSenderNameText').innerText = sName;
            document.getElementById('confirmTxnCodeText').innerText = sTxn;

            const vBadge = document.getElementById('confirmVerifiedStatusText');
            if (isVerified) {
                vBadge.className = 'badge bg-success';
                vBadge.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền vào tài khoản';
            } else {
                vBadge.className = 'badge bg-warning text-dark';
                vBadge.innerHTML = '<i class="bi bi-exclamation-triangle me-1"></i> Chưa xác nhận số dư';
            }
        } else if (mode === 'COMBO') {
            methodBadge.className = 'badge bg-primary fs-6 text-white';
            methodBadge.style.backgroundColor = '#0d6efd';
            methodBadge.innerHTML = '<i class="bi bi-layers-half me-1"></i> Kết hợp (Tiền mặt + QR)';
            if (comboDetails) comboDetails.classList.remove('d-none');

            const cashGiven = parseFloat(document.getElementById('comboCashInput').value) || 0;
            let cashAmt = 0;
            let cashChange = 0;
            let qrAmt = 0;
            if (cashGiven >= needed) {
                cashAmt = needed;
                cashChange = cashGiven - needed;
                qrAmt = 0;
            } else {
                cashAmt = Math.max(0, cashGiven);
                cashChange = 0;
                qrAmt = Math.max(0, needed - cashAmt);
            }

            const fmt = (n) => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(n);
            document.getElementById('confirmComboCashText').innerText = fmt(cashAmt);
            document.getElementById('confirmComboCashGivenText').innerText = fmt(cashGiven);
            document.getElementById('confirmComboCashChangeText').innerText = fmt(cashChange);
            document.getElementById('confirmComboQrText').innerText = fmt(qrAmt);

            const cBank = document.getElementById('comboSenderBank').value;
            const cName = document.getElementById('comboSenderName').value.trim() || 'Khách quét QR';
            const cTxn = document.getElementById('comboTxnCode').value.trim() || ('FT' + '${currentInvoice.maHoaDon}');
            const cVerified = document.getElementById('comboCheckVerified').checked;

            document.getElementById('confirmComboSenderBankText').innerText = cBank;
            document.getElementById('confirmComboSenderNameText').innerText = cName;
            document.getElementById('confirmComboTxnCodeText').innerText = cTxn;

            const cvBadge = document.getElementById('confirmComboVerifiedStatusText');
            if (cVerified) {
                cvBadge.className = 'badge bg-success';
                cvBadge.innerHTML = '<i class="bi bi-check-circle-fill me-1"></i> Đã nhận tiền vào tài khoản';
            } else {
                cvBadge.className = 'badge bg-warning text-dark';
                cvBadge.innerHTML = '<i class="bi bi-exclamation-triangle me-1"></i> Chưa xác nhận số dư';
            }
        }

        // Mở modal xác nhận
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

            const cBank = document.getElementById('comboSenderBank').value;
            const cName = document.getElementById('comboSenderName').value.trim() || '${not empty currentInvoice.khachHang ? fn:escapeXml(currentInvoice.khachHang.hoTen) : "Khách lẻ"}';
            const cTxn = document.getElementById('comboTxnCode').value.trim() || ('FT' + '${currentInvoice.maHoaDon}');

            document.getElementById('payFormSenderBank').value = cBank;
            document.getElementById('payFormSenderName').value = cName;
            document.getElementById('payFormTxnCode').value = cTxn;

            let comboFullNote = 'Kết hợp: Tiền mặt (' + new Intl.NumberFormat('vi-VN').format(cashAmt) + 'đ) + QR (' + new Intl.NumberFormat('vi-VN').format(qrAmt) + 'đ - ' + cBank + ')';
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

                const sBank = document.getElementById('qrSenderBank').value;
                const sName = document.getElementById('qrSenderName').value.trim() || '${not empty currentInvoice.khachHang ? fn:escapeXml(currentInvoice.khachHang.hoTen) : "Khách lẻ"}';
                const sTxn = document.getElementById('qrTxn').value.trim() || ('FT' + '${currentInvoice.maHoaDon}');

                formTxnCode.value = sTxn;
                let fullNote = 'CK VietQR [' + sBank + (sName ? (' - ' + sName) : '') + ']';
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
                    '<div class="small mt-1 text-muted">Vui lòng kiểm tra lại mã biến thể (hoặc chọn trực tiếp tại tab "Danh sách kho").</div>' +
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

    document.addEventListener('DOMContentLoaded', () => {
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
