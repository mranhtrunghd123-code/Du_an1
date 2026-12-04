<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quản lý Kích cỡ | Shoe Shop</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- Admin CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6" rel="stylesheet">
</head>
<body class="bg-light">



<div class="d-flex">
    <!-- SIDEBAR -->
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <!-- MAIN CONTENT -->
    <div class="flex-grow-1 min-vh-100">
        <!-- HEADER -->
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">
            <!-- BREADCRUMB -->
            <nav aria-label="breadcrumb" class="mb-3">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/dashboard" class="text-decoration-none"><i class="bi bi-house-door me-1"></i>Tổng quan</a></li>
                    <li class="breadcrumb-item text-muted">Thuộc tính sản phẩm</li>
                    <li class="breadcrumb-item active fw-bold" aria-current="page">Kích cỡ (Size)</li>
                </ol>
            </nav>

            <!-- NAV TABS CHUYỂN NHANH GIỮA 6 THUỘC TÍNH SẢN PHẨM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-2">
                    <ul class="nav nav-pills nav-fill gap-1">
                        <li class="nav-item">
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/brands">
                                <i class="bi bi-award me-1"></i> Thương hiệu
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/materials">
                                <i class="bi bi-layers me-1"></i> Chất liệu
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/colors">
                                <i class="bi bi-palette me-1"></i> Màu sắc
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 active fw-bold shadow-sm" href="${pageContext.request.contextPath}/admin/sizes">
                                <i class="bi bi-rulers me-1"></i> Kích cỡ
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/soles">
                                <i class="bi bi-shield-shaded me-1"></i> Đế giày
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/usage-purposes">
                                <i class="bi bi-compass me-1"></i> Mục đích SD
                            </a>
                        </li>
                    </ul>
                </div>
            </div>

            <!-- TIÊU ĐỀ & NÚT THÊM MỚI -->
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
                <div>
                    <h3 class="fw-bold mb-1 text-dark d-flex align-items-center">
                        <i class="bi bi-rulers text-info me-2"></i> Quản lý Kích cỡ (Size)
                    </h3>
                    <p class="text-secondary mb-0 small">Theo dõi và cập nhật danh sách các kích cỡ giày trong cửa hàng (38, 39, 40, 41, 42, 43...)</p>
                </div>
                <button type="button" class="btn btn-primary fw-bold shadow-sm px-3 py-2 d-flex align-items-center gap-2" onclick="openAddSizeModal()">
                    <i class="bi bi-plus-circle-fill fs-6"></i>
                    <span>Thêm kích cỡ mới</span>
                </button>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-3">
                    <form action="${pageContext.request.contextPath}/admin/sizes" method="get" class="row g-2 align-items-center">
                        <div class="col-md-9 col-lg-10">
                            <div class="input-group">
                                <span class="input-group-text bg-white border-end-0 text-muted">
                                    <i class="bi bi-search"></i>
                                </span>
                                <input type="text" name="keyword" class="form-control border-start-0" 
                                       placeholder="Tìm kiếm theo mã hoặc số kích cỡ..." 
                                       value="<c:out value='${keyword}'/>">
                            </div>
                        </div>
                        <div class="col-md-3 col-lg-2 d-flex gap-2">
                            <button type="submit" class="btn btn-dark w-100 fw-semibold">
                                <i class="bi bi-search me-1"></i> Tìm
                            </button>
                            <c:if test="${not empty keyword}">
                                <a href="${pageContext.request.contextPath}/admin/sizes" class="btn btn-outline-secondary" title="Xóa tìm kiếm">
                                    <i class="bi bi-arrow-counterclockwise"></i>
                                </a>
                            </c:if>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH KÍCH CỠ -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h6 class="fw-bold mb-0 text-dark">
                        <i class="bi bi-list-task me-1 text-primary"></i> Danh sách kích cỡ
                        <span class="badge bg-secondary-subtle text-secondary ms-1">${totalRecords} bản ghi</span>
                    </h6>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light text-uppercase small text-muted">
                            <tr>
                                <th class="text-center" style="width: 70px;">STT</th>
                                <th style="width: 180px;">Mã kích cỡ</th>
                                <th>Kích cỡ (Size)</th>
                                <th class="text-center" style="width: 180px;">Trạng thái</th>
                                <th class="text-center" style="width: 150px;">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="record" items="${records}" varStatus="loop">
                                <tr>
                                    <td class="text-center text-muted fw-semibold">${(page - 1) * pageSize + loop.count}</td>
                                    <td>
                                        <span class="badge bg-light text-primary border font-monospace px-2 py-1 fs-6">
                                            <c:out value="${record.code}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge bg-info-subtle text-info border border-info-subtle px-3 py-1 fs-6 fw-bold">
                                            Size <c:out value="${record.name}"/>
                                        </span>
                                    </td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${record.active}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1">
                                                    <i class="bi bi-check-circle-fill me-1"></i>Đang sử dụng
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-1">
                                                    <i class="bi bi-x-circle-fill me-1"></i>Ngừng sử dụng
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex justify-content-center gap-2">
                                            <button type="button" class="btn btn-sm btn-outline-primary"
                                                    onclick="openEditSizeModal('${record.id}', '${fn:escapeXml(record.code)}', '${fn:escapeXml(record.name)}', ${record.active})"
                                                    title="Chỉnh sửa kích cỡ">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>
                                            
                                                <form method="post" action="${pageContext.request.contextPath}/admin/sizes" class="d-inline m-0">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<c:out value='${record.id}'/>">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <input type="hidden" name="page" value="<c:out value='${page}'/>">
                                                    <button class="btn btn-sm ${record.active ? 'btn-outline-danger' : 'btn-outline-success'}" type="submit" 
                                                            title="${record.active ? 'Ngừng sử dụng' : 'Kích hoạt lại'}" 
                                                            onclick="return confirm('Bạn có chắc muốn ${record.active ? 'ngừng sử dụng' : 'kích hoạt lại'} kích cỡ ${record.name}?');">
                                                        <i class="bi ${record.active ? 'bi-toggle-on' : 'bi-toggle-off'}"></i>
                                                    </button>
                                                </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty records and empty error}">
                                <tr>
                                    <td colspan="5" class="text-center py-5 text-muted">
                                        <i class="bi bi-inbox fs-1 d-block mb-2 text-secondary"></i>
                                        <p class="mb-2">Không tìm thấy kích cỡ nào phù hợp.</p>
                                        <button type="button" class="btn btn-primary btn-sm" onclick="openAddSizeModal()">
                                            <i class="bi bi-plus-circle me-1"></i> Thêm mới ngay
                                        </button>
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- PHÂN TRANG & THỐNG KÊ FOOTER -->
                <div class="card-footer bg-white py-3 border-0 d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <div class="text-muted small">
                        <c:choose>
                            <c:when test="${totalRecords gt 0}">
                                Hiển thị <strong>${(page - 1) * pageSize + 1}</strong> - 
                                <strong>${page * pageSize gt totalRecords ? totalRecords : page * pageSize}</strong> 
                                trong tổng số <strong>${totalRecords}</strong> bản ghi (Trang <strong>${page}</strong> / ${totalPages})
                            </c:when>
                            <c:otherwise>
                                Tổng số <strong>0</strong> bản ghi
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:url var="pageBase" value="/admin/sizes">
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    </c:url>

                    <nav aria-label="Phân trang kích cỡ">
                        <ul class="pagination pagination-sm mb-0">
                            <!-- Nút Về trang đầu -->
                            <li class="page-item ${page le 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageBase}${not empty keyword ? '&amp;' : '?'}page=1" title="Trang đầu">
                                    <i class="bi bi-chevron-double-left"></i>
                                </a>
                            </li>

                            <!-- Nút Trước -->
                            <li class="page-item ${page le 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageBase}${not empty keyword ? '&amp;' : '?'}page=${page - 1}" title="Trang trước">
                                    <i class="bi bi-chevron-left"></i> Trước
                                </a>
                            </li>

                            <!-- Danh sách các trang -->
                            <c:forEach var="pageNumber" begin="1" end="${totalPages}">
                                <li class="page-item ${pageNumber eq page ? 'active' : ''}">
                                    <a class="page-link" href="${pageBase}${not empty keyword ? '&amp;' : '?'}page=${pageNumber}"><c:out value="${pageNumber}"/></a>
                                </li>
                            </c:forEach>

                            <!-- Nút Sau -->
                            <li class="page-item ${page ge totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageBase}${not empty keyword ? '&amp;' : '?'}page=${page + 1}" title="Trang sau">
                                    Sau <i class="bi bi-chevron-right"></i>
                                </a>
                            </li>

                            <!-- Nút Đến trang cuối -->
                            <li class="page-item ${page ge totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageBase}${not empty keyword ? '&amp;' : '?'}page=${totalPages}" title="Trang cuối">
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

