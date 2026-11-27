
package com.example.Shoe_Shop.servlet;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.service.AuthService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null &&
                session.getAttribute("accountID") != null) {

            String role = (String) session.getAttribute("role");

            if ("QL".equals(role)) {
                response.sendRedirect(
                        request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(
                        request.getContextPath() + "/nhan-vien/dashboard");
            }
            return;
        }

        request.getRequestDispatcher(
                "/WEB-INF/views/login.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        Account account = authService.login(email, password);

        if (account == null) {
            request.setAttribute(
                    "error",
                    "Email hoặc mật khẩu không chính xác."
            );

            request.getRequestDispatcher(
                    "/WEB-INF/views/login.jsp"
            ).forward(request, response);

            return;
        }

        HttpSession session = request.getSession(true);
        request.changeSessionId();

        String roleCode = account.getVaiTro().getMaVaiTro();

        session.setAttribute("accountID", account.getTaiKhoanID());
        session.setAttribute("email", account.getEmail());
        session.setAttribute("username", account.getTenDangNhap());
        session.setAttribute("role", roleCode);
        session.setAttribute(
                "roleName",
                account.getVaiTro().getTenVaiTro()
        );

        if ("QL".equalsIgnoreCase(roleCode)) {
            response.sendRedirect(
                    request.getContextPath() + "/admin/dashboard");
        } else if ("NV".equalsIgnoreCase(roleCode)) {
            response.sendRedirect(
                    request.getContextPath() + "/nhan-vien/dashboard");
        }
    }
}
