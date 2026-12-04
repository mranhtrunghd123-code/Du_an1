<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="reqUri" value="${pageContext.request.requestURI}"/>
<c:set var="isCatalogActive" value="${reqUri.contains('/brand') || reqUri.contains('/color') || reqUri.contains('/material') || reqUri.contains('/size') || reqUri.contains('/sole') || reqUri.contains('/usage-purpose')}"/>

<!-- Backdrop cho mobile -->
<div class="dx-sidebar-backdrop" id="dxSidebarBackdrop" onclick="dxCloseMobileSidebar()"></div>

<!-- DropX Admin Sidebar -->
<ul class="navbar-nav sidebar dx-sidebar accordion" id="accordionSidebar">

    <!-- Brand Header (Chuẩn LogoMark DropX) -->
    <a class="sidebar-brand" href="${pageContext.request.contextPath}/admin/dashboard">
        <span class="dx-logo-box">
            <i class="fas fa-shoe-prints"></i>
        </span>
        <div class="dx-brand-text">
            <span class="dx-brand-title">Shoe Shop</span>
            <span class="dx-brand-sub">Admin Pro</span>
        </div>
    </a>

    <div class="dx-sidebar-nav">
        <!-- TỔNG QUAN -->
        <div class="sidebar-heading">Tổng quan</div>

        <li class="nav-item ${reqUri.contains('/dashboard') || reqUri.contains('/statistic') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard" title="Thống kê & Báo cáo">
                <i class="fas fa-chart-line"></i>
                <span>Thống kê & Báo cáo</span>
            </a>
        </li>

        <!-- BÁN HÀNG & GIAO DỊCH -->
        <div class="sidebar-heading">Bán hàng & Giao dịch</div>

        <li class="nav-item ${reqUri.contains('/pos') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/pos" title="Bán hàng tại quầy">
                <i class="fas fa-cash-register"></i>
                <span>Bán hàng tại quầy</span>
            </a>
        </li>

        <li class="nav-item ${reqUri.contains('/invoice') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/invoices" title="Quản lý hóa đơn">
                <i class="fas fa-file-invoice-dollar"></i>
                <span>Quản lý hóa đơn</span>
            </a>
        </li>

        <!-- SẢN PHẨM -->
        <div class="sidebar-heading">Sản phẩm</div>

        <li class="nav-item ${reqUri.contains('/product') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/products" title="Quản lý sản phẩm">
                <i class="fas fa-box-open"></i>
                <span>Quản lý sản phẩm</span>
            </a>
        </li>

        <li class="nav-item ${isCatalogActive ? 'active' : ''}">
            <a class="nav-link ${isCatalogActive ? '' : 'collapsed'}"
               href="javascript:void(0)"
               id="dxCatalogToggle"
               onclick="dxToggleSubmenu('collapseCategories', this)"
               aria-expanded="${isCatalogActive ? 'true' : 'false'}"
               aria-controls="collapseCategories"
               title="Thuộc tính sản phẩm">
                <i class="fas fa-layer-group"></i>
                <span>Thuộc tính sản phẩm</span>
                <i class="fas fa-chevron-down dx-chevron"></i>
            </a>
            <div id="collapseCategories" class="collapse ${isCatalogActive ? 'show' : ''}">
                <div class="dx-submenu collapse-inner">
                    <a class="collapse-item ${reqUri.contains('/brand') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/brands">
                        <i class="fas fa-award"></i> Thương hiệu
                    </a>
                    <a class="collapse-item ${reqUri.contains('/material') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/materials">
                        <i class="fas fa-cube"></i> Chất liệu
                    </a>
                    <a class="collapse-item ${reqUri.contains('/color') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/colors">
                        <i class="fas fa-palette"></i> Màu sắc
                    </a>
                    <a class="collapse-item ${reqUri.contains('/size') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/sizes">
                        <i class="fas fa-ruler-combined"></i> Kích cỡ
                    </a>
                    <a class="collapse-item ${reqUri.contains('/sole') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/soles">
                        <i class="fas fa-shoe-prints"></i> Đế giày
                    </a>
                    <a class="collapse-item ${reqUri.contains('/usage-purpose') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/usage-purposes">
                        <i class="fas fa-bullseye"></i> Mục đích SD
                    </a>
                </div>
            </div>
        </li>

        <!-- KHÁCH HÀNG & KHUYẾN MÃI -->
        <div class="sidebar-heading">Khách hàng & Khuyến mãi</div>

        <li class="nav-item ${reqUri.contains('/customer') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/customers" title="Quản lý khách hàng">
                <i class="fas fa-users"></i>
                <span>Quản lý khách hàng</span>
            </a>
        </li>

        <li class="nav-item ${reqUri.contains('/voucher') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/vouchers" title="Phiếu giảm giá (Voucher)">
                <i class="fas fa-tags"></i>
                <span>Phiếu giảm giá</span>
            </a>
        </li>

        <!-- HỆ THỐNG & CẤU HÌNH -->
        <div class="sidebar-heading">Hệ thống & Cấu hình</div>

        <li class="nav-item ${reqUri.contains('/employee') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/admin/employees" title="Quản lý nhân viên">
                <i class="fas fa-user-tie"></i>
                <span>Quản lý nhân viên</span>
            </a>
        </li>
    </div>

</ul>
<!-- End of DropX Sidebar -->
