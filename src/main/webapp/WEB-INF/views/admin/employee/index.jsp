<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý nhân viên | Shoe Shop</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <!-- Custom CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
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
                    <h3 class="fw-bold mb-1">Quản lý Nhân viên</h3>
                    <p class="text-secondary mb-0">Xem danh sách, tìm kiếm, thêm mới, cập nhật và quản lý tài khoản nhân viên</p>
                </div>
                <button type="button" class="btn btn-primary d-flex align-items-center gap-2" data-bs-toggle="modal" data-bs-target="#modalCreateEmployee">
                    <i class="bi bi-person-plus-fill"></i>
                    <span>Thêm nhân viên</span>
                </button>
            </div>

            <!-- BỘ LỌC TÌM KIẾM -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body">
                    <form action="${pageContext.request.contextPath}/admin/employees" method="get" class="row g-3 align-items-center">
                        <div class="col-md-9 col-lg-10">
                            <div class="input-group">
                                <span class="input-group-text bg-white border-end-0">
                                    <i class="bi bi-search text-secondary"></i>
                                </span>
                                <input type="text" name="keyword" class="form-control border-start-0" 
                                       placeholder="Tìm kiếm theo mã, họ tên, số điện thoại hoặc tên đăng nhập..." 
                                       value="${keyword}">
                            </div>
                        </div>
                        <div class="col-md-3 col-lg-2 d-flex gap-2">
                            <button type="submit" class="btn btn-dark w-100">Tìm kiếm</button>
                            <c:if test="${not empty keyword}">
                                <a href="${pageContext.request.contextPath}/admin/employees" class="btn btn-outline-secondary">
                                    <i class="bi bi-arrow-counterclockwise"></i>
                                </a>
                            </c:if>
                        </div>
                    </form>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH NHÂN VIÊN -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 border-0">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0">Danh sách nhân viên (${employees.size()})</h5>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="text-center" style="width: 50px;">#</th>
                                <th>Mã NV</th>
                                <th>Họ và tên</th>
                                <th>Tài khoản & Email</th>
                                <th>Số điện thoại</th>
                                <th>Giới tính / NS</th>
                                <th>Vai trò</th>
                                <th>Trạng thái</th>
                                <th class="text-center" style="width: 200px;">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="e" items="${employees}" varStatus="loop">
                                <tr>
                                    <td class="text-center fw-semibold text-secondary">${(currentPage - 1) * pageSize + loop.index + 1}</td>
                                    <td>
                                        <span class="badge bg-light text-dark border font-monospace">${e.maNhanVien}</span>
                                    </td>
                                    <td class="fw-semibold">${e.hoTen}</td>
                                    <td>
                                        <div class="fw-medium text-dark">
                                            <i class="bi bi-person me-1"></i>${not empty e.taiKhoan ? e.taiKhoan.tenDangNhap : '<span class="text-muted">Chưa có</span>'}
                                        </div>
                                        <small class="text-secondary">
                                            <i class="bi bi-envelope me-1"></i>${not empty e.taiKhoan && not empty e.taiKhoan.email ? e.taiKhoan.email : '<span class="text-muted">Chưa có email</span>'}
                                        </small>
                                    </td>
                                    <td>${not empty e.soDienThoai ? e.soDienThoai : '<span class="text-muted">Chưa có</span>'}</td>
                                    <td>
                                        <span class="badge ${e.gioiTinh == 'Nam' ? 'bg-primary-subtle text-primary' : 'bg-warning-subtle text-dark'} me-1">
                                            ${e.gioiTinh}
                                        </span>
                                        <small class="text-secondary d-block mt-1">
                                            ${not empty e.ngaySinh ? e.ngaySinh : ''}
                                        </small>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty e.taiKhoan && not empty e.taiKhoan.vaiTro && e.taiKhoan.vaiTro.maVaiTro == 'QL'}">
                                                <span class="badge bg-danger text-white">Quản lý</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary text-white">Nhân viên</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${e.trangThai}">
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
                                            <!-- Nút sửa -->
                                            <button type="button" class="btn btn-outline-primary" 
                                                    title="Sửa thông tin"
                                                    onclick="openEditModal(${e.nhanVienID}, '${e.maNhanVien}', '${e.hoTen}', '${e.gioiTinh}', '${e.ngaySinh}', '${e.soDienThoai}', '${e.diaChi}', '${e.taiKhoan != null ? e.taiKhoan.email : ''}', ${e.taiKhoan != null && e.taiKhoan.vaiTro != null ? e.taiKhoan.vaiTro.vaiTroID : 2}, ${e.trangThai})">
                                                <i class="bi bi-pencil-square"></i>
                                            </button>

                                            <!-- Nút đổi mật khẩu -->
                                            <button type="button" class="btn btn-outline-warning" 
                                                    title="Đặt lại mật khẩu"
                                                    onclick="openResetPassModal(${e.nhanVienID}, '${e.hoTen}', '${e.taiKhoan != null ? e.taiKhoan.tenDangNhap : ''}')">
                                                <i class="bi bi-key"></i>
                                            </button>

                                            <!-- Nút khóa / mở -->
                                            <a href="${pageContext.request.contextPath}/admin/employees?action=toggle-status&id=${e.nhanVienID}&page=${currentPage}${not empty keyword ? '&keyword='.concat(keyword) : ''}"
                                               class="btn ${e.trangThai ? 'btn-outline-danger' : 'btn-outline-success'}"
                                               title="${e.trangThai ? 'Khóa nhân viên & tài khoản' : 'Kích hoạt'}"
                                               onclick="return confirm('Bạn có chắc muốn ${e.trangThai ? 'khóa' : 'kích hoạt'} nhân viên và tài khoản này?');">
                                                <i class="bi ${e.trangThai ? 'bi-lock' : 'bi-unlock'}"></i>
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>

                            <c:if test="${empty employees}">
                                <tr>
                                    <td colspan="9" class="text-center py-5 text-secondary">
                                        <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                                        Không tìm thấy nhân viên nào.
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
                            trong tổng số <strong>${totalItems}</strong> nhân viên (Trang <strong>${currentPage}</strong> / ${totalPages})
                        </small>

                        <c:if test="${totalPages > 1}">
                            <nav aria-label="Phân trang nhân viên">
                                <ul class="pagination pagination-sm mb-0">
                                    <!-- Nút Về trang đầu -->
                                    <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/employees?page=1${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang đầu">
                                            <i class="bi bi-chevron-double-left"></i>
                                        </a>
                                    </li>

                                    <!-- Nút Trang trước -->
                                    <li class="page-item ${currentPage == 1 ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/employees?page=${currentPage - 1}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang trước">
                                            <i class="bi bi-chevron-left"></i>
                                        </a>
                                    </li>

                                    <!-- Các trang hiển thị (Tối đa 5 trang) -->
                                    <c:forEach var="i" begin="${startPage}" end="${endPage}">
                                        <li class="page-item ${currentPage == i ? 'active' : ''}">
                                            <a class="page-link" href="${pageContext.request.contextPath}/admin/employees?page=${i}${not empty keyword ? '&keyword='.concat(keyword) : ''}">
                                                ${i}
                                            </a>
                                        </li>
                                    </c:forEach>

                                    <!-- Nút Trang sau -->
                                    <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/employees?page=${currentPage + 1}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang sau">
                                            <i class="bi bi-chevron-right"></i>
                                        </a>
                                    </li>

                                    <!-- Nút Đến trang cuối -->
                                    <li class="page-item ${currentPage == totalPages ? 'disabled' : ''}">
                                        <a class="page-link" href="${pageContext.request.contextPath}/admin/employees?page=${totalPages}${not empty keyword ? '&keyword='.concat(keyword) : ''}" title="Trang cuối">
                                            <i class="bi bi-chevron-double-right"></i>
                                        </a>
                                    </li>
                                </ul>
                            </nav>
                        </c:if>
                    </div>
                </c:if>
                    </table>
                </div>
            </div>

        </main>
    </div>
</div>

<!-- ================= MODAL THÊM NHÂN VIÊN ================= -->
<div class="modal fade" id="modalCreateEmployee" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/employees" method="post">
                <input type="hidden" name="action" value="create">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Thêm nhân viên mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Mã nhân viên</label>
                            <input type="text" name="maNhanVien" class="form-control" value="${nextCode}" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                            <input type="text" name="hoTen" class="form-control" placeholder="Nguyễn Văn A" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Giới tính</label>
                            <select name="gioiTinh" class="form-select">
                                <option value="Nam">Nam</option>
                                <option value="Nữ">Nữ</option>
                                <option value="Khác">Khác</option>
                            </select>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Ngày sinh</label>
                            <input type="date" name="ngaySinh" class="form-control">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Số điện thoại</label>
                            <input type="text" name="soDienThoai" class="form-control" placeholder="09xxxxxxxx">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Địa chỉ</label>
                        <input type="text" name="diaChi" class="form-control" placeholder="Số nhà, đường, quận/huyện, tỉnh/tp">
                    </div>

                    <hr>
                    <h6 class="fw-bold mb-3 text-primary"><i class="bi bi-shield-lock me-1"></i>Thông tin tài khoản đăng nhập (Phối hợp TV1)</h6>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Tên đăng nhập <span class="text-danger">*</span></label>
                            <input type="text" name="tenDangNhap" class="form-control" placeholder="Để trống sẽ tự động lấy theo mã NV">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Mật khẩu ban đầu</label>
                            <input type="password" name="matKhau" class="form-control" value="123456" placeholder="Mặc định: 123456">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Email tài khoản</label>
                            <input type="email" name="email" class="form-control" placeholder="nhanvien@gmail.com">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Vai trò <span class="text-danger">*</span></label>
                            <select name="vaiTroID" class="form-select">
                                <c:forEach var="r" items="${roles}">
                                    <option value="${r.vaiTroID}" ${r.maVaiTro == 'NV' ? 'selected' : ''}>${r.tenVaiTro} (${r.maVaiTro})</option>
                                </c:forEach>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary">Lưu nhân viên</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL SỬA NHÂN VIÊN ================= -->
<div class="modal fade" id="modalEditEmployee" tabindex="-1">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/employees" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="nhanVienID" id="edit_id">
                <input type="hidden" name="page" value="${currentPage}">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Cập nhật thông tin nhân viên</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Mã nhân viên</label>
                            <input type="text" name="maNhanVien" id="edit_ma" class="form-control" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                            <input type="text" name="hoTen" id="edit_hoten" class="form-control" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Giới tính</label>
                            <select name="gioiTinh" id="edit_gioitinh" class="form-select">
                                <option value="Nam">Nam</option>
                                <option value="Nữ">Nữ</option>
                                <option value="Khác">Khác</option>
                            </select>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Ngày sinh</label>
                            <input type="date" name="ngaySinh" id="edit_ngaysinh" class="form-control">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Số điện thoại</label>
                            <input type="text" name="soDienThoai" id="edit_sdt" class="form-control">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Địa chỉ</label>
                        <input type="text" name="diaChi" id="edit_diachi" class="form-control">
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Email tài khoản</label>
                            <input type="email" name="email" id="edit_email" class="form-control">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Vai trò</label>
                            <select name="vaiTroID" id="edit_vaitro" class="form-select">
                                <c:forEach var="r" items="${roles}">
                                    <option value="${r.vaiTroID}">${r.tenVaiTro} (${r.maVaiTro})</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Trạng thái</label>
                            <select name="trangThai" id="edit_trangthai" class="form-select">
                                <option value="1">Hoạt động</option>
                                <option value="0">Khóa</option>
                            </select>
                        </div>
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

<!-- ================= MODAL ĐẶT LẠI MẬT KHẨU ================= -->
<div class="modal fade" id="modalResetPassword" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <form action="${pageContext.request.contextPath}/admin/employees" method="post">
                <input type="hidden" name="action" value="reset-password">
                <input type="hidden" name="nhanVienID" id="reset_id">
                <input type="hidden" name="page" value="${currentPage}">

                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Đặt lại mật khẩu</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <p class="mb-3">Đặt lại mật khẩu cho nhân viên <strong id="reset_hoten"></strong> (<span id="reset_username"></span>):</p>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Mật khẩu mới</label>
                        <input type="password" name="matKhauMoi" class="form-control" value="123456" required>
                        <small class="text-secondary">Mặc định: 123456</small>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-warning">Đặt lại mật khẩu</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openEditModal(id, ma, hoTen, gioiTinh, ngaySinh, sdt, diaChi, email, vaiTroId, trangThai) {
        document.getElementById('edit_id').value = id;
        document.getElementById('edit_ma').value = ma;
        document.getElementById('edit_hoten').value = hoTen;
        document.getElementById('edit_gioitinh').value = gioiTinh || 'Nam';
        document.getElementById('edit_ngaysinh').value = (ngaySinh === 'null' || !ngaySinh) ? '' : ngaySinh;
        document.getElementById('edit_sdt').value = (sdt === 'null' || !sdt) ? '' : sdt;
        document.getElementById('edit_diachi').value = (diaChi === 'null' || !diaChi) ? '' : diaChi;
        document.getElementById('edit_email').value = (email === 'null' || !email) ? '' : email;
        document.getElementById('edit_vaitro').value = vaiTroId;
        document.getElementById('edit_trangthai').value = trangThai ? '1' : '0';
        new bootstrap.Modal(document.getElementById('modalEditEmployee')).show();
    }

    function openResetPassModal(id, hoTen, username) {
        document.getElementById('reset_id').value = id;
        document.getElementById('reset_hoten').innerText = hoTen;
        document.getElementById('reset_username').innerText = username;
        new bootstrap.Modal(document.getElementById('modalResetPassword')).show();
    }
</script>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
