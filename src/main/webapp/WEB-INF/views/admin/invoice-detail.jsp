<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi Tiết Hóa Đơn ${invoice.maHoaDon} | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5">
</head>
<body class="bg-light">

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

            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <a href="${baseInvoiceUrl}" class="btn btn-outline-secondary btn-sm mb-2">
                        <i class="bi bi-arrow-left me-1"></i> Quay lại danh sách
                    </a>
                    <h3 class="fw-bold mb-1">
                        Chi tiết hóa đơn: <span class="text-primary">${invoice.maHoaDon}</span>
                    </h3>
                </div>
                <div class="d-flex gap-2">
                    <button type="button" onclick="openPrintInvoiceModal(${invoice.hoaDonID}, '${invoice.maHoaDon}')" class="btn btn-outline-dark">
                        <i class="bi bi-printer me-1"></i> In hóa đơn
                    </button>
                    <c:if test="${invoice.trangThai == 'Chờ thanh toán'}">
                        <a href="${basePosUrl}?id=${invoice.hoaDonID}" class="btn btn-primary">
                            <i class="bi bi-play-circle me-1"></i> Sang màn hình POS
                        </a>
                    </c:if>
                </div>
            </div>

            <!-- THÔNG TIN TỔNG QUAN -->
            <div class="row g-4 mb-4">
                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white py-3">
                            <h6 class="mb-0 fw-bold"><i class="bi bi-info-circle me-2"></i> Thông tin chung</h6>
                        </div>
                        <div class="card-body">
                            <p class="mb-1"><strong>Mã hóa đơn:</strong> ${invoice.maHoaDon}</p>
                            <p class="mb-1"><strong>Ngày tạo:</strong> ${invoice.ngayTao}</p>
                            <p class="mb-1"><strong>Trạng thái:</strong>
                                <c:choose>
                                    <c:when test="${invoice.trangThai == 'Đã thanh toán'}">
                                        <span class="badge bg-success-subtle text-success">${invoice.trangThai}</span>
                                    </c:when>
                                    <c:when test="${invoice.trangThai == 'Chờ thanh toán'}">
                                        <span class="badge bg-warning-subtle text-warning">${invoice.trangThai}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-danger-subtle text-danger">${invoice.trangThai}</span>
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            <p class="mb-0"><strong>Ghi chú:</strong> ${invoice.ghiChu != null ? invoice.ghiChu : '---'}</p>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white py-3">
                            <h6 class="mb-0 fw-bold"><i class="bi bi-person me-2"></i> Khách hàng</h6>
                        </div>
                        <div class="card-body">
                            <c:choose>
                                <c:when test="${not empty invoice.khachHang}">
                                    <p class="mb-1"><strong>Họ tên:</strong> ${invoice.khachHang.hoTen}</p>
                                    <p class="mb-1"><strong>Mã KH:</strong> ${invoice.khachHang.maKhachHang}</p>
                                    <p class="mb-1"><strong>SĐT:</strong> ${invoice.khachHang.soDienThoai}</p>
                                    <p class="mb-0"><strong>Email:</strong> ${invoice.khachHang.email != null ? invoice.khachHang.email : '---'}</p>
                                </c:when>
                                <c:otherwise>
                                    <p class="text-muted mb-0">Khách lẻ (Khách vãng lai mua tại quầy)</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white py-3">
                            <h6 class="mb-0 fw-bold"><i class="bi bi-person-badge me-2"></i> Nhân viên lập đơn</h6>
                        </div>
                        <div class="card-body">
                            <p class="mb-1"><strong>Họ tên:</strong> ${invoice.nhanVien.hoTen}</p>
                            <p class="mb-1"><strong>Mã NV:</strong> ${invoice.nhanVien.maNhanVien}</p>
                            <p class="mb-1"><strong>SĐT:</strong> ${invoice.nhanVien.soDienThoai}</p>
                            <p class="mb-0"><strong>Tài khoản:</strong> ${invoice.nhanVien.taiKhoan != null ? invoice.nhanVien.taiKhoan.tenDangNhap : '---'}</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- DANH SÁCH SẢN PHẨM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header bg-white py-3">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-box-seam me-2"></i> Danh sách sản phẩm trong hóa đơn</h6>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th style="width: 50px;">#</th>
                                    <th>Mã SP</th>
                                    <th>Tên sản phẩm</th>
                                    <th>Màu sắc</th>
                                    <th>Kích cỡ</th>
                                    <th class="text-end">Đơn giá</th>
                                    <th class="text-center">Số lượng</th>
                                    <th class="text-end">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${details}" var="d" varStatus="loop">
                                    <tr>
                                        <td>${loop.index + 1}</td>
                                        <td class="fw-bold">${d.sanPhamChiTiet.sanPham.maSP}</td>
                                        <td>
                                            ${d.sanPhamChiTiet.sanPham.tenSP}
                                            <div class="small text-muted">${d.sanPhamChiTiet.sanPham.thuongHieu.tenThuongHieu}</div>
                                        </td>
                                        <td>${d.sanPhamChiTiet.mauSac.tenMau}</td>
                                        <td><span class="badge bg-secondary">${d.sanPhamChiTiet.kichCo.tenKichCo}</span></td>
                                        <td class="text-end">
                                            <fmt:formatNumber value="${d.donGia}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-center fw-bold">${d.soLuong}</td>
                                        <td class="text-end fw-bold text-primary">
                                            <fmt:formatNumber value="${d.thanhTien}" type="currency" currencySymbol="₫"/>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                            <tfoot class="table-light">
                                <tr>
                                    <td colspan="7" class="text-end fw-bold">Tiền hàng:</td>
                                    <td class="text-end fw-bold">
                                        <fmt:formatNumber value="${invoice.tienHang}" type="currency" currencySymbol="₫"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="7" class="text-end fw-bold text-success">
                                        Tiền giảm (${invoice.phieuGiamGia != null ? invoice.phieuGiamGia.maPhieu : 'Không áp dụng'}):
                                    </td>
                                    <td class="text-end fw-bold text-success">
                                        - <fmt:formatNumber value="${invoice.tienGiam}" type="currency" currencySymbol="₫"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="7" class="text-end fw-bold fs-5 text-danger">TỔNG TIỀN THANH TOÁN:</td>
                                    <td class="text-end fw-bold fs-5 text-danger">
                                        <fmt:formatNumber value="${invoice.tongTien}" type="currency" currencySymbol="₫"/>
                                    </td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>

            <!-- THANH TOÁN VÀ LỊCH SỬ -->
            <div class="row g-4">
                <div class="col-12 col-md-6">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white py-3">
                            <h6 class="mb-0 fw-bold"><i class="bi bi-credit-card me-2"></i> Lịch sử thanh toán</h6>
                        </div>
                        <div class="card-body p-0">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Phương thức</th>
                                        <th>Số tiền</th>
                                        <th>Mã giao dịch</th>
                                        <th>Thời gian</th>
                                        <th>Trạng thái</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${payments}" var="p">
                                        <tr>
                                            <td class="fw-bold">${p.phuongThuc.tenPhuongThuc}</td>
                                            <td class="text-success fw-bold">
                                                <fmt:formatNumber value="${p.soTien}" type="currency" currencySymbol="₫"/>
                                            </td>
                                            <td>${p.maGiaoDich != null ? p.maGiaoDich : 'Tiền mặt'}</td>
                                            <td>${p.ngayThanhToan}</td>
                                            <td><span class="badge bg-success-subtle text-success">${p.trangThai}</span></td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty payments}">
                                        <tr>
                                            <td colspan="5" class="text-center py-3 text-muted">Chưa có giao dịch thanh toán nào.</td>
                                        </tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-md-6">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-header bg-white py-3">
                            <h6 class="mb-0 fw-bold"><i class="bi bi-clock-history me-2"></i> Lịch sử thao tác hóa đơn</h6>
                        </div>
                        <div class="card-body p-3" style="max-height: 250px; overflow-y: auto;">
                            <ul class="list-group list-group-flush">
                                <c:forEach items="${histories}" var="h">
                                    <li class="list-group-item px-0">
                                        <div class="d-flex justify-content-between">
                                            <strong>${h.hanhDong}</strong>
                                            <small class="text-muted">${h.thoiGian}</small>
                                        </div>
                                        <small class="text-secondary">Người thực hiện: ${h.nguoiThaoTac}</small>
                                    </li>
                                </c:forEach>
                            </ul>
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
                        style="width: 100%; height: 100%; border: none; display: block; opacity: 0; transition: opacity 0.2s;"
                        onload="onPrintInvoiceLoaded()"></iframe>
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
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
