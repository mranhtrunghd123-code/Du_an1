package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.Invoice;
import com.example.Shoe_Shop.entity.InvoiceDetail;
import com.example.Shoe_Shop.entity.InvoiceHistory;
import com.example.Shoe_Shop.entity.Payment;
import com.example.Shoe_Shop.repository.CustomerRepository;
import com.example.Shoe_Shop.repository.EmployeeRepository;
import com.example.Shoe_Shop.service.InvoiceService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet(urlPatterns = {
        "/admin/invoices",
        "/admin/orders",
        "/nhan-vien/invoices"
})
public class InvoiceManagementServlet extends HttpServlet {

    private final InvoiceService invoiceService = new InvoiceService();
    private final EmployeeRepository employeeRepository = new EmployeeRepository();
    private final CustomerRepository customerRepository = new CustomerRepository();
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if ("view".equals(action)) {
            viewInvoiceDetail(request, response);
            return;
        }

        if ("print".equals(action)) {
            printInvoice(request, response);
            return;
        }

        // Danh sách hóa đơn có bộ lọc đa trường và phân trang
        String search = request.getParameter("search");
        String status = request.getParameter("status");
        String priceRange = request.getParameter("priceRange");
        String fromDateStr = request.getParameter("fromDate");
        String toDateStr = request.getParameter("toDate");

        Integer employeeId = null;
        try {
            String empStr = request.getParameter("employeeId");
            if (empStr != null && !empStr.trim().isEmpty()) {
                employeeId = Integer.parseInt(empStr.trim());
            }
        } catch (Exception ignored) {}

        Integer customerId = null;
        try {
            String custStr = request.getParameter("customerId");
            if (custStr != null && !custStr.trim().isEmpty()) {
                customerId = Integer.parseInt(custStr.trim());
            }
        } catch (Exception ignored) {}

        LocalDate fromDate = null;
        LocalDate toDate = null;
        try {
            if (fromDateStr != null && !fromDateStr.trim().isEmpty()) {
                fromDate = LocalDate.parse(fromDateStr.trim(), DATE_FORMATTER);
            }
            if (toDateStr != null && !toDateStr.trim().isEmpty()) {
                toDate = LocalDate.parse(toDateStr.trim(), DATE_FORMATTER);
            }
        } catch (Exception ignored) {}

        int page = 1;
        int pageSize = 10;
        try {
            String pageStr = request.getParameter("page");
            if (pageStr != null && !pageStr.trim().isEmpty()) {
                page = Math.max(1, Integer.parseInt(pageStr.trim()));
            }
        } catch (Exception ignored) {}
        try {
            String sizeStr = request.getParameter("pageSize");
            if (sizeStr != null && !sizeStr.trim().isEmpty()) {
                int parsedSize = Integer.parseInt(sizeStr.trim());
                if (parsedSize == 5 || parsedSize == 10 || parsedSize == 20 || parsedSize == 50) {
                    pageSize = parsedSize;
                }
            }
        } catch (Exception ignored) {}

        List<Invoice> invoiceList = invoiceService.getInvoices(search, status, employeeId, customerId, priceRange, fromDate, toDate, page, pageSize);
        long totalItems = invoiceService.countInvoices(search, status, employeeId, customerId, priceRange, fromDate, toDate);
        long totalPages = Math.max(1, (totalItems + pageSize - 1) / pageSize);
        if (page > totalPages) {
            page = (int) totalPages;
            invoiceList = invoiceService.getInvoices(search, status, employeeId, customerId, priceRange, fromDate, toDate, page, pageSize);
        }

        request.setAttribute("invoiceList", invoiceList);
        request.setAttribute("employeeList", employeeRepository.findAll());
        request.setAttribute("customerList", customerRepository.findAll());
        request.setAttribute("currentPage", page);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalItems", totalItems);
        request.setAttribute("search", search);
        request.setAttribute("status", status);
        request.setAttribute("employeeId", employeeId);
        request.setAttribute("customerId", customerId);
        request.setAttribute("priceRange", priceRange);
        request.setAttribute("fromDate", fromDateStr);
        request.setAttribute("toDate", toDateStr);

        request.getRequestDispatcher("/WEB-INF/views/admin/invoices.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        String operatorName = (session != null) ? (String) session.getAttribute("username") : "Quản lý";

        String action = request.getParameter("action");
        if ("cancel".equals(action)) {
            try {
                int invoiceId = Integer.parseInt(request.getParameter("invoiceId"));
                String reason = request.getParameter("reason");
                invoiceService.cancelInvoice(invoiceId, reason, operatorName);
                session.setAttribute("successMessage", "Hủy hóa đơn thành công!");
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            }
        }

        response.sendRedirect(request.getRequestURI());
    }

    private void viewInvoiceDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String baseFallback = request.getRequestURI().contains("/nhan-vien/")
                ? request.getContextPath() + "/nhan-vien/invoices"
                : request.getContextPath() + "/admin/invoices";
        try {
            int invoiceId = Integer.parseInt(request.getParameter("id"));
            Invoice invoice = invoiceService.getInvoiceById(invoiceId);
            if (invoice == null) {
                response.sendRedirect(baseFallback);
                return;
            }

            List<InvoiceDetail> details = invoiceService.getInvoiceDetails(invoiceId);
            List<Payment> payments = invoiceService.getPaymentsByInvoiceId(invoiceId);
            List<InvoiceHistory> histories = invoiceService.getHistoriesByInvoiceId(invoiceId);

            request.setAttribute("invoice", invoice);
            request.setAttribute("details", details);
            request.setAttribute("payments", payments);
            request.setAttribute("histories", histories);

            request.getRequestDispatcher("/WEB-INF/views/admin/invoice-detail.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(baseFallback);
        }
    }

    private void printInvoice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String baseFallback = request.getRequestURI().contains("/nhan-vien/")
                ? request.getContextPath() + "/nhan-vien/invoices"
                : request.getContextPath() + "/admin/invoices";
        try {
            int invoiceId = Integer.parseInt(request.getParameter("id"));
            Invoice invoice = invoiceService.getInvoiceById(invoiceId);
            if (invoice == null) {
                response.sendRedirect(baseFallback);
                return;
            }

            List<InvoiceDetail> details = invoiceService.getInvoiceDetails(invoiceId);
            List<Payment> payments = invoiceService.getPaymentsByInvoiceId(invoiceId);

            request.setAttribute("invoice", invoice);
            request.setAttribute("details", details);
            request.setAttribute("payments", payments);

            request.getRequestDispatcher("/WEB-INF/views/admin/invoice-print.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(baseFallback);
        }
    }
}
