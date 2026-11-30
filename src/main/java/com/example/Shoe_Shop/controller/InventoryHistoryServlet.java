package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.service.InventoryService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/inventory-history")
public class InventoryHistoryServlet extends HttpServlet {

    private final InventoryService inventoryService = new InventoryService();
    private static final int DEFAULT_PAGE_SIZE = 5;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String loaiGiaoDich = req.getParameter("type");
        String keyword = req.getParameter("keyword");
        String pageStr = req.getParameter("page");
        String sizeStr = req.getParameter("size");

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

        try {
            long totalCount = inventoryService.countHistory(loaiGiaoDich, keyword);
            int totalPages = (int) Math.ceil((double) totalCount / pageSize);
            if (totalPages < 1) totalPages = 1;
            if (currentPage > totalPages) currentPage = totalPages;

            var historyList = inventoryService.getHistory(loaiGiaoDich, keyword, currentPage, pageSize);

            req.setAttribute("historyList", historyList);
            req.setAttribute("currentPage", currentPage);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("totalCount", totalCount);
            req.setAttribute("pageSize", pageSize);
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Lỗi tải lịch sử kho: " + e.getMessage());
        }

        req.setAttribute("selectedType", loaiGiaoDich != null ? loaiGiaoDich : "all");
        req.setAttribute("keyword", keyword);

        req.getRequestDispatcher("/WEB-INF/views/admin/inventory/history.jsp").forward(req, resp);
    }
}
