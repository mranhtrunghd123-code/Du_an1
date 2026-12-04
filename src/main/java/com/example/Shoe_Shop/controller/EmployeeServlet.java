package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.service.EmployeeService;
import com.example.Shoe_Shop.service.EmailService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "EmployeeServlet", urlPatterns = {"/admin/employees", "/admin/employee"})
public class EmployeeServlet extends HttpServlet {

    private final EmployeeService employeeService = new EmployeeService();
    private final EmailService emailService = new EmailService();
    private static final int PAGE_SIZE = 5; // Tối đa 5 bản ghi mỗi trang
    private static final int MAX_DISPLAY_PAGES = 5; // Tối đa 5 trang hiển thị trên thanh phân trang

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "toggle-status":
                handleToggleStatus(request, response);
                break;
            case "list":
            default:
                handleList(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) {
            action = "";
        }

        switch (action) {
            case "create":
                handleCreate(request, response);
                break;
            case "update":
                handleUpdate(request, response);
                break;
            case "reset-password":
                handleResetPassword(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/admin/employees");
                break;
        }
    }

    // Hiển thị danh sách nhân viên có phân trang
    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("keyword");
        if (keyword != null) {
            keyword = keyword.trim();
        }

        int currentPage = 1;
        String pageStr = request.getParameter("page");
        if (pageStr != null && !pageStr.trim().isEmpty()) {
            try {
                currentPage = Integer.parseInt(pageStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        // Tính toán tổng số bản ghi và tổng số trang
        long totalItems = employeeService.countSearchEmployees(keyword);
        int totalPages = (int) Math.ceil((double) totalItems / PAGE_SIZE);
        if (totalPages <= 0) {
            totalPages = 1;
        }

        if (currentPage < 1) currentPage = 1;
        if (currentPage > totalPages) currentPage = totalPages;

        // Tính dải số trang hiển thị (tối đa 5 trang)
        int startPage = Math.max(1, currentPage - 2);
        int endPage = Math.min(totalPages, startPage + MAX_DISPLAY_PAGES - 1);
        if (endPage - startPage + 1 < MAX_DISPLAY_PAGES) {
            startPage = Math.max(1, endPage - MAX_DISPLAY_PAGES + 1);
        }

        List<Employee> employeeList = employeeService.searchEmployeesPaginated(keyword, currentPage, PAGE_SIZE);

        request.setAttribute("employees", employeeList);
        request.setAttribute("roles", employeeService.getAllRoles());
        request.setAttribute("keyword", keyword);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("pageSize", PAGE_SIZE);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
        request.setAttribute("nextCode", employeeService.generateNextEmployeeCode());

        // Lấy thông báo từ session (nếu có)
        HttpSession session = request.getSession(false);
        if (session != null) {
            if (session.getAttribute("msgSuccess") != null) {
                request.setAttribute("msgSuccess", session.getAttribute("msgSuccess"));
                session.removeAttribute("msgSuccess");
            }
            if (session.getAttribute("msgError") != null) {
                request.setAttribute("msgError", session.getAttribute("msgError"));
                session.removeAttribute("msgError");
            }
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/employee/index.jsp").forward(request, response);
    }

    // Đổi trạng thái (bật/tắt) và đồng bộ tài khoản
    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        String page = request.getParameter("page");
        String keyword = request.getParameter("keyword");

        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                boolean ok = employeeService.toggleStatus(id);
                if (ok) {
                    request.getSession().setAttribute("msgSuccess", "Đã cập nhật trạng thái nhân viên và tài khoản!");
                } else {
                    request.getSession().setAttribute("msgError", "Không thể cập nhật trạng thái nhân viên!");
                }
            } catch (NumberFormatException e) {
                request.getSession().setAttribute("msgError", "ID không hợp lệ!");
            }
        }
        String redirectUrl = request.getContextPath() + "/admin/employees?page=" + (page != null ? page : "1");
        if (keyword != null && !keyword.isEmpty()) {
            redirectUrl += "&keyword=" + java.net.URLEncoder.encode(keyword, java.nio.charset.StandardCharsets.UTF_8);
        }
        response.sendRedirect(redirectUrl);
    }

