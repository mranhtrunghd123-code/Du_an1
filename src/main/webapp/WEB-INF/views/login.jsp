<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Đăng nhập | Shoe Shop</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f3f4f6;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .login-wrapper {
            width: 100%;
            max-width: 420px;
            background: white;
            padding: 40px;
            border-radius: 14px;
            box-shadow: 0 10px 35px rgba(0,0,0,0.08);
        }

        .logo {
            text-align: center;
            margin-bottom: 30px;
        }

        .logo h1 {
            font-size: 30px;
            letter-spacing: 3px;
            color: #111827;
        }

        .logo p {
            color: #9ca3af;
            margin-top: 8px;
            font-size: 14px;
        }

        .login-title {
            font-size: 23px;
            color: #111827;
            margin-bottom: 8px;
        }

        .login-description {
            color: #6b7280;
            font-size: 14px;
            margin-bottom: 25px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            font-size: 14px;
            color: #374151;
        }

        .form-group input {
            width: 100%;
            height: 46px;
            padding: 0 13px;
            border: 1px solid #d1d5db;
            border-radius: 7px;
            outline: none;
            font-size: 14px;
        }

        .form-group input:focus {
            border-color: #111827;
            box-shadow: 0 0 0 2px rgba(17,24,39,0.08);
        }

        .password-wrapper {
            position: relative;
        }

        .password-wrapper input {
            padding-right: 65px;
        }

        .toggle-password {
            position: absolute;
            right: 12px;
            top: 50%;
            transform: translateY(-50%);
            border: none;
            background: none;
            color: #6b7280;
            cursor: pointer;
            font-size: 12px;
        }

        .error-message {
            background: #fee2e2;
            color: #b91c1c;
            padding: 12px;
            border-radius: 7px;
            font-size: 13px;
            margin-bottom: 20px;
        }

        .login-button {
            width: 100%;
            height: 47px;
            border: none;
            border-radius: 7px;
            background: #111827;
            color: white;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            transition: 0.2s;
        }

        .login-button:hover {
            background: #374151;
        }

        .footer {
            text-align: center;
            margin-top: 25px;
            color: #9ca3af;
            font-size: 12px;
        }
    </style>
</head>

<body>

<div class="login-wrapper">

    <div class="logo">
        <h1>SHOE SHOP</h1>
        <p>HỆ THỐNG QUẢN LÝ CỬA HÀNG GIÀY</p>
    </div>

    <h2 class="login-title">Đăng nhập</h2>

    <p class="login-description">
        Vui lòng đăng nhập để sử dụng hệ thống.
    </p>

    <c:if test="${not empty error}">
        <div class="error-message">
            <c:out value="${error}"/>
        </div>
    </c:if>

    <form action="${pageContext.request.contextPath}/login"
          method="post">

        <div class="form-group">
            <label for="email">Email</label>

            <input type="email"
                   id="email"
                   name="email"
                   placeholder="Nhập email của bạn"
                   value="<c:out value='${param.email}'/>"
                   maxlength="100"
                   autocomplete="username"
                   required>
        </div>

        <div class="form-group">
            <label for="password">Mật khẩu</label>

            <div class="password-wrapper">
                <input type="password"
                       id="password"
                       name="password"
                       placeholder="Nhập mật khẩu"
                       autocomplete="current-password"
                       required>

                <button type="button"
                        class="toggle-password"
                        onclick="togglePassword()">
                    Hiện
                </button>
            </div>
        </div>

        <button type="submit" class="login-button">
            ĐĂNG NHẬP
        </button>

    </form>

    <div class="footer">
        © 2026 SHOE SHOP. ALL RIGHTS RESERVED.
    </div>

</div>

<script>
    function togglePassword() {
        const password = document.getElementById("password");
        const button = document.querySelector(".toggle-password");

        if (password.type === "password") {
            password.type = "text";
            button.textContent = "Ẩn";
        } else {
            password.type = "password";
            button.textContent = "Hiện";
        }
    }
</script>

</body>
</html>
