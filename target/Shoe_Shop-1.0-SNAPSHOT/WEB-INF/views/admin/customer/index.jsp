<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý khách hàng | Shoe Shop</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- Custom CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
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

            <!-- TIÊU ĐỀ & NÚT THÊM -->
            <div class="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h3 class="fw-bold mb-1">Quản lý Khách hàng</h3>
                    <p class="text-secondary mb-0">Xem danh sách, tìm kiếm, thêm, sửa và quản lý địa chỉ khách hàng</p>
                </div>
                <button type="button" class="btn btn-primary d-flex align-items-center gap-2" data-bs-toggle="modal" data-bs-target="#modalCreateCustomer">
                    <i class="bi bi-person-plus-fill"></i>
                    <span>Thêm khách hàng</span>
                </button>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/admin/customers" method="get" class="row g-3 align-items-center">
                        <div class="col-md-9 col-lg-10">
                            <div class="input-group">
                                <span class="input-group-text bg-white border-end-0">
                                    <i class="bi bi-search text-secondary"></i>
                                </span>
                                <input type="text" name="keyword" class="form-control border-start-0" 
                                       placeholder="Tìm kiếm theo mã, họ tên hoặc số điện thoại..." 
                                       value="${keyword}">
                            </div>
                        </div>
                        <div class="col-md-3 col-lg-2 d-flex gap-2">
                            <button type="submit" class="btn btn-dark w-100">Tìm kiếm</button>
                            <c:if test="${not empty keyword}">
                                <a href="${pageContext.request.contextPath}/admin/customers" class="btn btn-outline-secondary">
                                    <i class="bi bi-arrow-counterclockwise"></i>
                                </a>
                            </c:if>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH KHÁCH HÀNG -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 border-0">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0">Danh sách khách hàng (${customers.size()})</h5>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="text-center" style="width: 50px;">#</th>
                                <th>Mã KH</th>
                                <th>Họ và tên</th>
                                <th>Số điện thoại</th>
                                <th>Email</th>
                                <th>Địa chỉ mặc định</th>
                                <th>Trạng thái</th>
                                <th class="text-center" style="width: 220px;">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="c" items="${customers}" varStatus="loop">
                                <tr>
                                    <td class="text-center fw-semibold text-secondary">${(currentPage - 1) * pageSize + loop.index + 1}</td>
                                    <td>
                                        <span class="badge bg-light text-dark border font-monospace">${c.maKhachHang}</span>
                                    </td>
                                    <td class="fw-semibold">${c.hoTen}</td>
                                    <td>${not empty c.soDienThoai ? c.soDienThoai : '<span class="text-muted">Chưa có</span>'}</td>
                                    <td>${not empty c.email ? c.email : '<span class="text-muted">Chưa có</span>'}</td>
                                    <td>
                                        <c:set var="hasDefault" value="false" />
                                        <c:forEach var="addr" items="${c.danhSachDiaChi}">
                                            <c:if test="${addr.macDinh}">
                                                <c:set var="hasDefault" value="true" />
                                                <small class="text-dark">
                                                    <i class="bi bi-geo-alt-fill text-danger me-1"></i>
                                                    ${addr.diaChiChiTiet}${not empty addr.phuongXa ? ', '.concat(addr.phuongXa) : ''}${not empty addr.tinhThanhPho ? ', '.concat(addr.tinhThanhPho) : ''}
                                                </small>
                                            </c:if>
                                        </c:forEach>
                                        <c:if test="${!hasDefault}">
                                            <small class="text-muted fst-italic">Chưa thiết lập</small>
                                        </c:if>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${c.trangThai}">
                                                <span class="badge bg-success-subtle text-success border border-success-subtle">
                                                    <i class="bi bi-check-circle me-1"></i> Hoạt động
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle">
                                                    <i class="bi bi-slash-circle me-1"></i> Bị khóa
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center">
                                        <div class="btn-group btn-group-sm">
                                            <!-- Nút quản lý địa chỉ -->
                                            <button type="button" class="btn btn-outline-info" 
                                                    title="Quản lý địa chỉ"
                                                    onclick="openAddressModal(${c.khachHangID}, '${c.maKhachHang}', '${c.hoTen}')">
                                                <i class="bi bi-geo-alt"></i>
                                            </button>

                                            <!-- Nút sửa -->
                                            <button type="button" class="btn btn-outline-primary" 
                                                    title="Sửa thông tin"
                                                    onclick="openEditModal(${c.khachHangID}, '${c.maKhachHang}', '${c.hoTen}', '${c.soDienThoai}', '${c.email}', ${c.trangThai})">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>

                                            <!-- Nút khóa / mở -->
                                            <a href="${pageContext.request.contextPath}/admin/customers?action=toggle-status&id=${c.khachHangID}&page=${currentPage}${not empty keyword ? '&keyword='.concat(keyword) : ''}"
                                               class="btn ${c.trangThai ? 'btn-outline-danger' : 'btn-outline-success'}"
                                               title="${c.trangThai ? 'Khóa khách hàng' : 'Kích hoạt'}"
                                               onclick="return confirm('Bạn có chắc muốn ${c.trangThai ? 'khóa' : 'kích hoạt'} khách hàng này?');">
                                                <i class="bi ${c.trangThai ? 'bi-lock' : 'bi-unlock'}"></i>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>

                            <c:if test="${empty customers}">
                                <tr>
                                    <td colspan="8" class="text-center py-5 text-secondary">
                                        <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                                        Không tìm thấy khách hàng nào.
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>

                <!-- THANH PHÂN TRANG (TỐI ĐA 5 TRANG HIỂN THỊ, MỖI TRANG TỐI ĐA 5 BẢN GHI) -->
                <c:if test="${totalItems > 0}">
                    <div class="card-footer bg-white py-3 border-0 d-flex flex-column flex-md-row justify-content-between align-items-center gap-3">
                        <small class="text-secondary">
                            Hiển thị <strong>${(currentPage - 1) * pageSize + 1}</strong> - 
                            <strong>${currentPage * pageSize > totalItems ? totalItems : currentPage * pageSize}</strong> 
                            trong tổng số <strong>${totalItems}</strong> khách hàng (Trang <strong>${currentPage}</strong> / ${totalPages})
                        </small>

                        <c:if test="${totalPages > 1}">
                            <nav aria-label="Phân trang khách hàng">
                                <ul class="pagination pagination-sm mb-0">
                                    <!-- Nút Về trang đầu -->
                                    <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/customers?page=1${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang đầu">
                                            <i class="bi bi-chevron-double-left"></i>
                                        </a>
                                    </li>

                                    <!-- Nút Trang trước -->
                                    <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/customers?page=${currentPage - 1}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang trước">
                                            <i class="bi bi-chevron-left"></i>
                                        </a>
                                    </li>

                                    <!-- Các trang hiển thị (Tối đa 5 trang) -->
                                    <c:forEach var="i" begin="${startPage}" end="${endPage}">
                                        <li class="page-item ${currentPage == i ? 'active' : ''}">
                                            <a class="page-link" href="${pageContext.request.contextPath}/admin/customers?page=${i}${not empty keyword ? '&keyword='.concat(keyword) : ''}">
                                                ${i}
                                            </a>
                                        </li>
                                    </c:forEach>

                                    <!-- Nút Trang sau -->
                                    <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/customers?page=${currentPage + 1}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang sau">
                                            <i class="bi bi-chevron-right"></i>
                                        </a>
                                    </li>

                                    <!-- Nút Đến trang cuối -->
                                    <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/customers?page=${totalPages}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang cuối">
                                            <i class="bi bi-chevron-double-right"></i>
                                        </a>
                                    </li>
                                </ul>
                            </nav>
                        </c:if>
                    </div>
                </c:if>
            </div>

        </main>
    </div>
</div>

<!-- ================= MODAL THÊM KHÁCH HÀNG ================= -->
<div class="modal fade" id="modalCreateCustomer" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/customers" method="post">
                <input type="hidden" name="action" value="create">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Thêm khách hàng mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Mã khách hàng</label>
                        <input type="text" name="maKhachHang" class="form-control" value="${nextCode}" required>
                        <small class="text-secondary">Tự động gợi ý mã tiếp theo</small>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                        <input type="text" name="hoTen" class="form-control" placeholder="Ví dụ: Nguyễn Văn A" required>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Số điện thoại</label>
                            <input type="text" name="soDienThoai" class="form-control" placeholder="Ví dụ: 0912345678">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Email</label>
                            <input type="email" name="email" class="form-control" placeholder="email@gmail.com">
                        </div>
                    </div>
                    <hr>
                    <h6 class="fw-bold mb-2 text-secondary"><i class="bi bi-geo-alt me-1"></i>Địa chỉ ban đầu (tùy chọn)</h6>
                    <div class="mb-3">
                        <label class="form-label">Địa chỉ chi tiết</label>
                        <input type="text" name="diaChiChiTiet" class="form-control" placeholder="Số nhà, tên đường...">
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Phường / Xã</label>
                            <input type="text" name="phuongXa" class="form-control" placeholder="Phường/Xã">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Tỉnh / Thành phố</label>
                            <input type="text" name="tinhThanhPho" class="form-control" placeholder="Tỉnh/TP">
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary">Lưu khách hàng</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL SỬA KHÁCH HÀNG ================= -->
<div class="modal fade" id="modalEditCustomer" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/customers" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="khachHangID" id="edit_id">
                <input type="hidden" name="page" value="${currentPage}">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Cập nhật thông tin khách hàng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Mã khách hàng</label>
                        <input type="text" name="maKhachHang" id="edit_ma" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                        <input type="text" name="hoTen" id="edit_hoten" class="form-control" required>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Số điện thoại</label>
                            <input type="text" name="soDienThoai" id="edit_sdt" class="form-control">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Email</label>
                            <input type="email" name="email" id="edit_email" class="form-control">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Trạng thái</label>
                        <select name="trangThai" id="edit_trangthai" class="form-select">
                            <option value="1">Hoạt động</option>
                            <option value="0">Khóa</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary">Cập nhật</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL QUẢN LÝ ĐỊA CHỈ ================= -->
<div class="modal fade" id="modalAddressManager" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header">
                <div>
                    <h5 class="modal-title fw-bold">Quản lý địa chỉ</h5>
                    <small class="text-secondary" id="addr_modal_customer_name"></small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <!-- FORM THÊM ĐỊA CHỈ MỚI -->
                <div class="card bg-light border-0 mb-4">
                    <div class="card-body">
                        <h6 class="fw-bold mb-3"><i class="bi bi-plus-circle me-1"></i>Thêm địa chỉ mới</h6>
                        <form action="${pageContext.request.contextPath}/admin/customers" method="post" class="row g-2">
                            <input type="hidden" name="action" value="add-address">
                            <input type="hidden" name="customerId" id="addr_customer_id">
                            <input type="hidden" name="page" value="${currentPage}">

                            <div class="col-md-6">
                                <input type="text" name="diaChiChiTiet" class="form-control form-control-sm" placeholder="Địa chỉ chi tiết (số nhà, đường...)" required>
                            </div>
                            <div class="col-md-3">
                                <input type="text" name="phuongXa" class="form-control form-control-sm" placeholder="Phường / Xã">
                            </div>
                            <div class="col-md-3">
                                <input type="text" name="tinhThanhPho" class="form-control form-control-sm" placeholder="Tỉnh / Thành phố">
                            </div>
                            <div class="col-12 d-flex justify-content-between align-items-center mt-2">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" name="macDinh" value="1" id="checkMacDinh">
                                    <label class="form-check-label small" for="checkMacDinh">
                                        Đặt làm địa chỉ mặc định
                                    </label>
                                </div>
                                <button type="submit" class="btn btn-sm btn-dark">
                                    <i class="bi bi-plus"></i> Thêm địa chỉ
                                </button>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- DANH SÁCH ĐỊA CHỈ CỦA KHÁCH HÀNG -->
                <h6 class="fw-bold mb-2">Danh sách địa chỉ hiện tại</h6>
                <div id="addr_list_container">
                    <!-- Được render bằng JavaScript từ data có sẵn trong trang -->
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
            </div>
        </div>
    </div>
</div>

<!-- DỮ LIỆU JSON ĐỊA CHỈ KHÁCH HÀNG ĐỂ JS XỬ LÝ -->
<script>
    const customerAddressData = {
        <c:forEach var="c" items="${customers}">
            "${c.khachHangID}": [
                <c:forEach var="a" items="${c.danhSachDiaChi}">
                    {
                        id: ${a.diaChiID},
                        chiTiet: "${a.diaChiChiTiet}",
                        phuongXa: "${a.phuongXa}",
                        tinhThanh: "${a.tinhThanhPho}",
                        macDinh: ${a.macDinh}
                    },
                </c:forEach>
            ],
        </c:forEach>
    };

    function openEditModal(id, ma, hoTen, sdt, email, trangThai) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_ma').value = ma;
        document.getElementById('edit_hoten').value = hoTen;
        document.getElementById('edit_sdt').value = (sdt === 'null' || !sdt) ? '' : sdt;
        document.getElementById('edit_email').value = (email === 'null' || !email) ? '' : email;
        document.getElementById('edit_trangthai').value = trangThai ? '1' : '0';
        new bootstrap.Modal(document.getElementById('modalEditCustomer')).show();
    }

    function openAddressModal(customerId, maKhachHang, hoTen) {
        document.getElementById('addr_customer_id').value = customerId;
        document.getElementById('addr_modal_customer_name').innerText = hoTen + " (" + maKhachHang + ")";

        const list = customerAddressData[customerId] || [];
        const container = document.getElementById('addr_list_container');

        if (list.length === 0) {
            container.innerHTML = '<div class="alert alert-light text-center text-muted">Khách hàng chưa có địa chỉ nào.</div>';
        } else {
            let html = '<ul class="list-group list-group-flush">';
            list.forEach(item => {
                const fullAddr = [item.chiTiet, item.phuongXa, item.tinhThanh].filter(Boolean).join(', ');
                html += `
                    <li class="list-group-item d-flex justify-content-between align-items-center py-3">
                        <div>
                            <div class="fw-semibold text-dark">
                                \${fullAddr}
                                \${item.macDinh ? '<span class="badge bg-primary ms-2"><i class="bi bi-star-fill me-1"></i>Mặc định</span>' : ''}
                            </div>
                        </div>
                        <div class="btn-group btn-group-sm">
                            \${!item.macDinh ? `
                                <a href="${pageContext.request.contextPath}/admin/customers?action=set-default-address&customerId=\${customerId}&addressId=\${item.id}&page=${currentPage}"
                                   class="btn btn-outline-secondary btn-sm" title="Đặt làm mặc định">
                                    <i class="bi bi-star"></i> Mặc định
                                </a>
                            ` : ''}
                            <a href="${pageContext.request.contextPath}/admin/customers?action=delete-address&addressId=\${item.id}&page=${currentPage}"
                               class="btn btn-outline-danger btn-sm" title="Xóa địa chỉ"
                               onclick="return confirm('Bạn có chắc muốn xóa địa chỉ này?');">
                                <i class="bi bi-trash"></i>
                            </a>
                        </div>
                    </li>
                `;
            });
            html += '</ul>';
            container.innerHTML = html;
        }

        new bootstrap.Modal(document.getElementById('modalAddressManager')).show();
    }
</script>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
