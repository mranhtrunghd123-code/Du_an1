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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5">
    <!-- Thư viện quét mã QR CCCD bằng Camera / Ảnh -->
    <script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"
            onerror="var s=document.createElement('script');s.src='https://cdn.jsdelivr.net/npm/html5-qrcode@2.3.8/html5-qrcode.min.js';document.head.appendChild(s);"></script>
    <script src="https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.min.js"></script>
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
            <c:if test="${not empty msgSuccess}">
                <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                    <i class="bi bi-check-circle me-2"></i>${msgSuccess}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty msgError}">
                <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                    <i class="bi bi-exclamation-triangle me-2"></i>${msgError}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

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
                    <div id="create_cccd_feedback" class="alert alert-success py-2 px-3 small d-none mb-3" role="alert"></div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Mã nhân viên</label>
                            <input type="text" name="maNhanVien" class="form-control" value="${nextCode}" readonly>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                            <input type="text" name="hoTen" id="create_hoten" class="form-control" placeholder="Nguyễn Văn A" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Giới tính</label>
                            <select name="gioiTinh" id="create_gioitinh" class="form-select">
                                <option value="Nam">Nam</option>
                                <option value="Nữ">Nữ</option>
                                <option value="Khác">Khác</option>
                            </select>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Ngày sinh</label>
                            <input type="date" name="ngaySinh" id="create_ngaysinh" class="form-control">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Số điện thoại</label>
                            <input type="text" name="soDienThoai" class="form-control" placeholder="09xxxxxxxx">
                        </div>
                    </div>

                    <div class="mb-3">
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="form-label fw-semibold mb-0">Địa chỉ</label>
                            <button type="button" class="btn btn-sm btn-outline-primary" onclick="openCccdScanner('create')">
                                <i class="bi bi-qr-code-scan me-1"></i> Quét căn cước công dân
                            </button>
                        </div>
                        <input type="text" name="diaChi" id="create_diachi" class="form-control" placeholder="Số nhà, đường, quận/huyện, tỉnh/tp">
                    </div>

                    <hr>
                    <h6 class="fw-bold mb-3 text-primary"><i class="bi bi-shield-lock me-1"></i>Thông tin tài khoản đăng nhập (Phối hợp TV1)</h6>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Email đăng nhập <span class="text-danger">*</span></label>
                        <input type="email" name="email" class="form-control" placeholder="nhanvien@gmail.com" required>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Mật khẩu ban đầu</label>
                            <div class="input-group">
                                <input type="password" name="matKhau" id="create_password" class="form-control" value="123456" minlength="6" placeholder="Mặc định: 123456">
                                <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('create_password', this)" title="Hiện/ẩn mật khẩu">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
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
                    <div id="edit_cccd_feedback" class="alert alert-success py-2 px-3 small d-none mb-3" role="alert"></div>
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
                        <div class="d-flex justify-content-between align-items-center mb-1">
                            <label class="form-label fw-semibold mb-0">Địa chỉ</label>
                            <button type="button" class="btn btn-sm btn-outline-primary" onclick="openCccdScanner('edit')">
                                <i class="bi bi-qr-code-scan me-1"></i> Quét căn cước công dân
                            </button>
                        </div>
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
                        <div class="input-group">
                            <input type="password" name="matKhauMoi" id="reset_password" class="form-control" value="123456" minlength="6" required>
                            <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('reset_password', this)" title="Hiện/ẩn mật khẩu">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                        <small class="text-secondary">Mặc định: 123456</small>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Xác nhận mật khẩu mới</label>
                        <div class="input-group">
                            <input type="password" name="xacNhanMatKhau" id="reset_password_confirm" class="form-control" value="123456" minlength="6" required>
                            <button type="button" class="btn btn-outline-secondary" onclick="togglePassword('reset_password_confirm', this)" title="Hiện/ẩn mật khẩu">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                        <small id="reset_password_error" class="text-danger d-none">Mật khẩu xác nhận không khớp.</small>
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

