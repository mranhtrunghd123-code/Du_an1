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
    <!-- FontAwesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <!-- Select2 & Flatpickr -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet"/>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flatpickr/dist/flatpickr.min.css">
    <!-- Custom CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
    <!-- Thư viện quét mã QR CCCD bằng Camera / Ảnh -->
    <script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"
            onerror="var s=document.createElement('script');s.src='https://cdn.jsdelivr.net/npm/html5-qrcode@2.3.8/html5-qrcode.min.js';document.head.appendChild(s);"></script>
    <script src="https://cdn.jsdelivr.net/npm/jsqr@1.4.0/dist/jsQR.min.js"></script>
    <style>
        .emp-card {
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 4px 14px rgba(15, 23, 42, 0.04);
        }
        .emp-search-pill {
            display: flex;
            align-items: center;
            height: 38px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            padding: 0 12px;
            transition: border-color 0.15s ease;
        }
        .emp-search-pill:focus-within {
            border-color: #dc2626;
        }
        .emp-search-pill i {
            color: #94a3b8;
            font-size: 13px;
            margin-right: 8px;
        }
        .emp-search-pill input {
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
            background: transparent;
            width: 100%;
            font-size: 13px;
            color: #111827;
        }
        .emp-table thead th {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            color: #64748b;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            padding: 11px 10px;
            white-space: nowrap;
        }
        .emp-table tbody td {
            padding: 11px 10px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 13px;
            vertical-align: middle;
        }
        .emp-table tbody tr:hover {
            background: #fef2f2;
        }
        .emp-avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 12.5px;
            background: #fef2f2;
            color: #dc2626;
            border: 1px solid #fecaca;
            flex-shrink: 0;
        }
        .emp-avatar-lg {
            width: 88px;
            height: 88px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 800;
            font-size: 28px;
            background: #f1f5f9;
            color: #334155;
            border: 2px solid #e2e8f0;
        }
        .emp-footer {
            padding: 12px 18px;
            border-top: 1px solid #e2e8f0;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #ffffff;
            border-radius: 0 0 14px 14px;
        }
        #empPageSize {
            width: 74px;
            height: 32px;
            padding: 0 26px 0 12px !important;
            font-size: 13px;
            font-weight: 600;
            color: #111827;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px;
            outline: none !important;
            box-shadow: none !important;
        }
        #empPageSize:focus,
        #empPageSize:focus-visible {
            outline: none !important;
            border-color: #94a3b8 !important;
            box-shadow: none !important;
        }
        .emp-pg-btn {
            min-width: 32px;
            height: 32px;
            padding: 0 8px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #ffffff;
            color: #374151;
            font-size: 12.5px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: all 0.15s ease;
        }
        .emp-pg-btn:hover:not(.disabled):not(.active) {
            border-color: #dc2626;
            color: #dc2626;
            background: #fef2f2;
        }
        .emp-pg-btn.active {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }
        .emp-pg-btn.disabled {
            opacity: 0.45;
            pointer-events: none;
        }
        /* Crimson Select2 Theme */
        .select2-container--default .select2-selection--single {
            height: 38px !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 8px !important;
            background: #ffffff !important;
            display: flex !important;
            align-items: center !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-container--default.select2-container--open .select2-selection--single,
        .select2-container--default.select2-container--focus .select2-selection--single {
            border-color: #94a3b8 !important;
        }
        .select2-container--default .select2-selection--single .select2-selection__rendered {
            color: #111827 !important;
            font-size: 13px !important;
            padding-left: 12px !important;
            padding-right: 28px !important;
            line-height: 36px !important;
        }
        .select2-container--default .select2-selection--single .select2-selection__arrow {
            height: 36px !important;
            right: 8px !important;
        }
        .select2-dropdown {
            border: 1px solid #dc2626 !important;
            border-radius: 10px !important;
            box-shadow: 0 10px 25px rgba(15, 23, 42, 0.12), 0 0 0 3px rgba(220, 38, 38, 0.12) !important;
            overflow: hidden;
            z-index: 1090 !important;
        }
        .select2-dropdown.select2-dropdown--below {
            margin-top: -38px !important;
        }
        .select2-dropdown.select2-dropdown--above {
            margin-bottom: -38px !important;
        }
        /* Crimson Flatpickr + Visible Year Input */
        .flatpickr-calendar {
            border: 1px solid #e2e8f0 !important;
            border-radius: 12px !important;
            box-shadow: 0 12px 28px rgba(15, 23, 42, 0.12) !important;
        }
        .flatpickr-months .flatpickr-month {
            height: 38px !important;
        }
        .flatpickr-current-month {
            display: flex !important;
            align-items: center !important;
            justify-content: center !important;
            gap: 6px !important;
            padding: 4px 0 0 0 !important;
            font-size: 14px !important;
        }
        .flatpickr-current-month .flatpickr-monthDropdown-months {
            font-weight: 700 !important;
            color: #111827 !important;
            background: transparent !important;
            border-radius: 6px !important;
            padding: 2px 4px !important;
        }
        .flatpickr-current-month .numInputWrapper {
            display: inline-block !important;
            width: 68px !important;
            opacity: 1 !important;
            visibility: visible !important;
        }
        .flatpickr-current-month input.cur-year {
            display: inline-block !important;
            width: 64px !important;
            font-weight: 700 !important;
            font-size: 14px !important;
            color: #111827 !important;
            background: #f8fafc !important;
            border: 1px solid #cbd5e1 !important;
            border-radius: 6px !important;
            padding: 1px 6px !important;
            opacity: 1 !important;
            visibility: visible !important;
        }
        .flatpickr-day.selected,
        .flatpickr-day.selected:hover,
        .flatpickr-day.startRange,
        .flatpickr-day.endRange {
            background: #dc2626 !important;
            border-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .flatpickr-day.today {
            border-color: #dc2626 !important;
            color: #dc2626 !important;
        }
        .flatpickr-day:hover {
            background: #fef2f2 !important;
            border-color: #fecaca !important;
        }
        .select2-search--dropdown {
            padding: 0 !important;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
        }
        .select2-container--default .select2-search--dropdown .select2-search__field {
            border: none !important;
            border-radius: 0 !important;
            height: 37px !important;
            padding: 0 12px !important;
            font-size: 13px !important;
            color: #111827 !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-container--default .select2-search--dropdown .select2-search__field:focus {
            border: none !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .select2-results__option {
            font-size: 13px !important;
            padding: 8px 12px !important;
        }
        .select2-container--default .select2-results__option--highlighted.select2-results__option--selectable {
            background-color: #dc2626 !important;
            color: #ffffff !important;
        }
        .select2-container--default .select2-results__option--selected {
            background-color: #fef2f2 !important;
            color: #dc2626 !important;
            font-weight: 600 !important;
        }
    </style>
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

            <!-- ==================== VIEW 1: DANH SÁCH NHÂN VIÊN ==================== -->
            <div id="empListView">
                <!-- BỘ LỌC TÌM KIẾM -->
                <div class="emp-card p-3 p-md-4 mb-4">
                    <div class="d-flex align-items-center justify-content-between mb-3">
                        <div class="d-flex align-items-center gap-2">
                            <i class="fas fa-filter text-danger"></i>
                            <span class="fw-bold text-dark" style="font-size: 14.5px;">Bộ lọc</span>
                        </div>
                    </div>
                    <form id="empFilterForm" action="${pageContext.request.contextPath}/admin/employees" method="get">
                        <input type="hidden" name="page" id="filterPageInput" value="1">
                        <input type="hidden" name="pageSize" id="filterPageSizeInput" value="${pageSize}">
                        <div class="row g-3 align-items-end">
                            <div class="col-lg-4 col-md-6">
                                <label class="form-label small fw-semibold text-muted mb-1">Tìm kiếm nhân viên</label>
                                <div class="emp-search-pill">
                                    <i class="fas fa-search"></i>
                                    <input type="text" name="keyword" id="filterKeyword"
                                           placeholder="Tìm theo mã, họ tên, tài khoản, SĐT, email..."
                                           value="${keyword}">
                                </div>
                            </div>
                            <div class="col-lg-2 col-md-6">
                                <label class="form-label small fw-semibold text-muted mb-1">Vai trò</label>
                                <select name="roleId" id="filterRoleId" class="form-select emp-select2"
                                        data-search-placeholder="Tìm vai trò..." onchange="submitEmpFilter(1)">
                                    <option value="">Tất cả vai trò</option>
                                    <c:forEach var="r" items="${roles}">
                                        <option value="${r.vaiTroID}" ${selectedRoleId == r.vaiTroID ? 'selected' : ''}>${r.tenVaiTro}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-lg-2 col-md-6">
                                <label class="form-label small fw-semibold text-muted mb-1">Giới tính</label>
                                <select name="gender" id="filterGender" class="form-select emp-select2"
                                        data-search-placeholder="Chọn giới tính..." onchange="submitEmpFilter(1)">
                                    <option value="">Tất cả giới tính</option>
                                    <option value="Nam" ${selectedGender == 'Nam' ? 'selected' : ''}>Nam</option>
                                    <option value="Nữ" ${selectedGender == 'Nữ' ? 'selected' : ''}>Nữ</option>
                                </select>
                            </div>
                            <div class="col-lg-2 col-md-6">
                                <label class="form-label small fw-semibold text-muted mb-1">Trạng thái</label>
                                <select name="status" id="filterStatus" class="form-select emp-select2"
                                        data-search-placeholder="Chọn trạng thái..." onchange="submitEmpFilter(1)">
                                    <option value="">Tất cả</option>
                                    <option value="1" ${selectedStatus != null && selectedStatus ? 'selected' : ''}>Hoạt động</option>
                                    <option value="0" ${selectedStatus != null && !selectedStatus ? 'selected' : ''}>Ngừng hoạt động</option>
                                </select>
                            </div>
                            <div class="col-lg-2 col-md-12 d-flex gap-2 justify-content-lg-end">
                                <button type="submit" class="btn btn-danger flex-grow-1" style="height: 38px; border-radius: 8px; font-size: 13px; font-weight: 600;">
                                    <i class="fas fa-search me-1"></i>Lọc
                                </button>
                                <a href="${pageContext.request.contextPath}/admin/employees"
                                   class="btn btn-outline-secondary d-inline-flex align-items-center justify-content-center"
                                   style="height: 38px; border-radius: 8px; border-color: #cbd5e1; font-size: 13px;" title="Đặt lại bộ lọc">
                                    <i class="fas fa-sync-alt"></i>
                                </a>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- BẢNG DANH SÁCH NHÂN VIÊN -->
                <div class="emp-card">
                    <div class="p-3 p-md-4 border-bottom d-flex flex-wrap align-items-center justify-content-between gap-2">
                        <div class="d-flex align-items-center gap-2">
                            <i class="fas fa-users text-danger"></i>
                            <span class="fw-bold text-dark" style="font-size: 15px;">Danh sách nhân viên</span>
                            <span class="badge rounded-pill" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-size: 11.5px; padding: 4px 10px;">
                                ${totalItems} nhân viên
                            </span>
                        </div>
                        <div class="d-flex align-items-center gap-2">
                            <button type="button" onclick="exportEmployeesExcel()"
                               class="btn btn-sm btn-outline-danger fw-semibold d-inline-flex align-items-center gap-1"
                               style="height: 36px; border-radius: 8px; border-color: #fecaca; padding: 0 14px;">
                                <i class="fas fa-file-excel"></i> Xuất Excel
                            </button>
                            <button type="button" onclick="showCreateEmployeeView()"
                                    class="btn btn-sm btn-danger fw-semibold d-inline-flex align-items-center gap-1"
                                    style="height: 36px; border-radius: 8px; padding: 0 16px;">
                                <i class="fas fa-plus"></i> Thêm nhân viên
                            </button>
                        </div>
                    </div>

                    <div class="table-responsive">
                        <table class="table emp-table mb-0">
                            <thead>
                                <tr>
                                    <th class="text-center" style="width: 56px;">STT</th>
                                    <th class="text-center" style="width: 60px;">Ảnh</th>
                                    <th style="width: 110px;">Mã NV</th>
                                    <th>Họ tên</th>
                                    <th>Email &amp; Tài khoản</th>
                                    <th class="text-center">Giới tính</th>
                                    <th>SĐT</th>
                                    <th>Địa chỉ</th>
                                    <th>Vai trò</th>
                                    <th class="text-center">Trạng thái</th>
                                    <th class="text-center" style="width: 140px;">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="e" items="${employees}" varStatus="loop">
                                    <tr>
                                        <td class="text-center text-muted fw-semibold">${(currentPage - 1) * pageSize + loop.index + 1}</td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${not empty avatarMap[e.maNhanVien]}">
                                                    <img src="${avatarMap[e.maNhanVien]}" alt="${e.hoTen}" class="emp-avatar" style="object-fit: cover;">
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="emp-avatar emp-initials-target" data-fullname="${e.hoTen}">NV</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <span class="badge bg-light text-dark border font-monospace px-2 py-1" style="border-radius: 6px;">${e.maNhanVien}</span>
                                        </td>
                                        <td class="fw-bold text-dark">${e.hoTen}</td>
                                        <td>
                                            <div class="text-dark fw-medium">${not empty e.taiKhoan && not empty e.taiKhoan.email ? e.taiKhoan.email : '—'}</div>
                                            <small class="text-muted">@${not empty e.taiKhoan ? e.taiKhoan.tenDangNhap : 'chua-co'}</small>
                                        </td>
                                        <td class="text-center">
                                            <span class="badge rounded-pill px-2 py-1"
                                                  style="${e.gioiTinh == 'Nam' ? 'background:#eff6ff;color:#2563eb;border:1px solid #bfdbfe;' : 'background:#fdf2f8;color:#db2777;border:1px solid #fbcfe8;'}">
                                                ${not empty e.gioiTinh ? e.gioiTinh : '—'}
                                            </span>
                                        </td>
                                        <td class="text-nowrap">${not empty e.soDienThoai ? e.soDienThoai : '—'}</td>
                                        <td style="max-width: 170px;">
                                            <span class="text-muted small d-inline-block text-truncate" style="max-width: 160px;" title="${e.diaChi}">
                                                ${not empty e.diaChi ? e.diaChi : '—'}
                                            </span>
                                        </td>
                                        <td>
                                            <span class="fw-medium text-dark">
                                                ${e.taiKhoan != null && e.taiKhoan.vaiTro != null ? e.taiKhoan.vaiTro.tenVaiTro : 'Nhân viên'}
                                            </span>
                                        </td>
                                        <td class="text-center">
                                            <span class="badge rounded-pill px-2 py-1"
                                                  style="${e.trangThai ? 'background:#ecfdf5;color:#059669;border:1px solid #a7f3d0;' : 'background:#fef2f2;color:#dc2626;border:1px solid #fecaca;'}">
                                                ${e.trangThai ? 'Hoạt động' : 'Ngừng hoạt động'}
                                            </span>
                                        </td>
                                        <td class="text-center text-nowrap">
                                            <a href="${pageContext.request.contextPath}/admin/employees?action=toggle-status&id=${e.nhanVienID}&page=${currentPage}"
                                               class="btn btn-sm btn-outline-secondary"
                                               style="border-radius: 7px; border-color: #e2e8f0;"
                                               title="${e.trangThai ? 'Ngừng hoạt động' : 'Kích hoạt lại'}"
                                               onclick="return confirm('Xác nhận thay đổi trạng thái nhân viên ${e.hoTen}?')">
                                                <i class="fas fa-power-off ${e.trangThai ? 'text-danger' : 'text-success'}"></i>
                                            </a>
                                            <button type="button"
                                                    class="btn btn-sm btn-outline-secondary"
                                                    style="border-radius: 7px; border-color: #e2e8f0;"
                                                    title="Chỉnh sửa thông tin"
                                                    onclick="openEditModal(${e.nhanVienID}, '${e.maNhanVien}', '${e.hoTen}', '${e.gioiTinh}', '${e.ngaySinh}', '${e.soDienThoai}', '${e.diaChi}', '${e.taiKhoan != null ? e.taiKhoan.email : ''}', ${e.taiKhoan != null && e.taiKhoan.vaiTro != null ? e.taiKhoan.vaiTro.vaiTroID : 2}, ${e.trangThai})">
                                                <i class="fas fa-pen text-dark"></i>
                                            </button>
                                            <button type="button"
                                                    class="btn btn-sm btn-outline-secondary"
                                                    style="border-radius: 7px; border-color: #e2e8f0;"
                                                    title="Đặt lại mật khẩu"
                                                    onclick="openResetPassModal(${e.nhanVienID}, '${e.hoTen}', '${e.taiKhoan != null ? e.taiKhoan.tenDangNhap : ''}')">
                                                <i class="fas fa-key text-warning"></i>
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty employees}">
                                    <tr>
                                        <td colspan="11" class="text-center text-muted py-5">
                                            <i class="fas fa-users-slash fa-2x mb-2 d-block text-secondary"></i>
                                            Không tìm thấy nhân viên nào phù hợp với bộ lọc.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>

                    <!-- PHÂN TRANG -->
                    <div class="emp-footer">
                        <div class="d-flex align-items-center gap-2">
                            <select id="empPageSize" class="form-select form-select-sm" onchange="changeEmpPageSize(this.value)">
                                <option value="5" ${pageSize == 5 ? 'selected' : ''}>5</option>
                                <option value="10" ${pageSize == 10 ? 'selected' : ''}>10</option>
                                <option value="20" ${pageSize == 20 ? 'selected' : ''}>20</option>
                            </select>
                            <span class="small text-muted">
                                <c:choose>
                                    <c:when test="${totalItems > 0}">
                                        Hiển thị ${(currentPage - 1) * pageSize + 1}–${(currentPage * pageSize) > totalItems ? totalItems : (currentPage * pageSize)} / ${totalItems} nhân viên
                                    </c:when>
                                    <c:otherwise>Hiển thị 0 / 0 nhân viên</c:otherwise>
                                </c:choose>
                            </span>
                        </div>

                        <div class="d-flex align-items-center gap-1">
                            <c:set var="empFilterQs" value="${not empty keyword ? '&keyword='.concat(keyword) : ''}${selectedRoleId != null ? '&roleId='.concat(selectedRoleId) : ''}${not empty selectedGender ? '&gender='.concat(selectedGender) : ''}${selectedStatus != null ? '&status='.concat(selectedStatus ? '1' : '0') : ''}&pageSize=${pageSize}"/>
                            <a class="emp-pg-btn ${currentPage == 1 ? 'disabled' : ''}"
                               href="${pageContext.request.contextPath}/admin/employees?page=1${empFilterQs}" title="Trang đầu">«</a>
                            <a class="emp-pg-btn ${currentPage == 1 ? 'disabled' : ''}"
                               href="${pageContext.request.contextPath}/admin/employees?page=${currentPage - 1}${empFilterQs}" title="Trang trước">‹</a>

                            <c:forEach begin="${startPage}" end="${endPage}" var="p">
                                <a class="emp-pg-btn ${p == currentPage ? 'active' : ''}"
                                   href="${pageContext.request.contextPath}/admin/employees?page=${p}${empFilterQs}">${p}</a>
                            </c:forEach>

                            <a class="emp-pg-btn ${currentPage == totalPages ? 'disabled' : ''}"
                               href="${pageContext.request.contextPath}/admin/employees?page=${currentPage + 1}${empFilterQs}" title="Trang sau">›</a>
                            <a class="emp-pg-btn ${currentPage == totalPages ? 'disabled' : ''}"
                               href="${pageContext.request.contextPath}/admin/employees?page=${totalPages}${empFilterQs}" title="Trang cuối">»</a>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ==================== VIEW 2: THÊM NHÂN VIÊN MỚI ==================== -->
            <div id="empCreateView" class="d-none">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <div class="d-flex align-items-center gap-3">
                        <button type="button" onclick="showEmployeeListView()"
                                class="btn btn-sm btn-outline-secondary d-inline-flex align-items-center justify-content-center"
                                style="width: 36px; height: 36px; border-radius: 50%; border-color: #cbd5e1;" title="Quay lại danh sách">
                            <i class="fas fa-arrow-left"></i>
                        </button>
                        <div>
                            <h5 class="fw-bold mb-0 text-dark">Thêm nhân viên mới</h5>
                            <small class="text-muted">Tài khoản &amp; mật khẩu đăng nhập sẽ được tự động tạo và gửi về email nhân viên</small>
                        </div>
                    </div>
                </div>

                <form id="createEmployeeForm" action="${pageContext.request.contextPath}/admin/employees" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="create">
                    <input type="hidden" name="diaChi" id="create_diachi">
                    <div class="row g-4">
                        <div class="col-lg-3">
                            <div class="emp-card p-4 text-center">
                                <div class="d-flex justify-content-center mb-3">
                                    <div class="position-relative d-inline-block" style="cursor: pointer;"
                                         onclick="document.getElementById('create_avatar_file').click()" title="Chọn ảnh nhân viên">
                                        <div class="emp-avatar-lg" id="createAvatarInitials">NV</div>
                                        <img id="createAvatarImg" src="" alt="Avatar" class="emp-avatar-lg d-none" style="object-fit: cover;">
                                        <span class="position-absolute bottom-0 end-0 d-inline-flex align-items-center justify-content-center bg-white border rounded-circle shadow-sm"
                                              style="width: 28px; height: 28px; border-color: #cbd5e1;">
                                            <i class="fas fa-camera text-danger" style="font-size: 12px;"></i>
                                        </span>
                                    </div>
                                </div>
                                <input type="file" name="avatarFile" id="create_avatar_file" accept="image/*" class="d-none" onchange="previewCreateAvatar(this)">
                                <h6 class="fw-bold text-dark mb-1" id="createPreviewName">Nhân viên mới</h6>
                                <p class="small text-muted mb-2" id="createPreviewEmail">Chưa cập nhật email</p>
                                <button type="button" onclick="document.getElementById('create_avatar_file').click()"
                                        class="btn btn-sm btn-outline-secondary mb-2" style="border-radius: 8px; border-color: #cbd5e1; font-size: 12px;">
                                    <i class="fas fa-upload me-1"></i> Chọn ảnh nhân viên
                                </button>
                                <div>
                                    <span class="badge rounded-pill" style="background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; font-size: 11px;">
                                        <i class="fas fa-envelope me-1"></i>Tự động gửi tài khoản qua Email
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="col-lg-9">
                            <div class="emp-card p-4 mb-4">
                                <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
                                    <div>
                                        <div class="d-flex align-items-center gap-2">
                                            <i class="fas fa-user text-danger"></i>
                                            <span class="fw-bold text-dark" style="font-size: 15px;">Thông tin cơ bản</span>
                                        </div>
                                        <small class="text-muted">Họ tên, email, liên hệ và vai trò tài khoản.</small>
                                    </div>
                                    <button type="button" class="btn btn-sm btn-outline-danger fw-semibold"
                                            style="border-radius: 8px; border-color: #fecaca;"
                                            onclick="openCccdScanner('create')">
                                        <i class="bi bi-qr-code-scan me-1"></i> Quét mã QR CCCD
                                    </button>
                                </div>

                                <div id="create_cccd_feedback" class="alert alert-success py-2 px-3 small d-none mb-3" role="alert"></div>

                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Họ và tên <span class="text-danger">*</span></label>
                                        <input type="text" name="hoTen" id="create_hoten" class="form-control"
                                               style="height: 38px; border-radius: 8px; border-color: #cbd5e1;"
                                               placeholder="Nhập họ và tên" required>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Email <span class="text-danger">*</span></label>
                                        <input type="email" name="email" id="create_email" class="form-control"
                                               style="height: 38px; border-radius: 8px; border-color: #cbd5e1;"
                                               placeholder="Nhập email nhận tài khoản & mật khẩu" required>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Số điện thoại <span class="text-danger">*</span></label>
                                        <input type="text" name="soDienThoai" id="create_sdt" class="form-control"
                                               style="height: 38px; border-radius: 8px; border-color: #cbd5e1;"
                                               placeholder="Nhập số điện thoại" required>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Vai trò <span class="text-danger">*</span></label>
                                        <select name="vaiTroID" id="create_vaitro" class="form-select emp-create-select2" data-search-placeholder="Tìm vai trò...">
                                            <c:forEach var="r" items="${roles}">
                                                <option value="${r.vaiTroID}" ${r.maVaiTro == 'NV' ? 'selected' : ''}>${r.tenVaiTro}</option>
                                            </c:forEach>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Giới tính <span class="text-danger">*</span></label>
                                        <select name="gioiTinh" id="create_gioitinh" class="form-select emp-create-select2" data-search-placeholder="Chọn giới tính...">
                                            <option value="Nam" selected>Nam</option>
                                            <option value="Nữ">Nữ</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Ngày sinh</label>
                                        <input type="text" id="create_ngaysinh_display" class="form-control"
                                               style="height: 38px; border-radius: 8px; border-color: #cbd5e1; background: #fff;"
                                               placeholder="dd/mm/yyyy">
                                        <input type="hidden" name="ngaySinh" id="create_ngaysinh">
                                    </div>
                                </div>
                            </div>

                            <div class="emp-card p-4 mb-4">
                                <div class="d-flex align-items-center gap-2 mb-3">
                                    <i class="fas fa-map-marker-alt text-danger"></i>
                                    <span class="fw-bold text-dark" style="font-size: 15px;">Địa chỉ</span>
                                </div>
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Tỉnh/Thành phố</label>
                                        <select name="tinhThanh" id="create_province" class="form-select emp-create-select2" data-search-placeholder="Tìm tỉnh/thành phố...">
                                            <option value="">Chọn tỉnh thành</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label small fw-semibold text-dark">Xã/Phường/Thị trấn</label>
                                        <select name="phuongXa" id="create_ward" class="form-select emp-create-select2" data-search-placeholder="Tìm xã/phường...">
                                            <option value="">Chọn xã phường</option>
                                        </select>
                                    </div>
                                    <div class="col-12">
                                        <label class="form-label small fw-semibold text-dark">Địa chỉ cụ thể</label>
                                        <input type="text" name="diaChiChiTiet" id="create_diachi_detail" class="form-control"
                                               style="height: 38px; border-radius: 8px; border-color: #cbd5e1;"
                                               placeholder="Nhập địa chỉ cụ thể (số nhà, tên đường...)">
                                    </div>
                                </div>
                            </div>

                            <div class="d-flex align-items-center gap-2">
                                <button type="submit" class="btn btn-danger fw-semibold px-4" style="height: 40px; border-radius: 8px;">
                                    <i class="fas fa-user-plus me-1"></i> Tạo nhân viên &amp; Gửi Email
                                </button>
                                <button type="button" onclick="showEmployeeListView()"
                                        class="btn btn-outline-secondary fw-semibold px-4"
                                        style="height: 40px; border-radius: 8px; border-color: #cbd5e1;">
                                    Hủy
                                </button>
                            </div>
                        </div>
                    </div>
                </form>
            </div>

        </main>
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

<!-- jQuery, Bootstrap, Select2 & Flatpickr -->
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/flatpickr"></script>
<script src="https://cdn.jsdelivr.net/npm/flatpickr/dist/l10n/vn.js"></script>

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

        if (info.hoTen && hoTenEl) {
            hoTenEl.value = info.hoTen;
            hoTenEl.dispatchEvent(new Event('input'));
        }
        if (info.ngaySinh && ngaySinhEl) {
            ngaySinhEl.value = info.ngaySinh;
            if (prefix === 'create_' && window.createBirthPicker) {
                window.createBirthPicker.setDate(info.ngaySinh, false, 'Y-m-d');
            }
        }
        if (info.gioiTinh && gioiTinhEl) {
            gioiTinhEl.value = info.gioiTinh;
            if (window.jQuery && jQuery.fn.select2) {
                jQuery(gioiTinhEl).trigger('change');
            }
        }
        if (info.diaChi && diaChiEl) {
            diaChiEl.value = info.diaChi;
            const detailEl = document.getElementById('create_diachi_detail');
            if (prefix === 'create_' && detailEl) detailEl.value = info.diaChi;
        }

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
                // Giữ trạng thái cuộn của modal sửa nếu đang mở
                const editModalEl = document.getElementById('modalEditEmployee');
                const editOpen = editModalEl && editModalEl.classList.contains('show');
                if (editOpen) {
                    document.body.classList.add('modal-open');
                }
            });
        }

        // Khởi tạo avatar chữ cái đầu cho bảng danh sách
        document.querySelectorAll('.emp-initials-target').forEach(function(el) {
            el.textContent = computeInitials(el.getAttribute('data-fullname') || '');
        });

        // Khởi tạo Select2 cho bộ lọc danh sách & form tạo mới
        initEmpSelect2('.emp-select2');
        initEmpSelect2('.emp-create-select2');

        // Khởi tạo Flatpickr ngày sinh (có dropdown tháng + ô nhập/chọn năm)
        if (window.flatpickr) {
            window.createBirthPicker = flatpickr('#create_ngaysinh_display', {
                locale: 'vn',
                dateFormat: 'd/m/Y',
                monthSelectorType: 'dropdown',
                allowInput: true,
                maxDate: 'today',
                onChange: function(selectedDates, dateStr) {
                    const hidden = document.getElementById('create_ngaysinh');
                    if (hidden) {
                        hidden.value = selectedDates.length ? flatpickr.formatDate(selectedDates[0], 'Y-m-d') : '';
                    }
                }
            });
        }

        // Live preview họ tên & email trên card Avatar khi tạo mới
        const createNameInput = document.getElementById('create_hoten');
        const createEmailInput = document.getElementById('create_email');
        if (createNameInput) {
            createNameInput.addEventListener('input', function() {
                const val = (this.value || '').trim();
                document.getElementById('createAvatarInitials').textContent = val ? computeInitials(val) : 'NV';
                document.getElementById('createPreviewName').textContent = val || 'Nhân viên mới';
            });
        }
        if (createEmailInput) {
            createEmailInput.addEventListener('input', function() {
                const val = (this.value || '').trim();
                document.getElementById('createPreviewEmail').textContent = val || 'Chưa cập nhật email';
            });
        }

        // Tải danh sách Tỉnh/Thành phố & Phường/Xã
        loadVietnamProvinces();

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

    function previewCreateAvatar(input) {
        const initialsEl = document.getElementById('createAvatarInitials');
        const imgEl = document.getElementById('createAvatarImg');
        if (!initialsEl || !imgEl) return;
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                imgEl.src = e.target.result;
                imgEl.classList.remove('d-none');
                initialsEl.classList.add('d-none');
            };
            reader.readAsDataURL(input.files[0]);
        } else {
            imgEl.src = '';
            imgEl.classList.add('d-none');
            initialsEl.classList.remove('d-none');
        }
    }

    function computeInitials(fullName) {
        const parts = (fullName || '').trim().split(/\s+/).filter(Boolean);
        if (parts.length === 0) return 'NV';
        if (parts.length === 1) return parts[0].substring(0, 2).toUpperCase();
        return (parts[0].charAt(0) + parts[parts.length - 1].charAt(0)).toUpperCase();
    }

    function initEmpSelect2(selector) {
        if (!(window.jQuery && jQuery.fn.select2)) return;
        jQuery(selector).each(function() {
            const $el = jQuery(this);
            if ($el.hasClass('select2-hidden-accessible')) {
                $el.select2('destroy');
            }
            $el.select2({
                width: '100%',
                minimumResultsForSearch: 0,
                language: {
                    noResults: function() { return 'Không tìm thấy kết quả'; }
                }
            }).on('select2:open', function() {
                const placeholder = $el.data('search-placeholder') || 'Tìm kiếm...';
                setTimeout(function() {
                    const searchInput = document.querySelector('.select2-container--open .select2-search__field');
                    if (searchInput) searchInput.setAttribute('placeholder', placeholder);
                }, 0);
            });
        });
    }

    function submitEmpFilter(page) {
        const pageInput = document.getElementById('filterPageInput');
        if (pageInput) pageInput.value = page || 1;
        const form = document.getElementById('empFilterForm');
        if (form) form.submit();
    }

    function exportEmployeesExcel() {
        const params = new URLSearchParams();
        params.set('action', 'export-excel');
        const kw = (document.getElementById('filterKeyword') && document.getElementById('filterKeyword').value || '').trim();
        const roleId = (document.getElementById('filterRoleId') && document.getElementById('filterRoleId').value || '').trim();
        const gender = (document.getElementById('filterGender') && document.getElementById('filterGender').value || '').trim();
        const status = (document.getElementById('filterStatus') && document.getElementById('filterStatus').value || '').trim();
        if (kw) params.set('keyword', kw);
        if (roleId) params.set('roleId', roleId);
        if (gender) params.set('gender', gender);
        if (status) params.set('status', status);
        window.location.href = '${pageContext.request.contextPath}/admin/employees?' + params.toString();
    }

    function changeEmpPageSize(size) {
        const sizeInput = document.getElementById('filterPageSizeInput');
        if (sizeInput) sizeInput.value = size || 5;
        submitEmpFilter(1);
    }

    function showCreateEmployeeView() {
        document.getElementById('empListView').classList.add('d-none');
        document.getElementById('empCreateView').classList.remove('d-none');
        const fb = document.getElementById('create_cccd_feedback');
        if (fb) fb.classList.add('d-none');
        initEmpSelect2('.emp-create-select2');
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    function showEmployeeListView() {
        document.getElementById('empCreateView').classList.add('d-none');
        document.getElementById('empListView').classList.remove('d-none');
        window.scrollTo({ top: 0, behavior: 'smooth' });
    }

    function loadVietnamProvinces() {
        const provinceSelect = document.getElementById('create_province');
        const wardSelect = document.getElementById('create_ward');
        if (!provinceSelect || !wardSelect) return;

        const fallbackProvinces = [
            'Thành phố Hà Nội', 'Thành phố Hồ Chí Minh', 'Thành phố Đà Nẵng',
            'Thành phố Hải Phòng', 'Thành phố Cần Thơ', 'Tỉnh Phú Thọ',
            'Tỉnh Bắc Ninh', 'Tỉnh Hải Dương', 'Tỉnh Hưng Yên',
            'Tỉnh Quảng Ninh', 'Tỉnh Nghệ An', 'Tỉnh Thanh Hóa',
            'Tỉnh Bình Dương', 'Tỉnh Đồng Nai'
        ];

        fetch('https://provinces.open-api.vn/api/p/')
            .then(function(res) { return res.ok ? res.json() : Promise.reject(); })
            .then(function(list) {
                provinceSelect.innerHTML = '<option value="">Chọn tỉnh thành</option>';
                list.forEach(function(p) {
                    const opt = document.createElement('option');
                    opt.value = p.name;
                    opt.textContent = p.name;
                    opt.setAttribute('data-code', p.code);
                    provinceSelect.appendChild(opt);
                });
                initEmpSelect2('#create_province');
            })
            .catch(function() {
                provinceSelect.innerHTML = '<option value="">Chọn tỉnh thành</option>';
                fallbackProvinces.forEach(function(name) {
                    const opt = document.createElement('option');
                    opt.value = name;
                    opt.textContent = name;
                    provinceSelect.appendChild(opt);
                });
                initEmpSelect2('#create_province');
            });

        jQuery('#create_province').on('change', function() {
            const selectedOpt = this.options[this.selectedIndex];
            const code = selectedOpt ? selectedOpt.getAttribute('data-code') : null;
            wardSelect.innerHTML = '<option value="">Chọn xã phường</option>';
            if (!code) {
                initEmpSelect2('#create_ward');
                return;
            }
            fetch('https://provinces.open-api.vn/api/p/' + code + '?depth=3')
                .then(function(res) { return res.ok ? res.json() : Promise.reject(); })
                .then(function(data) {
                    const districts = data && data.districts ? data.districts : [];
                    districts.forEach(function(d) {
                        const wards = d.wards || [];
                        wards.forEach(function(w) {
                            const opt = document.createElement('option');
                            opt.value = w.name + ', ' + d.name;
                            opt.textContent = w.name + ' (' + d.name + ')';
                            wardSelect.appendChild(opt);
                        });
                    });
                    initEmpSelect2('#create_ward');
                })
                .catch(function() {
                    initEmpSelect2('#create_ward');
                });
        });
    }
</script>
</body>
</html>
