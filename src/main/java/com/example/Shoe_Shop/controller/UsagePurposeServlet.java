package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.UsagePurpose;
import com.example.Shoe_Shop.service.UsagePurposeService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(urlPatterns = {"/admin/usage-purposes", "/admin/usage-purposes/new", "/admin/usage-purposes/edit"})
public class UsagePurposeServlet extends HttpServlet {

    private static final int PAGE_SIZE = 5;
    private static final Logger LOGGER = Logger.getLogger(UsagePurposeServlet.class.getName());
    private final UsagePurposeService service = new UsagePurposeService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        String keyword = request.getParameter("keyword");
        if ("/admin/usage-purposes/new".equals(path)) {
            request.setAttribute("formItem", service.newEntity());
            renderForm(request, response, keyword);
        } else if ("/admin/usage-purposes/edit".equals(path)) {
            Integer id = parseId(request.getParameter("id"));
            if (id == null) {
                request.setAttribute("error", "Mã bản ghi không hợp lệ.");
            } else {
                try {
                    UsagePurpose usagePurpose = service.findById(id);
                    if (usagePurpose == null) {
                        request.setAttribute("error", "Không tìm thấy dữ liệu cần sửa.");
                    } else {
                        request.setAttribute("formItem", usagePurpose);
                    }
                } catch (RuntimeException exception) {
                    LOGGER.log(Level.SEVERE, "Không thể tải dữ liệu cần sửa.", exception);
                    request.setAttribute("error", "Không thể tải dữ liệu cần sửa.");
                }
            }
            if (request.getAttribute("formItem") == null) {
                request.setAttribute("formItem", service.newEntity());
            }
            renderForm(request, response, keyword);
        } else if ("/admin/usage-purposes".equals(path)) {
            renderList(request, response, keyword, parsePage(request.getParameter("page")));
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if ("save".equals(action)) {
            save(request, response);
        } else if ("delete".equals(action)) {
            deactivate(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }

    private void save(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String rawId = request.getParameter("id");
        String code = request.getParameter("code");
        String name = request.getParameter("name");
        String active = request.getParameter("active");
        String error = service.save(rawId, code, name, active);
        if (error != null) {
            String redirectUrl = request.getContextPath() + "/admin/usage-purposes?error=" + URLEncoder.encode(error, StandardCharsets.UTF_8);
            response.sendRedirect(redirectUrl);
            return;
        }
        redirectToList(request, response, "saved");
    }

    private void deactivate(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Integer id = parseId(request.getParameter("id"));
        if (id == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try {
            if (!service.deactivate(id)) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
        } catch (RuntimeException exception) {
            LOGGER.log(Level.SEVERE, "Không thể cập nhật trạng thái dữ liệu.", exception);
            request.setAttribute("error", "Không thể cập nhật trạng thái dữ liệu.");
            renderList(request, response, request.getParameter("keyword"),
                    parsePage(request.getParameter("page")));
            return;
        }
        redirectToList(request, response, "deleted");
    }

    private void renderList(
            HttpServletRequest request,
            HttpServletResponse response,
            String keyword,
            int requestedPage
    )
            throws ServletException, IOException {
        request.setAttribute("keyword", keyword == null ? "" : keyword);
        long totalRecords = 0;
        int totalPages = 1;
        int page = 1;
        try {
            totalRecords = service.count(keyword);
            long pageCount = totalRecords / PAGE_SIZE
                    + (totalRecords % PAGE_SIZE == 0 ? 0 : 1);
            totalPages = (int) Math.max(1, Math.min(Integer.MAX_VALUE, pageCount));
            page = Math.min(requestedPage, totalPages);
            int offset = (int) Math.min((long) (page - 1) * PAGE_SIZE, Integer.MAX_VALUE);
            request.setAttribute("records", service.findAll(keyword, offset, PAGE_SIZE));
        } catch (RuntimeException exception) {
            LOGGER.log(Level.SEVERE, "Không thể tải danh sách.", exception);
            request.setAttribute("error", "Không thể tải danh sách. Vui lòng kiểm tra kết nối cơ sở dữ liệu.");
        }
        request.setAttribute("page", page);
        request.setAttribute("pageSize", PAGE_SIZE);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("totalRecords", totalRecords);
        request.getRequestDispatcher("/WEB-INF/views/admin/usage-purpose/list.jsp")
                .forward(request, response);
    }

    private void renderForm(HttpServletRequest request, HttpServletResponse response, String keyword)
            throws ServletException, IOException {
        request.setAttribute("keyword", keyword == null ? "" : keyword);
        request.getRequestDispatcher("/WEB-INF/views/admin/usage-purpose/form.jsp")
                .forward(request, response);
    }

    private void redirectToList(HttpServletRequest request, HttpServletResponse response, String notice)
            throws IOException {
        String redirectUrl = request.getContextPath() + "/admin/usage-purposes?notice=" + notice;
        String keyword = request.getParameter("keyword");
        if (keyword != null && !keyword.isBlank()) {
            redirectUrl += "&keyword=" + URLEncoder.encode(keyword, StandardCharsets.UTF_8);
        }
        String page = request.getParameter("page");
        if (page != null && !page.isBlank()) {
            redirectUrl += "&page=" + URLEncoder.encode(page, StandardCharsets.UTF_8);
        }
        response.sendRedirect(redirectUrl);
    }

    private Integer parseId(String rawId) {
        if (rawId == null || rawId.isBlank()) {
            return null;
        }
        try {
            int id = Integer.parseInt(rawId);
            return id > 0 ? id : null;
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private int parsePage(String rawPage) {
        if (rawPage == null || rawPage.isBlank()) {
            return 1;
        }
        try {
            int page = Integer.parseInt(rawPage);
            return page > 0 ? page : 1;
        } catch (NumberFormatException exception) {
            return 1;
        }
    }
}
