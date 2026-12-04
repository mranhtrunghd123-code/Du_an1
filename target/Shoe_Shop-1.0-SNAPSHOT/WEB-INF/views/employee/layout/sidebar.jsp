<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="reqUri" value="${pageContext.request.requestURI}"/>

<!-- Backdrop cho mobile -->
<div class="dx-sidebar-backdrop" id="dxSidebarBackdrop" onclick="dxCloseMobileSidebar()"></div>

<!-- DropX Employee Sidebar -->
<ul class="navbar-nav sidebar dx-sidebar accordion" id="accordionSidebar">

    <!-- Brand Header -->
    <a class="sidebar-brand" href="${pageContext.request.contextPath}/nhan-vien/dashboard">
        <span class="dx-logo-box">
            <i class="fas fa-shoe-prints"></i>
        </span>
        <div class="dx-brand-text">
            <span class="dx-brand-title">Shoe Shop</span>
            <span class="dx-brand-sub">Staff POS</span>
        </div>
    </a>

    <div class="dx-sidebar-nav">
        <div class="sidebar-heading">Bàn làm việc</div>

        <li class="nav-item ${reqUri.endsWith('/dashboard') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/nhan-vien/dashboard" title="Bàn làm việc">
                <i class="fas fa-desktop"></i>
                <span>Bàn làm việc</span>
            </a>
        </li>

        <li class="nav-item ${reqUri.contains('/pos') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/nhan-vien/pos" title="Bán hàng tại quầy">
                <i class="fas fa-cash-register"></i>
                <span>Bán hàng tại quầy</span>
            </a>
        </li>

        <div class="sidebar-heading">Nghiệp vụ</div>

        <li class="nav-item ${reqUri.contains('/invoice') ? 'active' : ''}">
            <a class="nav-link" href="${pageContext.request.contextPath}/nhan-vien/invoices" title="Hóa đơn bán hàng">
                <i class="fas fa-file-invoice-dollar"></i>
                <span>Hóa đơn bán hàng</span>
            </a>
        </li>
    </div>

</ul>
<!-- End of DropX Employee Sidebar -->
