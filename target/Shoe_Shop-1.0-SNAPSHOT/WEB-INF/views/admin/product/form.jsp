<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${isEdit ? 'Cập nhật' : 'Thêm mới'} sản phẩm | Shoe Shop</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- CSS riêng -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5">
</head>
<body class="bg-light">

<!-- TOAST NOTIFICATIONS (Bootstrap 5.2) -->
<div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 999999;">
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
            <!-- TIÊU ĐỀ & BREADCRUMB -->
            <div class="mb-4">
                <h3 class="fw-bold mb-1">${isEdit ? 'Cập nhật sản phẩm' : 'Thêm sản phẩm mới'}</h3>
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb mb-0">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/dashboard" class="text-decoration-none">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/products" class="text-decoration-none">Sản phẩm</a></li>
                        <li class="breadcrumb-item active" aria-current="page">${isEdit ? 'Chỉnh sửa' : 'Thêm mới'}</li>
                    </ol>
                </nav>
            </div>

            <!-- CARD FORM -->
            <div class="card border-0 shadow-sm" style="max-width: 900px;">
                <div class="card-header bg-white py-3">
                    <h6 class="fw-bold mb-0 text-primary">
                        <i class="bi bi-pencil-square me-2"></i>Thông tin chi tiết sản phẩm
                    </h6>
                </div>
                <div class="card-body p-4">
                    <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="action" value="${isEdit ? 'edit' : 'add'}">
                        <c:if test="${isEdit}">
                            <input type="hidden" name="sanPhamID" value="${product.sanPhamID}">
                        </c:if>

                        <div class="row g-3">
                            <!-- Mã sản phẩm -->
                            <c:choose>
                                <c:when test="${isEdit}">
                                    <div class="col-md-4">
                                        <label for="maSP" class="form-label fw-semibold">Mã sản phẩm</label>
                                        <input type="text" class="form-control bg-light" id="maSP" name="maSP" 
                                               value="${product.maSP}" readonly style="text-transform: uppercase;">
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <input type="hidden" name="maSP" value="${nextMaSP}">
                                </c:otherwise>
                            </c:choose>

                            <!-- Tên sản phẩm -->
                            <div class="${isEdit ? 'col-md-8' : 'col-12'}">
                                <label for="tenSP" class="form-label fw-semibold">Tên sản phẩm <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="tenSP" name="tenSP" 
                                       placeholder="VD: Nike Air Zoom Pegasus 41" value="${product.tenSP}" required>
                            </div>

                            <!-- Thương hiệu -->
                            <div class="col-md-4">
                                <label for="thuongHieuID" class="form-label fw-semibold">Thương hiệu <span class="text-danger">*</span></label>
                                <select class="form-select" id="thuongHieuID" name="thuongHieuID" required>
                                    <option value="">-- Chọn thương hiệu --</option>
                                    <c:forEach var="b" items="${brands}">
                                        <option value="${b.thuongHieuID}" ${product.thuongHieu.thuongHieuID == b.thuongHieuID ? 'selected' : ''}>
                                            ${b.tenThuongHieu}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <!-- Chất liệu -->
                            <div class="col-md-4">
                                <label for="chatLieuID" class="form-label fw-semibold">Chất liệu <span class="text-danger">*</span></label>
                                <select class="form-select" id="chatLieuID" name="chatLieuID" required>
                                    <option value="">-- Chọn chất liệu --</option>
                                    <c:forEach var="m" items="${materials}">
                                        <option value="${m.chatLieuID}" ${product.chatLieu.chatLieuID == m.chatLieuID ? 'selected' : ''}>
                                            ${m.tenChatLieu}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <!-- Mục đích sử dụng -->
                            <div class="col-md-4">
                                <label for="mucDichID" class="form-label fw-semibold">Mục đích sử dụng <span class="text-danger">*</span></label>
                                <select class="form-select" id="mucDichID" name="mucDichID" required>
                                    <option value="">-- Chọn mục đích --</option>
                                    <c:forEach var="u" items="${purposes}">
                                        <option value="${u.mucDichID}" ${product.mucDich.mucDichID == u.mucDichID ? 'selected' : ''}>
                                            ${u.tenMucDich}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>

                            <!-- Trạng thái -->
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Trạng thái kinh doanh</label>
                                <div class="d-flex gap-4 mt-2">
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="trangThai" id="tt1" value="1" 
                                               ${empty product || product.trangThai ? 'checked' : ''}>
                                        <label class="form-check-label text-success fw-semibold" for="tt1">
                                            Đang kinh doanh
                                        </label>
                                    </div>
                                    <div class="form-check">
                                        <input class="form-check-input" type="radio" name="trangThai" id="tt0" value="0" 
                                               ${not empty product && !product.trangThai ? 'checked' : ''}>
                                        <label class="form-check-label text-danger fw-semibold" for="tt0">
                                            Ngừng kinh doanh
                                        </label>
                                    </div>
                                </div>
                            </div>

                            <!-- Upload ảnh sản phẩm -->
                            <div class="col-md-8">
                                <label for="imageFile" class="form-label fw-semibold">Ảnh sản phẩm</label>
                                <input type="file" class="form-control" id="imageFile" name="imageFile" accept="image/*">
                                <div class="form-text">Hỗ trợ các định dạng .jpg, .jpeg, .png, .webp.</div>
                            </div>

                            <!-- Mô tả -->
                            <div class="col-12">
                                <label for="moTa" class="form-label fw-semibold">Mô tả sản phẩm</label>
                                <textarea class="form-control" id="moTa" name="moTa" rows="3" 
                                          placeholder="Nhập thông tin mô tả chi tiết sản phẩm...">${product.moTa}</textarea>
                            </div>
                        </div>

                        <hr class="my-4">

                        <div class="d-flex justify-content-end gap-2">
                            <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline-secondary px-4">
                                <i class="bi bi-x-circle me-1"></i> Hủy
                            </a>
                            <button type="submit" class="btn btn-primary px-4 shadow-sm">
                                <i class="bi bi-check2-circle me-1"></i> ${isEdit ? 'Lưu thay đổi' : 'Tạo sản phẩm'}
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.querySelectorAll('.toast').forEach(toastEl => {
        const toast = new bootstrap.Toast(toastEl, { delay: 2000, autohide: true });
        toast.show();
    });
</script>
</body>
</html>
