
<%@ page contentType="text/html;charset=UTF-8" %>

<div class="sidebar d-flex flex-column flex-shrink-0 p-3 text-bg-dark"
     style="width: 260px; min-height: 100vh;">

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="d-flex align-items-center mb-4 text-white text-decoration-none">

        <i class="bi bi-shop fs-3 me-2"></i>
        <span class="fs-5 fw-bold">SHOE SHOP</span>
    </a>

    <hr>

    <ul class="nav nav-pills flex-column mb-auto">

        <li class="nav-item">
            <a href="${pageContext.request.contextPath}/admin/dashboard"
               class="nav-link active text-white">
                <i class="bi bi-speedometer2 me-2"></i>
                Dashboard
            </a>
        </li>

        <li class="mt-4 mb-2 text-secondary small fw-bold">
            QUẢN LÝ CỬA HÀNG
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/products"
               class="nav-link text-white">
                <i class="bi bi-box-seam me-2"></i>
                Sản phẩm
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/categories"
               class="nav-link text-white">
                <i class="bi bi-tags me-2"></i>
                Danh mục
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/orders"
               class="nav-link text-white">
                <i class="bi bi-receipt me-2"></i>
                Đơn hàng
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/customers"
               class="nav-link text-white">
                <i class="bi bi-people me-2"></i>
                Khách hàng
            </a>
        </li>

        <li class="mt-4 mb-2 text-secondary small fw-bold">
            KHO HÀNG
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/inventory"
               class="nav-link text-white">
                <i class="bi bi-boxes me-2"></i>
                Quản lý tồn kho
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/inventory-history"
               class="nav-link text-white">
                <i class="bi bi-clock-history me-2"></i>
                Lịch sử kho
            </a>
        </li>

        <li class="mt-4 mb-2 text-secondary small fw-bold">
            HỆ THỐNG
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/employees"
               class="nav-link text-white">
                <i class="bi bi-person-badge me-2"></i>
                Nhân viên
            </a>
        </li>

        <li>
            <a href="${pageContext.request.contextPath}/admin/vouchers"
               class="nav-link text-white">
                <i class="bi bi-ticket-perforated me-2"></i>
                Phiếu giảm giá
            </a>
        </li>

    </ul>

    <hr>

    <div class="small text-secondary">
        <i class="bi bi-circle-fill text-success me-2"
           style="font-size: 8px;"></i>
        Hệ thống đang hoạt động
    </div>

</div>
