package com.example.Shoe_Shop.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter(urlPatterns = {
        "/admin/*",
        "/nhan-vien/*"
})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(
            jakarta.servlet.ServletRequest request,
            jakarta.servlet.ServletResponse response,
            FilterChain chain
    ) throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);

        // 1. Kiểm tra đăng nhập
        if (session == null || session.getAttribute("accountID") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // 2. Lấy vai trò và đường dẫn tương đối
        String role = (String) session.getAttribute("role");
        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();
        String path = uri.startsWith(contextPath) ? uri.substring(contextPath.length()) : uri;

        boolean isAdmin = "QL".equalsIgnoreCase(role)
                || "ADMIN".equalsIgnoreCase(role);

        boolean isStaff = "NV".equalsIgnoreCase(role)
                || "STAFF".equalsIgnoreCase(role);

        // 3. /admin/* → CHỈ vai trò QL được vào
        if (path.startsWith("/admin/") && !isAdmin) {
            if (isStaff) {
                // Nhân viên cố truy cập trang Admin → chuyển về trang nhân viên
                res.sendRedirect(req.getContextPath() + "/nhan-vien/dashboard");
            } else {
                res.sendError(HttpServletResponse.SC_FORBIDDEN,
                        "Bạn không có quyền truy cập khu vực Quản lý.");
            }
            return;
        }

        // 4. /nhan-vien/* → CHỈ vai trò NV được vào (QL KHÔNG được vào khu vực NV)
        if (path.startsWith("/nhan-vien/") && !isStaff) {
            if (isAdmin) {
                // Quản lý cố truy cập trang Nhân viên → chuyển về trang admin
                res.sendRedirect(req.getContextPath() + "/admin/dashboard");
            } else {
                res.sendError(HttpServletResponse.SC_FORBIDDEN,
                        "Bạn không có quyền truy cập khu vực Nhân viên.");
            }
            return;
        }

        // 5. Cho phép tiếp tục
        chain.doFilter(request, response);
    }
}
