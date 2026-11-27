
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
        if (session == null ||
                session.getAttribute("accountID") == null) {

            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // 2. Lấy vai trò người dùng
        String role = (String) session.getAttribute("role");

        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();

        String path = uri.substring(contextPath.length());

        // 3. Nhân viên không được vào trang quản lý
        if (path.startsWith("/admin/")
                && !"QL".equalsIgnoreCase(role)) {

            res.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Ban khong co quyen truy cap khu vuc quan ly."
            );
            return;
        }

        // 4. Quản lý không được vào khu vực nhân viên
        if (path.startsWith("/nhan-vien/")
                && !"NV".equalsIgnoreCase(role)) {

            res.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Ban khong co quyen truy cap khu vuc nhan vien."
            );
            return;
        }

        // 5. Cho phép tiếp tục
        chain.doFilter(request, response);
    }
}
