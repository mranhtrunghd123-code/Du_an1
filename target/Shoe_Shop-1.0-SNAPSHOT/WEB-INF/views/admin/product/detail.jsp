<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết biến thể: ${product.tenSP} | Shoe Shop</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- DataTables Bootstrap 5 CSS -->
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <!-- CSS riêng -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5">
    <style>
        .product-hero-img {
            width: 100px;
            height: 100px;
            object-fit: cover;
            border-radius: 12px;
            background-color: #f8f9fa;
        }
        .btn-action-icon {
            width: 32px;
            height: 32px;
            padding: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 600;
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
        .dataTables_wrapper .dataTables_filter {
            margin-bottom: 0.5rem;
        }
        .dataTables_wrapper .dataTables_filter input {
            display: inline-block !important;
            width: auto !important;
            min-width: 180px !important;
            padding: 5px 12px !important;
            font-size: 0.875rem !important;
            border: 1px solid #ced4da !important;
            border-radius: 6px !important;
        }
        .dataTables_wrapper .dataTables_paginate {
            padding-top: 8px !important;
        }
        .dataTables_wrapper .dataTables_paginate .paginate_button {
            padding: 0 !important;
            margin: 0 2px !important;
            border: none !important;
        }
        #variantsTable thead th {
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
</div>

<div class="d-flex">
    <!-- SIDEBAR -->
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <!-- MAIN CONTENT -->
    <div class="flex-grow-1 min-vh-100">
        <!-- HEADER -->
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">
            <!-- BREADCRUMB & NÚT ĐIỀU HƯỚNG TẬP TRUNG -->
            <div class="mb-4 d-flex flex-wrap justify-content-between align-items-center gap-2">
                <div>
                    <h3 class="fw-bold mb-1">Quản lý biến thể sản phẩm</h3>
                    <nav aria-label="breadcrumb">
                        <ol class="breadcrumb mb-0">
                            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/dashboard" class="text-decoration-none">Dashboard</a></li>
                            <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/products" class="text-decoration-none">Sản phẩm</a></li>
                            <li class="breadcrumb-item active" aria-current="page">${product.maSP} - ${product.tenSP}</li>
                        </ol>
                    </nav>
                </div>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline-secondary">
                        <i class="bi bi-arrow-left me-1"></i> Danh sách sản phẩm
                    </a>
                    <!-- NÚT DUY NHẤT: Thêm biến thể mới -->
                    <button type="button" class="btn btn-primary shadow-sm" data-bs-toggle="modal" data-bs-target="#addDetailModal">
                        <i class="bi bi-plus-circle me-1"></i> Thêm biến thể mới
                    </button>
                </div>
            </div>

            <!-- TỔNG QUAN SẢN PHẨM & ẢNH -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-4">
                    <div class="row align-items-center g-3">
                        <!-- Ảnh sản phẩm -->
                        <div class="col-auto">
                            <div class="position-relative">
                                <c:choose>
                                    <c:when test="${not empty product.hinhAnh}">
                                        <img src="${pageContext.request.contextPath}/uploads/products/${product.hinhAnh}" alt="${product.tenSP}" class="product-hero-img border shadow-sm">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="product-hero-img border d-flex align-items-center justify-content-center text-secondary">
                                            <i class="bi bi-image fs-1"></i>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                                <button type="button" class="btn btn-sm btn-light border position-absolute bottom-0 end-0 p-1 rounded-circle shadow-sm"
                                        data-bs-toggle="modal" data-bs-target="#uploadImageModal" title="Đổi ảnh đại diện">
                                    <i class="bi bi-camera-fill text-primary" style="font-size: 13px;"></i>
                                </button>
                            </div>
                        </div>

                        <!-- Chi tiết thông số cơ bản -->
                        <div class="col">
                            <div class="d-flex align-items-center gap-2 mb-2 flex-wrap">
                                <span class="badge bg-primary fs-6">${product.maSP}</span>
                                <h4 class="fw-bold mb-0 text-dark">${product.tenSP}</h4>
                                <c:choose>
                                    <c:when test="${product.trangThai}">
                                        <span class="badge bg-success-subtle text-success">
                                            <i class="bi bi-check-circle me-1"></i>Đang kinh doanh
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-danger-subtle text-danger">
                                            <i class="bi bi-x-circle me-1"></i>Ngừng kinh doanh
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="row g-2 text-secondary small">
                                <div class="col-sm-4"><i class="bi bi-tag-fill me-1 text-primary"></i>Thương hiệu: <strong class="text-dark">${product.thuongHieu.tenThuongHieu}</strong></div>
                                <div class="col-sm-4"><i class="bi bi-layers-fill me-1 text-primary"></i>Chất liệu: <strong class="text-dark">${product.chatLieu.tenChatLieu}</strong></div>
                                <div class="col-sm-4"><i class="bi bi-compass-fill me-1 text-primary"></i>Mục đích: <strong class="text-dark">${product.mucDich.tenMucDich}</strong></div>
                            </div>
                            <c:if test="${not empty product.moTa}">
                                <p class="text-muted small mt-2 mb-0">${product.moTa}</p>
                            </c:if>
                        </div>

                        <!-- Thống kê tồn kho của sản phẩm -->
                        <div class="col-12 col-md-auto text-md-end border-start ps-md-4 mt-3 mt-md-0">
                            <div class="text-secondary small fw-semibold">Tổng số lượng tồn kho</div>
                            <h2 class="fw-bold text-success mb-0">${not empty totalStock ? totalStock : product.tongSoLuongTon} <small class="fs-6 text-muted">đôi</small></h2>
                            <div class="small text-muted mt-1">Gồm <strong>${details.size()}</strong> biến thể phối hợp</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- BỘ LỌC TÌM KIẾM BIẾN THỂ -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-3">
                    <div class="row g-2 align-items-center">
                        <div class="col-12 col-md-3">
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="bi bi-search text-secondary"></i></span>
                                <input type="text" id="filterKeyword" class="form-control" placeholder="Tìm theo mã, màu, size, giá...">
                            </div>
                        </div>
                        <div class="col-6 col-md-2">
                            <select id="filterColor" class="form-select">
                                <option value="">-- Tất cả màu --</option>
                                <c:forEach var="c" items="${colors}">
                                    <option value="${c.tenMau}">${c.tenMau}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-6 col-md-2">
                            <select id="filterSize" class="form-select">
                                <option value="">-- Tất cả size --</option>
                                <c:forEach var="s" items="${sizes}">
                                    <option value="${s.tenKichCo}">Size ${s.tenKichCo}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-6 col-md-2">
                            <select id="filterSole" class="form-select">
                                <option value="">-- Tất cả đế --</option>
                                <c:forEach var="sol" items="${soles}">
                                    <option value="${sol.tenDeGiay}">${sol.tenDeGiay}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-6 col-md-2">
                            <select id="filterStatus" class="form-select">
                                <option value="">-- Tất cả trạng thái --</option>
                                <option value="Đang bán">Đang bán</option>
                                <option value="Ngừng bán">Ngừng bán</option>
                            </select>
                        </div>
                        <div class="col-12 col-md-1 d-flex">
                            <button type="button" id="btnResetFilter" class="btn btn-outline-danger w-100" title="Đặt lại bộ lọc">
                                <i class="bi bi-arrow-counterclockwise me-1"></i>Đặt lại
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- DANH SÁCH BIẾN THỂ (DATATABLES: 5 BIẾN THỂ / TRANG) -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                    <div class="d-flex align-items-center gap-2">
                        <i class="bi bi-grid-3x3-gap-fill text-primary"></i>
                        <h6 class="fw-bold mb-0">Danh sách biến thể chi tiết (Màu sắc / Kích cỡ / Đế giày)</h6>
                        <span class="badge bg-primary-subtle text-primary rounded-pill" id="badgeVariantCount">${details.size()} biến thể</span>
                    </div>
                </div>
                <div class="card-body p-3">
                    <div class="table-responsive">
                        <table id="variantsTable" class="table table-hover align-middle mb-0 w-100">
                            <thead>
                                <tr>
                                    <th class="text-center" style="width: 50px;">STT</th>
                                    <th style="width: 80px;">Mã SPCT</th>
                                    <th>Màu sắc</th>
                                    <th style="width: 100px;">Kích cỡ</th>
                                    <th>Đế giày</th>
                                    <th>Giá nhập</th>
                                    <th>Giá bán</th>
                                    <th class="text-center" style="width: 130px;">Số lượng tồn</th>
                                    <th class="text-center" style="width: 120px;">Trạng thái</th>
                                    <th class="text-center text-nowrap" style="width: 130px; min-width: 130px;">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="d" items="${details}" varStatus="status">
                                    <tr>
                                        <td class="text-center text-secondary">${status.count}</td>
                                        <td><span class="badge bg-light text-dark border">#${d.spctID}</span></td>
                                        <td>
                                            <span class="fw-semibold">
                                                <i class="bi bi-circle-fill me-1 text-primary" style="font-size: 10px;"></i>${d.mauSac.tenMau}
                                            </span>
                                        </td>
                                        <td>
                                            <span class="badge bg-secondary-subtle text-secondary px-2 py-1">Size ${d.kichCo.tenKichCo}</span>
                                        </td>
                                        <td>${d.deGiay.tenDeGiay}</td>
                                        <td class="text-secondary">
                                            <fmt:formatNumber value="${d.giaNhap}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                        </td>
                                        <td class="fw-bold text-primary">
                                            <fmt:formatNumber value="${d.giaBan}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${d.soLuongTon <= 0}">
                                                    <span class="badge bg-danger-subtle text-danger px-2 py-1">Hết hàng (0)</span>
                                                </c:when>
                                                <c:when test="${d.soLuongTon <= 5}">
                                                    <span class="badge bg-warning-subtle text-warning px-2 py-1">Sắp hết (${d.soLuongTon})</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-success-subtle text-success px-2 py-1">Còn ${d.soLuongTon} đôi</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${d.trangThai}">
                                                    <span class="badge bg-success-subtle text-success">Đang bán</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-danger-subtle text-danger">Ngừng bán</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center text-nowrap py-2">
                                            <div class="d-inline-flex align-items-center justify-content-center gap-1 flex-nowrap">
                                                <!-- Tạo / Xem mã QR biến thể -->
                                                <button type="button" class="btn btn-outline-dark btn-action-icon btn-qr-code"
                                                        data-id="${d.spctID}"
                                                        data-sku="${product.maSP}-CT${d.spctID}"
                                                        data-product-name="${fn:escapeXml(product.tenSP)}"
                                                        data-product-code="${product.maSP}"
                                                        data-color="${d.mauSac.tenMau}"
                                                        data-size="${d.kichCo.tenKichCo}"
                                                        data-sole="${d.deGiay.tenDeGiay}"
                                                        data-price="<fmt:formatNumber value="${d.giaBan}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>"
                                                        data-stock="${d.soLuongTon}"
                                                        title="Xem & in mã QR biến thể">
                                                    <i class="bi bi-qr-code"></i>
                                                </button>
                                                <!-- Sửa biến thể -->
                                                <button type="button" class="btn btn-outline-primary btn-action-icon btn-edit-detail"
                                                        data-id="${d.spctID}"
                                                        data-mausac="${d.mauSac.mauSacID}"
                                                        data-kichco="${d.kichCo.kichCoID}"
                                                        data-degiay="${d.deGiay.deGiayID}"
                                                        data-gianhap="${d.giaNhap}"
                                                        data-giaban="${d.giaBan}"
                                                        data-soluong="${d.soLuongTon}"
                                                        data-trangthai="${d.trangThai ? '1' : '0'}"
                                                        title="Chỉnh sửa biến thể">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <!-- Bật / Tắt trạng thái -->
                                                <a href="${pageContext.request.contextPath}/admin/products?action=toggle-detail&id=${d.spctID}&productId=${product.sanPhamID}"
                                                   class="btn btn-action-icon ${d.trangThai ? 'btn-outline-danger' : 'btn-outline-success'}"
                                                   title="${d.trangThai ? 'Ngừng kinh doanh biến thể' : 'Mở lại biến thể'}"
                                                   onclick="return confirm('Bạn có chắc muốn đổi trạng thái biến thể này?');">
                                                    <i class="bi ${d.trangThai ? 'bi-toggle-on' : 'bi-toggle-off'}"></i>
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

<!-- ========================================================= -->
<!-- MODAL XEM & IN MÃ QR BIẾN THỂ                            -->
<!-- ========================================================= -->
<div class="modal fade" id="qrCodeModal" tabindex="-1" aria-labelledby="qrCodeModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-dark text-white py-3">
                <h5 class="modal-title fw-bold" id="qrCodeModalLabel">
                    <i class="bi bi-qr-code-scan me-2 text-warning"></i>Mã QR Biến thể sản phẩm
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4 text-center bg-light">
                <!-- Khung tem nhãn dán hộp giày / sản phẩm -->
                <div id="printableQrSticker" class="p-3 bg-white rounded-3 border shadow-sm mx-auto" style="max-width: 320px;">
                    <div class="text-uppercase fw-bold text-primary small mb-1">SHOE SHOP PRO</div>
                    <h6 class="fw-bold mb-1 text-dark text-truncate" id="qrProductName">Tên sản phẩm</h6>
                    <div class="small text-muted mb-2">Mã SP: <span class="fw-semibold text-dark" id="qrProductCode">SP001</span> | SKU: <span class="fw-semibold text-dark" id="qrVariantSku">SPCT#10</span></div>

                    <!-- Ảnh mã QR tạo động -->
                    <div class="d-flex justify-content-center my-2">
                        <div class="p-2 border rounded-2 bg-white d-inline-block shadow-sm">
                            <img id="qrCodeImg" src="" alt="Mã QR" style="width: 180px; height: 180px; display: block; object-fit: contain;">
                        </div>
                    </div>

                    <!-- Thông số chi tiết biến thể -->
                    <div class="row g-1 text-start small border-top pt-2 mt-2">
                        <div class="col-6">Màu: <strong id="qrVariantColor" class="text-dark">Đen</strong></div>
                        <div class="col-6 text-end">Size: <strong id="qrVariantSize" class="text-dark">41</strong></div>
                        <div class="col-12">Đế giày: <strong id="qrVariantSole" class="text-dark">Đế cao su</strong></div>
                    </div>

                    <!-- Giá bán nổi bật -->
                    <div class="border-top pt-2 mt-2">
                        <div class="text-secondary small">Giá niêm yết:</div>
                        <div class="fs-4 fw-bold text-danger mb-0" id="qrVariantPrice">0 ₫</div>
                    </div>
                </div>

                <div class="small text-muted mt-3">
                    <i class="bi bi-info-circle me-1"></i>Mã QR chứa mã SKU định danh. Bạn có thể in tem dán lên hộp giày để quét barcode tại quầy POS.
                </div>
            </div>
            <div class="modal-footer py-2 bg-white justify-content-between">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">
                    <i class="bi bi-x-circle me-1"></i>Đóng
                </button>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-outline-success" onclick="downloadVariantQr()">
                        <i class="bi bi-download me-1"></i>Tải ảnh QR
                    </button>
                    <button type="button" class="btn btn-primary" onclick="printVariantQrSticker()">
                        <i class="bi bi-printer me-1"></i>In tem nhãn
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- ========================================================= -->
<!-- MODAL ĐỔI ẢNH SẢN PHẨM                                    -->
<!-- ========================================================= -->
<div class="modal fade" id="uploadImageModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                <input type="hidden" name="action" value="upload-image">
                <input type="hidden" name="sanPhamID" value="${product.sanPhamID}">

                <div class="modal-header bg-primary text-white py-3">
                    <h5 class="modal-title fw-bold">
                        <i class="bi bi-camera me-2"></i>Cập nhật ảnh sản phẩm
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <label for="detailImageFile" class="form-label fw-semibold small">Chọn file ảnh mới</label>
                    <input type="file" class="form-control" id="detailImageFile" name="imageFile" accept="image/*" required>
                    <div class="form-text small mt-2">Hỗ trợ các định dạng .jpg, .jpeg, .png, .webp.</div>
                </div>
                <div class="modal-footer py-2 bg-light">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i>Đóng
                    </button>
                    <button type="submit" class="btn btn-primary fw-bold px-4">
                        <i class="bi bi-upload me-1"></i>Tải lên
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ========================================================= -->
<!-- MODAL THÊM BIẾN THỂ                                       -->
<!-- ========================================================= -->
<div class="modal fade" id="addDetailModal" tabindex="-1" aria-labelledby="addDetailModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content border-0 shadow-lg">
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                <input type="hidden" name="action" value="add-detail">
                <input type="hidden" name="sanPhamID" value="${product.sanPhamID}">

                <div class="modal-header bg-primary text-white py-3">
                    <h5 class="modal-title fw-bold" id="addDetailModalLabel">
                        <i class="bi bi-plus-circle me-2"></i>Thêm biến thể mới cho: ${product.tenSP}
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4 bg-light">
                    <div class="bg-white p-3 rounded-3 border shadow-sm">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Màu sắc <span class="text-danger">*</span></label>
                                <select name="mauSacID" class="form-select" required>
                                    <option value="">-- Chọn màu --</option>
                                    <c:forEach var="c" items="${colors}">
                                        <option value="${c.mauSacID}">${c.tenMau}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Kích cỡ <span class="text-danger">*</span></label>
                                <select name="kichCoID" class="form-select" required>
                                    <option value="">-- Chọn size --</option>
                                    <c:forEach var="s" items="${sizes}">
                                        <option value="${s.kichCoID}">Size ${s.tenKichCo}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Đế giày <span class="text-danger">*</span></label>
                                <select name="deGiayID" class="form-select" required>
                                    <option value="">-- Chọn đế --</option>
                                    <c:forEach var="sol" items="${soles}">
                                        <option value="${sol.deGiayID}">${sol.tenDeGiay}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Giá nhập (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" step="1000" min="0" name="giaNhap" class="form-control" placeholder="VD: 1500000" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Giá bán (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" step="1000" min="0" name="giaBan" class="form-control" placeholder="VD: 2400000" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Số lượng tồn kho <span class="text-danger">*</span></label>
                                <input type="number" min="0" name="soLuongTon" class="form-control" placeholder="VD: 20" value="10" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Trạng thái kinh doanh</label>
                                <select name="trangThai" class="form-select">
                                    <option value="1">Đang kinh doanh</option>
                                    <option value="0">Ngừng kinh doanh</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i>Hủy
                    </button>
                    <button type="submit" class="btn btn-primary fw-bold px-4">
                        <i class="bi bi-save me-1"></i>Lưu biến thể
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ========================================================= -->
<!-- MODAL SỬA BIẾN THỂ                                       -->
<!-- ========================================================= -->
<div class="modal fade" id="editDetailModal" tabindex="-1" aria-labelledby="editDetailModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content border-0 shadow-lg">
            <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                <input type="hidden" name="action" value="edit-detail">
                <input type="hidden" name="sanPhamID" value="${product.sanPhamID}">
                <input type="hidden" name="spctID" id="editSpctId">

                <div class="modal-header bg-primary text-white py-3">
                    <h5 class="modal-title fw-bold" id="editDetailModalLabel">
                        <i class="bi bi-pencil-square me-2"></i>Cập nhật biến thể
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4 bg-light">
                    <div class="bg-white p-3 rounded-3 border shadow-sm">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Màu sắc <span class="text-danger">*</span></label>
                                <select name="mauSacID" id="editMauSac" class="form-select" required>
                                    <c:forEach var="c" items="${colors}">
                                        <option value="${c.mauSacID}">${c.tenMau}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Kích cỡ <span class="text-danger">*</span></label>
                                <select name="kichCoID" id="editKichCo" class="form-select" required>
                                    <c:forEach var="s" items="${sizes}">
                                        <option value="${s.kichCoID}">Size ${s.tenKichCo}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold small">Đế giày <span class="text-danger">*</span></label>
                                <select name="deGiayID" id="editDeGiay" class="form-select" required>
                                    <c:forEach var="sol" items="${soles}">
                                        <option value="${sol.deGiayID}">${sol.tenDeGiay}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Giá nhập (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" step="1000" min="0" name="giaNhap" id="editGiaNhap" class="form-control" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Giá bán (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" step="1000" min="0" name="giaBan" id="editGiaBan" class="form-control" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Số lượng tồn kho <span class="text-danger">*</span></label>
                                <input type="number" min="0" name="soLuongTon" id="editSoLuongTon" class="form-control" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small">Trạng thái kinh doanh</label>
                                <select name="trangThai" id="editTrangThai" class="form-select">
                                    <option value="1">Đang kinh doanh</option>
                                    <option value="0">Ngừng kinh doanh</option>
                                </select>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i>Hủy
                    </button>
                    <button type="submit" class="btn btn-primary fw-bold px-4">
                        <i class="bi bi-save me-1"></i>Lưu thay đổi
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

    // 2. Kích hoạt DataTables 5 biến thể / trang
    $(document).ready(function() {
        const table = $('#variantsTable').DataTable({
            pageLength: 5,
            lengthMenu: [5, 10, 20],
            language: {
                lengthMenu: "Hiển thị _MENU_ biến thể / trang",
                zeroRecords: "Không tìm thấy biến thể nào phù hợp",
                info: "Hiển thị trang _PAGE_ / _PAGES_ (tổng _TOTAL_ biến thể)",
                infoEmpty: "Không có biến thể",
                infoFiltered: "(lọc từ _MAX_ biến thể)",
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
                { orderable: false, targets: [9] },
                { targets: [0, 7, 8, 9], className: "text-center" }
            ]
        });

        // 3. Tích hợp Bộ lọc tìm kiếm chi tiết vào DataTables
        $.fn.dataTable.ext.search.push(function(settings, data, dataIndex) {
            if (settings.nTable.id !== 'variantsTable') return true;

            const colorFilter = $('#filterColor').val().trim().toLowerCase();
            const sizeFilter = $('#filterSize').val().trim().toLowerCase();
            const soleFilter = $('#filterSole').val().trim().toLowerCase();
            const statusFilter = $('#filterStatus').val().trim().toLowerCase();

            const rowColor = (data[2] || '').toLowerCase();   // Màu sắc
            const rowSize = (data[3] || '').toLowerCase();    // Kích cỡ
            const rowSole = (data[4] || '').toLowerCase();    // Đế giày
            const rowStatus = (data[8] || '').toLowerCase();  // Trạng thái

            if (colorFilter && !rowColor.includes(colorFilter)) return false;
            if (sizeFilter && !rowSize.includes(sizeFilter)) return false;
            if (soleFilter && !rowSole.includes(soleFilter)) return false;
            if (statusFilter && !rowStatus.includes(statusFilter)) return false;

            return true;
        });

        $('#filterColor, #filterSize, #filterSole, #filterStatus').on('change', function() {
            table.draw();
        });

        $('#filterKeyword').on('keyup input', function() {
            table.search(this.value).draw();
        });

        $('#btnResetFilter').on('click', function() {
            $('#filterKeyword').val('');
            $('#filterColor').val('');
            $('#filterSize').val('');
            $('#filterSole').val('');
            $('#filterStatus').val('');
            table.search('').draw();
        });
    });

    // 4. Đổ dữ liệu vào Modal Sửa biến thể
    document.querySelectorAll('.btn-edit-detail').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('editSpctId').value = this.dataset.id;
            document.getElementById('editMauSac').value = this.dataset.mausac;
            document.getElementById('editKichCo').value = this.dataset.kichco;
            document.getElementById('editDeGiay').value = this.dataset.degiay;
            document.getElementById('editGiaNhap').value = this.dataset.gianhap;
            document.getElementById('editGiaBan').value = this.dataset.giaban;
            document.getElementById('editSoLuongTon').value = this.dataset.soluong;
            document.getElementById('editTrangThai').value = this.dataset.trangthai;

            new bootstrap.Modal(document.getElementById('editDetailModal')).show();
        });
    });

    // 5. Tạo & hiển thị Mã QR cho biến thể
    const qrModalEl = document.getElementById('qrCodeModal');
    let qrModalInstance = null;
    function getQrModal() {
        if (!qrModalInstance) {
            qrModalInstance = new bootstrap.Modal(qrModalEl);
        }
        return qrModalInstance;
    }

    document.querySelectorAll('.btn-qr-code').forEach(btn => {
        btn.addEventListener('click', function() {
            const spctId = this.dataset.id;
            const sku = this.dataset.sku;
            const productName = this.dataset.productName;
            const productCode = this.dataset.productCode;
            const color = this.dataset.color;
            const size = this.dataset.size;
            const sole = this.dataset.sole;
            const price = this.dataset.price;

            document.getElementById('qrProductName').textContent = productName;
            document.getElementById('qrProductCode').textContent = productCode;
            document.getElementById('qrVariantSku').textContent = sku;
            document.getElementById('qrVariantColor').textContent = color;
            document.getElementById('qrVariantSize').textContent = size;
            document.getElementById('qrVariantSole').textContent = sole;
            document.getElementById('qrVariantPrice').textContent = price;

            // Dữ liệu mã QR mã hóa chuẩn để máy quét POS nhận diện ngay
            const qrPayload = 'SPCT_' + spctId + '_' + sku;
            const qrUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=' + encodeURIComponent(qrPayload);
            document.getElementById('qrCodeImg').src = qrUrl;

            getQrModal().show();
        });
    });

    // 6. Tải ảnh mã QR về máy
    function downloadVariantQr() {
        const img = document.getElementById('qrCodeImg');
        const sku = document.getElementById('qrVariantSku').textContent || 'SPCT';
        fetch(img.src)
            .then(res => res.blob())
            .then(blob => {
                const url = window.URL.createObjectURL(blob);
                const a = document.createElement('a');
                a.style.display = 'none';
                a.href = url;
                a.download = 'QR_' + sku + '.png';
                document.body.appendChild(a);
                a.click();
                window.URL.revokeObjectURL(url);
                document.body.removeChild(a);
            })
            .catch(() => {
                window.open(img.src, '_blank');
            });
    }

    // 7. In tem nhãn dán hộp giày / sản phẩm
    function printVariantQrSticker() {
        const printContent = document.getElementById('printableQrSticker').outerHTML;
        const printWindow = window.open('', '_blank', 'width=450,height=600');
        printWindow.document.write('<html><head><title>In tem dán giày - ' + document.getElementById('qrVariantSku').textContent + '</title>');
        printWindow.document.write('<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">');
        printWindow.document.write('<style>@media print { body { margin: 0; padding: 10px; } #printableQrSticker { border: 1px dashed #333 !important; box-shadow: none !important; width: 100% !important; max-width: 100% !important; } } </style>');
        printWindow.document.write('</head><body class="p-3 text-center">');
        printWindow.document.write(printContent);
        printWindow.document.write('</body></html>');
        printWindow.document.close();
        printWindow.focus();
        setTimeout(() => {
            printWindow.print();
            printWindow.close();
        }, 400);
    }
</script>
</body>
</html>
