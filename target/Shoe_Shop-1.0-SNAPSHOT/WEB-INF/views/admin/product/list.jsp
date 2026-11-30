<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý sản phẩm | Shoe Shop</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- DataTables Bootstrap 5 CSS -->
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <!-- CSS riêng -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
    <style>
        .btn-action-icon {
            width: 32px;
            height: 32px;
            padding: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 6px;
            font-size: 14px;
            line-height: 1;
            flex-shrink: 0;
            transition: all 0.15s ease-in-out;
        }
        .btn-action-icon:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.12);
        }
        .btn-action-icon i {
            display: inline-block;
            line-height: 1;
            font-size: 14px;
        }
        /* Sửa lỗi giao diện phân trang DataTables & dropdown số dòng hiển thị */
        .dataTables_wrapper .dataTables_length {
            display: flex;
            align-items: center;
            margin-bottom: 0.5rem;
        }
        .dataTables_wrapper .dataTables_length label {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 0.875rem;
            color: #495057;
            margin-bottom: 0;
        }
        .dataTables_wrapper .dataTables_length select {
            display: inline-block !important;
            width: auto !important;
            min-width: 72px !important;
            padding: 5px 30px 5px 12px !important;
            font-size: 0.875rem !important;
            line-height: 1.5 !important;
            color: #495057 !important;
            background-color: #fff !important;
            border: 1px solid #ced4da !important;
            border-radius: 6px !important;
            background-image: url("data:image/svg+xml,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3e%3cpath fill='none' stroke='%23343a40' stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='m2 5 6 6 6-6'/%3e%3c/svg%3e") !important;
            background-repeat: no-repeat !important;
            background-position: right 10px center !important;
            background-size: 12px 8px !important;
            -webkit-appearance: none !important;
            -moz-appearance: none !important;
            appearance: none !important;
            vertical-align: middle !important;
            cursor: pointer;
        }
        .dataTables_wrapper .dataTables_paginate {
            padding-top: 8px !important;
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button {
            padding: 0 !important;
            margin: 0 2px !important;
            border: none !important;
        }
        #productsTable thead th {
            font-weight: 600;
            font-size: 0.85rem;
            letter-spacing: 0.3px;
            text-transform: uppercase;
            color: #495057;
            background-color: #f8f9fa;
            border-bottom: 2px solid #dee2e6;
            vertical-align: middle;
        }
    </style>
</head>
<body class="bg-light">

<!-- ========================================================= -->
<!-- TOAST NOTIFICATIONS (Bootstrap 5.2)                       -->
<!-- ========================================================= -->
<div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 999999;">
    <c:if test="${not empty param.success}">
        <div id="toastSuccess" class="toast align-items-center text-bg-success border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="d-flex">
                <div class="toast-body d-flex align-items-center">
                    <i class="bi bi-check-circle-fill fs-5 me-2"></i>
                    <div>${param.success}</div>
                </div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
        </div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div id="toastError" class="toast align-items-center text-bg-danger border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="d-flex">
                <div class="toast-body d-flex align-items-center">
                    <i class="bi bi-exclamation-triangle-fill fs-5 me-2"></i>
                    <div>${param.error}</div>
                </div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
        </div>
    </c:if>
    <c:if test="${not empty errorMessage}">
        <div id="toastErrorMessage" class="toast align-items-center text-bg-danger border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
            <div class="d-flex">
                <div class="toast-body d-flex align-items-center">
                    <i class="bi bi-exclamation-triangle-fill fs-5 me-2"></i>
                    <div>${errorMessage}</div>
                </div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>
        </div>
    </c:if>
</div>

