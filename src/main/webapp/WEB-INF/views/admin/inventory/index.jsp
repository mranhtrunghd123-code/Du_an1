<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý tồn kho | Shoe Shop</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- CSS riêng -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
</head>
<body class="bg-light">

<div class="d-flex">
    <!-- SIDEBAR -->
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <!-- MAIN CONTENT -->
    <div class="flex-grow-1 min-vh-100 d-flex flex-column">
        <!-- HEADER -->
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4 flex-grow-1">
            <!-- Header title -->
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
                <div>
                    <h3 class="fw-bold mb-1">Quản lý tồn kho</h3>
                    <p class="text-secondary mb-0">Theo dõi số lượng tồn chi tiết từng biến thể sản phẩm, nhập hàng và điều chỉnh (Phụ trách: Đức Anh)</p>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/admin/inventory-history" class="btn btn-outline-primary">
                        <i class="bi bi-clock-history me-1"></i> Xem lịch sử giao dịch kho
                    </a>
                </div>
            </div>

            <!-- Bộ lọc & Tìm kiếm -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/admin/inventory" method="get" class="row g-3 align-items-center">
                        <input type="hidden" name="size" value="${pageSize}">
                        <div class="col-md-3">
                            <label class="form-label small fw-bold text-secondary">Trạng thái tồn kho</label>
                            <select name="filter" class="form-select" onchange="this.form.submit()">
                                <option value="all" ${filter == 'all' ? 'selected' : ''}>Tất cả sản phẩm</option>
                                <option value="low_stock" ${filter == 'low_stock' ? 'selected' : ''}>Cảnh báo sắp hết (≤ 10)</option>
                            </select>
                        </div>

                        <div class="col-md-7">
                            <label class="form-label small fw-bold text-secondary">Tìm kiếm sản phẩm</label>
                            <div class="input-group">
                                <input type="text" name="keyword" class="form-control" 
                                       placeholder="Tìm theo mã SP hoặc tên sản phẩm..." value="${keyword}">
                                <button class="btn btn-outline-secondary" type="submit">
                                    <i class="bi bi-search"></i> Tìm
                                </button>
                                <c:if test="${not empty keyword or filter != 'all'}">
                                    <a href="${pageContext.request.contextPath}/admin/inventory" class="btn btn-outline-danger" title="Xóa lọc">
                                        <i class="bi bi-x-lg"></i>
                                    </a>
                                </c:if>
                            </div>
                        </div>

                        <div class="col-md-2 text-md-end mt-md-4">
                            <span class="badge bg-light text-dark border p-2">
                                Tổng: <strong>${totalCount}</strong> biến thể
                            </span>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG TỒN KHO -->
            <div class="card border-0 shadow-sm">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="text-center" style="width: 60px;">STT</th>
                                    <th>Mã SP</th>
                                    <th>Tên sản phẩm</th>
                                    <th>Màu sắc</th>
                                    <th>Kích cỡ</th>
                                    <th>Đế giày</th>
                                    <th class="text-end">Giá bán</th>
                                    <th class="text-center">Số lượng tồn</th>
                                    <th class="text-center">Tình trạng</th>
                                    <th class="text-center" style="width: 170px;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty stockList}">
                                        <tr>
                                            <td colspan="10" class="text-center py-5 text-secondary">
                                                <i class="bi bi-boxes fs-1 d-block mb-2 text-muted"></i>
                                                Chưa có dữ liệu tồn kho phù hợp.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach items="${stockList}" var="p" varStatus="loop">
                                            <tr>
                                                <td class="text-center">
                                                    <span class="badge bg-light text-dark border px-2 py-1 fw-bold">
                                                        ${(currentPage - 1) * pageSize + loop.index + 1}
                                                    </span>
                                                </td>
                                                <td>
                                                    <span class="badge bg-secondary-subtle text-secondary-emphasis border">
                                                        ${p.sanPham.maSP}
                                                    </span>
                                                </td>
                                                <td class="fw-bold text-dark">${p.sanPham.tenSP}</td>
                                                <td>${p.mauSac.tenMau}</td>
                                                <td><span class="badge bg-light text-dark border">${p.kichCo.tenKichCo}</span></td>
                                                <td class="small text-secondary">${p.deGiay.tenDeGiay}</td>
                                                <td class="text-end fw-semibold">
                                                    <fmt:formatNumber value="${p.giaBan}" pattern="#,##0"/> đ
                                                </td>
                                                <td class="text-center">
                                                    <span class="fs-6 fw-bold ${p.soLuongTon <= 5 ? 'text-danger' : (p.soLuongTon <= 10 ? 'text-warning' : 'text-success')}">
                                                        ${p.soLuongTon}
                                                    </span>
                                                </td>
                                                <td class="text-center">
                                                    <c:choose>
                                                        <c:when test="${p.soLuongTon <= 0}">
                                                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle">Hết hàng</span>
                                                        </c:when>
                                                        <c:when test="${p.soLuongTon <= 10}">
                                                            <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">Sắp hết hàng</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-success-subtle text-success border border-success-subtle">Còn hàng</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-center">
                                                    <button class="btn btn-sm btn-outline-success me-1" 
                                                            onclick="openStockModal(${p.spctID}, '${p.sanPham.tenSP}', '${p.mauSac.tenMau}', '${p.kichCo.tenKichCo}', ${p.soLuongTon}, 'import')" 
                                                            title="Nhập thêm hàng">
                                                        <i class="bi bi-box-arrow-in-down"></i> Nhập
                                                    </button>
                                                    <button class="btn btn-sm btn-outline-primary" 
                                                            onclick="openStockModal(${p.spctID}, '${p.sanPham.tenSP}', '${p.mauSac.tenMau}', '${p.kichCo.tenKichCo}', ${p.soLuongTon}, 'adjust')" 
                                                            title="Điều chỉnh kiểm kê">
                                                        <i class="bi bi-sliders"></i> Chỉnh
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- PHÂN TRANG -->
                <div class="card-footer bg-white py-3 border-top d-flex justify-content-between align-items-center flex-wrap gap-2">
                    <div class="d-flex align-items-center gap-3">
                        <div class="small text-secondary">
                            Hiển thị <strong>${totalCount > 0 ? (currentPage - 1) * pageSize + 1 : 0}</strong> - 
                            <strong>${currentPage * pageSize > totalCount ? totalCount : currentPage * pageSize}</strong> 
                            trên tổng số <strong>${totalCount}</strong> biến thể
                        </div>
                        <div class="d-flex align-items-center gap-1">
                            <span class="small text-secondary">Xem:</span>
                            <select class="form-select form-select-sm" style="width: 75px;" onchange="location.href='${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=1&size=' + this.value">
                                <option value="5" ${pageSize == 5 ? 'selected' : ''}>5</option>
                                <option value="10" ${pageSize == 10 ? 'selected' : ''}>10</option>
                                <option value="20" ${pageSize == 20 ? 'selected' : ''}>20</option>
                                <option value="50" ${pageSize == 50 ? 'selected' : ''}>50</option>
                            </select>
                            <span class="small text-secondary">dòng</span>
                        </div>
                    </div>
                    <nav aria-label="Page navigation">
                        <ul class="pagination pagination-sm mb-0">
                            <!-- Về trang đầu -->
                            <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=1&size=${pageSize}" title="Trang đầu">
                                    <i class="bi bi-chevron-double-left"></i>
                                </a>
                            </li>
                            <!-- Trang trước -->
                            <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=${currentPage - 1}&size=${pageSize}" title="Trang trước">
                                    <i class="bi bi-chevron-left"></i>
                                </a>
                            </li>
                            <!-- Số trang -->
                            <c:forEach begin="1" end="${totalPages}" var="p">
                                <c:if test="${p >= currentPage - 2 and p <= currentPage + 2}">
                                    <li class="page-item ${currentPage == p ? 'active' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=${p}&size=${pageSize}">
                                            ${p}
                                        </a>
                                    </li>
                                </c:if>
                            </c:forEach>
                            <!-- Trang sau -->
                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=${currentPage + 1}&size=${pageSize}" title="Trang sau">
                                    <i class="bi bi-chevron-right"></i>
                                </a>
                            </li>
                            <!-- Trang cuối -->
                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory?filter=${filter}&keyword=${keyword}&page=${totalPages}&size=${pageSize}" title="Trang cuối">
                                    <i class="bi bi-chevron-double-right"></i>
                                </a>
                            </li>
                        </ul>
                    </nav>
                </div>
            </div>
        </main>
    </div>
