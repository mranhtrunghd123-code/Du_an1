<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!-- Topbar (Sticky Cố Định Ở Đầu Trang Khi Cuộn Chuột) -->
<nav class="navbar navbar-expand navbar-light bg-white topbar mb-4 sticky-top shadow-sm">

    <!-- Sidebar Toggle (Topbar) -->
    <button id="sidebarToggleTop" class="btn btn-link d-md-none rounded-circle mr-3">
        <i class="fa fa-bars"></i>
    </button>

    <!-- Topbar Brand / Title -->
    <div class="d-none d-sm-inline-block form-inline mr-auto ml-md-3 my-2 my-md-0 mw-100">
        <span class="text-gray-700 font-weight-bold" style="font-size: 15px;">
            <i class="fas fa-store text-primary mr-1"></i> Hệ Thống Quản Lý Cửa Hàng Giày - Shoe Shop
        </span>
    </div>

    <!-- Topbar Navbar -->
    <ul class="navbar-nav ml-auto">

        <!-- Quick POS Link -->
        <li class="nav-item my-auto mr-3">
            <c:set var="isStaffHeader" value="${sessionScope.role == 'NV' || sessionScope.role == 'STAFF'}"/>
            <a href="${pageContext.request.contextPath}${isStaffHeader ? '/nhan-vien/pos' : '/admin/pos'}" class="btn btn-sm btn-warning font-weight-bold shadow-sm">
                <i class="fas fa-cash-register fa-sm mr-1"></i> Bán hàng POS
            </a>
        </li>

        <div class="topbar-divider d-none d-sm-block"></div>

        <!-- Nav Item - User Information -->
        <li class="nav-item dropdown no-arrow">
            <a class="nav-link dropdown-toggle" href="#" id="userDropdown" role="button"
                data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
                <span class="mr-2 d-none d-lg-inline text-gray-700 small font-weight-bold">
                    ${not empty sessionScope.username ? sessionScope.username : 'Quản trị viên'}
                    <span class="badge badge-primary ml-1">${not empty sessionScope.roleName ? sessionScope.roleName : 'Quản lý'}</span>
                </span>
                <img class="img-profile rounded-circle"
                     src="${pageContext.request.contextPath}/assets/img/undraw_profile.svg"
                     alt="Profile" width="32" height="32"
                     onerror="this.src='https://ui-avatars.com/api/?name=${sessionScope.username}&background=4e73df&color=fff'">
            </a>
            <!-- Dropdown - User Information -->
            <div class="dropdown-menu dropdown-menu-right shadow animated--grow-in"
                aria-labelledby="userDropdown">
                <div class="dropdown-header">Thông tin tài khoản:</div>
                <a class="dropdown-item" href="#">
                    <i class="fas fa-user fa-sm fa-fw mr-2 text-gray-400"></i>
                    ${sessionScope.username}
                </a>
                <a class="dropdown-item" href="#">
                    <i class="fas fa-id-badge fa-sm fa-fw mr-2 text-gray-400"></i>
                    Vai trò: ${sessionScope.roleName}
                </a>
                <div class="dropdown-divider"></div>
                <a class="dropdown-item text-danger" href="#" data-toggle="modal" data-target="#logoutModal">
                    <i class="fas fa-sign-out-alt fa-sm fa-fw mr-2 text-danger"></i>
                    Đăng xuất
                </a>
            </div>
        </li>

    </ul>

</nav>
<!-- End of Topbar -->

<!-- Global Bootstrap Toast Notifications -->
<jsp:include page="/WEB-INF/views/admin/layout/toast.jsp"/>

<!-- Logout Modal-->
<div class="modal fade" id="logoutModal" tabindex="-1" role="dialog" aria-labelledby="logoutModalLabel"
    aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title font-weight-bold text-gray-900" id="logoutModalLabel">Xác nhận đăng xuất</h5>
                <button class="close" type="button" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">×</span>
                </button>
            </div>
            <div class="modal-body">Bạn có chắc chắn muốn kết thúc phiên làm việc và đăng xuất không?</div>
            <div class="modal-footer">
                <button class="btn btn-secondary" type="button" data-dismiss="modal">Hủy bỏ</button>
                <form action="${pageContext.request.contextPath}/logout" method="post" class="d-inline">
                    <button type="submit" class="btn btn-danger font-weight-bold">Đăng xuất</button>
                </form>
            </div>
        </div>
    </div>
</div>