<div class="d-flex">
    <!-- SIDEBAR -->
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <!-- MAIN CONTENT -->
    <div class="flex-grow-1 min-vh-100">
        <!-- HEADER -->
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">
            <!-- TIÊU ĐỀ & NÚT THAO TÁC -->
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
                <div>
                    <h3 class="fw-bold mb-1">Quản lý sản phẩm</h3>
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0">
                            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/dashboard" class="text-decoration-none">Dashboard</a></li>
                            <li class="breadcrumb-item active" aria-current="page">Sản phẩm</li>
                        </ol>
                    </nav>
                </div>
                <div>
                    <button type="button" class="btn btn-primary shadow-sm" onclick="openAddProductModal()">
                        <i class="bi bi-plus-circle me-1"></i> Thêm sản phẩm mới
                    </button>
                </div>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-3">
                    <form action="${pageContext.request.contextPath}/admin/products" method="get" class="row g-2 align-items-center">
                        <div class="col-12 col-md-5">
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-secondary"></i></span>
                                <input type="text" name="keyword" class="form-control" placeholder="Tìm theo mã hoặc tên sản phẩm..." value="${selectedKeyword}">
                            </div>
                        </div>

                        <div class="col-6 col-md-3">
                            <select name="brandId" class="form-select">
                                <option value="">-- Tất cả thương hiệu --</option>
                                <c:forEach var="b" items="${brands}">
                                    <option value="${b.thuongHieuID}" ${selectedBrandId == b.thuongHieuID ? 'selected' : ''}>${b.tenThuongHieu}</option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="col-6 col-md-2">
                            <select name="status" class="form-select">
                                <option value="">-- Tất cả trạng thái --</option>
                                <option value="1" ${selectedStatus == '1' ? 'selected' : ''}>Đang kinh doanh</option>
                                <option value="0" ${selectedStatus == '0' ? 'selected' : ''}>Ngừng kinh doanh</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-2 d-flex gap-2">
                            <button type="submit" class="btn btn-primary w-100" title="Tìm kiếm & lọc">
                                <i class="bi bi-funnel me-1"></i> Lọc
                            </button>
                            <c:if test="${not empty selectedKeyword or not empty selectedBrandId or not empty selectedStatus}">
                                <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline-danger" title="Xóa lọc">
                                    <i class="bi bi-x-lg"></i>
                                </a>
                            </c:if>
                        </div>
                    </form>
                </div>
            </div>

            <!-- ========================================================= -->
            <!-- DANH SÁCH SẢN PHẨM (DATATABLES: 5 SP / TRANG)             -->
            <!-- ========================================================= -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                    <h6 class="fw-bold mb-0">
                        <i class="bi bi-box-seam me-2 text-primary"></i>Danh sách sản phẩm (${products.size()} kết quả)
                    </h6>
                </div>
                <div class="card-body p-3">
                    <div class="table-responsive">
                        <table id="productsTable" class="table table-hover align-middle mb-0 w-100">
                            <thead>
                                <tr>
                                    <th class="text-center" style="width: 50px;">STT</th>
                                    <th style="width: 140px;">Mã sản phẩm</th>
                                    <th>Tên sản phẩm</th>
                                    <th style="width: 160px;">Thương hiệu</th>
                                    <th style="width: 160px;">Chất liệu</th>
                                    <th class="text-center" style="width: 150px;">Trạng thái</th>
                                    <th class="text-center" style="width: 180px;">Quản lý biến thể</th>
                                    <th class="text-center text-nowrap" style="width: 100px;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="p" items="${products}" varStatus="status">
                                    <tr>
                                        <td class="text-center text-secondary">${status.count}</td>
                                        <td>
                                            <span class="badge bg-secondary-subtle text-secondary fw-semibold">${p.maSP}</span>
                                        </td>
                                        <td>
                                            <div class="fw-semibold text-dark">${p.tenSP}</div>
                                            <c:if test="${not empty p.moTa}">
                                                <small class="text-muted text-truncate d-inline-block" style="max-width: 280px;">${p.moTa}</small>
                                            </c:if>
                                        </td>
                                        <td>
                                            <span class="fw-medium">${p.thuongHieu.tenThuongHieu}</span>
                                        </td>
                                        <td>
                                            <span class="text-secondary">${p.chatLieu.tenChatLieu}</span>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${p.trangThai}">
                                                    <span class="badge bg-success-subtle text-success px-2 py-1">
                                                        <i class="bi bi-check-circle me-1"></i>Đang kinh doanh
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger-subtle text-danger px-2 py-1">
                                                        <i class="bi bi-x-circle me-1"></i>Ngừng kinh doanh
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <a href="${pageContext.request.contextPath}/admin/products?action=detail&id=${p.sanPhamID}" 
                                               class="btn btn-sm btn-outline-primary d-inline-flex align-items-center gap-1 shadow-sm px-2 py-1"
                                               title="Quản lý các biến thể kích cỡ, màu sắc, giá bán, tồn kho">
                                                <i class="bi bi-boxes"></i>
                                                <span>Quản lý biến thể</span>
                                                <span class="badge bg-primary text-white rounded-pill ms-1">${p.danhSachChiTiet.size()}</span>
                                            </a>
                                        </td>
                                        <td class="text-center text-nowrap py-2">
                                            <div class="d-inline-flex align-items-center justify-content-center gap-1 flex-nowrap">
                                                <!-- Sửa thông tin sản phẩm cha -->
                                                <button type="button" class="btn btn-outline-primary btn-action-icon"
                                                        onclick="openEditProductModal('${p.sanPhamID}', '${p.maSP}', '${fn:escapeXml(p.tenSP)}', '${p.thuongHieu.thuongHieuID}', '${p.chatLieu.chatLieuID}', '${p.mucDich.mucDichID}', ${p.trangThai}, '${fn:escapeXml(p.moTa)}')"
                                                        title="Sửa thông tin sản phẩm">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <!-- Bật / Tắt kinh doanh -->
                                                <a href="${pageContext.request.contextPath}/admin/products?action=toggle&id=${p.sanPhamID}" 
                                                   class="btn btn-action-icon ${p.trangThai ? 'btn-outline-danger' : 'btn-outline-success'}" 
                                                   title="${p.trangThai ? 'Ngừng kinh doanh' : 'Kích hoạt lại'}"
                                                   onclick="return confirm('Bạn có chắc chắn muốn thay đổi trạng thái sản phẩm ${p.tenSP}?');">
                                                    <i class="bi ${p.trangThai ? 'bi-toggle-on' : 'bi-toggle-off'}"></i>
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>

