<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!-- Khôi phục theme Sáng/Tối & trạng thái Sidebar ngay lập tức (chống nháy giao diện) -->
<style>
    /* Fallback đảm bảo dropdown không bao giờ bị trôi kể cả trước khi CSS ngoài load xong */
    .dx-user-dropdown { display: none; position: absolute; right: 0; top: calc(100% + 8px); z-index: 1050; }
    .dx-user-dropdown.show { display: block; }
    .dx-sidebar-backdrop { display: none; }
</style>
<script>
    (function() {
        try {
            if (localStorage.getItem('dx_theme') === 'dark') {
                document.documentElement.classList.add('dark');
            }
            if (localStorage.getItem('dx_sidebar_collapsed') === '1' && window.innerWidth >= 992) {
                var sb = document.getElementById('accordionSidebar');
                if (sb) sb.classList.add('dx-collapsed');
            }
        } catch(e) {}
    })();
</script>

<c:set var="isStaffHeader" value="${sessionScope.role == 'NV' || sessionScope.role == 'STAFF'}"/>
<c:set var="displayUsername" value="${not empty sessionScope.username ? sessionScope.username : 'Quản trị viên'}"/>
<c:set var="displayRoleName" value="${not empty sessionScope.roleName ? sessionScope.roleName : 'Quản lý'}"/>
<c:set var="avatarLetter" value="${fn:toUpperCase(fn:substring(displayUsername, 0, 2))}"/>
<c:set var="hUri" value="${pageContext.request.requestURI}"/>
<c:set var="dxPageTitle" value="Shoe Shop"/>
<c:choose>
    <c:when test="${hUri.contains('/pos')}"><c:set var="dxPageTitle" value="Bán hàng tại quầy"/></c:when>
    <c:when test="${hUri.contains('/dashboard')}"><c:set var="dxPageTitle" value="Thống kê & Báo cáo"/></c:when>
    <c:when test="${hUri.contains('/product')}"><c:set var="dxPageTitle" value="Quản lý sản phẩm"/></c:when>
    <c:when test="${hUri.contains('/invoice')}"><c:set var="dxPageTitle" value="Quản lý hóa đơn"/></c:when>
    <c:when test="${hUri.contains('/customer')}"><c:set var="dxPageTitle" value="Quản lý khách hàng"/></c:when>
    <c:when test="${hUri.contains('/voucher')}"><c:set var="dxPageTitle" value="Phiếu giảm giá"/></c:when>
    <c:when test="${hUri.contains('/employee')}"><c:set var="dxPageTitle" value="Quản lý nhân viên"/></c:when>
    <c:when test="${hUri.contains('/payment-method')}"><c:set var="dxPageTitle" value="Phương thức thanh toán"/></c:when>
    <c:when test="${hUri.contains('/brand')}"><c:set var="dxPageTitle" value="Thuộc tính / Thương hiệu"/></c:when>
    <c:when test="${hUri.contains('/material')}"><c:set var="dxPageTitle" value="Thuộc tính / Chất liệu"/></c:when>
    <c:when test="${hUri.contains('/color')}"><c:set var="dxPageTitle" value="Thuộc tính / Màu sắc"/></c:when>
    <c:when test="${hUri.contains('/size')}"><c:set var="dxPageTitle" value="Thuộc tính / Kích cỡ"/></c:when>
    <c:when test="${hUri.contains('/sole')}"><c:set var="dxPageTitle" value="Thuộc tính / Đế giày"/></c:when>
    <c:when test="${hUri.contains('/usage-purpose')}"><c:set var="dxPageTitle" value="Thuộc tính / Mục đích sử dụng"/></c:when>
</c:choose>