<!-- ============================================================== -->
<!-- MODAL THÊM / SỬA KÍCH CỠ Ở GIỮA MÀN HÌNH                       -->
<!-- ============================================================== -->
<div class="modal fade" id="sizeModal" tabindex="-1" data-bs-backdrop="static" aria-labelledby="sizeModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-info text-dark py-3">
                <h5 class="modal-title fw-bold" id="sizeModalLabel">
                    <i class="bi bi-rulers me-2"></i> Thêm kích cỡ mới
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/admin/sizes" id="sizeForm">
                <input type="hidden" name="action" value="save">
                <input type="hidden" name="id" id="sizeModalId" value="">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <input type="hidden" name="page" value="<c:out value='${page}'/>">

                <div class="modal-body p-4 bg-light">
                    <div class="bg-white p-3 rounded-3 border shadow-sm">
                        <div class="mb-3" id="sizeModalCodeGroup">
                            <label for="sizeModalCode" class="form-label fw-semibold small">Mã kích cỡ <span class="text-danger">*</span></label>
                            <input id="sizeModalCode" name="code" class="form-control" maxlength="20" placeholder="VD: SZ38, SZ39, SZ40, SZ41..." style="text-transform: uppercase;">
                            <div class="form-text small">Mã tối đa 20 ký tự và duy nhất trong hệ thống.</div>
                        </div>
                        <div class="mb-3">
                            <label for="sizeModalName" class="form-label fw-semibold small">Kích cỡ (Size giày) <span class="text-danger">*</span></label>
                            <input id="sizeModalName" name="name" class="form-control" maxlength="20" required placeholder="VD: 38, 39, 40, 41, 42, 43...">
                        </div>
                        <div class="mb-2">
                            <label for="sizeModalActive" class="form-label fw-semibold small">Trạng thái hoạt động <span class="text-danger">*</span></label>
                            <select id="sizeModalActive" name="active" class="form-select" required>
                                <option value="true">Đang sử dụng</option>
                                <option value="false">Ngừng sử dụng</option>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i> Hủy
                    </button>
                    <button type="submit" class="btn btn-info fw-bold px-4 text-dark" id="sizeModalSubmitBtn">
                        <i class="bi bi-save me-1"></i> Lưu kích cỡ
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Bootstrap 5 Bundle JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>


    let sizeModalInstance = null;
    function getSizeModal() {
        if (!sizeModalInstance) {
            sizeModalInstance = new bootstrap.Modal(document.getElementById('sizeModal'));
        }
        return sizeModalInstance;
    }

    function openAddSizeModal() {
        document.getElementById('sizeModalId').value = '';
        document.getElementById('sizeModalLabel').innerHTML = '<i class="bi bi-rulers me-2"></i> Thêm kích cỡ mới';
        document.getElementById('sizeModalSubmitBtn').innerHTML = '<i class="bi bi-plus-circle me-1"></i> Tạo kích cỡ';
        document.getElementById('sizeModalCode').value = '';
        document.getElementById('sizeModalCodeGroup').style.display = 'none';
        document.getElementById('sizeModalCode').readOnly = false;
        document.getElementById('sizeModalName').value = '';
        document.getElementById('sizeModalActive').value = 'true';
        getSizeModal().show();
    }

    function openEditSizeModal(id, code, name, active) {
        document.getElementById('sizeModalId').value = id;
        document.getElementById('sizeModalLabel').innerHTML = '<i class="bi bi-pencil-square me-2"></i> Cập nhật kích cỡ: ' + code;
        document.getElementById('sizeModalSubmitBtn').innerHTML = '<i class="bi bi-save me-1"></i> Lưu thay đổi';
        document.getElementById('sizeModalCode').value = code;
        document.getElementById('sizeModalCodeGroup').style.display = 'block';
        document.getElementById('sizeModalCode').readOnly = true;
        document.getElementById('sizeModalName').value = name;
        document.getElementById('sizeModalActive').value = (active === true || active === 'true') ? 'true' : 'false';
        getSizeModal().show();
    }
</script>
</body>
</html>