<!-- ============================================================== -->
<!-- MODAL THÊM / SỬA SẢN PHẨM Ở GIỮA MÀN HÌNH                     -->
<!-- ============================================================== -->
<div class="modal fade" id="productModal" tabindex="-1" data-bs-backdrop="static" aria-labelledby="productModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-primary text-white py-3">
                <h5 class="modal-title fw-bold" id="productModalLabel">
                    <i class="bi bi-box-seam me-2"></i> Thêm sản phẩm mới
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data" id="productForm">
                <input type="hidden" name="action" id="modalProductAction" value="add">
                <input type="hidden" name="sanPhamID" id="modalProductId" value="">
                <!-- Giữ mục đích mặc định thỏa mãn ràng buộc khóa ngoại DB -->
                <input type="hidden" name="mucDichID" id="prodModalMucDichID" value="${not empty purposes ? purposes[0].mucDichID : 1}">

                <div class="modal-body p-4 bg-light">
                    <!-- Thông tin cơ bản sản phẩm -->
                    <div class="bg-white p-3 rounded-3 border shadow-sm mb-3">
                        <h6 class="fw-bold text-primary mb-3">
                            <i class="bi bi-info-circle me-1"></i> Thông tin sản phẩm
                        </h6>
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label for="prodModalMaSP" class="form-label fw-semibold small">Mã sản phẩm <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="prodModalMaSP" name="maSP"
                                       placeholder="VD: SP001" required style="text-transform: uppercase;">
                            </div>
                            <div class="col-md-8">
                                <label for="prodModalTenSP" class="form-label fw-semibold small">Tên sản phẩm <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="prodModalTenSP" name="tenSP"
                                       placeholder="VD: Nike Air Zoom Pegasus 41" required>
                            </div>
                            <div class="col-md-6">
                                <label for="prodModalThuongHieuID" class="form-label fw-semibold small">Thương hiệu <span class="text-danger">*</span></label>
                                <select class="form-select" id="prodModalThuongHieuID" name="thuongHieuID" required>
                                    <option value="">-- Chọn thương hiệu --</option>
                                    <c:forEach var="b" items="${brands}">
                                        <option value="${b.thuongHieuID}">${b.tenThuongHieu}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label for="prodModalChatLieuID" class="form-label fw-semibold small">Chất liệu <span class="text-danger">*</span></label>
                                <select class="form-select" id="prodModalChatLieuID" name="chatLieuID" required>
                                    <option value="">-- Chọn chất liệu --</option>
                                    <c:forEach var="m" items="${materials}">
                                        <option value="${m.chatLieuID}">${m.tenChatLieu}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small d-block">Trạng thái kinh doanh</label>
                                <div class="form-check form-check-inline mt-1">
                                    <input class="form-check-input" type="radio" name="trangThai" id="prodModalTrangThai1" value="1" checked>
                                    <label class="form-check-label text-success fw-semibold small" for="prodModalTrangThai1">
                                        <i class="bi bi-check-circle me-1"></i>Đang kinh doanh
                                    </label>
                                </div>
                                <div class="form-check form-check-inline mt-1">
                                    <input class="form-check-input" type="radio" name="trangThai" id="prodModalTrangThai0" value="0">
                                    <label class="form-check-label text-danger fw-semibold small" for="prodModalTrangThai0">
                                        <i class="bi bi-x-circle me-1"></i>Ngừng kinh doanh
                                    </label>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <label for="prodModalImageFile" class="form-label fw-semibold small">Ảnh đại diện sản phẩm</label>
                                <input type="file" class="form-control form-control-sm" id="prodModalImageFile" name="imageFile" accept="image/*">
                            </div>
                            <div class="col-12">
                                <label for="prodModalMoTa" class="form-label fw-semibold small">Mô tả sản phẩm</label>
                                <textarea class="form-control" id="prodModalMoTa" name="moTa" rows="3" placeholder="Ghi chú về kiểu dáng, tính năng nổi bật..."></textarea>
                            </div>
                        </div>
                    </div>

                    <!-- Ghi chú quy trình nghiệp vụ -->
                    <div class="alert alert-info py-2 px-3 small mb-0 d-flex align-items-center">
                        <i class="bi bi-info-circle-fill fs-5 text-primary me-2"></i>
                        <div>
                            Sau khi lưu sản phẩm, bạn có thể bấm nút <strong>"Quản lý biến thể"</strong> để thêm chi tiết: kích cỡ (size), màu sắc, đế giày, giá bán và số lượng tồn kho.
                        </div>
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i> Hủy
                    </button>
                    <button type="submit" class="btn btn-primary fw-bold px-4" id="prodModalSubmitBtn">
                        <i class="bi bi-save me-1"></i> Lưu sản phẩm
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- jQuery & DataTables JS -->
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/dataTables.bootstrap5.min.js"></script>
<!-- Bootstrap 5 Bundle JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    // 1. Kích hoạt Toast thông báo (Bootstrap 5.2)
    document.querySelectorAll('.toast').forEach(toastEl => {
        const toast = new bootstrap.Toast(toastEl, { delay: 2500, autohide: true });
        toast.show();
    });

    // 2. Kích hoạt DataTables phân trang 5 sản phẩm / trang
    $(document).ready(function() {
        $('#productsTable').DataTable({
            pageLength: 5,
            lengthMenu: [5, 10, 20, 50],
            language: {
                lengthMenu: "Hiển thị _MENU_ sản phẩm / trang",
                zeroRecords: "Không tìm thấy sản phẩm nào phù hợp",
                info: "Hiển thị trang _PAGE_ / _PAGES_ (tổng _TOTAL_ sản phẩm)",
                infoEmpty: "Không có dữ liệu",
                infoFiltered: "(lọc từ _MAX_ sản phẩm)",
                search: "Tìm nhanh:",
                paginate: {
                    first: "Đầu",
                    last: "Cuối",
                    next: "Sau",
                    previous: "Trước"
                }
            },
            order: [[0, 'asc']],
            columnDefs: [
                { orderable: false, targets: [6, 7] },
                { targets: [0, 5, 6, 7], className: "text-center" }
            ]
        });
    });

    // 3. Xử lý Modal Thêm / Sửa sản phẩm
    const productModalEl = document.getElementById('productModal');
    let productModalInstance = null;
    function getProductModal() {
        if (!productModalInstance) {
            productModalInstance = new bootstrap.Modal(productModalEl);
        }
        return productModalInstance;
    }

    function openAddProductModal() {
        document.getElementById('modalProductAction').value = 'add';
        document.getElementById('modalProductId').value = '';
        document.getElementById('productModalLabel').innerHTML = '<i class="bi bi-box-seam me-2"></i> Thêm sản phẩm mới';
        document.getElementById('prodModalSubmitBtn').innerHTML = '<i class="bi bi-plus-circle me-1"></i> Tạo sản phẩm';

        // Reset form
        document.getElementById('productForm').reset();
        document.getElementById('prodModalMaSP').readOnly = false;
        document.getElementById('prodModalTrangThai1').checked = true;

        getProductModal().show();
    }

    function openEditProductModal(id, maSP, tenSP, brandId, materialId, purposeId, trangThai, moTa) {
        document.getElementById('modalProductAction').value = 'edit';
        document.getElementById('modalProductId').value = id;
        document.getElementById('productModalLabel').innerHTML = '<i class="bi bi-pencil-square me-2"></i> Cập nhật sản phẩm: ' + maSP;
        document.getElementById('prodModalSubmitBtn').innerHTML = '<i class="bi bi-save me-1"></i> Lưu thay đổi';

        document.getElementById('prodModalMaSP').value = maSP;
        document.getElementById('prodModalMaSP').readOnly = true;
        document.getElementById('prodModalTenSP').value = tenSP;
        document.getElementById('prodModalThuongHieuID').value = brandId;
        document.getElementById('prodModalChatLieuID').value = materialId;
        if (purposeId) {
            document.getElementById('prodModalMucDichID').value = purposeId;
        }
        document.getElementById('prodModalMoTa').value = moTa || '';

        if (trangThai === true || trangThai === 'true') {
            document.getElementById('prodModalTrangThai1').checked = true;
        } else {
            document.getElementById('prodModalTrangThai0').checked = true;
        }

        getProductModal().show();
    }
</script>
</body>
</html>