<!-- Sticky Glass Header (Chuẩn ảnh mẫu: nút menu tròn + Tiêu đề trang | POS pill • + Sáng/Tối + User pill) -->
<nav class="navbar navbar-expand topbar sticky-top d-flex align-items-center justify-content-between">

    <!-- Bên trái: Toggle Sidebar + Tiêu đề trang động -->
    <div class="d-flex align-items-center" style="gap: 12px;">
        <!-- Mobile menu button -->
        <button type="button" class="dx-icon-btn d-lg-none" onclick="dxToggleMobileSidebar()" title="Mở menu">
            <i class="fas fa-bars"></i>
        </button>

        <!-- Desktop collapse button -->
        <button type="button" class="dx-icon-btn d-none d-lg-inline-flex" onclick="dxToggleSidebarCollapse()" title="Thu gọn / Mở rộng menu">
            <i class="fas fa-bars" id="dxCollapseIcon"></i>
        </button>

        <!-- Dynamic Page Title (như ảnh mẫu) -->
        <div class="dx-header-pill d-none d-sm-inline-flex">
            <span>${dxPageTitle}</span>
        </div>
    </div>

    <!-- Bên phải: Quick POS pill + Dark/Light Mode + User Menu -->
    <div class="d-flex align-items-center" style="gap: 10px;">
        <!-- Quick POS Pill Link (giống nút Ca làm việc • trong ảnh) -->
        <a href="${pageContext.request.contextPath}${isStaffHeader ? '/nhan-vien/pos' : '/admin/pos'}" class="dx-header-pos-btn">
            <i class="fas fa-cash-register" style="color: var(--dx-primary);"></i>
            <span class="d-none d-md-inline">Bán hàng POS</span>
            <span class="dx-pos-dot"></span>
        </a>

        <!-- Dark / Light Mode Toggle -->
        <button type="button" class="dx-icon-btn" onclick="dxToggleTheme()" title="Chuyển chế độ Sáng / Tối">
            <i class="fas fa-sun" id="dxThemeIcon"></i>
        </button>

        <!-- User Menu (Chuẩn DropX user-menu.tsx) -->
        <div class="position-relative" id="dxUserMenuRoot">
            <button type="button" class="dx-user-trigger" id="dxUserMenuBtn" onclick="dxToggleUserMenu(event)">
                <span class="dx-user-avatar">${avatarLetter}</span>
                <span class="d-none d-md-flex flex-column text-left" style="line-height: 1.15;">
                    <span style="font-size: 12.5px; font-weight: 600; color: var(--dx-fg);">${displayUsername}</span>
                    <span style="font-size: 10.5px; color: var(--dx-muted-fg); display: inline-flex; align-items: center; gap: 4px;">
                        <i class="fas fa-shield-alt" style="color: #10b981; font-size: 10px;"></i> ${displayRoleName}
                    </span>
                </span>
                <i class="fas fa-chevron-down d-none d-sm-inline" style="font-size: 10px; color: var(--dx-muted-fg); margin-left: 2px;"></i>
            </button>

            <div class="dx-user-dropdown" id="dxUserDropdown">
                <div style="padding: 8px 10px 10px; border-bottom: 1px solid var(--dx-border); margin-bottom: 4px;">
                    <div style="font-size: 13.5px; font-weight: 600; color: var(--dx-fg);">${displayUsername}</div>
                    <div style="font-size: 11.5px; color: var(--dx-muted-fg);">Vai trò: ${displayRoleName}</div>
                </div>
                <a class="dx-user-dropdown-item" href="${pageContext.request.contextPath}${isStaffHeader ? '/nhan-vien/dashboard' : '/admin/dashboard'}">
                    <i class="fas fa-chart-pie" style="color: var(--dx-muted-fg); width: 16px;"></i> Tổng quan hệ thống
                </a>
                <a class="dx-user-dropdown-item" href="${pageContext.request.contextPath}${isStaffHeader ? '/nhan-vien/pos' : '/admin/pos'}">
                    <i class="fas fa-cash-register" style="color: var(--dx-primary); width: 16px;"></i> Màn hình bán hàng POS
                </a>
                <div style="border-top: 1px solid var(--dx-border); margin: 4px 0;"></div>
                <button type="button" class="dx-user-dropdown-item text-danger" onclick="dxOpenLogoutModal()">
                    <i class="fas fa-sign-out-alt" style="width: 16px;"></i> Đăng xuất
                </button>
            </div>
        </div>
    </div>
</nav>
<!-- End of DropX Header -->

<!-- Global Bootstrap Toast Notifications -->
<jsp:include page="/WEB-INF/views/admin/layout/toast.jsp"/>

<!-- Logout Modal (Hỗ trợ cả Bootstrap 4 & Bootstrap 5) -->
<div class="modal fade" id="logoutModal" tabindex="-1" role="dialog" aria-labelledby="logoutModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" role="document" style="max-width: 420px;">
        <div class="modal-content">
            <div class="modal-header py-3 px-4">
                <h5 class="modal-title fw-bold font-weight-bold mb-0" id="logoutModalLabel" style="font-size: 16px;">
                    <i class="fas fa-sign-out-alt text-danger mr-2 me-2"></i>Xác nhận đăng xuất
                </h5>
                <button type="button" class="btn-close close" data-bs-dismiss="modal" data-dismiss="modal" aria-label="Close" onclick="dxCloseLogoutModal()">
                    <span aria-hidden="true" class="d-none">×</span>
                </button>
            </div>
            <div class="modal-body px-4 py-3" style="font-size: 14px; color: var(--dx-muted-fg);">
                Bạn có chắc chắn muốn kết thúc phiên làm việc hiện tại và đăng xuất không?
            </div>
            <div class="modal-footer px-4 py-2 d-flex justify-content-end" style="gap: 8px;">
                <button class="btn btn-outline-secondary btn-sm px-3" type="button" data-bs-dismiss="modal" data-dismiss="modal" onclick="dxCloseLogoutModal()">Hủy bỏ</button>
                <form action="${pageContext.request.contextPath}/logout" method="post" class="d-inline m-0">
                    <button type="submit" class="btn btn-danger btn-sm fw-bold font-weight-bold px-3">Đăng xuất</button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- DropX UI Controller Script (Hoạt động độc lập với Bootstrap 4 & Bootstrap 5) -->
