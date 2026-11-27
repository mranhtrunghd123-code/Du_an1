
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Dashboard | Shoe Shop</title>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- CSS riêng -->
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>

<body class="bg-light">

<div class="d-flex">

    <!-- SIDEBAR -->
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <!-- MAIN CONTENT -->
    <div class="flex-grow-1 min-vh-100">

        <!-- HEADER -->
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <!-- DASHBOARD -->
        <main class="container-fluid p-4">

            <div class="mb-4">
                <h3 class="fw-bold">Dashboard</h3>
                <p class="text-secondary">
                    Chào mừng bạn đến với hệ thống quản lý Shoe Shop.
                </p>
            </div>

            <!-- THÔNG BÁO LỖI -->
            <c:if test="${not empty error}">
                <div class="alert alert-danger">
                        ${error}
                </div>
            </c:if>

            <!-- STATISTICS -->
            <div class="row g-4 mb-4">

                <!-- TỔNG SẢN PHẨM -->
                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <p class="text-secondary mb-2">
                                        Tổng sản phẩm
                                    </p>
                                    <h3 class="fw-bold mb-0">
                                        ${totalProducts}
                                    </h3>
                                </div>

                                <div class="stat-icon bg-primary-subtle text-primary">
                                    <i class="bi bi-box-seam"></i>
                                </div>
                            </div>

                            <small class="text-secondary">
                                Sản phẩm trong hệ thống
                            </small>
                        </div>
                    </div>
                </div>

                <!-- ĐƠN HÀNG -->
                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <p class="text-secondary mb-2">
                                        Đơn hàng
                                    </p>
                                    <h3 class="fw-bold mb-0">
                                        ${totalInvoices}
                                    </h3>
                                </div>

                                <div class="stat-icon bg-success-subtle text-success">
                                    <i class="bi bi-receipt"></i>
                                </div>
                            </div>

                            <small class="text-secondary">
                                Tổng số đơn hàng
                            </small>
                        </div>
                    </div>
                </div>

                <!-- KHÁCH HÀNG -->
                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <p class="text-secondary mb-2">
                                        Khách hàng
                                    </p>
                                    <h3 class="fw-bold mb-0">
                                        ${totalCustomers}
                                    </h3>
                                </div>

                                <div class="stat-icon bg-warning-subtle text-warning">
                                    <i class="bi bi-people"></i>
                                </div>
                            </div>

                            <small class="text-secondary">
                                Khách hàng đã đăng ký
                            </small>
                        </div>
                    </div>
                </div>

                <!-- NHÂN VIÊN -->
                <div class="col-12 col-sm-6 col-xl-3">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <p class="text-secondary mb-2">
                                        Nhân viên
                                    </p>
                                    <h3 class="fw-bold mb-0">
                                        ${totalEmployees}
                                    </h3>
                                </div>

                                <div class="stat-icon bg-danger-subtle text-danger">
                                    <i class="bi bi-person-badge"></i>
                                </div>
                            </div>

                            <small class="text-secondary">
                                Nhân viên trong hệ thống
                            </small>
                        </div>
                    </div>
                </div>

            </div>

            <!-- RECENT ORDERS -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header bg-white py-3">
                    <h6 class="fw-bold mb-0">
                        <i class="bi bi-clock-history me-2"></i>
                        Đơn hàng gần đây
                    </h6>
                </div>

                <div class="card-body p-0">
                    <div class="text-center py-5 text-secondary">
                        <i class="bi bi-inbox fs-1"></i>
                        <p class="mt-2 mb-0">
                            Chưa có dữ liệu đơn hàng.
                        </p>
                    </div>
                </div>
            </div>

            <!-- SYSTEM INFORMATION -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3">
                    <h6 class="fw-bold mb-0">
                        Thông tin tài khoản
                    </h6>
                </div>

                <div class="card-body">
                    <div class="row">

                        <div class="col-md-6 mb-3">
                            <small class="text-secondary">
                                Tên đăng nhập
                            </small>
                            <p class="fw-semibold mb-0">
                                <c:out value="${sessionScope.username}"/>
                            </p>
                        </div>

                        <div class="col-md-6 mb-3">
                            <small class="text-secondary">
                                Vai trò
                            </small>
                            <p class="fw-semibold mb-0">
                                <c:out value="${sessionScope.roleName}"/>
                            </p>
                        </div>

                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
