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
        .bg-password-shoe {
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
            border: 1px solid rgba(255, 255, 255, 0.25);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            color: #ffffff;
            margin-bottom: 20px;
        }
        .dx-btn-submit {
            background: #dc2626 !important;
            border: none !important;
            border-radius: 10px !important;
            font-weight: 600;
            padding: 11px !important;
            box-shadow: 0 6px 18px rgba(220, 38, 38, 0.28);
        }
        .dx-btn-submit:hover {
            background: #b91c1c !important;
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
                            <div class="col-lg-5 d-none d-lg-flex bg-password-shoe">
                                <div class="dx-login-logo">
                                    <i class="fas fa-unlock-alt"></i>
                                </div>
                                <h2 class="font-weight-bold mb-1">KHÔI PHỤC MẬT KHẨU</h2>
                                <p class="mb-4" style="opacity: 0.92;">Hệ Thống Shoe Shop</p>
                                <hr class="w-50" style="border-color: rgba(255,255,255,0.25);">
                                <small style="opacity: 0.85;">Nhập đúng Gmail và Số điện thoại nhân viên để được cấp mật khẩu mới tự động</small>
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
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-envelope" style="color: #dc2626;"></i></span>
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
                                                    <span class="input-group-text bg-light border-0"><i class="fas fa-phone-alt" style="color: #dc2626;"></i></span>
                                                </div>
                                                <input type="tel" class="form-control"
                                                    id="phone" name="phone"
                                                    placeholder="Nhập số điện thoại nhân viên (ví dụ: 0912345678)..."
                                                    value="<c:out value='${phoneInput}'/>"
                                                    required>
                                            </div>
                                        </div>

                                        <button type="submit" class="btn btn-primary btn-block dx-btn-submit mt-4" style="font-size: 14.5px;">
                                            <i class="fas fa-paper-plane mr-1"></i> GỬI MẬT KHẨU MỚI
                                        </button>
                                    </form>

                                    <hr>

                                    <div class="text-center small text-muted mb-2">
                                        <div><span class="badge mr-1" style="background: #fef2f2; color: #dc2626;">Admin Demo:</span> Gmail: <code>admin@gmail.com</code> | SĐT: <code>0901234567</code></div>
                                        <div class="mt-1"><span class="badge mr-1" style="background: #ecfdf5; color: #059669;">NV Demo:</span> Gmail: <code>nv01@gmail.com</code> | SĐT: <code>0907654321</code></div>
                                    </div>

                                    <div class="text-center mt-3">
                                        <a class="small font-weight-bold" style="color: #dc2626;" href="${pageContext.request.contextPath}/login">
                                            <i class="fas fa-arrow-left mr-1"></i> Quay lại trang Đăng nhập
                                        </a>
                                    </div>

                                    <div class="text-center mt-2">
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
    </script>

</body>

</html>
