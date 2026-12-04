<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử kho | Shoe Shop</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- CSS riêng -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5">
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
                    <h3 class="fw-bold mb-1">Lịch sử giao dịch kho</h3>
                    <p class="text-secondary mb-0">Theo dõi toàn bộ biến động xuất, nhập, bán hàng và điều chỉnh tồn kho (Phụ trách: Đức Anh)</p>
                </div>
                <div>
                    <a href="${pageContext.request.contextPath}/admin/inventory" class="btn btn-primary">
                        <i class="bi bi-boxes me-1"></i> Quản lý tồn kho
                    </a>
                </div>
            </div>

            <!-- Bộ lọc & Tìm kiếm -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/admin/inventory-history" method="get" class="row g-3 align-items-center">
                        <input type="hidden" name="size" value="${pageSize}">
                        <div class="col-md-4">
                            <label class="form-label small fw-bold text-secondary">Loại giao dịch</label>
                            <select name="type" class="form-select" onchange="this.form.submit()">
                                <option value="all" ${selectedType == 'all' ? 'selected' : ''}>Tất cả giao dịch</option>
                                <option value="Nhập kho" ${selectedType == 'Nhập kho' ? 'selected' : ''}>Nhập kho</option>
                                <option value="Bán hàng" ${selectedType == 'Bán hàng' ? 'selected' : ''}>Bán hàng / Xuất kho</option>
                                <option value="Điều chỉnh" ${selectedType == 'Điều chỉnh' ? 'selected' : ''}>Điều chỉnh kiểm kê</option>
                            </select>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label small fw-bold text-secondary">Tìm kiếm sản phẩm</label>
                            <div class="input-group">
                                <input type="text" name="keyword" class="form-control" 
                                       placeholder="Tìm theo mã SP hoặc tên sản phẩm..." value="${keyword}">
                                <button class="btn btn-outline-secondary" type="submit">
                                    <i class="bi bi-search"></i> Tìm
                                </button>
                                <c:if test="${not empty keyword or (selectedType != 'all' and not empty selectedType)}">
                                    <a href="${pageContext.request.contextPath}/admin/inventory-history" class="btn btn-outline-danger" title="Xóa lọc">
                                        <i class="bi bi-x-lg"></i>
                                    </a>
                                </c:if>
                            </div>
                        </div>

                        <div class="col-md-2 text-md-end mt-md-4">
                            <span class="badge bg-light text-dark border p-2">
                                Tổng: <strong>${totalCount}</strong> giao dịch
                            </span>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG LỊCH SỬ KHO -->
            <div class="card border-0 shadow-sm">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="text-center" style="width: 60px;">STT</th>
                                    <th>Thời gian</th>
                                    <th>Sản phẩm / Phân loại</th>
                                    <th class="text-center">Loại giao dịch</th>
                                    <th class="text-center">Số lượng</th>
                                    <th class="text-center">Tồn trước</th>
                                    <th class="text-center">Tồn sau</th>
                                    <th>Ghi chú</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty historyList}">
                                        <tr>
                                            <td colspan="8" class="text-center py-5 text-secondary">
                                                <i class="bi bi-clock-history fs-1 d-block mb-2 text-muted"></i>
                                                Chưa có dữ liệu lịch sử kho phù hợp.
                                            </td>
                                        </tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach items="${historyList}" var="h" varStatus="loop">
                                            <tr>
                                                <td class="text-center">
                                                    <span class="badge bg-light text-dark border px-2 py-1 fw-bold">
                                                        ${(currentPage - 1) * pageSize + loop.index + 1}
                                                    </span>
                                                </td>
                                                <td class="small text-nowrap">
                                                    <i class="bi bi-calendar3 me-1 text-secondary"></i>
                                                    ${h.ngayTao}
                                                </td>
                                                <td>
                                                    <div class="fw-bold text-dark">${h.sanPhamChiTiet.sanPham.tenSP}</div>
                                                    <div class="small text-secondary">
                                                        <span class="badge bg-secondary-subtle text-secondary me-1">Mã: ${h.sanPhamChiTiet.sanPham.maSP}</span>
                                                        <span>Màu: <strong>${h.sanPhamChiTiet.mauSac.tenMau}</strong></span> | 
                                                        <span>Size: <strong>${h.sanPhamChiTiet.kichCo.tenKichCo}</strong></span>
                                                    </div>
                                                </td>
                                                <td class="text-center">
                                                    <c:choose>
                                                        <c:when test="${h.loaiGiaoDich == 'Nhập kho'}">
                                                            <span class="badge bg-success-subtle text-success border border-success-subtle px-2 py-1">
                                                                <i class="bi bi-box-arrow-in-down me-1"></i>Nhập kho
                                                            </span>
                                                        </c:when>
                                                        <c:when test="${h.loaiGiaoDich == 'Bán hàng' or h.loaiGiaoDich == 'Xuất kho'}">
                                                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle px-2 py-1">
                                                                <i class="bi bi-box-arrow-up me-1"></i>${h.loaiGiaoDich}
                                                            </span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-primary-subtle text-primary border border-primary-subtle px-2 py-1">
                                                                <i class="bi bi-sliders me-1"></i>${h.loaiGiaoDich}
                                                            </span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-center fw-bold">
                                                    <c:choose>
                                                        <c:when test="${h.loaiGiaoDich == 'Nhập kho'}">
                                                            <span class="text-success">+${h.soLuong}</span>
                                                        </c:when>
                                                        <c:when test="${h.loaiGiaoDich == 'Bán hàng' or h.loaiGiaoDich == 'Xuất kho'}">
                                                            <span class="text-danger">-${h.soLuong}</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="text-primary">${h.soLuong}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-center text-secondary">${h.tonTruoc}</td>
                                                <td class="text-center fw-bold text-dark">${h.tonSau}</td>
                                                <td class="small text-muted">${h.ghiChu}</td>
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
                            trên tổng số <strong>${totalCount}</strong> giao dịch
                        </div>
                        <div class="d-flex align-items-center gap-1">
                            <span class="small text-secondary">Xem:</span>
                            <select class="form-select form-select-sm" style="width: 75px;" onchange="location.href='${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=1&size=' + this.value">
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
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=1&size=${pageSize}" title="Trang đầu">
                                    <i class="bi bi-chevron-double-left"></i>
                                </a>
                            </li>
                            <!-- Trang trước -->
                            <li class="page-item ${currentPage <= 1 ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=${currentPage - 1}&size=${pageSize}" title="Trang trước">
                                    <i class="bi bi-chevron-left"></i>
                                </a>
                            </li>
                            <!-- Số trang -->
                            <c:forEach begin="1" end="${totalPages}" var="p">
                                <c:if test="${p >= currentPage - 2 and p <= currentPage + 2}">
                                    <li class="page-item ${currentPage == p ? 'active' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=${p}&size=${pageSize}">
                                            ${p}
                                        </a>
                                    </li>
                                </c:if>
                            </c:forEach>
                            <!-- Trang sau -->
                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=${currentPage + 1}&size=${pageSize}" title="Trang sau">
                                    <i class="bi bi-chevron-right"></i>
                                </a>
                            </li>
                            <!-- Trang cuối -->
                            <li class="page-item ${currentPage >= totalPages ? 'disabled' : ''}">
                                <a class="page-link" href="${pageContext.request.contextPath}/admin/inventory-history?type=${selectedType}&keyword=${keyword}&page=${totalPages}&size=${pageSize}" title="Trang cuối">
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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