</div>

<!-- MODAL NHẬP KHO / ĐIỀU CHỈNH -->
<div class="modal fade" id="stockModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="${pageContext.request.contextPath}/admin/inventory" method="post">
                <input type="hidden" name="action" id="modalAction">
                <input type="hidden" name="spctId" id="modalSpctId">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold" id="modalTitle">Thao tác kho</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="alert alert-light border mb-3">
                        <div class="fw-bold" id="modalProductName"></div>
                        <div class="small text-secondary" id="modalProductVariant"></div>
                        <div class="small mt-1">Số lượng hiện tại: <strong id="modalCurrentStock" class="text-primary"></strong></div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold" id="modalQuantityLabel">Số lượng nhập <span class="text-danger">*</span></label>
                        <input type="number" name="quantity" id="modalQuantityInput" class="form-control" min="1" required>
                        <div class="form-text" id="modalQuantityHelp">Nhập số lượng sản phẩm nhập thêm vào kho.</div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Ghi chú giao dịch</label>
                        <input type="text" name="ghiChu" id="modalNote" class="form-control" placeholder="Lý do nhập / điều chỉnh...">
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary" id="modalSubmitBtn">Xác nhận</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function openStockModal(spctId, productName, color, size, currentStock, action) {
        document.getElementById('modalSpctId').value = spctId;
        document.getElementById('modalAction').value = action;
        document.getElementById('modalProductName').textContent = productName;
        document.getElementById('modalProductVariant').textContent = 'Màu: ' + color + ' | Size: ' + size;
        document.getElementById('modalCurrentStock').textContent = currentStock;

        var title = document.getElementById('modalTitle');
        var qtyLabel = document.getElementById('modalQuantityLabel');
        var qtyInput = document.getElementById('modalQuantityInput');
        var qtyHelp = document.getElementById('modalQuantityHelp');
        var submitBtn = document.getElementById('modalSubmitBtn');
        var note = document.getElementById('modalNote');

        if (action === 'import') {
            title.textContent = 'Nhập thêm hàng vào kho';
            qtyLabel.innerHTML = 'Số lượng nhập thêm <span class="text-danger">*</span>';
            qtyInput.min = '1';
            qtyInput.value = '10';
            qtyHelp.textContent = 'Số lượng này sẽ được CỘNG THÊM vào tồn hiện tại.';
            note.value = 'Nhập hàng bổ sung';
            submitBtn.className = 'btn btn-success';
            submitBtn.textContent = 'Xác nhận nhập kho';
        } else {
            title.textContent = 'Điều chỉnh số lượng tồn kho';
            qtyLabel.innerHTML = 'Số lượng tồn mới thực tế <span class="text-danger">*</span>';
            qtyInput.min = '0';
            qtyInput.value = currentStock;
            qtyHelp.textContent = 'Số lượng tồn kho sẽ được CẬP NHẬT trực tiếp thành giá trị này.';
            note.value = 'Kiểm kê điều chỉnh kho';
            submitBtn.className = 'btn btn-primary';
            submitBtn.textContent = 'Lưu điều chỉnh';
        }

        new bootstrap.Modal(document.getElementById('stockModal')).show();
    }
</script>
</body>
</html>
