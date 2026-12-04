<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Phiếu Giảm Giá | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
</head>
<body class="bg-light">

<div class="d-flex">
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <div class="flex-grow-1 min-vh-100">
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">

            <!-- TIÊU ĐỀ & NÚT THÊM -->
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h3 class="fw-bold mb-1">Phiếu giảm giá (Vouchers)</h3>
                    <p class="text-secondary mb-0">Quản lý các chương trình ưu đãi, khuyến mãi của cửa hàng.</p>
                </div>
                <button type="button" class="btn btn-primary fw-bold" onclick="openCreateModal()">
                    <i class="bi bi-plus-circle me-1"></i> Tạo phiếu mới
                </button>
            </div>

            <!-- TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="" method="get" class="row g-2">
                        <div class="col-md-6">
                            <input type="text" name="keyword" class="form-control" placeholder="Tìm theo mã phiếu hoặc tên chương trình..." value="${keyword}">
                        </div>
                        <div class="col-md-2">
                            <button type="submit" class="btn btn-outline-primary w-100">
                                <i class="bi bi-search me-1"></i> Tìm kiếm
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH VOUCHER -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-ticket-perforated me-2 text-primary"></i> Danh sách phiếu giảm giá</h6>
                    <span class="text-muted small">Tổng số: <strong>${totalItems}</strong> phiếu</span>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="text-center" style="width: 50px;">#</th>
                                    <th>Mã phiếu</th>
                                    <th>Tên chương trình</th>
                                    <th>Loại giảm</th>
                                    <th>Mức giảm</th>
                                    <th>Đơn tối thiểu</th>
                                    <th>Giảm tối đa</th>
                                    <th class="text-center">Số lượng</th>
                                    <th>Thời gian áp dụng</th>
                                    <th class="text-center">Trạng thái</th>
                                    <th class="text-center" style="width: 100px;">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${vouchers}" var="v" varStatus="loop">
                                    <tr>
                                        <td class="text-center">${(currentPage - 1) * 10 + loop.index + 1}</td>
                                        <td class="fw-bold text-primary font-monospace">${v.maPhieu}</td>
                                        <td class="fw-semibold">${v.tenPhieu}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${v.loaiGiam == 'PERCENT' || v.loaiGiam == 'PHAN_TRAM'}">
                                                    <span class="badge bg-primary-subtle text-primary">Phần trăm (%)</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-success-subtle text-success">Tiền mặt</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="fw-bold">
                                            <c:choose>
                                                <c:when test="${v.loaiGiam == 'PERCENT' || v.loaiGiam == 'PHAN_TRAM'}">
                                                    ${v.giaTriGiam}%
                                                </c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${v.giaTriGiam}" type="currency" currencySymbol="₫"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${empty v.donToiThieu || v.donToiThieu <= 0}">
                                                    <span class="text-success small fw-semibold">Toàn bộ đơn (0 ₫)</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${v.donToiThieu}" type="currency" currencySymbol="₫"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${empty v.giamToiDa || v.giamToiDa <= 0}">
                                                    <span class="text-muted small">Không giới hạn</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <fmt:formatNumber value="${v.giamToiDa}" type="currency" currencySymbol="₫"/>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center fw-bold">${v.soLuong}</td>
                                        <td class="small">
                                            <div>Từ: ${v.ngayBatDau}</div>
                                            <div>Đến: ${v.ngayKetThuc}</div>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${v.trangThai}">
                                                    <span class="badge bg-success-subtle text-success">Hoạt động</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary-subtle text-secondary">Khóa</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <div class="btn-group btn-group-sm">
                                                <button type="button" class="btn btn-outline-primary"
                                                        onclick="openEditModal('${v.phieuGiamGiaID}', '${v.maPhieu}', '${v.tenPhieu}', '${v.loaiGiam}', '${v.giaTriGiam}', '${v.giamToiDa}', '${v.donToiThieu}', '${v.soLuong}', '${v.ngayBatDau}', '${v.ngayKetThuc}')"
                                                        title="Sửa">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <form action="" method="post" class="d-inline m-0" onsubmit="return confirm('Thay đổi trạng thái phiếu này?');">
                                                    <input type="hidden" name="action" value="toggle">
                                                    <input type="hidden" name="id" value="${v.phieuGiamGiaID}">
                                                    <button type="submit" class="btn btn-outline-${v.trangThai ? 'danger' : 'success'}" title="${v.trangThai ? 'Khóa' : 'Kích hoạt'}">
                                                        <i class="bi bi-${v.trangThai ? 'lock' : 'unlock'}"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty vouchers}">
                                    <tr>
                                        <td colspan="11" class="text-center py-4 text-muted">Chưa có phiếu giảm giá nào.</td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- PHÂN TRANG -->
                <c:if test="${totalPages > 1}">
                    <div class="card-footer bg-white py-3 d-flex justify-content-between align-items-center">
                        <small class="text-muted">Trang <strong>${currentPage}</strong> / <strong>${totalPages}</strong></small>
                        <nav>
                            <ul class="pagination pagination-sm mb-0">
                                <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                    <a class="page-link" href="?keyword=${keyword}&page=${currentPage - 1}">Trước</a>
                                </li>
                                <c:forEach begin="1" end="${totalPages}" var="p">
                                    <li class="page-item ${p == currentPage ? 'active' : ''}">
                                        <a class="page-link" href="?keyword=${keyword}&page=${p}">${p}</a>
                                    </li>
                                </c:forEach>
                                <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                    <a class="page-link" href="?keyword=${keyword}&page=${currentPage + 1}">Sau</a>
                                </li>
                            </ul>
                        </nav>
                    </div>
                </c:if>
            </div>

        </main>
    </div>
