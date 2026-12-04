package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.service.EmployeeService;
import com.example.Shoe_Shop.service.EmailService;
import com.example.Shoe_Shop.utils.ExcelReportExporter;
import com.example.Shoe_Shop.utils.FileUploadUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "EmployeeServlet", urlPatterns = {"/admin/employees", "/admin/employee"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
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
            case "export-excel":
                handleExportExcel(request, response);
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

    // Hiển thị danh sách nhân viên có bộ lọc & phân trang
    private void handleList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = trimOrNull(request.getParameter("keyword"));
        Integer roleId = parseIntegerOrNull(request.getParameter("roleId"));
        String gender = trimOrNull(request.getParameter("gender"));
        Boolean status = parseStatusOrNull(request.getParameter("status"));
        int pageSize = parsePageSize(request.getParameter("pageSize"));

        int currentPage = 1;
        String pageStr = request.getParameter("page");
        if (pageStr != null && !pageStr.trim().isEmpty()) {
            try {
                currentPage = Integer.parseInt(pageStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        // Tính toán tổng số bản ghi và tổng số trang
        long totalItems = employeeService.countSearchEmployees(keyword, roleId, gender, status);
        int totalPages = (int) Math.ceil((double) totalItems / pageSize);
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

        List<Employee> employeeList = employeeService.searchEmployeesPaginated(
                keyword, roleId, gender, status, currentPage, pageSize
        );
        Map<String, String> avatarMap = new HashMap<>();
        for (Employee emp : employeeList) {
            String url = FileUploadUtil.getEmployeeAvatarUrl(request, emp.getMaNhanVien());
            if (url != null) {
                avatarMap.put(emp.getMaNhanVien(), url);
            }
        }

        request.setAttribute("employees", employeeList);
        request.setAttribute("avatarMap", avatarMap);
        request.setAttribute("roles", employeeService.getAllRoles());
        request.setAttribute("keyword", keyword);
        request.setAttribute("selectedRoleId", roleId);
        request.setAttribute("selectedGender", gender);
        request.setAttribute("selectedStatus", status);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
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

    // Xuất Excel danh sách nhân viên theo bộ lọc hiện tại
    private void handleExportExcel(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String keyword = trimOrNull(request.getParameter("keyword"));
        Integer roleId = parseIntegerOrNull(request.getParameter("roleId"));
        String gender = trimOrNull(request.getParameter("gender"));
        Boolean status = parseStatusOrNull(request.getParameter("status"));
        List<Employee> employees = employeeService.searchEmployees(keyword, roleId, gender, status);
        ExcelReportExporter.writeEmployees(response, employees);
    }

    private String trimOrNull(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private Integer parseIntegerOrNull(String value) {
        if (value == null || value.trim().isEmpty()) return null;
        try {
            return Integer.valueOf(value.trim());
        } catch (NumberFormatException ignored) {
            return null;
        }
    }

    private Boolean parseStatusOrNull(String value) {
        if (value == null || value.trim().isEmpty()) return null;
        String v = value.trim().toLowerCase();
        if ("1".equals(v) || "true".equals(v)) return Boolean.TRUE;
        if ("0".equals(v) || "false".equals(v)) return Boolean.FALSE;
        return null;
    }

    private int parsePageSize(String value) {
        if (value == null || value.trim().isEmpty()) return PAGE_SIZE;
        try {
            int parsed = Integer.parseInt(value.trim());
            if (parsed == 5 || parsed == 10 || parsed == 20) return parsed;
        } catch (NumberFormatException ignored) {}
        return PAGE_SIZE;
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
            throws IOException, ServletException {
        String hoTen = request.getParameter("hoTen");
        String gioiTinh = request.getParameter("gioiTinh");
        String ngaySinh = request.getParameter("ngaySinh");
        String sdt = request.getParameter("soDienThoai");
        String diaChi = trimOrNull(request.getParameter("diaChi"));
        if (diaChi == null) {
            String detail = trimOrNull(request.getParameter("diaChiChiTiet"));
            String ward = trimOrNull(request.getParameter("phuongXa"));
            String province = trimOrNull(request.getParameter("tinhThanh"));
            StringBuilder addr = new StringBuilder();
            if (detail != null) addr.append(detail);
            if (ward != null) {
                if (addr.length() > 0) addr.append(", ");
                addr.append(ward);
            }
            if (province != null) {
                if (addr.length() > 0) addr.append(", ");
                addr.append(province);
            }
            diaChi = addr.length() > 0 ? addr.toString() : null;
        }
        String username = request.getParameter("tenDangNhap");
        String email = request.getParameter("email");
        String roleIdStr = request.getParameter("vaiTroID");

        Integer roleId = null;
        if (roleIdStr != null && !roleIdStr.trim().isEmpty()) {
            try {
                roleId = Integer.parseInt(roleIdStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        EmployeeService.CreateEmployeeResult result = employeeService.createEmployeeWithCredentials(
                null, hoTen, gioiTinh, ngaySinh, sdt, diaChi, username, null, email, roleId
        );

        if (result.getError() == null) {
            try {
                Part avatarPart = request.getPart("avatarFile");
                if (avatarPart != null && avatarPart.getSize() > 0) {
                    String empCode = result.getUsername() != null ? result.getUsername().toUpperCase() : "NV";
                    FileUploadUtil.saveEmployeeAvatar(request, avatarPart, empCode);
                }
            } catch (Exception ignored) {}
            boolean emailSent = emailService.sendEmployeeCredentialsEmail(
                    result.getEmail(), result.getEmployeeName(),
                    result.getUsername(), result.getPassword()
            );
            request.getSession().setAttribute("msgSuccess", emailSent
                    ? "Thêm nhân viên thành công! Tài khoản và mật khẩu đã được gửi về email."
                    : "Thêm nhân viên thành công nhưng chưa gửi được email. Mật khẩu ban đầu (chỉ hiển thị lần này): "
                            + result.getPassword());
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