<!-- ================= MODAL QUÉT CCCD ================= -->
<div class="modal fade" id="modalCccdScanner" tabindex="-1" style="z-index: 1065;">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow">
            <div class="modal-header">
                <h5 class="modal-title fw-bold"><i class="bi bi-qr-code-scan me-2"></i>Quét mã căn cước công dân</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
            </div>
            <div class="modal-body">
                <div id="cccdCameraRow" class="input-group input-group-sm mb-2 d-none">
                    <span class="input-group-text"><i class="bi bi-camera-video"></i></span>
                    <select id="cccdCameraSelect" class="form-select"></select>
                </div>

                <div id="cccdQrReader" class="w-100 rounded border bg-dark overflow-hidden" style="min-height: 260px;"></div>
                <video id="cccdVideo" class="w-100 rounded border bg-dark d-none" muted playsinline></video>
                <div id="cccdFileReader" class="d-none"></div>

                <small id="cccdStatus" class="text-muted d-block mt-2">Đang mở camera...</small>
                <div class="alert alert-light border py-2 px-2 mt-2 mb-0 small text-secondary">
                    <i class="bi bi-info-circle text-primary me-1"></i>
                    Hãy quét <strong>mã QR in trên thẻ CCCD / Căn cước vật lý</strong> (dạng văn bản chuẩn).
                    Mã QR định danh trên app <strong>VNeID</strong> được Bộ Công An mã hóa JWT nên trình duyệt/ứng dụng ngoài không thể giải mã.
                </div>

                <div class="mt-3">
                    <label for="cccdImageInput" class="form-label fw-semibold small mb-1">
                        <i class="bi bi-image me-1"></i>Hoặc chọn ảnh chụp mã QR trên CCCD
                    </label>
                    <input type="file" id="cccdImageInput" class="form-control form-control-sm" accept="image/*">
                    <small class="text-secondary">Mẹo: Nếu camera laptop khó lấy nét mã QR nhỏ, hãy chụp ảnh gần ô mã QR góc phải CCCD rồi tải lên.</small>
                </div>

                <div class="mt-3">
                    <label for="cccdManual" class="form-label fw-semibold small mb-1">
                        <i class="bi bi-keyboard me-1"></i>Hoặc nhập/dán/bắn mã QR CCCD
                    </label>
                    <input type="text" id="cccdManual" class="form-control form-control-sm"
                           placeholder="Số CCCD|CMND cũ (hoặc trống)|Họ tên|DDMMYYYY|Nam/Nữ|Địa chỉ|Ngày cấp">
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                <button type="button" class="btn btn-primary" onclick="applyManualCccd()">
                    <i class="bi bi-check2-circle me-1"></i>Điền thông tin
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>
    let cccdStream = null;
    let cccdScanLoop = null;
    let cccdHtml5QrCode = null;
    let cccdTargetMode = 'create';
    let cccdHandlingSuccess = false;
    let cccdModalEl = null;

    function togglePassword(inputId, button) {
        const input = document.getElementById(inputId);
        const icon = button.querySelector('i');
        input.type = input.type === 'password' ? 'text' : 'password';
        icon.className = input.type === 'password' ? 'bi bi-eye' : 'bi bi-eye-slash';
    }

    function setCccdStatus(message, type) {
        const status = document.getElementById('cccdStatus');
        if (!status) return;
        status.textContent = message;
        status.className = 'd-block mt-2 small ' + (
            type === 'error' ? 'text-danger fw-semibold' :
            type === 'success' ? 'text-success fw-semibold' :
            type === 'warning' ? 'text-warning-emphasis fw-semibold' :
            'text-muted'
        );
    }

    function openCccdScanner(targetMode) {
        cccdTargetMode = targetMode === 'edit' ? 'edit' : 'create';
        cccdHandlingSuccess = false;
        const manualInput = document.getElementById('cccdManual');
        const fileInput = document.getElementById('cccdImageInput');
        if (manualInput) manualInput.value = '';
        if (fileInput) fileInput.value = '';
        setCccdStatus('Đang chuẩn bị camera...', 'info');

        cccdModalEl = document.getElementById('modalCccdScanner');
        const modal = bootstrap.Modal.getOrCreateInstance(cccdModalEl);
        modal.show();
    }

    async function startCccdCamera(preferredCameraId) {
        await stopCccdScanner();
        cccdHandlingSuccess = false;

        const readerEl = document.getElementById('cccdQrReader');
        const videoEl = document.getElementById('cccdVideo');
        if (readerEl) readerEl.classList.remove('d-none');
        if (videoEl) videoEl.classList.add('d-none');

        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
            setCccdStatus('Không thể truy cập Camera (cần chạy trên localhost hoặc HTTPS). Bạn vẫn có thể chọn ảnh CCCD hoặc dán dữ liệu mã QR bên dưới.', 'warning');
            return;
        }

        // Ưu tiên thư viện html5-qrcode (hỗ trợ mọi trình duyệt trên Windows/macOS/Mobile)
        if (typeof Html5Qrcode !== 'undefined') {
            try {
                let cameraId = preferredCameraId || null;
                try {
                    const cameras = await Html5Qrcode.getCameras();
                    const cameraRow = document.getElementById('cccdCameraRow');
                    const cameraSelect = document.getElementById('cccdCameraSelect');
                    if (cameras && cameras.length > 0) {
                        if (cameras.length > 1 && cameraRow && cameraSelect) {
                            cameraSelect.innerHTML = '';
                            cameras.forEach(function(cam, idx) {
                                const opt = document.createElement('option');
                                opt.value = cam.id;
                                opt.textContent = cam.label || ('Camera ' + (idx + 1));
                                cameraSelect.appendChild(opt);
                            });
                            cameraRow.classList.remove('d-none');
                        } else if (cameraRow) {
                            cameraRow.classList.add('d-none');
                        }
                        if (!cameraId) {
                            const backCam = cameras.find(function(c) {
                                return /back|rear|environment/i.test(c.label || '');
                            });
                            cameraId = backCam ? backCam.id : cameras[0].id;
                        }
                        if (cameraSelect && cameraId) {
                            cameraSelect.value = cameraId;
                        }
                    }
                } catch (ignored) {}

                const formats = (typeof Html5QrcodeSupportedFormats !== 'undefined')
                    ? [Html5QrcodeSupportedFormats.QR_CODE]
                    : undefined;

                cccdHtml5QrCode = new Html5Qrcode('cccdQrReader', {
                    formatsToSupport: formats,
                    experimentalFeatures: { useBarCodeDetectorIfSupported: true },
                    verbose: false
                });

                const qrboxFn = function(viewfinderWidth, viewfinderHeight) {
                    const minEdge = Math.min(viewfinderWidth, viewfinderHeight);
                    const size = Math.max(180, Math.min(300, Math.floor(minEdge * 0.8)));
                    return { width: size, height: size };
                };

                const cameraArg = cameraId || { facingMode: 'environment' };
                const hdConstraints = cameraId
                    ? { deviceId: { exact: cameraId }, width: { ideal: 1280 }, height: { ideal: 720 } }
                    : { facingMode: 'environment', width: { ideal: 1280 }, height: { ideal: 720 } };

                try {
                    await cccdHtml5QrCode.start(
                        cameraArg,
                        { fps: 12, qrbox: qrboxFn, videoConstraints: hdConstraints },
                        handleCccdQrDecoded,
                        function() {}
                    );
                } catch (constraintErr) {
                    // Fallback nếu webcam không hỗ trợ độ phân giải 1280x720
                    await cccdHtml5QrCode.start(
                        cameraArg,
                        { fps: 12, qrbox: qrboxFn },
                        handleCccdQrDecoded,
                        function() {}
                    );
                }

                setCccdStatus('Đang quét mã QR trên CCCD... Đưa mã QR (góc trên bên phải CCCD) vào khung.', 'info');
                return;
            } catch (err) {
                await stopCccdScanner();
                setCccdStatus('Không thể mở Camera: ' + (err && err.message ? err.message : err) + '. Bạn có thể tải ảnh CCCD hoặc nhập mã thủ công.', 'error');
                return;
            }
        }

        // Fallback nếu không tải được CDN html5-qrcode: dùng getUserMedia + BarcodeDetector / jsQR
        try {
            if (readerEl) readerEl.classList.add('d-none');
            if (videoEl) videoEl.classList.remove('d-none');

            cccdStream = await navigator.mediaDevices.getUserMedia({
                video: { facingMode: 'environment', width: { ideal: 1280 }, height: { ideal: 720 } }
            });
            videoEl.srcObject = cccdStream;
            await videoEl.play();

            const hasBarcodeDetector = ('BarcodeDetector' in window);
            const hasJsQr = (typeof jsQR === 'function');
            if (!hasBarcodeDetector && !hasJsQr) {
                setCccdStatus('Camera đã mở nhưng chưa tải được thư viện giải mã QR. Vui lòng kiểm tra kết nối mạng hoặc nhập dữ liệu mã CCCD bên dưới.', 'warning');
                return;
            }

            const detector = hasBarcodeDetector ? new BarcodeDetector({ formats: ['qr_code'] }) : null;
            const canvas = document.createElement('canvas');
            const ctx = canvas.getContext('2d', { willReadFrequently: true });
            setCccdStatus('Đang quét mã QR trên CCCD...', 'info');

            cccdScanLoop = setInterval(async function() {
                if (cccdHandlingSuccess || !videoEl || videoEl.readyState < 2) return;
                try {
                    if (detector) {
                        const codes = await detector.detect(videoEl);
                        if (codes && codes.length > 0 && codes[0].rawValue) {
                            handleCccdQrDecoded(codes[0].rawValue);
                            return;
                        }
                    }
                    if (hasJsQr && videoEl.videoWidth > 0 && videoEl.videoHeight > 0) {
                        canvas.width = videoEl.videoWidth;
                        canvas.height = videoEl.videoHeight;
                        ctx.drawImage(videoEl, 0, 0, canvas.width, canvas.height);
                        const imgData = ctx.getImageData(0, 0, canvas.width, canvas.height);
                        const qr = jsQR(imgData.data, imgData.width, imgData.height, { inversionAttempts: 'dontInvert' });
                        if (qr && qr.data) {
                            handleCccdQrDecoded(qr.data);
                        }
                    }
                } catch (ignored) {}
            }, 300);
        } catch (error) {
            setCccdStatus('Không thể mở Camera: ' + error.message, 'error');
        }
    }

    async function stopCccdScanner() {
        if (cccdScanLoop) {
            clearInterval(cccdScanLoop);
            cccdScanLoop = null;
        }
        if (cccdStream) {
            cccdStream.getTracks().forEach(function(track) { track.stop(); });
            cccdStream = null;
        }
        const videoEl = document.getElementById('cccdVideo');
        if (videoEl) {
            videoEl.srcObject = null;
        }
        if (cccdHtml5QrCode) {
            const scanner = cccdHtml5QrCode;
            cccdHtml5QrCode = null;
            try {
                if (scanner.isScanning) {
                    await scanner.stop();
                }
            } catch (ignored) {}
            try {
                scanner.clear();
            } catch (ignored) {}
        }
    }

    function fixUtf8Mojibake(str) {
        if (!str) return '';
        let hasHighByte = false;
        for (let i = 0; i < str.length; i++) {
            const code = str.charCodeAt(i);
            if (code > 255) return str;
            if (code >= 128) hasHighByte = true;
        }
        if (!hasHighByte) return str;
        try {
            const bytes = new Uint8Array(str.length);
            for (let i = 0; i < str.length; i++) {
                bytes[i] = str.charCodeAt(i);
            }
            return new TextDecoder('utf-8', { fatal: true }).decode(bytes);
        } catch (e) {
            return str;
        }
    }

    function isValidDateParts(y, m, d) {
        const year = parseInt(y, 10);
        const month = parseInt(m, 10);
        const day = parseInt(d, 10);
        if (year < 1900 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 31) return false;
        const dt = new Date(year, month - 1, day);
        return dt.getFullYear() === year && (dt.getMonth() + 1) === month && dt.getDate() === day;
    }

    function parseCccdDate(raw) {
        if (!raw) return '';
        const s = raw.trim();
        let m = /^(\d{2})(\d{2})(\d{4})$/.exec(s);
        if (m) {
            const day = m[1] === '00' ? '01' : m[1];
            const month = m[2] === '00' ? '01' : m[2];
            const year = m[3];
            return isValidDateParts(year, month, day) ? (year + '-' + month + '-' + day) : '';
        }
        m = /^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$/.exec(s);
        if (m) {
            const day = m[1].padStart(2, '0');
            const month = m[2].padStart(2, '0');
            const year = m[3];
            return isValidDateParts(year, month, day) ? (year + '-' + month + '-' + day) : '';
        }
        m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(s);
        if (m && isValidDateParts(m[1], m[2], m[3])) {
            return s;
        }
        return '';
    }

    function extractCccdFields(rawText) {
        if (!rawText) return null;
        const cleaned = fixUtf8Mojibake(String(rawText))
            .replace(/^\uFEFF/, '')
            .replace(/[\r\n]+/g, ' ')
            .trim();

        if (!cleaned.includes('|')) return null;
        const parts = cleaned.split('|').map(function(p) { return p.trim(); });
        if (parts.length < 3) return null;

        let hoTen = '';
        let ngaySinhRaw = '';
        let gioiTinhRaw = '';
        let diaChi = '';

        // Chuẩn QR CCCD Việt Nam (7 trường):
        // [0] Số CCCD | [1] Số CMND cũ (hoặc trống) | [2] Họ và tên | [3] DDMMYYYY | [4] Giới tính | [5] Địa chỉ | [6] Ngày cấp
        const dobAt3 = parts.length > 3 ? parseCccdDate(parts[3]) : '';
        const dobAt2 = parts.length > 2 ? parseCccdDate(parts[2]) : '';

        if (dobAt3) {
            hoTen = parts[2] || '';
            ngaySinhRaw = parts[3] || '';
            gioiTinhRaw = parts[4] || '';
            diaChi = parts[5] || '';
        } else if (dobAt2 && parts[1] && !/^\d+$/.test(parts[1])) {
            // Định dạng rút gọn 6 trường: Số CCCD | Họ tên | DDMMYYYY | Giới tính | Địa chỉ | Ngày cấp
            hoTen = parts[1] || '';
            ngaySinhRaw = parts[2] || '';
            gioiTinhRaw = parts[3] || '';
            diaChi = parts[4] || '';
        } else if (parts.length >= 6 && (parts[1] === '' || /^\d{8,12}$/.test(parts[1]))) {
            hoTen = parts[2] || '';
            ngaySinhRaw = parts[3] || '';
            gioiTinhRaw = parts[4] || '';
            diaChi = parts[5] || '';
        } else {
            hoTen = parts[1] || parts[2] || '';
            ngaySinhRaw = parts[2] || '';
            gioiTinhRaw = parts[3] || '';
            diaChi = parts[4] || '';
        }

        const ngaySinh = parseCccdDate(ngaySinhRaw);
        const genderNorm = gioiTinhRaw
            .normalize('NFD')
            .replace(/[\u0300-\u036f]/g, '')
            .toLowerCase()
            .trim();

        let gioiTinh = '';
        if (genderNorm === 'nu' || genderNorm.includes('nu') || genderNorm === 'f' || genderNorm === 'female') {
            gioiTinh = 'Nữ';
        } else if (genderNorm === 'nam' || genderNorm.includes('nam') || genderNorm === 'm' || genderNorm === 'male') {
            gioiTinh = 'Nam';
        } else if (gioiTinhRaw) {
            gioiTinh = 'Khác';
        }

        if (!hoTen && !ngaySinh && !diaChi) {
            return null;
        }

        return {
            cccdNumber: parts[0] || '',
            hoTen: hoTen,
            ngaySinh: ngaySinh,
            gioiTinh: gioiTinh,
            diaChi: diaChi
        };
    }

    function isVneidEncryptedJwt(text) {
        if (!text) return false;
        const s = String(text).trim();
        // JWT gồm 3 phần Base64URL ngăn cách bởi dấu chấm, header thường bắt đầu bằng eyJ ({"alg":...)
        if (!/^eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/.test(s)) {
            return false;
        }
        try {
            const parts = s.split('.');
            const b64 = parts[0].replace(/-/g, '+').replace(/_/g, '/');
            const padded = b64 + '='.repeat((4 - (b64.length % 4)) % 4);
            const header = JSON.parse(atob(padded));
            return Boolean(header && header.alg);
        } catch (e) {
            return true;
        }
    }

    function parseCccdText(text) {
        if (isVneidEncryptedJwt(text)) {
            setCccdStatus(
                'Bạn vừa quét mã QR định danh đã mã hóa (JWT) trên ứng dụng VNeID — mã này chỉ app VNeID/Bộ Công An mới giải mã được. ' +
                'Vui lòng quét mã QR in trực tiếp trên thẻ CCCD/Căn cước vật lý hoặc nhập dữ liệu thủ công bên dưới.',
                'warning'
            );
            return false;
        }

        const info = extractCccdFields(text);
        if (!info) {
            const preview = text ? String(text).trim().substring(0, 60) : '';
            setCccdStatus(
                'Không nhận dạng được dữ liệu CCCD' + (preview ? (' (đọc được: "' + preview + '")') : '') +
                '. Dữ liệu QR CCCD có dạng: Số CCCD|CMND cũ|Họ tên|DDMMYYYY|Nam/Nữ|Địa chỉ|Ngày cấp.',
                'error'
            );
            return false;
        }

        const prefix = cccdTargetMode === 'edit' ? 'edit_' : 'create_';
        const hoTenEl = document.getElementById(prefix + 'hoten');
        const ngaySinhEl = document.getElementById(prefix + 'ngaysinh');
        const gioiTinhEl = document.getElementById(prefix + 'gioitinh');
        const diaChiEl = document.getElementById(prefix + 'diachi');
        const feedbackEl = document.getElementById(prefix + 'cccd_feedback');

        if (info.hoTen && hoTenEl) hoTenEl.value = info.hoTen;
        if (info.ngaySinh && ngaySinhEl) ngaySinhEl.value = info.ngaySinh;
        if (info.gioiTinh && gioiTinhEl) gioiTinhEl.value = info.gioiTinh;
        if (info.diaChi && diaChiEl) diaChiEl.value = info.diaChi;

        if (feedbackEl) {
            const summary = [info.hoTen, info.ngaySinh, info.gioiTinh].filter(Boolean).join(' • ');
            feedbackEl.textContent = 'Đã lấy thông tin từ CCCD: ' + summary;
            feedbackEl.classList.remove('d-none');
        }

        setCccdStatus('Đã nhận diện CCCD thành công!', 'success');
        return true;
    }

    async function handleCccdQrDecoded(decodedText) {
        if (cccdHandlingSuccess) return;
        const manualInput = document.getElementById('cccdManual');
        if (manualInput && !isVneidEncryptedJwt(decodedText)) {
            manualInput.value = fixUtf8Mojibake(String(decodedText || '')).trim();
        }

        const ok = parseCccdText(decodedText);
        if (ok) {
            cccdHandlingSuccess = true;
            await stopCccdScanner();
            const modal = bootstrap.Modal.getInstance(document.getElementById('modalCccdScanner'));
            if (modal) modal.hide();
        }
    }

    async function applyManualCccd() {
        const val = document.getElementById('cccdManual').value;
        if (!val || !val.trim()) {
            setCccdStatus('Vui lòng nhập hoặc dán dữ liệu mã CCCD trước khi điền.', 'warning');
            return;
        }
        const ok = parseCccdText(val);
        if (ok) {
            await stopCccdScanner();
            const modal = bootstrap.Modal.getInstance(document.getElementById('modalCccdScanner'));
            if (modal) modal.hide();
        }
    }

    async function decodeQrFromImageWithCanvas(file) {
        return new Promise(function(resolve) {
            const url = URL.createObjectURL(file);
            const img = new Image();
            img.onload = async function() {
                try {
                    const canvas = document.createElement('canvas');
                    const ctx = canvas.getContext('2d', { willReadFrequently: true });
                    const hasJsQr = (typeof jsQR === 'function');
                    const detector = ('BarcodeDetector' in window) ? new BarcodeDetector({ formats: ['qr_code'] }) : null;

                    // Thử quét toàn ảnh + các vùng góc (trên CCCD Việt Nam mã QR nằm ở góc trên bên phải)
                    const regions = [
                        { x: 0, y: 0, w: 1, h: 1, maxDim: 1600 },
                        { x: 0.55, y: 0, w: 0.45, h: 0.55, maxDim: 1200 },
                        { x: 0.65, y: 0, w: 0.35, h: 0.45, maxDim: 1200 },
                        { x: 0, y: 0, w: 0.45, h: 0.55, maxDim: 1200 },
                        { x: 0.55, y: 0.45, w: 0.45, h: 0.55, maxDim: 1200 },
                        { x: 0, y: 0.45, w: 0.45, h: 0.55, maxDim: 1200 },
                        { x: 0.15, y: 0.15, w: 0.7, h: 0.7, maxDim: 1200 },
                        { x: 0, y: 0, w: 1, h: 1, maxDim: 900 }
                    ];

                    for (let i = 0; i < regions.length; i++) {
                        const r = regions[i];
                        const sx = Math.floor(img.naturalWidth * r.x);
                        const sy = Math.floor(img.naturalHeight * r.y);
                        const sw = Math.max(1, Math.floor(img.naturalWidth * r.w));
                        const sh = Math.max(1, Math.floor(img.naturalHeight * r.h));
                        const scale = Math.min(1.5, r.maxDim / Math.max(sw, sh));
                        canvas.width = Math.max(1, Math.round(sw * scale));
                        canvas.height = Math.max(1, Math.round(sh * scale));
                        ctx.drawImage(img, sx, sy, sw, sh, 0, 0, canvas.width, canvas.height);

                        if (hasJsQr) {
                            const imgData = ctx.getImageData(0, 0, canvas.width, canvas.height);
                            const qr = jsQR(imgData.data, imgData.width, imgData.height, { inversionAttempts: 'attemptBoth' });
                            if (qr && qr.data) {
                                resolve(qr.data);
                                return;
                            }
                        }
                        if (detector) {
                            try {
                                const codes = await detector.detect(canvas);
                                if (codes && codes.length > 0 && codes[0].rawValue) {
                                    resolve(codes[0].rawValue);
                                    return;
                                }
                            } catch (ignored) {}
                        }
                    }
                    resolve(null);
                } catch (e) {
                    resolve(null);
                } finally {
                    URL.revokeObjectURL(url);
                }
            };
            img.onerror = function() {
                URL.revokeObjectURL(url);
                resolve(null);
            };
            img.src = url;
        });
    }

    async function scanCccdImageFile(file) {
        if (!file) return;
        setCccdStatus('Đang đọc mã QR từ ảnh...', 'info');
        let decodedText = null;

        if (typeof Html5Qrcode !== 'undefined') {
            let fileScanner = null;
            try {
                const formats = (typeof Html5QrcodeSupportedFormats !== 'undefined')
                    ? [Html5QrcodeSupportedFormats.QR_CODE]
                    : undefined;
                fileScanner = new Html5Qrcode('cccdFileReader', {
                    formatsToSupport: formats,
                    verbose: false
                });
                decodedText = await fileScanner.scanFile(file, false);
            } catch (ignored) {
                decodedText = null;
            } finally {
                if (fileScanner) {
                    try { fileScanner.clear(); } catch (ignored) {}
                }
            }
        }

        if (!decodedText) {
            decodedText = await decodeQrFromImageWithCanvas(file);
        }

        if (decodedText) {
            await handleCccdQrDecoded(decodedText);
        } else {
            setCccdStatus('Không tìm thấy mã QR trong ảnh. Hãy chụp rõ nét hơn hoặc cắt gần vào ô mã QR trên góc phải CCCD.', 'error');
        }
    }

    // Gắn sự kiện vòng đời modal quét CCCD và chọn ảnh / đổi camera / nhấn Enter
    document.addEventListener('DOMContentLoaded', function() {
        const scannerModal = document.getElementById('modalCccdScanner');
        if (scannerModal) {
            scannerModal.addEventListener('shown.bs.modal', function() {
                startCccdCamera();
            });
            scannerModal.addEventListener('hidden.bs.modal', function() {
                stopCccdScanner();
                // Giữ trạng thái cuộn của modal cha nếu modal Thêm/Sửa vẫn đang mở
                const createOpen = document.getElementById('modalCreateEmployee').classList.contains('show');
                const editOpen = document.getElementById('modalEditEmployee').classList.contains('show');
                if (createOpen || editOpen) {
                    document.body.classList.add('modal-open');
                }
            });
        }

        const createModal = document.getElementById('modalCreateEmployee');
        if (createModal) {
            createModal.addEventListener('show.bs.modal', function() {
                const fb = document.getElementById('create_cccd_feedback');
                if (fb) fb.classList.add('d-none');
            });
        }

        const cameraSelect = document.getElementById('cccdCameraSelect');
        if (cameraSelect) {
            cameraSelect.addEventListener('change', function() {
                if (this.value) startCccdCamera(this.value);
            });
        }

        const imageInput = document.getElementById('cccdImageInput');
        if (imageInput) {
            imageInput.addEventListener('change', function() {
                if (this.files && this.files[0]) {
                    scanCccdImageFile(this.files[0]);
                }
            });
        }

        const manualInput = document.getElementById('cccdManual');
        if (manualInput) {
            manualInput.addEventListener('keydown', function(event) {
                if (event.key === 'Enter') {
                    event.preventDefault();
                    applyManualCccd();
                }
            });
        }
    });

    const resetForm = document.querySelector('#modalResetPassword form');
    if (resetForm) {
        resetForm.addEventListener('submit', function(event) {
            const password = document.getElementById('reset_password').value;
            const confirm = document.getElementById('reset_password_confirm').value;
            const error = document.getElementById('reset_password_error');
            if (password.length < 6 || password !== confirm) {
                event.preventDefault();
                error.classList.toggle('d-none', password === confirm);
                if (password === confirm) error.textContent = 'Mật khẩu phải có ít nhất 6 ký tự.';
                else error.textContent = 'Mật khẩu xác nhận không khớp.';
            } else {
                error.classList.add('d-none');
            }
        });
    }

    function openEditModal(id, ma, hoTen, gioiTinh, ngaySinh, sdt, diaChi, email, vaiTroId, trangThai) {
        const fb = document.getElementById('edit_cccd_feedback');
        if (fb) fb.classList.add('d-none');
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
        bootstrap.Modal.getOrCreateInstance(document.getElementById('modalEditEmployee')).show();
    }

    function openResetPassModal(id, hoTen, username) {
        document.getElementById('reset_id').value = id;
        document.getElementById('reset_hoten').innerText = hoTen;
        document.getElementById('reset_username').innerText = username;
        bootstrap.Modal.getOrCreateInstance(document.getElementById('modalResetPassword')).show();
    }
</script>
</body>
</html>