</div>

<!-- MODAL THÊM / SỬA PHIẾU GIẢM GIÁ (ĐƠN GIẢN, GỌN GÀNG) -->
<div class="modal fade" id="voucherModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form action="" method="post" id="voucherForm">
                <input type="hidden" name="action" value="save">
                <input type="hidden" name="id" id="modalVoucherId">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="modalTitle">Thêm mới phiếu giảm giá</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <!-- GỢI Ý NHANH (1 DÒNG GỌN GÀNG ĐƠN GIẢN) -->
                    <div class="d-flex flex-wrap align-items-center gap-2 mb-3 p-2 bg-light rounded small">
                        <span class="text-muted fw-bold"><i class="bi bi-magic me-1"></i>Mẫu nhanh:</span>
                        <button type="button" class="btn btn-sm btn-outline-dark py-0 px-2" onclick="fillQuickPreset('BLACKFRIDAY20', 'Giảm giá Black Friday 20%', 'PERCENT', 20, '', 0, 1000, 7)">Black Friday (-20%)</button>
                        <button type="button" class="btn btn-sm btn-outline-warning text-dark py-0 px-2" onclick="fillQuickPreset('CLEARANCE35', 'Xả hàng cuối mùa giảm 35%', 'PERCENT', 35, 500000, 0, 1000, 14)">Xả kho (-35%)</button>
                        <button type="button" class="btn btn-sm btn-outline-danger py-0 px-2" onclick="fillQuickPreset('TET2027', 'Lì xì Tết 100K', 'FIXED', 100000, 100000, 500000, 500, 15)">Lì xì Tết (-100K)</button>
                        <button type="button" class="btn btn-sm btn-outline-primary py-0 px-2" onclick="fillQuickPreset('FLASH15', 'Flash Sale Giờ Vàng 15%', 'PERCENT', 15, 150000, 200000, 200, 3)">Flash Sale (-15%)</button>
                    </div>

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label required fw-bold small">Mã phiếu giảm giá:</label>
                            <input type="text" name="maPhieu" id="modalMaPhieu" class="form-control text-uppercase" placeholder="VD: SALE20 hoặc BLACKFRIDAY20" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label required fw-bold small">Tên chương trình ưu đãi:</label>
                            <input type="text" name="tenPhieu" id="modalTenPhieu" class="form-control" placeholder="VD: Giảm giá hè 20%" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label required fw-bold small">Loại giảm:</label>
                            <select name="loaiGiam" id="modalLoaiGiam" class="form-select" required>
                                <option value="PERCENT">Phần trăm (%)</option>
                                <option value="FIXED">Số tiền cố định (VNĐ)</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label required fw-bold small">Giá trị giảm:</label>
                            <input type="number" step="any" name="giaTriGiam" id="modalGiaTriGiam" class="form-control" placeholder="10 hoặc 50000" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label fw-bold small">Giảm tối đa (VNĐ):</label>
                            <input type="number" step="any" name="giamToiDa" id="modalGiamToiDa" class="form-control" placeholder="Để trống = Không giới hạn">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-bold small">Đơn tối thiểu (VNĐ):</label>
                            <input type="number" step="any" name="donToiThieu" id="modalDonToiThieu" class="form-control" placeholder="0 hoặc để trống = Áp dụng toàn bộ đơn">
                            <small class="text-muted" style="font-size: 11px;">Để 0 hoặc trống để giảm giá toàn bộ sản phẩm (VD: Black Friday).</small>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label required fw-bold small">Số lượt sử dụng:</label>
                            <input type="number" name="soLuong" id="modalSoLuong" class="form-control" placeholder="100" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label required fw-bold small">Ngày bắt đầu:</label>
                            <input type="datetime-local" name="ngayBatDau" id="modalNgayBatDau" class="form-control" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label required fw-bold small">Ngày kết thúc:</label>
                            <input type="datetime-local" name="ngayKetThuc" id="modalNgayKetThuc" class="form-control" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary fw-bold">Lưu thông tin</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const modalEl = document.getElementById('voucherModal');
    const voucherModal = new bootstrap.Modal(modalEl);

    function formatDT(d) {
        const pad = (n) => (n < 10 ? '0' + n : n);
        return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()) + 'T' + pad(d.getHours()) + ':' + pad(d.getMinutes());
    }

    function openCreateModal() {
        document.getElementById('modalTitle').innerText = 'Thêm mới phiếu giảm giá';
        document.getElementById('modalVoucherId').value = '';
        document.getElementById('modalMaPhieu').value = '';
        document.getElementById('modalTenPhieu').value = '';
        document.getElementById('modalLoaiGiam').value = 'PERCENT';
        document.getElementById('modalGiaTriGiam').value = '';
        document.getElementById('modalGiamToiDa').value = '';
        document.getElementById('modalDonToiThieu').value = '';
        document.getElementById('modalSoLuong').value = '100';

        const now = new Date();
        const nextMonth = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);
        document.getElementById('modalNgayBatDau').value = formatDT(now);
        document.getElementById('modalNgayKetThuc').value = formatDT(nextMonth);

        voucherModal.show();
    }

    function openEditModal(id, code, name, type, val, max, min, qty, start, end) {
        document.getElementById('modalTitle').innerText = 'Cập nhật phiếu giảm giá';
        document.getElementById('modalVoucherId').value = id;
        document.getElementById('modalMaPhieu').value = code;
        document.getElementById('modalTenPhieu').value = name;
        if (type === 'PHAN_TRAM') type = 'PERCENT';
        if (type === 'TIEN_MAT') type = 'FIXED';
        document.getElementById('modalLoaiGiam').value = type;
        document.getElementById('modalGiaTriGiam').value = val;
        document.getElementById('modalGiamToiDa').value = (max && max !== 'null') ? max : '';
        document.getElementById('modalDonToiThieu').value = (min && min !== 'null') ? min : '';
        document.getElementById('modalSoLuong').value = qty;
        document.getElementById('modalNgayBatDau').value = start ? start.slice(0, 16) : '';
        document.getElementById('modalNgayKetThuc').value = end ? end.slice(0, 16) : '';

        voucherModal.show();
    }

    function fillQuickPreset(code, name, type, val, max, min, qty, days) {
        document.getElementById('modalMaPhieu').value = code;
        document.getElementById('modalTenPhieu').value = name;
        document.getElementById('modalLoaiGiam').value = type;
        document.getElementById('modalGiaTriGiam').value = val;
        document.getElementById('modalGiamToiDa').value = max !== '' ? max : '';
        document.getElementById('modalDonToiThieu').value = min !== '' ? min : '';
        document.getElementById('modalSoLuong').value = qty;

        const now = new Date();
        const end = new Date(now.getTime() + days * 24 * 60 * 60 * 1000);
        document.getElementById('modalNgayBatDau').value = formatDT(now);
        document.getElementById('modalNgayKetThuc').value = formatDT(end);
    }
</script>
</body>
</html>