<script>
    function dxSyncThemeIcon() {
        var icon = document.getElementById('dxThemeIcon');
        if (!icon) return;
        if (document.documentElement.classList.contains('dark')) {
            icon.className = 'fas fa-sun';
            icon.style.color = '#f59e0b';
        } else {
            icon.className = 'fas fa-moon';
            icon.style.color = '';
        }
    }

    function dxToggleTheme() {
        var isDark = document.documentElement.classList.toggle('dark');
        try { localStorage.setItem('dx_theme', isDark ? 'dark' : 'light'); } catch(e) {}
        dxSyncThemeIcon();
    }

    function dxToggleFullscreen() {
        var icon = document.getElementById('dxFullscreenIcon');
        if (!document.fullscreenElement) {
            document.documentElement.requestFullscreen && document.documentElement.requestFullscreen();
            if (icon) icon.className = 'fas fa-compress';
        } else {
            document.exitFullscreen && document.exitFullscreen();
            if (icon) icon.className = 'fas fa-expand';
        }
    }

    function dxToggleSidebarCollapse() {
        var sb = document.getElementById('accordionSidebar');
        if (!sb) return;
        var collapsed = sb.classList.toggle('dx-collapsed');
        sb.classList.toggle('toggled', collapsed);
        try { localStorage.setItem('dx_sidebar_collapsed', collapsed ? '1' : '0'); } catch(e) {}
    }

    function dxToggleMobileSidebar() {
        var sb = document.getElementById('accordionSidebar');
        var bd = document.getElementById('dxSidebarBackdrop');
        if (sb) sb.classList.toggle('dx-mobile-open');
        if (bd) bd.classList.toggle('show');
    }

    function dxCloseMobileSidebar() {
        var sb = document.getElementById('accordionSidebar');
        var bd = document.getElementById('dxSidebarBackdrop');
        if (sb) sb.classList.remove('dx-mobile-open');
        if (bd) bd.classList.remove('show');
    }

    function dxToggleSubmenu(targetId, triggerEl) {
        var sb = document.getElementById('accordionSidebar');
        if (sb && sb.classList.contains('dx-collapsed')) {
            sb.classList.remove('dx-collapsed', 'toggled');
            try { localStorage.setItem('dx_sidebar_collapsed', '0'); } catch(e) {}
        }
        var target = document.getElementById(targetId);
        if (!target) return;
        var isOpen = target.classList.toggle('show');
        if (triggerEl) {
            triggerEl.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
            triggerEl.classList.toggle('collapsed', !isOpen);
        }
    }

    function dxToggleUserMenu(e) {
        if (e) e.stopPropagation();
        var dd = document.getElementById('dxUserDropdown');
        if (dd) dd.classList.toggle('show');
    }

    function dxOpenLogoutModal() {
        var dd = document.getElementById('dxUserDropdown');
        if (dd) dd.classList.remove('show');
        var modalEl = document.getElementById('logoutModal');
        if (!modalEl) return;
        if (window.bootstrap && window.bootstrap.Modal) {
            window.bootstrap.Modal.getOrCreateInstance(modalEl).show();
        } else if (window.jQuery && window.jQuery.fn && window.jQuery.fn.modal) {
            window.jQuery('#logoutModal').modal('show');
        } else {
            modalEl.classList.add('show');
            modalEl.style.display = 'block';
        }
    }

    function dxCloseLogoutModal() {
        var modalEl = document.getElementById('logoutModal');
        if (!modalEl) return;
        if (window.bootstrap && window.bootstrap.Modal) {
            var inst = window.bootstrap.Modal.getInstance(modalEl);
            if (inst) inst.hide();
        } else if (window.jQuery && window.jQuery.fn && window.jQuery.fn.modal) {
            window.jQuery('#logoutModal').modal('hide');
        } else {
            modalEl.classList.remove('show');
            modalEl.style.display = 'none';
        }
    }

    document.addEventListener('click', function(e) {
        var root = document.getElementById('dxUserMenuRoot');
        var dd = document.getElementById('dxUserDropdown');
        if (dd && root && !root.contains(e.target)) {
            dd.classList.remove('show');
        }
    });

    document.addEventListener('DOMContentLoaded', dxSyncThemeIcon);
</script>
