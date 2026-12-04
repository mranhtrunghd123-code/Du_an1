<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quản lý Đế giày | Shoe Shop</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- Admin CSS -->
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5" rel="stylesheet">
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
                    <li class="breadcrumb-item active fw-bold" aria-current="page">Đế giày</li>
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
                            <a class="nav-link py-2 text-secondary" href="${pageContext.request.contextPath}/admin/sizes">
                                <i class="bi bi-rulers me-1"></i> Kích cỡ
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link py-2 active fw-bold shadow-sm" href="${pageContext.request.contextPath}/admin/soles">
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
                        <i class="bi bi-shield-shaded text-danger me-2"></i> Quản lý Đế giày
                    </h3>
                    <p class="text-secondary mb-0 small">Theo dõi và cập nhật danh sách các loại đế giày trong cửa hàng (Đế cao su, Đế Boost, Đế Phylon, Đế Air...)</p>
                </div>
                <button type="button" class="btn btn-primary fw-bold shadow-sm px-3 py-2 d-flex align-items-center gap-2" onclick="openAddSoleModal()">
                    <i class="bi bi-plus-circle-fill fs-6"></i>
                    <span>Thêm đế giày mới</span>
                </button>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-3">
                    <form action="${pageContext.request.contextPath}/admin/soles" method="get" class="row g-2 align-items-center">
                        <div class="col-md-9 col-lg-10">
                            <div class="input-group">
                                <span class="input-group-text bg-white border-end-0 text-muted">
                                    <i class="bi bi-search"></i>
                                </span>
                                <input type="text" name="keyword" class="form-control border-start-0" 
                                       placeholder="Tìm kiếm theo mã hoặc tên loại đế giày..." 
                                       value="<c:out value='${keyword}'/>">
                            </div>
                        </div>
                        <div class="col-md-3 col-lg-2 d-flex gap-2">
                            <button type="submit" class="btn btn-dark w-100 fw-semibold">
                                <i class="bi bi-search me-1"></i> Tìm
                            </button>
                            <c:if test="${not empty keyword}">
                                <a href="${pageContext.request.contextPath}/admin/soles" class="btn btn-outline-secondary" title="Xóa tìm kiếm">
                                    <i class="bi bi-arrow-counterclockwise"></i>
                                </a>
                            </c:if>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH ĐẾ GIÀY -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 border-0 d-flex justify-content-between align-items-center">
                    <h6 class="fw-bold mb-0 text-dark">
                        <i class="bi bi-list-task me-1 text-primary"></i> Danh sách đế giày
                        <span class="badge bg-secondary-subtle text-secondary ms-1">${totalRecords} bản ghi</span>
                    </h6>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light text-uppercase small text-muted">
                            <tr>
                                <th class="text-center" style="width: 70px;">STT</th>
                                <th style="width: 180px;">Mã đế giày</th>
                                <th>Tên loại đế giày</th>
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
                                        <strong class="text-dark fs-6"><c:out value="${record.name}"/></strong>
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
                                                    onclick="openEditSoleModal('${record.id}', '${fn:escapeXml(record.code)}', '${fn:escapeXml(record.name)}', ${record.active})"
                                                    title="Chỉnh sửa đế giày">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>
                                            
                                                <form method="post" action="${pageContext.request.contextPath}/admin/soles" class="d-inline m-0">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<c:out value='${record.id}'/>">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <input type="hidden" name="page" value="<c:out value='${page}'/>">
                                                    <button class="btn btn-sm ${record.active ? 'btn-outline-danger' : 'btn-outline-success'}" type="submit" 
                                                            title="${record.active ? 'Ngừng sử dụng' : 'Kích hoạt lại'}" 
                                                            onclick="return confirm('Bạn có chắc muốn ${record.active ? 'ngừng sử dụng' : 'kích hoạt lại'} loại đế giày ${record.name}?');">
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
                                        <p class="mb-2">Không tìm thấy loại đế giày nào phù hợp.</p>
                                        <button type="button" class="btn btn-primary btn-sm" onclick="openAddSoleModal()">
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

                    <c:url var="pageBase" value="/admin/soles">
                        <c:if test="${not empty keyword}"><c:param name="keyword" value="${keyword}"/></c:if>
                    </c:url>

                    <nav aria-label="Phân trang đế giày">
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
<!-- MODAL THÊM / SỬA ĐẾ GIÀY Ở GIỮA MÀN HÌNH                       -->
<!-- ============================================================== -->
<div class="modal fade" id="soleModal" tabindex="-1" data-bs-backdrop="static" aria-labelledby="soleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-danger text-white py-3">
                <h5 class="modal-title fw-bold" id="soleModalLabel">
                    <i class="bi bi-shield-shaded me-2"></i> Thêm đế giày mới
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/admin/soles" id="soleForm">
                <input type="hidden" name="action" value="save">
                <input type="hidden" name="id" id="soleModalId" value="">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <input type="hidden" name="page" value="<c:out value='${page}'/>">

                <div class="modal-body p-4 bg-light">
                    <div class="bg-white p-3 rounded-3 border shadow-sm">
                        <div class="mb-3" id="soleModalCodeGroup">
                            <label for="soleModalCode" class="form-label fw-semibold small">Mã đế giày <span class="text-danger">*</span></label>
                            <input id="soleModalCode" name="code" class="form-control" maxlength="20" placeholder="VD: DE-CAOSU, DE-BOOST, DE-PHYLON..." style="text-transform: uppercase;">
                            <div class="form-text small">Mã tối đa 20 ký tự và duy nhất trong hệ thống.</div>
                        </div>
                        <div class="mb-3">
                            <label for="soleModalName" class="form-label fw-semibold small">Tên loại đế giày <span class="text-danger">*</span></label>
                            <input id="soleModalName" name="name" class="form-control" maxlength="100" required placeholder="VD: Đế cao su đúc nguyên khối, Đế hạt Boost, Đế Air...">
                        </div>
                        <div class="mb-2">
                            <label for="soleModalActive" class="form-label fw-semibold small">Trạng thái hoạt động <span class="text-danger">*</span></label>
                            <select id="soleModalActive" name="active" class="form-select" required>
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
                    <button type="submit" class="btn btn-danger fw-bold px-4" id="soleModalSubmitBtn">
                        <i class="bi bi-save me-1"></i> Lưu đế giày
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Bootstrap 5 Bundle JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>


    let soleModalInstance = null;
    function getSoleModal() {
        if (!soleModalInstance) {
            soleModalInstance = new bootstrap.Modal(document.getElementById('soleModal'));
        }
        return soleModalInstance;
    }

    function openAddSoleModal() {
        document.getElementById('soleModalId').value = '';
        document.getElementById('soleModalLabel').innerHTML = '<i class="bi bi-shield-shaded me-2"></i> Thêm đế giày mới';
        document.getElementById('soleModalSubmitBtn').innerHTML = '<i class="bi bi-plus-circle me-1"></i> Tạo đế giày';
        document.getElementById('soleModalCode').value = '';
        document.getElementById('soleModalCodeGroup').style.display = 'none';
        document.getElementById('soleModalCode').readOnly = false;
        document.getElementById('soleModalName').value = '';
        document.getElementById('soleModalActive').value = 'true';
        getSoleModal().show();
    }

    function openEditSoleModal(id, code, name, active) {
        document.getElementById('soleModalId').value = id;
        document.getElementById('soleModalLabel').innerHTML = '<i class="bi bi-pencil-square me-2"></i> Cập nhật đế giày: ' + code;
        document.getElementById('soleModalSubmitBtn').innerHTML = '<i class="bi bi-save me-1"></i> Lưu thay đổi';
        document.getElementById('soleModalCode').value = code;
        document.getElementById('soleModalCodeGroup').style.display = 'block';
        document.getElementById('soleModalCode').readOnly = true;
        document.getElementById('soleModalName').value = name;
        document.getElementById('soleModalActive').value = (active === true || active === 'true') ? 'true' : 'false';
        getSoleModal().show();
    }
</script>
</body>
</html>
