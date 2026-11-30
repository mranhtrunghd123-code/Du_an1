<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!-- Sidebar -->
<ul class="navbar-nav bg-gradient-primary sidebar sidebar-dark accordion" id="accordionSidebar">

    <!-- Sidebar - Brand -->
    <a class="sidebar-brand d-flex align-items-center justify-content-center" href="${pageContext.request.contextPath}/admin/dashboard">
        <div class="sidebar-brand-icon rotate-n-15">
            <i class="fas fa-shoe-prints"></i>
        </div>
        <div class="sidebar-brand-text mx-3">SHOE SHOP <sup>PRO</sup></div>
    </a>

    <!-- Divider -->
    <hr class="sidebar-divider my-0">

    <!-- Heading: TỔNG QUAN -->
    <div class="sidebar-heading mt-2">
        Tổng quan
    </div>

    <!-- Nav Item - Dashboard / Thống kê & Báo cáo -->
    <li class="nav-item ${pageContext.request.requestURI.endsWith('/dashboard') || pageContext.request.requestURI.contains('/statistic') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">
            <i class="fas fa-fw fa-chart-line"></i>
            <span>Thống kê & Báo cáo</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider">

    <!-- Heading: BÁN HÀNG -->
    <div class="sidebar-heading">
        Bán hàng & Giao dịch
    </div>

    <!-- Nav Item - POS (Bán hàng) -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/pos') ? 'active' : ''}">
        <a class="nav-link font-weight-bold" href="${pageContext.request.contextPath}/admin/pos" style="color: #ffe600;">
            <i class="fas fa-fw fa-cash-register" style="color: #ffe600;"></i>
            <span>Bán hàng tại quầy (POS)</span>
        </a>
    </li>

    <!-- Nav Item - Quản lý hóa đơn -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/invoice') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/invoices">
            <i class="fas fa-fw fa-file-invoice-dollar"></i>
            <span>Quản lý hóa đơn</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider">

    <!-- Heading: SẢN PHẨM -->
    <div class="sidebar-heading">
        Sản phẩm
    </div>

    <!-- Nav Item - Sản phẩm -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/product') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/products">
            <i class="fas fa-fw fa-box-open"></i>
            <span>Quản lý sản phẩm</span>
        </a>
    </li>

    <!-- Nav Item - Quản lý danh mục (Accordion Menu) -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/brand') || pageContext.request.requestURI.contains('/color') || pageContext.request.requestURI.contains('/material') || pageContext.request.requestURI.contains('/size') || pageContext.request.requestURI.contains('/sole') || pageContext.request.requestURI.contains('/usage-purpose') ? 'active' : ''}">
        <a class="nav-link ${pageContext.request.requestURI.contains('/brand') || pageContext.request.requestURI.contains('/color') || pageContext.request.requestURI.contains('/material') || pageContext.request.requestURI.contains('/size') || pageContext.request.requestURI.contains('/sole') || pageContext.request.requestURI.contains('/usage-purpose') ? '' : 'collapsed'}" 
           href="#" data-toggle="collapse" data-bs-toggle="collapse" data-target="#collapseCategories" data-bs-target="#collapseCategories"
           aria-expanded="true" aria-controls="collapseCategories">
            <i class="fas fa-fw fa-layer-group"></i>
            <span>Thuộc tính sản phẩm</span>
        </a>
        <div id="collapseCategories" class="collapse ${pageContext.request.requestURI.contains('/brand') || pageContext.request.requestURI.contains('/color') || pageContext.request.requestURI.contains('/material') || pageContext.request.requestURI.contains('/size') || pageContext.request.requestURI.contains('/sole') || pageContext.request.requestURI.contains('/usage-purpose') ? 'show' : ''}" 
             aria-labelledby="headingCategories" data-parent="#accordionSidebar">
            <div class="bg-white py-2 collapse-inner rounded">
                <h6 class="collapse-header">Thuộc tính danh mục:</h6>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/brand') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/brands">
                    <i class="fas fa-award mr-1"></i> Thương hiệu
                </a>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/material') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/materials">
                    <i class="fas fa-cube mr-1"></i> Chất liệu
                </a>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/color') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/colors">
                    <i class="fas fa-palette mr-1"></i> Màu sắc
                </a>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/size') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/sizes">
                    <i class="fas fa-ruler-combined mr-1"></i> Kích cỡ
                </a>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/sole') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/soles">
                    <i class="fas fa-shoe-prints mr-1"></i> Đế giày
                </a>
                <a class="collapse-item ${pageContext.request.requestURI.contains('/usage-purpose') ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/usage-purposes">
                    <i class="fas fa-bullseye mr-1"></i> Mục đích SD
                </a>
            </div>
        </div>
    </li>



    <!-- Divider -->
    <hr class="sidebar-divider">

    <!-- Heading: KHÁCH HÀNG & KHUYẾN MÃI -->
    <div class="sidebar-heading">
        Khách hàng & Khuyến mãi
    </div>

    <!-- Nav Item - Khách hàng -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/customer') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/customers">
            <i class="fas fa-fw fa-users"></i>
            <span>Quản lý khách hàng</span>
        </a>
    </li>

    <!-- Nav Item - Phiếu giảm giá -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/voucher') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/vouchers">
            <i class="fas fa-fw fa-tags"></i>
            <span>Phiếu giảm giá (Voucher)</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider">

    <!-- Heading: HỆ THỐNG -->
    <div class="sidebar-heading">
        Hệ thống & Cấu hình
    </div>

    <!-- Nav Item - Nhân viên -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/employee') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/employees">
            <i class="fas fa-fw fa-user-tie"></i>
            <span>Quản lý nhân viên</span>
        </a>
    </li>

    <!-- Nav Item - Phương thức thanh toán -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/payment-methods') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/admin/payment-methods">
            <i class="fas fa-fw fa-credit-card"></i>
            <span>Phương thức thanh toán</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider d-none d-md-block">

    <!-- Sidebar Toggler (Sidebar) -->
    <div class="text-center d-none d-md-inline">
        <button class="rounded-circle border-0" id="sidebarToggle"></button>
    </div>

</ul>
<!-- End of Sidebar -->
