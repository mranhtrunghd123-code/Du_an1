<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Đăng nhập | Shoe Shop</title>

    <!-- Custom fonts for this template-->
    <link href="${pageContext.request.contextPath}/assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">
    <link href="https://fonts.googleapis.com/css?family=Nunito:200,200i,300,300i,400,400i,600,600i,700,700i,800,800i,900,900i" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <style>
        .bg-login-shoe {
            background: linear-gradient(135deg, #4e73df 0%, #224abe 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            color: white;
            padding: 40px;
            text-align: center;
        }
        .bg-login-shoe i {
            font-size: 80px;
            margin-bottom: 20px;
            color: #f6c23e;
        }
        .role-selector .btn {
            border-radius: 6px;
            font-size: 13px;
            padding: 9px 12px;
            transition: all 0.2s;
        }
        .role-selector .btn.active {
            background-color: #4e73df;
            color: #ffffff;
            border-color: #4e73df;
            box-shadow: 0 3px 8px rgba(78, 115, 223, 0.35);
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
                            <div class="col-lg-5 d-none d-lg-block bg-login-shoe">
                                <i class="fas fa-shoe-prints"></i>
                                <h2 class="font-weight-bold">SHOE SHOP</h2>
                                <p class="lead mb-4">Hệ Thống Quản Lý Cửa Hàng Giày Thể Thao Cao Cấp</p>
                                <hr class="border-light w-50">
                                <small class="text-white-50">Giải pháp toàn diện: Bán hàng POS, Quản lý kho, Quản lý hóa đơn & Sản phẩm</small>
                            </div>
                            <div class="col-lg-7">
                                <div class="p-5">
                                    <div class="text-center mb-4">
                                        <h1 class="h4 text-gray-900 font-weight-bold">CHÀO MỪNG TRỞ LẠI!</h1>
                                        <p class="text-muted small">Vui lòng chọn vai trò và nhập thông tin để đăng nhập</p>
                                    </div>

                                    <c:if test="${not empty error}">
                                        <!-- Bootstrap Toast cho màn hình Đăng nhập -->
                                        <div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 999999;">
                                            <div class="toast align-items-center text-white bg-danger border-0 shadow-lg" role="alert" aria-live="assertive" aria-atomic="true">
                                                <div class="d-flex">
                                                    <div class="toast-body d-flex align-items-center py-3">
                                                        <i class="fas fa-exclamation-triangle fa-2x mr-3 text-white"></i>
                                                        <div>
                                                            <div class="font-weight-bold" style="font-size: 15px;">Đăng nhập không thành công!</div>
                                                            <div class="small">${error}</div>
                                                        </div>
                                                    </div>
                                                    <button type="button" class="close text-white mr-3 m-auto" data-dismiss="toast" aria-label="Close" style="opacity: 0.9; text-shadow: none;">
                                                        <span aria-hidden="true">&times;</span>
                                                    </button>
                                                </div>
                                            </div>
                                        </div>
                                    </c:if>

                                    <form class="user" action="${pageContext.request.contextPath}/login" method="post">
                                        
                                        <!-- Chọn vai trò (Admin hoặc Nhân viên) -->
                                        <div class="form-group mb-3">
                                            <label class="small font-weight-bold text-gray-700 mb-2 d-block">
                                                <i class="fas fa-user-check text-primary mr-1"></i> Vai trò đăng nhập:
                                            </label>
                                            <div class="btn-group btn-group-toggle w-100 role-selector" data-toggle="buttons">
                                                <label class="btn btn-outline-primary ${empty selectedRole or selectedRole eq 'QL' ? 'active' : ''}" id="btnRoleAdmin" style="flex: 1;">
                                                    <input type="radio" name="role" id="roleAdmin" value="QL" ${empty selectedRole or selectedRole eq 'QL' ? 'checked' : ''}>
                                                    <i class="fas fa-user-shield mr-1"></i> Quản lý (Admin)
                                                </label>
                                                <label class="btn btn-outline-primary ${selectedRole eq 'NV' ? 'active' : ''}" id="btnRoleStaff" style="flex: 1;">
                                                    <input type="radio" name="role" id="roleStaff" value="NV" ${selectedRole eq 'NV' ? 'checked' : ''}>
                                                    <i class="fas fa-user-tag mr-1"></i> Nhân viên (Staff)
                                                </label>
                                            </div>
                                        </div>

                                        <div class="form-group">
                                            <label for="email" class="small font-weight-bold text-gray-700">Email đăng nhập</label>
                                            <div class="input-group">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-envelope text-primary"></i></span>
                                                </div>
                                                <input type="email" class="form-control"
                                                    id="email" name="email" aria-describedby="emailHelp"
                                                    placeholder="Nhập địa chỉ email..."
                                                    value="<c:out value='${param.email}'/>"
                                                    required autofocus>
                                            </div>
                                        </div>

                                        <div class="form-group">
                                            <label for="password" class="small font-weight-bold text-gray-700">Mật khẩu</label>
                                            <div class="input-group">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-lock text-primary"></i></span>
                                                </div>
                                                <input type="password" class="form-control"
                                                    id="password" name="password" placeholder="Nhập mật khẩu..." required>
                                                <div class="input-group-append">
                                                    <button class="btn btn-outline-secondary border-0" type="button" onclick="togglePassword()">
                                                        <i class="fas fa-eye" id="toggleIcon"></i>
                                                    </button>
                                                </div>
                                            </div>
                                        </div>

                                        <div class="d-flex justify-content-between align-items-center mb-3">
                                            <div class="custom-control custom-checkbox small">
                                                <input type="checkbox" class="custom-control-input" id="customCheck">
                                                <label class="custom-control-label text-muted" for="customCheck">Ghi nhớ tài khoản</label>
                                            </div>
                                            <!-- Liên kết Quên mật khẩu -->
                                            <a href="${pageContext.request.contextPath}/forgot-password" class="small text-primary font-weight-bold">
                                                <i class="fas fa-key mr-1"></i> Quên mật khẩu?
                                            </a>
                                        </div>

                                        <button type="submit" class="btn btn-primary btn-user btn-block font-weight-bold py-2 mt-4 shadow-sm" style="font-size: 15px;">
                                            <i class="fas fa-sign-in-alt mr-1"></i> ĐĂNG NHẬP
                                        </button>
                                    </form>

                                    <hr>

                                    <div class="text-center small text-muted">
                                        <div><span class="badge badge-primary mr-1">Admin Demo:</span> admin@gmail.com (hoặc admin@shoeshop.vn) / 123456</div>
                                        <div class="mt-1"><span class="badge badge-success mr-1">Nhân viên Demo:</span> nv01@gmail.com (hoặc nv01@shoeshop.vn) / 123456</div>
                                    </div>

                                    <div class="text-center mt-3">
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

        function togglePassword() {
            var passwordField = document.getElementById("password");
            var icon = document.getElementById("toggleIcon");
            if (passwordField.type === "password") {
                passwordField.type = "text";
                icon.classList.remove("fa-eye");
                icon.classList.add("fa-eye-slash");
            } else {
                passwordField.type = "password";
                icon.classList.remove("fa-eye-slash");
                icon.classList.add("fa-eye");
            }
        }
    </script>

</body>

</html>
