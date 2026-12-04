<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Bàn làm việc Nhân viên | Shoe Shop</title>

    <!-- Custom fonts for this template-->
    <link href="${pageContext.request.contextPath}/assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">
    <link href="https://fonts.googleapis.com/css?family=Nunito:200,200i,300,300i,400,400i,600,600i,700,700i,800,800i,900,900i" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5" rel="stylesheet">
</head>

<body id="page-top">

    <!-- Page Wrapper -->
    <div id="wrapper">

        <!-- Sidebar -->
        <jsp:include page="/WEB-INF/views/employee/layout/sidebar.jsp"/>

        <!-- Content Wrapper -->
        <div id="content-wrapper" class="d-flex flex-column">

            <!-- Main Content -->
            <div id="content">

                <!-- Topbar Header -->
                <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

                <!-- Begin Page Content -->
                <div class="container-fluid">

                    <!-- Page Heading -->
                    <div class="d-sm-flex align-items-center justify-content-between mb-4">
                        <div>
                            <h1 class="h3 mb-0 text-gray-800 font-weight-bold">Bàn làm việc Nhân viên</h1>
                            <p class="text-muted small mb-0">Xin chào <strong>${sessionScope.username}</strong> (${sessionScope.roleName}). Chúc bạn một ca làm việc thành công!</p>
                        </div>
                    </div>

                    <!-- Content Row - Action Cards -->
                    <div class="row">

                        <!-- POS Action Card -->
                        <div class="col-xl-6 col-md-6 mb-4">
                            <div class="card border-left-warning shadow h-100 py-3">
                                <div class="card-body">
                                    <div class="row no-gutters align-items-center">
                                        <div class="col mr-2">
                                            <div class="text-xs font-weight-bold text-warning text-uppercase mb-1">
                                                Nghiệp vụ thu ngân
                                            </div>
                                            <div class="h4 mb-2 font-weight-bold text-gray-800">Bán Hàng Tại Quầy (POS)</div>
                                            <p class="text-muted small mb-3">Tạo hóa đơn chờ, chọn giày từ danh sách, áp dụng phiếu giảm giá voucher và thanh toán ngay.</p>
                                            <a href="${pageContext.request.contextPath}/nhan-vien/pos" class="btn btn-warning font-weight-bold shadow-sm">
                                                <i class="fas fa-cash-register mr-1"></i> Mở màn hình POS
                                            </a>
                                        </div>
                                        <div class="col-auto">
                                            <i class="fas fa-cart-plus fa-3x text-gray-300"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Invoices History Action Card -->
                        <div class="col-xl-6 col-md-6 mb-4">
                            <div class="card border-left-success shadow h-100 py-3">
                                <div class="card-body">
                                    <div class="row no-gutters align-items-center">
                                        <div class="col mr-2">
                                            <div class="text-xs font-weight-bold text-success text-uppercase mb-1">
                                                Tra cứu giao dịch
                                            </div>
                                            <div class="h4 mb-2 font-weight-bold text-gray-800">Lịch Sử Hóa Đơn</div>
                                            <p class="text-muted small mb-3">Xem danh sách các hóa đơn bán trong ca, kiểm tra chi tiết hóa đơn và in lại hóa đơn cho khách.</p>
                                            <a href="${pageContext.request.contextPath}/nhan-vien/invoices" class="btn btn-success font-weight-bold shadow-sm">
                                                <i class="fas fa-receipt mr-1"></i> Xem hóa đơn đã bán
                                            </a>
                                        </div>
                                        <div class="col-auto">
                                            <i class="fas fa-file-invoice fa-3x text-gray-300"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                    </div>

                </div>
                <!-- /.container-fluid -->

            </div>
            <!-- End of Main Content -->

            <!-- Footer -->
            <jsp:include page="/WEB-INF/views/admin/layout/footer.jsp"/>

        </div>
        <!-- End of Content Wrapper -->

    </div>
    <!-- End of Page Wrapper -->

    <!-- Scroll to Top Button-->
    <a class="scroll-to-top rounded" href="#page-top">
        <i class="fas fa-angle-up"></i>
    </a>

    <!-- Bootstrap core JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/vendor/bootstrap/js/bootstrap.bundle.min.js"></script>

    <!-- Core plugin JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery-easing/jquery.easing.min.js"></script>

    <!-- Custom scripts for all pages-->
    <script src="${pageContext.request.contextPath}/assets/js/sb-admin-2.min.js"></script>

</body>

</html>
