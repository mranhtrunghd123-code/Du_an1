<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>Đăng nhập</title>

    <!-- Custom fonts for this template-->
    <link href="${pageContext.request.contextPath}/assets/vendor/fontawesome-free/css/all.min.css" rel="stylesheet" type="text/css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Custom styles for this template-->
    <link href="${pageContext.request.contextPath}/assets/css/sb-admin-2.min.css" rel="stylesheet">
    <style>
        body.dx-auth-bg {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: #ffffff;
            color: #111827;
        }
        .dx-auth-card {
            max-width: 440px;
            width: 100%;
            margin: 0 auto;
            border-radius: 16px !important;
            border: 1px solid #cbd5e1 !important;
            box-shadow: 0 10px 30px -10px rgba(15, 23, 42, 0.1) !important;
            background: #ffffff;
            overflow: hidden;
        }
        .dx-auth-input-group {
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            overflow: hidden;
            background: #ffffff;
            transition: border-color 0.15s ease, box-shadow 0.15s ease;
        }
        .dx-auth-input-group:focus-within {
            border-color: #dc2626;
            box-shadow: 0 0 0 3px rgba(220, 38, 38, 0.14);
        }
        .dx-auth-card .form-control {
            border-radius: 10px !important;
            padding: 0.65rem 0.9rem;
            height: auto;
            font-size: 14px;
        }
        .dx-btn-submit {
            background: #dc2626 !important;
            border: none !important;
            border-radius: 10px !important;
            font-weight: 600;
            padding: 11px !important;
            box-shadow: 0 6px 18px rgba(220, 38, 38, 0.25);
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
        <div class="d-flex justify-content-center align-items-center" style="min-height: 100vh;">
            <div class="card dx-auth-card my-4">
                <div class="card-body p-4 p-sm-5">
                    <div class="text-center mb-4">
                        <h1 class="h4 text-gray-900 font-weight-bold mb-1">ĐĂNG NHẬP</h1>
                        <p class="text-muted small mb-0">Vui lòng nhập email và mật khẩu để tiếp tục</p>
                    </div>

                    <c:if test="${not empty error}">
                        <!-- Bootstrap Toast cho màn hình Đăng nhập -->
                        <div class="toast-container position-fixed top-0 end-0 p-3" style="z-index: 999999;">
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
                        <div class="form-group">
                            <label for="email" class="small font-weight-bold text-gray-700">Email đăng nhập</label>
                            <div class="input-group dx-auth-input-group">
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
                            <div class="input-group dx-auth-input-group">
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
