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
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <style>
        body.dx-auth-bg {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: radial-gradient(circle at 15% 20%, rgba(220, 38, 38, 0.1), transparent 40%),
                        radial-gradient(circle at 85% 80%, rgba(239, 68, 68, 0.08), transparent 40%),
                        #f8f9fb;
            color: #111827;
        }
        .dx-auth-card {
            border-radius: 18px !important;
            border: 1px solid #eceff3 !important;
            box-shadow: 0 20px 50px -12px rgba(15, 23, 42, 0.12) !important;
            overflow: hidden;
        }
        .bg-login-shoe {
            background: linear-gradient(135deg, #dc2626 0%, #b91c1c 60%, #991b1b 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            color: white;
            padding: 44px 36px;
            text-align: center;
        }
        .dx-login-logo {
            width: 76px;
            height: 76px;
            border-radius: 20px;
            background: rgba(255, 255, 255, 0.18);
            backdrop-filter: blur(8px);
            border: 1px solid rgba(255, 255, 255, 0.25);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 34px;
            color: #ffffff;
            margin-bottom: 20px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.15);
        }
        .role-selector .btn {
            border-radius: 10px !important;
            font-size: 13px;
            font-weight: 600;
            padding: 10px 12px;
            border-color: #e5e7eb;
            color: #4b5563;
            background: #f9fafb;
            transition: all 0.18s ease;
        }
        .role-selector .btn.active {
            background: #dc2626 !important;
            color: #ffffff !important;
            border-color: #dc2626 !important;
            box-shadow: 0 4px 12px rgba(220, 38, 38, 0.28);
        }
        .dx-auth-card .form-control {
            border-radius: 10px !important;
            border: 1px solid #e5e7eb;
            padding: 0.65rem 0.9rem;
            height: auto;
            font-size: 14px;
        }
        .dx-auth-card .form-control:focus {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .dx-btn-submit {
            background: #dc2626 !important;
            border: none !important;
            border-radius: 10px !important;
            font-weight: 600;
            padding: 11px !important;
            box-shadow: 0 6px 18px rgba(220, 38, 38, 0.28);
            transition: background-color 0.15s ease, transform 0.15s ease;
        }
        .dx-btn-submit:hover {
            background: #b91c1c !important;
            transform: translateY(-1px);
        }
    </style>
</head>

<body class="dx-auth-bg">

    <div class="container">

        <!-- Outer Row -->
        <div class="row justify-content-center" style="min-height: 100vh; align-items: center;">

            <div class="col-xl-10 col-lg-12 col-md-9">

                <div class="card dx-auth-card my-5">
                    <div class="card-body p-0">
                        <!-- Nested Row within Card Body -->
                        <div class="row no-gutters">
                            <div class="col-lg-5 d-none d-lg-flex bg-login-shoe">
                                <div class="dx-login-logo">
                                    <i class="fas fa-shoe-prints"></i>
                                </div>
                                <h2 class="font-weight-bold mb-1" style="letter-spacing: -0.02em;">SHOE SHOP</h2>
                                <span class="badge mb-3 px-3 py-1" style="background: rgba(255,255,255,0.18); color: #fff; font-size: 11px; letter-spacing: 0.14em;">ADMIN PRO</span>
                                <p class="mb-4" style="opacity: 0.92; font-size: 14.5px;">Hệ Thống Quản Lý Cửa Hàng Giày Thể Thao Hiện Đại</p>
                                <hr class="w-50" style="border-color: rgba(255,255,255,0.25);">
                                <small style="opacity: 0.8;">Bán hàng POS • Quản lý hóa đơn • Sản phẩm & Thống kê báo cáo</small>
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
                                                <i class="fas fa-user-check mr-1" style="color: #dc2626;"></i> Vai trò đăng nhập:
                                            </label>
                                            <div class="btn-group btn-group-toggle w-100 role-selector" data-toggle="buttons">
                                                <label class="btn btn-outline-danger ${empty selectedRole or selectedRole eq 'QL' ? 'active' : ''}" id="btnRoleAdmin" style="flex: 1;">
                                                    <input type="radio" name="role" id="roleAdmin" value="QL" ${empty selectedRole or selectedRole eq 'QL' ? 'checked' : ''}>
                                                    <i class="fas fa-user-shield mr-1"></i> Quản lý (Admin)
                                                </label>
                                                <label class="btn btn-outline-danger ${selectedRole eq 'NV' ? 'active' : ''}" id="btnRoleStaff" style="flex: 1;">
                                                    <input type="radio" name="role" id="roleStaff" value="NV" ${selectedRole eq 'NV' ? 'checked' : ''}>
                                                    <i class="fas fa-user-tag mr-1"></i> Nhân viên (Staff)
                                                </label>
                                            </div>
                                        </div>

                                        <div class="form-group">
                                            <label for="email" class="small font-weight-bold text-gray-700">Email đăng nhập</label>
                                            <div class="input-group" style="border: 1px solid #e5e7eb; border-radius: 10px; overflow: hidden; background: #fff;">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-white border-0" style="padding-left: 14px; color: #dc2626;"><i class="fas fa-envelope"></i></span>
                                                </div>
                                                <input type="email" class="form-control border-0 shadow-none"
                                                    id="email" name="email" aria-describedby="emailHelp"
                                                    placeholder="Nhập địa chỉ email..."
                                                    value="<c:out value='${param.email}'/>"
                                                    required autofocus>
                                            </div>
                                        </div>

                                        <div class="form-group">
                                            <label for="password" class="small font-weight-bold text-gray-700">Mật khẩu</label>
                                            <div class="input-group" style="border: 1px solid #e5e7eb; border-radius: 10px; overflow: hidden; background: #fff;">
                                                <div class="input-group-prepend">
                                                    <span class="input-group-text bg-white border-0" style="padding-left: 14px; color: #dc2626;"><i class="fas fa-lock"></i></span>
                                                </div>
                                                <input type="password" class="form-control border-0 shadow-none"
                                                    id="password" name="password" placeholder="Nhập mật khẩu..." required>
                                                <div class="input-group-append">
                                                    <button class="btn bg-white border-0 text-muted px-3" type="button" onclick="togglePassword()" title="Hiện/Ẩn mật khẩu">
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
                                            <a href="${pageContext.request.contextPath}/forgot-password" class="small font-weight-bold" style="color: #dc2626;">
                                                <i class="fas fa-key mr-1"></i> Quên mật khẩu?
                                            </a>
                                        </div>

                                        <button type="submit" class="btn btn-primary btn-block dx-btn-submit mt-4" style="font-size: 14.5px;">
                                            <i class="fas fa-sign-in-alt mr-1"></i> ĐĂNG NHẬP
                                        </button>
                                    </form>

                                    <hr>

                                    <div class="text-center small text-muted">
                                        <div><span class="badge mr-1" style="background: #fef2f2; color: #dc2626;">Admin Demo:</span> admin@gmail.com / 123456</div>
                                        <div class="mt-1"><span class="badge mr-1" style="background: #ecfdf5; color: #059669;">Nhân viên Demo:</span> nv01@gmail.com / 123456</div>
                                    </div>

                                    <div class="text-center mt-3">
                                        <small class="text-muted">&copy; 2026 SHOE SHOP — ADMIN PRO</small>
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
