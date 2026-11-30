package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.service.AuthService;
import com.example.Shoe_Shop.service.AuthService.LoginResult;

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

        if (session != null && session.getAttribute("accountID") != null) {
            String role = (String) session.getAttribute("role");
            String targetUrl = resolveDashboardUrl(request.getContextPath(), role);

            if (targetUrl != null) {
                response.sendRedirect(targetUrl);
                return;
            }
        }

        request.getRequestDispatcher("/WEB-INF/views/login.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String selectedRole = request.getParameter("role"); // "QL" hoặc "NV"

        LoginResult result = authService.authenticate(email, password, selectedRole);

        if (!result.isSuccess()) {
            request.setAttribute("error", result.getErrorMessage());
            request.setAttribute("selectedRole", selectedRole);
            request.getRequestDispatcher("/WEB-INF/views/login.jsp")
                    .forward(request, response);
            return;
        }

        Account account = result.getAccount();
        String roleCode = account.getVaiTro().getMaVaiTro();

        // Trang đích dựa trên vai trò THỰC TẾ của tài khoản (không dùng selectedRole)
        String targetUrl = resolveDashboardUrl(request.getContextPath(), roleCode);

        if (targetUrl == null) {
            request.setAttribute(
                    "error",
                    "Vai trò tài khoản (" + roleCode + ") không có quyền truy cập."
            );
            request.setAttribute("selectedRole", selectedRole);
            request.getRequestDispatcher("/WEB-INF/views/login.jsp")
                    .forward(request, response);
            return;
        }

        HttpSession session = request.getSession(true);
        request.changeSessionId();

        session.setAttribute("accountID", account.getTaiKhoanID());
        session.setAttribute("email", account.getEmail());
        session.setAttribute("username", account.getTenDangNhap());
        session.setAttribute("role", roleCode);
        session.setAttribute("roleName", account.getVaiTro().getTenVaiTro());

        response.sendRedirect(targetUrl);
    }

    private String resolveDashboardUrl(String contextPath, String roleCode) {
        if (roleCode == null) {
            return null;
        }

        if ("QL".equalsIgnoreCase(roleCode) || "ADMIN".equalsIgnoreCase(roleCode)) {
            return contextPath + "/admin/dashboard";
        }

        if ("NV".equalsIgnoreCase(roleCode)
                || "STAFF".equalsIgnoreCase(roleCode)
                || "MANAGER".equalsIgnoreCase(roleCode)) {
            return contextPath + "/nhan-vien/dashboard";
        }

        return null;
    }
}
