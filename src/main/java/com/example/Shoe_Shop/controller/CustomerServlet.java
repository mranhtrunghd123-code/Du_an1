package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.Customer;
import com.example.Shoe_Shop.service.CustomerService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "CustomerServlet", urlPatterns = {"/admin/customers", "/admin/customer"})
public class CustomerServlet extends HttpServlet {

    private final CustomerService customerService = new CustomerService();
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
            case "detail":
                handleDetail(request, response);
                break;
            case "set-default-address":
                handleSetDefaultAddress(request, response);
                break;
            case "delete-address":
                handleDeleteAddress(request, response);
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
            case "add-address":
                handleAddAddress(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/admin/customers");
                break;
        }
    }

    // Hiển thị danh sách khách hàng có phân trang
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
        long totalItems = customerService.countSearchCustomers(keyword);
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

        List<Customer> customerList = customerService.searchCustomersPaginated(keyword, currentPage, PAGE_SIZE);

        request.setAttribute("customers", customerList);
        request.setAttribute("keyword", keyword);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("pageSize", PAGE_SIZE);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
        request.setAttribute("nextCode", customerService.generateNextCustomerCode());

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

        request.getRequestDispatcher("/WEB-INF/views/admin/customer/index.jsp").forward(request, response);
    }

    // Xem chi tiết khách hàng và địa chỉ
    private void handleDetail(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                Customer c = customerService.getCustomerById(id);
                if (c != null) {
                    request.getSession().setAttribute("selectedCustomer", c);
                }
            } catch (NumberFormatException ignored) {}
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers");
    }

    // Bật/tắt trạng thái hoạt động của khách hàng
    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        String page = request.getParameter("page");
        String keyword = request.getParameter("keyword");

        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                boolean ok = customerService.toggleStatus(id);
                if (ok) {
                    request.getSession().setAttribute("msgSuccess", "Đã cập nhật trạng thái khách hàng thành công!");
                } else {
                    request.getSession().setAttribute("msgError", "Không thể cập nhật trạng thái!");
                }
            } catch (NumberFormatException e) {
                request.getSession().setAttribute("msgError", "ID không hợp lệ!");
            }
        }
        String redirectUrl = request.getContextPath() + "/admin/customers?page=" + (page != null ? page : "1");
        if (keyword != null && !keyword.isEmpty()) {
            redirectUrl += "&keyword=" + java.net.URLEncoder.encode(keyword, java.nio.charset.StandardCharsets.UTF_8);
        }
        response.sendRedirect(redirectUrl);
    }

    // Thêm mới khách hàng
    private void handleCreate(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String ma = request.getParameter("maKhachHang");
        String hoTen = request.getParameter("hoTen");
        String sdt = request.getParameter("soDienThoai");
        String email = request.getParameter("email");
        String diaChi = request.getParameter("diaChiChiTiet");
        String phuongXa = request.getParameter("phuongXa");
        String tinhThanh = request.getParameter("tinhThanhPho");

        Customer customer = new Customer();
        customer.setMaKhachHang(ma);
        customer.setHoTen(hoTen);
        customer.setSoDienThoai(sdt);
        customer.setEmail(email);

        String error = customerService.createCustomer(customer, diaChi, phuongXa, tinhThanh);
        if (error == null) {
            request.getSession().setAttribute("msgSuccess", "Thêm khách hàng mới thành công!");
        } else {
            request.getSession().setAttribute("msgError", error);
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers");
    }

    // Cập nhật thông tin khách hàng
    private void handleUpdate(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("khachHangID");
        String ma = request.getParameter("maKhachHang");
        String hoTen = request.getParameter("hoTen");
        String sdt = request.getParameter("soDienThoai");
        String email = request.getParameter("email");
        String trangThaiStr = request.getParameter("trangThai");
        String page = request.getParameter("page");

        try {
            int id = Integer.parseInt(idStr);
            Customer customer = new Customer();
            customer.setKhachHangID(id);
            customer.setMaKhachHang(ma);
            customer.setHoTen(hoTen);
            customer.setSoDienThoai(sdt);
            customer.setEmail(email);
            customer.setTrangThai("1".equals(trangThaiStr) || "true".equalsIgnoreCase(trangThaiStr));

            String error = customerService.updateCustomer(customer);
            if (error == null) {
                request.getSession().setAttribute("msgSuccess", "Cập nhật khách hàng thành công!");
            } else {
                request.getSession().setAttribute("msgError", error);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "ID khách hàng không hợp lệ!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers" + (page != null ? "?page=" + page : ""));
    }

    // Thêm địa chỉ mới
    private void handleAddAddress(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String customerIdStr = request.getParameter("customerId");
        String diaChi = request.getParameter("diaChiChiTiet");
        String phuongXa = request.getParameter("phuongXa");
        String tinhThanh = request.getParameter("tinhThanhPho");
        boolean macDinh = "1".equals(request.getParameter("macDinh")) || "true".equalsIgnoreCase(request.getParameter("macDinh"));
        String page = request.getParameter("page");

        try {
            int cId = Integer.parseInt(customerIdStr);
            String error = customerService.addAddress(cId, diaChi, phuongXa, tinhThanh, macDinh);
            if (error == null) {
                request.getSession().setAttribute("msgSuccess", "Thêm địa chỉ cho khách hàng thành công!");
            } else {
                request.getSession().setAttribute("msgError", error);
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "ID khách hàng không hợp lệ!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers" + (page != null ? "?page=" + page : ""));
    }

    // Đặt địa chỉ mặc định
    private void handleSetDefaultAddress(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String cIdStr = request.getParameter("customerId");
        String aIdStr = request.getParameter("addressId");
        String page = request.getParameter("page");

        try {
            int cId = Integer.parseInt(cIdStr);
            int aId = Integer.parseInt(aIdStr);
            boolean ok = customerService.setDefaultAddress(cId, aId);
            if (ok) {
                request.getSession().setAttribute("msgSuccess", "Đã đặt địa chỉ mặc định!");
            } else {
                request.getSession().setAttribute("msgError", "Không thể cập nhật địa chỉ mặc định!");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "Dữ liệu không hợp lệ!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers" + (page != null ? "?page=" + page : ""));
    }

    // Xóa địa chỉ
    private void handleDeleteAddress(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String aIdStr = request.getParameter("addressId");
        String page = request.getParameter("page");

        try {
            int aId = Integer.parseInt(aIdStr);
            boolean ok = customerService.deleteAddress(aId);
            if (ok) {
                request.getSession().setAttribute("msgSuccess", "Đã xóa địa chỉ!");
            } else {
                request.getSession().setAttribute("msgError", "Không thể xóa địa chỉ!");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("msgError", "ID địa chỉ không hợp lệ!");
        }
        response.sendRedirect(request.getContextPath() + "/admin/customers" + (page != null ? "?page=" + page : ""));
    }
}