    // Thêm nhân viên mới
    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String maNV = request.getParameter("maNhanVien");
        String hoTen = request.getParameter("hoTen");
        String gioiTinh = request.getParameter("gioiTinh");
        String ngaySinh = request.getParameter("ngaySinh");
        String sdt = request.getParameter("soDienThoai");
        String diaChi = request.getParameter("diaChi");
        String username = request.getParameter("tenDangNhap");
        String password = request.getParameter("matKhau");
        String email = request.getParameter("email");
        String roleIdStr = request.getParameter("vaiTroID");

        Integer roleId = null;
        if (roleIdStr != null && !roleIdStr.trim().isEmpty()) {
            try {
                roleId = Integer.parseInt(roleIdStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        EmployeeService.CreateEmployeeResult result = employeeService.createEmployeeWithCredentials(
                maNV, hoTen, gioiTinh, ngaySinh, sdt, diaChi, username, password, email, roleId
        );

        if (result.getError() == null) {
            boolean emailSent = emailService.sendEmployeeCredentialsEmail(
                    result.getEmail(), result.getEmployeeName(),
                    result.getUsername(), result.getPassword()
            );
            request.getSession().setAttribute("msgSuccess", emailSent
                    ? "Thêm nhân viên thành công! Tài khoản và mật khẩu đã được gửi về email."
                    : "Thêm nhân viên thành công nhưng chưa gửi được email tài khoản.");
        } else {
            request.getSession().setAttribute("msgError", result.getError());
        }

        response.sendRedirect(request.getContextPath() + "/admin/employees");
    }

    // Cập nhật thông tin nhân viên
    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("nhanVienID");
        String maNV = request.getParameter("maNhanVien");
        String hoTen = request.getParameter("hoTen");
        String gioiTinh = request.getParameter("gioiTinh");
        String ngaySinh = request.getParameter("ngaySinh");
        String sdt = request.getParameter("soDienThoai");
        String diaChi = request.getParameter("diaChi");
        String email = request.getParameter("email");
        String roleIdStr = request.getParameter("vaiTroID");
        String trangThaiStr = request.getParameter("trangThai");
        String page = request.getParameter("page");

        try {
            int id = Integer.parseInt(idStr);
            Integer roleId = null;
            if (roleIdStr != null && !roleIdStr.trim().isEmpty()) {
                roleId = Integer.parseInt(roleIdStr.trim());
            }
            Boolean trangThai = "1".equals(trangThaiStr) || "true".equalsIgnoreCase(trangThaiStr);

            String error = employeeService.updateEmployee(
                    id, maNV, hoTen, gioiTinh, ngaySinh, sdt, diaChi, email, roleId, trangThai
            );

            if (error == null) {
                request.getSession().setAttribute("msgSuccess", "Cập nhật nhân viên thành công!");
            } else {
                request.getSession().setAttribute("msgError", error);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "Dữ liệu không hợp lệ!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/employees" + (page != null ? "?page=" + page : ""));
    }

    // Đặt lại mật khẩu
    private void handleResetPassword(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("nhanVienID");
        String newPass = request.getParameter("matKhauMoi");
        String confirmPass = request.getParameter("xacNhanMatKhau");
        String page = request.getParameter("page");

        try {
            int id = Integer.parseInt(idStr);
            if (newPass == null || newPass.trim().length() < 6) {
                request.getSession().setAttribute("msgError", "Mật khẩu mới phải có ít nhất 6 ký tự!");
            } else if (confirmPass == null || !newPass.equals(confirmPass)) {
                request.getSession().setAttribute("msgError", "Mật khẩu xác nhận không khớp!");
            } else {
                boolean ok = employeeService.resetPassword(id, newPass);
                if (ok) {
                    Employee employee = employeeService.getEmployeeById(id);
                    boolean emailSent = false;
                    if (employee != null && employee.getTaiKhoan() != null
                            && employee.getTaiKhoan().getEmail() != null) {
                        emailSent = emailService.sendNewPasswordEmail(
                                employee.getTaiKhoan().getEmail(),
                                employee.getHoTen(),
                                newPass.trim()
                        );
                    }
                    request.getSession().setAttribute("msgSuccess", emailSent
                            ? "Đặt lại mật khẩu thành công! Mật khẩu mới đã được gửi về email."
                            : "Đặt lại mật khẩu thành công nhưng email nhân viên chưa được cấu hình.");
                } else {
                    request.getSession().setAttribute("msgError", "Không thể đặt lại mật khẩu!");
                }
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "ID không hợp lệ!");
        }

        response.sendRedirect(request.getContextPath() + "/admin/employees" + (page != null ? "?page=" + page : ""));
    }
}
