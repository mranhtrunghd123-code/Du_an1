<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Hóa Đơn | Shoe Shop</title>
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
                    <h3 class="fw-bold mb-1">Quản lý hóa đơn</h3>
                    <p class="text-secondary mb-0">Theo dõi, tra cứu và xử lý toàn bộ hóa đơn bán hàng.</p>
                </div>
                <a href="${basePosUrl}" class="btn btn-primary fw-bold">
                    <i class="bi bi-cart-plus me-1"></i> Bán hàng tại quầy (POS)
                </a>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="" method="get" class="row g-3">
                        <div class="col-12 col-md-4">
                            <label class="form-label small fw-bold">Tìm kiếm:</label>
                            <input type="text" name="search" class="form-control"
                                   placeholder="Mã HĐ, Tên hoặc SĐT khách hàng..." value="${search}">
                        </div>

                        <div class="col-12 col-md-3">
                            <label class="form-label small fw-bold">Trạng thái:</label>
                            <select name="status" class="form-select">
                                <option value="">-- Tất cả trạng thái --</option>
                                <option value="Chờ thanh toán" ${status == 'Chờ thanh toán' ? 'selected' : ''}>Chờ thanh toán</option>
                                <option value="Đã thanh toán" ${status == 'Đã thanh toán' ? 'selected' : ''}>Đã thanh toán</option>
                                <option value="Đã hủy" ${status == 'Đã hủy' ? 'selected' : ''}>Đã hủy</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-2">
                            <label class="form-label small fw-bold">Từ ngày:</label>
                            <input type="date" name="fromDate" class="form-control" value="${fromDate}">
                        </div>

                        <div class="col-12 col-md-2">
                            <label class="form-label small fw-bold">Đến ngày:</label>
                            <input type="date" name="toDate" class="form-control" value="${toDate}">
                        </div>

                        <div class="col-12 col-md-1 d-flex align-items-end">
                            <button type="submit" class="btn btn-primary w-100">
                                <i class="bi bi-filter"></i> Lọc
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH HÓA ĐƠN -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                    <h6 class="mb-0 fw-bold">
                        <i class="bi bi-list-ul me-1"></i> Danh sách hóa đơn
                        <span class="badge bg-secondary ms-2">${totalItems} kết quả</span>
                    </h6>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th style="width: 50px;">#</th>
                                    <th>Mã hóa đơn</th>
                                    <th>Khách hàng</th>
                                    <th>Nhân viên</th>
                                    <th>Ngày tạo</th>
                                    <th class="text-end">Tiền hàng</th>
                                    <th class="text-end">Tiền giảm</th>
                                    <th class="text-end">Tổng tiền</th>
                                    <th class="text-center">Trạng thái</th>
                                    <th class="text-center" style="width: 140px;">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${invoiceList}" var="inv" varStatus="loop">
                                    <tr>
                                        <td>${(currentPage - 1) * 10 + loop.index + 1}</td>
                                        <td>
                                            <a href="${baseInvoiceUrl}?action=view&id=${inv.hoaDonID}" class="fw-bold text-decoration-none">
                                                ${inv.maHoaDon}
                                            </a>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty inv.khachHang}">
                                                    <div class="fw-semibold">${inv.khachHang.hoTen}</div>
                                                    <small class="text-muted">${inv.khachHang.soDienThoai}</small>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="text-muted">Khách lẻ</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div>${inv.nhanVien.hoTen}</div>
                                            <small class="text-muted">${inv.nhanVien.maNhanVien}</small>
                                        </td>
                                        <td>
                                            ${inv.ngayTao}
                                        </td>
                                        <td class="text-end text-nowrap">
                                            <fmt:formatNumber value="${inv.tienHang}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-end text-nowrap text-success">
                                            <fmt:formatNumber value="${inv.tienGiam}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-end text-nowrap fw-bold text-danger">
                                            <fmt:formatNumber value="${inv.tongTien}" type="currency" currencySymbol="₫"/>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${inv.trangThai == 'Đã thanh toán'}">
                                                    <span class="badge bg-success-subtle text-success px-3 py-2 rounded-pill">
                                                        <i class="bi bi-check-circle-fill me-1"></i> Đã thanh toán
                                                    </span>
                                                </c:when>
                                                <c:when test="${inv.trangThai == 'Chờ thanh toán'}">
                                                    <span class="badge bg-warning-subtle text-warning px-3 py-2 rounded-pill">
                                                        <i class="bi bi-hourglass-split me-1"></i> Chờ thanh toán
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger-subtle text-danger px-3 py-2 rounded-pill">
                                                        <i class="bi bi-x-circle-fill me-1"></i> ${inv.trangThai}
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <div class="btn-group btn-group-sm">
                                                <a href="${baseInvoiceUrl}?action=view&id=${inv.hoaDonID}" class="btn btn-outline-info" title="Xem chi tiết">
                                                    <i class="bi bi-eye"></i>
                                                </a>
                                                <button type="button" onclick="openPrintInvoiceModal(${inv.hoaDonID}, '${inv.maHoaDon}')" class="btn btn-outline-secondary" title="In hóa đơn">
                                                    <i class="bi bi-printer"></i>
                                                </button>
                                                <c:if test="${inv.trangThai == 'Chờ thanh toán'}">
                                                    <a href="${basePosUrl}?id=${inv.hoaDonID}" class="btn btn-outline-primary" title="Tiếp tục bán hàng">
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
                <c:if test="${totalPages > 1}">
                    <div class="card-footer bg-white py-3">
                        <nav>
                            <ul class="pagination justify-content-center mb-0">
                                <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                    <a class="page-link" href="?page=${currentPage - 1}&search=${search}&status=${status}&fromDate=${fromDate}&toDate=${toDate}">Trước</a>
                                </li>
                                <c:forEach begin="1" end="${totalPages}" var="p">
                                    <li class="page-item ${currentPage == p ? 'active' : ''}">
                                        <a class="page-link" href="?page=${p}&search=${search}&status=${status}&fromDate=${fromDate}&toDate=${toDate}">${p}</a>
                                    </li>
                                </c:forEach>
                                <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                    <a class="page-link" href="?page=${currentPage + 1}&search=${search}&status=${status}&fromDate=${fromDate}&toDate=${toDate}">Sau</a>
                                </li>
                            </ul>
                        </nav>
                    </div>
                </c:if>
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
