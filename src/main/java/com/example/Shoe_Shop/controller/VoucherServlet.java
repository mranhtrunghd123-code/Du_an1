package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.DiscountVoucher;
import com.example.Shoe_Shop.service.VoucherService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet("/admin/vouchers")
public class VoucherServlet extends HttpServlet {

    private final VoucherService voucherService = new VoucherService();
    private static final DateTimeFormatter DATETIME_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String keyword = request.getParameter("keyword");
        String filter = request.getParameter("filter");

        // Nếu người dùng chọn lọc theo chiến dịch mùa
        if ((keyword == null || keyword.trim().isEmpty()) && filter != null && !filter.trim().isEmpty() && !"ALL".equalsIgnoreCase(filter)) {
            keyword = filter.trim();
        }

        int page = 1;
        int pageSize = 10;
        try {
            String p = request.getParameter("page");
            if (p != null) page = Math.max(1, Integer.parseInt(p));
        } catch (Exception ignored) {}

        List<DiscountVoucher> vouchers = voucherService.getVouchers(keyword, page, pageSize);
        long totalItems = voucherService.countVouchers(keyword);
        long totalPages = (totalItems + pageSize - 1) / pageSize;

        request.setAttribute("vouchers", vouchers);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", Math.max(1, totalPages));
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("keyword", keyword);
        request.setAttribute("currentFilter", filter != null ? filter : "ALL");

        request.getRequestDispatcher("/WEB-INF/views/admin/vouchers.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        String action = request.getParameter("action");

        try {
            if ("toggle".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                voucherService.toggleStatus(id);
                session.setAttribute("successMessage", "Thay đổi trạng thái phiếu giảm giá thành công.");

            } else if ("save".equals(action)) {
                String idStr = request.getParameter("id");
                String code = request.getParameter("maPhieu");
                String name = request.getParameter("tenPhieu");
                String type = request.getParameter("loaiGiam");
                BigDecimal value = new BigDecimal(request.getParameter("giaTriGiam"));
                
                String maxStr = request.getParameter("giamToiDa");
                BigDecimal maxDiscount = (maxStr != null && !maxStr.trim().isEmpty()) ? new BigDecimal(maxStr.trim()) : null;
                if (maxDiscount != null && maxDiscount.compareTo(BigDecimal.ZERO) <= 0) {
                    maxDiscount = null;
                }

                String minOrderStr = request.getParameter("donToiThieu");
                BigDecimal minOrder = (minOrderStr != null && !minOrderStr.trim().isEmpty()) ? new BigDecimal(minOrderStr.trim()) : null;
                if (minOrder != null && minOrder.compareTo(BigDecimal.ZERO) <= 0) {
                    minOrder = null;
                }

                int quantity = Integer.parseInt(request.getParameter("soLuong"));
                LocalDateTime startDate = LocalDateTime.parse(request.getParameter("ngayBatDau"), DATETIME_FORMATTER);
                LocalDateTime endDate = LocalDateTime.parse(request.getParameter("ngayKetThuc"), DATETIME_FORMATTER);

                if (idStr != null && !idStr.trim().isEmpty()) {
                    // Update
                    DiscountVoucher v = voucherService.getVoucherById(Integer.parseInt(idStr.trim()));
                    if (v != null) {
                        v.setMaPhieu(code.trim().toUpperCase());
                        v.setTenPhieu(name.trim());
                        v.setLoaiGiam(type);
                        v.setGiaTriGiam(value);
                        v.setGiamToiDa(maxDiscount);
                        v.setDonToiThieu(minOrder);
                        v.setSoLuong(quantity);
                        v.setNgayBatDau(startDate);
                        v.setNgayKetThuc(endDate);
                        voucherService.updateVoucher(v);
                        session.setAttribute("successMessage", "Cập nhật phiếu giảm giá thành công!");
                    }
                } else {
                    // Create
                    DiscountVoucher v = new DiscountVoucher();
                    v.setMaPhieu(code.trim().toUpperCase());
                    v.setTenPhieu(name.trim());
                    v.setLoaiGiam(type);
                    v.setGiaTriGiam(value);
                    v.setGiamToiDa(maxDiscount);
                    v.setDonToiThieu(minOrder);
                    v.setSoLuong(quantity);
                    v.setNgayBatDau(startDate);
                    v.setNgayKetThuc(endDate);
                    v.setTrangThai(true);
                    voucherService.createVoucher(v);
                    session.setAttribute("successMessage", "Thêm phiếu giảm giá mới thành công!");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/admin/vouchers");
    }
}
