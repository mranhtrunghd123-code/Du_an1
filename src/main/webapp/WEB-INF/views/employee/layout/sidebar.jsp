<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!-- Sidebar Employee -->
<ul class="navbar-nav bg-gradient-dark sidebar sidebar-dark accordion" id="accordionSidebar">

    <!-- Sidebar - Brand -->
    <a class="sidebar-brand d-flex align-items-center justify-content-center" href="${pageContext.request.contextPath}/nhan-vien/dashboard">
        <div class="sidebar-brand-icon rotate-n-15">
            <i class="fas fa-cash-register text-warning"></i>
        </div>
        <div class="sidebar-brand-text mx-3">POS <sup>NV</sup></div>
    </a>

    <!-- Divider -->
    <hr class="sidebar-divider my-0">

    <!-- Nav Item - Dashboard -->
    <li class="nav-item ${pageContext.request.requestURI.endsWith('/dashboard') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/nhan-vien/dashboard">
            <i class="fas fa-fw fa-desktop"></i>
            <span>Bàn làm việc</span>
        </a>
    </li>

    <!-- Nav Item - POS -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/pos') ? 'active' : ''}">
        <a class="nav-link font-weight-bold" href="${pageContext.request.contextPath}/nhan-vien/pos" style="color: #ffc107;">
            <i class="fas fa-fw fa-cart-plus" style="color: #ffc107;"></i>
            <span>Bán hàng tại quầy (POS)</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider">

    <!-- Heading -->
    <div class="sidebar-heading">
        Nghiệp vụ
    </div>

    <!-- Nav Item - Hóa đơn bán hàng -->
    <li class="nav-item ${pageContext.request.requestURI.contains('/invoice') ? 'active' : ''}">
        <a class="nav-link" href="${pageContext.request.contextPath}/nhan-vien/invoices">
            <i class="fas fa-fw fa-file-invoice"></i>
            <span>Hóa đơn bán hàng</span>
        </a>
    </li>

    <!-- Divider -->
    <hr class="sidebar-divider d-none d-md-block">

    <!-- Sidebar Toggler (Sidebar) -->
    <div class="text-center d-none d-md-inline">
        <button class="rounded-circle border-0" id="sidebarToggle"></button>
    </div>

</ul>
<!-- End of Sidebar Employee -->
