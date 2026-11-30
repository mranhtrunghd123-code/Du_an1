<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Quên mật khẩu | Shoe Shop</title>

    <!-- Custom fonts for this template-->
    <link href="${pageContext.request.contextPath}/assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">
    <link href="https://fonts.googleapis.com/css?family=Nunito:200,200i,300,300i,400,400i,600,600i,700,700i,800,800i,900,900i" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <style>
        .bg-password-shoe {
            background: linear-gradient(135deg, #4e73df 0%, #224abe 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            color: white;
            padding: 40px;
            text-align: center;
        }
        .bg-password-shoe i {
            font-size: 80px;
            margin-bottom: 20px;
            color: #f6c23e;
        }
    </style>
</head>

<body class="bg-gradient-primary">

    <div class="container">

        <!-- Outer Row -->
        <div class="row justify-content-center" style="min-height: 100vh; align-items: center;">

            <div class="col-xl-10 col-lg-12 col-md-9">

                <div class="card o-hidden border-0 shadow-lg my-5">
                    <div class="card-body p-0">
                        <!-- Nested Row within Card Body -->
                        <div class="row">
                            <div class="col-lg-5 d-none d-lg-block bg-password-shoe">
                                <i class="fas fa-unlock-alt"></i>
                                <h2 class="font-weight-bold">KHÔI PHỤC MẬT KHẨU</h2>
                                <p class="lead mb-4">Hệ Thống Shoe Shop</p>
                                <hr class="border-light w-50">
                                <small class="text-white-50">Nhập đúng Gmail và Số điện thoại nhân viên để được cấp mật khẩu mới tự động</small>
                            </div>
                            <div class="col-lg-7">
                                <div class="p-5">
                                    <div class="text-center mb-4">
                                        <h1 class="h4 text-gray-900 font-weight-bold">QUÊN MẬT KHẨU?</h1>
                                        <p class="text-muted small">Nhập Gmail và số điện thoại đã đăng ký để nhận mật khẩu mới</p>
                                    </div>

                                    <!-- BOOTSTRAP TOAST CONTAINER -->
                                    <div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 999999;">
                                        <!-- Báo lỗi -->
                                        <c:if test="${not empty errorMessage}">
                                            <div class="toast align-items-center text-white bg-danger border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true">
                                                <div class="d-flex">
                                                    <div class="toast-body d-flex align-items-center py-3">
                                                        <i class="fas fa-exclamation-triangle fa-2x mr-3 text-white"></i>
                                                        <div>
                                                            <div class="font-weight-bold" style="font-size: 15px;">Thông báo lỗi!</div>
                                                            <div class="small">${errorMessage}</div>
                                                        </div>
                                                    </div>
                                                    <button type="button" class="close text-white mr-3 m-auto" data-dismiss="toast" aria-label="Close" style="opacity: 0.9; text-shadow: none;">
                                                        <span aria-hidden="true">&times;</span>
                                                    </button>
                                                </div>
                                            </div>
                                        </c:if>

                                        <!-- Báo thành công -->
                                        <c:if test="${not empty successMessage}">
                                            <div class="toast align-items-center text-white bg-success border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true">
                                                <div class="d-flex">
                                                    <div class="toast-body d-flex align-items-center py-3">
                                                        <i class="fas fa-check-circle fa-2x mr-3 text-white"></i>
                                                        <div>
                                                            <div class="font-weight-bold" style="font-size: 15px;">Thành công!</div>
                                                            <div class="small">${successMessage}</div>
                                                        </div>
                                                    </div>
                                                    <button type="button" class="close text-white mr-3 m-auto" data-dismiss="toast" aria-label="Close" style="opacity: 0.9; text-shadow: none;">
                                                        <span aria-hidden="true">&times;</span>
                                                    </button>
                                                </div>
                                            </div>
                                        </c:if>
                                    </div>

                                    <c:if test="${not empty successMessage}">
                                        <c:if test="${not empty newPassword}">
                                            <div class="card bg-light border-left-success my-3 shadow-sm">
                                                <div class="card-body py-3">
                                                    <div class="small text-muted font-weight-bold">MẬT KHẨU MỚI ĐÃ TẠO:</div>
                                                    <div class="h4 text-success font-weight-bold mb-1" style="letter-spacing: 2px;">
                                                        <c:out value="${newPassword}"/>
                                                    </div>
                                                    <small class="text-gray-600">Bạn có thể sao chép mật khẩu này và quay lại đăng nhập ngay.</small>
                                                </div>
                                            </div>
                                        </c:if>
                                    </c:if>

                                    <form class="user" action="${pageContext.request.contextPath}/forgot-password" method="post">
                                        <!-- Nhập Gmail -->
                                        <div class="form-group">
                                            <label for="email" class="small font-weight-bold text-gray-700">Gmail tài khoản</label>
                                            <div class="input-group">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-envelope text-primary"></i></span>
                                                </div>
                                                <input type="email" class="form-control"
                                                    id="email" name="email"
                                                    placeholder="Nhập địa chỉ Gmail..."
                                                    value="<c:out value='${emailInput}'/>"
                                                    required autofocus>
                                            </div>
                                        </div>

                                        <!-- Nhập Số điện thoại -->
                                        <div class="form-group">
                                            <label for="phone" class="small font-weight-bold text-gray-700">Số điện thoại đăng ký</label>
                                            <div class="input-group">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-phone-alt text-primary"></i></span>
                                                </div>
                                                <input type="tel" class="form-control"
                                                    id="phone" name="phone"
                                                    placeholder="Nhập số điện thoại nhân viên (ví dụ: 0912345678)..."
                                                    value="<c:out value='${phoneInput}'/>"
                                                    required>
                                            </div>
                                        </div>

                                        <button type="submit" class="btn btn-primary btn-user btn-block font-weight-bold py-2 mt-4 shadow-sm" style="font-size: 15px;">
                                            <i class="fas fa-paper-plane mr-1"></i> GỬI MẬT KHẨU MỚI
                                        </button>
                                    </form>

                                    <hr>

                                    <div class="text-center small text-muted mb-2">
                                        <div><span class="badge badge-primary mr-1">Admin Demo:</span> Gmail: <code>admin@gmail.com</code> | SĐT: <code>0912345678</code></div>
                                        <div class="mt-1"><span class="badge badge-success mr-1">NV Demo:</span> Gmail: <code>nv01@gmail.com</code> | SĐT: <code>0987654321</code></div>
                                    </div>

                                    <div class="text-center mt-3">
                                        <a class="small font-weight-bold text-primary" href="${pageContext.request.contextPath}/login">
                                            <i class="fas fa-arrow-left mr-1"></i> Quay lại trang Đăng nhập
                                        </a>
                                    </div>

                                    <div class="text-center mt-2">
                                        <small class="text-gray-500">&copy; 2026 SHOE SHOP - SB ADMIN 2 TEMPLATE</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

            </div>

        </div>

    </div>

    <!-- Bootstrap core JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/assets/vendor/bootstrap/js/bootstrap.bundle.min.js"></script>
    <!-- Core plugin JavaScript-->
    <script src="${pageContext.request.contextPath}/assets/vendor/jquery-easing/jquery.easing.min.js"></script>
    <!-- Custom scripts for all pages-->
    <script src="${pageContext.request.contextPath}/assets/js/sb-admin-2.min.js"></script>
    <script>
        $(document).ready(function() {
            $('.toast').toast({ delay: 2000, autohide: true }).toast('show');
        });
    </script>

</body>

</html>
