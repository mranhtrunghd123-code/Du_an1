package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.service.InventoryService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/admin/inventory")
public class InventoryServlet extends HttpServlet {

    private final InventoryService inventoryService = new InventoryService();
    private static final int DEFAULT_PAGE_SIZE = 5;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        String filter = req.getParameter("filter");
        String pageStr = req.getParameter("page");
        String sizeStr = req.getParameter("size");
        boolean lowStockOnly = "low_stock".equalsIgnoreCase(filter);

        int pageSize = DEFAULT_PAGE_SIZE;
        if (sizeStr != null && !sizeStr.trim().isEmpty()) {
            try {
                int parsed = Integer.parseInt(sizeStr.trim());
                if (parsed > 0) pageSize = parsed;
            } catch (NumberFormatException ignored) {}
        }

        int currentPage = 1;
        if (pageStr != null && !pageStr.trim().isEmpty()) {
            try {
                currentPage = Math.max(1, Integer.parseInt(pageStr.trim()));
            } catch (NumberFormatException ignored) {}
        }

        HttpSession session = req.getSession();
        if (session.getAttribute("successMessage") != null) {
            req.setAttribute("successMessage", session.getAttribute("successMessage"));
            session.removeAttribute("successMessage");
        }
        if (session.getAttribute("errorMessage") != null) {
            req.setAttribute("errorMessage", session.getAttribute("errorMessage"));
            session.removeAttribute("errorMessage");
        }

        try {
            long totalCount = inventoryService.countStock(keyword, lowStockOnly);
            int totalPages = (int) Math.ceil((double) totalCount / pageSize);
            if (totalPages < 1) totalPages = 1;
            if (currentPage > totalPages) currentPage = totalPages;

            var stockList = inventoryService.getStockList(keyword, lowStockOnly, currentPage, pageSize);

            req.setAttribute("stockList", stockList);
            req.setAttribute("currentPage", currentPage);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("totalCount", totalCount);
            req.setAttribute("pageSize", pageSize);
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Lỗi tải danh sách tồn kho: " + e.getMessage());
        }

        req.setAttribute("keyword", keyword);
        req.setAttribute("filter", filter != null ? filter : "all");

        req.getRequestDispatcher("/WEB-INF/views/admin/inventory/index.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        String spctIdStr = req.getParameter("spctId");
        String quantityStr = req.getParameter("quantity");
        String ghiChu = req.getParameter("ghiChu");

        HttpSession session = req.getSession();

        try {
            int spctId = Integer.parseInt(spctIdStr);
            int quantity = Integer.parseInt(quantityStr);

            if ("import".equalsIgnoreCase(action)) {
                inventoryService.importStock(spctId, quantity, ghiChu);
                session.setAttribute("successMessage", "Nhập kho thành công!");
            } else if ("adjust".equalsIgnoreCase(action)) {
                inventoryService.adjustStock(spctId, quantity, ghiChu);
                session.setAttribute("successMessage", "Điều chỉnh số lượng tồn kho thành công!");
            }
        } catch (Exception e) {
            session.setAttribute("errorMessage", "Thao tác thất bại: " + e.getMessage());
        }

        resp.sendRedirect(req.getContextPath() + "/admin/inventory");
    }
}
