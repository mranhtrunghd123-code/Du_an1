package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.dto.StatisticDTO.*;
import com.example.Shoe_Shop.entity.Brand;
import com.example.Shoe_Shop.repository.BrandRepository;
import com.example.Shoe_Shop.repository.UserRepository;
import com.example.Shoe_Shop.service.DashboardService;
import com.example.Shoe_Shop.service.EmailService;
import com.example.Shoe_Shop.service.ReportEmailTemplate;
import com.example.Shoe_Shop.utils.ExcelReportExporter;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

@WebServlet(urlPatterns = {"/admin/dashboard", "/admin/statistics"})
public class AdminDashboardServlet extends HttpServlet {

    private final DashboardService dashboardService = new DashboardService();
    private final BrandRepository brandRepository = new BrandRepository();
    private final UserRepository userRepository = new UserRepository();
    private final EmailService emailService = new EmailService();
    private final ReportEmailTemplate reportEmailTemplate = new ReportEmailTemplate();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        int days = 1;
        try {
            days = Math.max(1, Math.min(3650, Integer.parseInt(request.getParameter("days"))));
        } catch (Exception ignored) {}

        LocalDate toDate = LocalDate.now();
        LocalDate fromDate = toDate.minusDays(Math.max(1, days) - 1L);
        try {
            LocalDate requestedFrom = LocalDate.parse(request.getParameter("fromDate"));
            LocalDate requestedTo = LocalDate.parse(request.getParameter("toDate"));
            if (requestedFrom.isAfter(requestedTo)) {
                throw new IllegalArgumentException("Invalid date range");
            }
            fromDate = requestedFrom;
            toDate = requestedTo;
        } catch (RuntimeException ignored) {}
        days = (int) ChronoUnit.DAYS.between(fromDate, toDate) + 1;
        Integer brandId = null;
        try {
            String brandParam = request.getParameter("brandId");
            if (brandParam != null && !brandParam.isBlank()) {
                int candidateId = Integer.parseInt(brandParam);
                if (brandRepository.findAllActive().stream()
                        .anyMatch(brand -> brand.getThuongHieuID().equals(candidateId))) {
                    brandId = candidateId;
                }
            }
        } catch (NumberFormatException ignored) {}
        int chartYear = LocalDate.now().getYear();
        try {
            int requestedYear = Integer.parseInt(request.getParameter("chartYear"));
            if (requestedYear >= 2000 && requestedYear <= LocalDate.now().getYear()) {
                chartYear = requestedYear;
            }
        } catch (NumberFormatException ignored) {}
        String overviewPeriod = request.getParameter("overviewPeriod");
        if (!"week".equals(overviewPeriod) && !"month".equals(overviewPeriod)) {
            overviewPeriod = "day";
        }
        String datePreset = request.getParameter("datePreset");
        if (!isKnownDatePreset(datePreset)) {
            datePreset = "today";
        }
        boolean hasDateFilter = request.getParameter("fromDate") != null
                && !request.getParameter("fromDate").isBlank()
                && request.getParameter("toDate") != null
                && !request.getParameter("toDate").isBlank();
        String filterQuery = "?fromDate=" + (hasDateFilter ? fromDate : "")
                + "&toDate=" + (hasDateFilter ? toDate : "")
                + (brandId == null ? "" : "&brandId=" + brandId)
                + "&overviewPeriod=" + overviewPeriod
                + "&datePreset=" + datePreset
                + "&chartYear=" + chartYear;

        List<String> adminEmails = userRepository.findActiveAdminEmails();
        if (adminEmails.isEmpty()) {
            request.getSession().setAttribute("msgError",
                    "Không tìm thấy tài khoản Admin/Quản lý đang hoạt động nào có cấu hình email.");
            response.sendRedirect(request.getContextPath() + "/admin/dashboard" + filterQuery);
            return;
        }

        FullDashboardData data = dashboardService.getFullDashboardDataForAdminReport(
                fromDate, toDate, brandId, 5, 15
        );
        boolean sent = emailService.sendReportEmail(
                adminEmails,
                "[Shoe Shop] Báo cáo tổng hợp " + fromDate + " - " + toDate,
                reportEmailTemplate.render(data, fromDate, toDate),
                ExcelReportExporter.toBytes(data, days),
                "bao-cao-thong-ke-" + days + "-ngay.xlsx"
        );
        if (sent) {
            request.getSession().setAttribute("msgSuccess",
                    "Đã gửi báo cáo tổng hợp về " + adminEmails.size()
                            + " email Admin: " + String.join(", ", adminEmails));
        } else {
            request.getSession().setAttribute("msgError",
                    "Không gửi được báo cáo. Kiểm tra cấu hình SMTP hoặc danh sách email Admin.");
        }
        response.sendRedirect(request.getContextPath() + "/admin/dashboard" + filterQuery);
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            List<Brand> brands = brandRepository.findAllActive();
            LocalDate today = LocalDate.now();
            int days = 1;
            String daysParam = request.getParameter("days");
            if (daysParam != null && !daysParam.trim().isEmpty()) {
                try {
                    days = Math.max(1, Math.min(3650, Integer.parseInt(daysParam)));
                } catch (NumberFormatException ignored) {}
            }

            LocalDate fromDate = today.minusDays(days - 1L);
            LocalDate toDate = today;
            String fromDateParam = request.getParameter("fromDate");
            String toDateParam = request.getParameter("toDate");
            String filterError = null;
            String fromDateFilter = "";
            String toDateFilter = "";
            if ((fromDateParam != null && !fromDateParam.isBlank())
                    || (toDateParam != null && !toDateParam.isBlank())) {
                try {
                    if (fromDateParam == null || fromDateParam.isBlank()
                            || toDateParam == null || toDateParam.isBlank()) {
                        throw new IllegalArgumentException("Vui lòng chọn đầy đủ ngày bắt đầu và ngày kết thúc.");
                    }
                    fromDate = LocalDate.parse(fromDateParam);
                    toDate = LocalDate.parse(toDateParam);
                    if (fromDate.isAfter(toDate)) {
                        throw new IllegalArgumentException("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc.");
                    }
                    fromDateFilter = fromDate.toString();
                    toDateFilter = toDate.toString();
                } catch (RuntimeException exception) {
                    filterError = exception instanceof IllegalArgumentException
                            ? exception.getMessage()
                            : "Khoảng thời gian không hợp lệ.";
                    fromDate = today;
                    toDate = today;
                }
            }

            Integer brandId = null;
            String brandParam = request.getParameter("brandId");
            if (brandParam != null && !brandParam.isBlank()) {
                try {
                    int requestedBrandId = Integer.parseInt(brandParam);
                    boolean activeBrand = brands.stream()
                            .anyMatch(brand -> brand.getThuongHieuID().equals(requestedBrandId));
                    if (activeBrand) {
                        brandId = requestedBrandId;
                    } else {
                        filterError = "Thương hiệu được chọn không hợp lệ.";
                    }
                } catch (NumberFormatException exception) {
                    filterError = "Thương hiệu được chọn không hợp lệ.";
                }
            }

            days = (int) ChronoUnit.DAYS.between(fromDate, toDate) + 1;
            String overviewPeriodFilter = request.getParameter("overviewPeriod");
            if (!"week".equals(overviewPeriodFilter) && !"month".equals(overviewPeriodFilter)) {
                overviewPeriodFilter = "day";
            }
            String datePresetFilter = request.getParameter("datePreset");
            if (!isKnownDatePreset(datePresetFilter)) {
                boolean datesSpecified = (fromDateParam != null && !fromDateParam.isBlank())
                        || (toDateParam != null && !toDateParam.isBlank());
                datePresetFilter = datesSpecified ? "custom" : "today";
            }
            int chartYear = today.getYear();
            String chartYearParam = request.getParameter("chartYear");
            if (chartYearParam != null && !chartYearParam.isBlank()) {
                try {
                    int requestedYear = Integer.parseInt(chartYearParam);
                    if (requestedYear < 2000 || requestedYear > today.getYear()) {
                        throw new NumberFormatException("Year is outside the supported range");
                    }
                    chartYear = requestedYear;
                } catch (NumberFormatException exception) {
                    filterError = "Năm thống kê biểu đồ không hợp lệ.";
                }
            }
            FullDashboardData data = dashboardService.getFullDashboardData(fromDate, toDate, brandId, 5, 15);

            if ("xlsx".equalsIgnoreCase(request.getParameter("format"))) {
                ExcelReportExporter.write(response, data, days, request.getParameter("section"));
                return;
            }

            // Gán dữ liệu sang request
            request.setAttribute("summary", data.getSummary());
            request.setAttribute("revenueChartData", data.getRevenueChartData());
            request.setAttribute("topSellingProducts", data.getTopSellingProducts());
            request.setAttribute("slowSellingProducts", data.getSlowSellingProducts());
            request.setAttribute("employeeRevenues", data.getEmployeeRevenues());
            request.setAttribute("inventoryAlerts", data.getInventoryAlerts());
            List<RevenueByTime> monthlyRevenue = dashboardService.getMonthlyRevenueByYear(chartYear, brandId);
            List<BrandPerformance> brandPerformance =
                    dashboardService.getBrandPerformance(fromDate, toDate, brandId);
            request.setAttribute("monthlyRevenueByYear", monthlyRevenue);
            request.setAttribute("brandPerformance", brandPerformance);
            request.setAttribute("brands", brands);
            request.setAttribute("selectedBrandId", brandId == null ? "" : brandId.toString());
            request.setAttribute("overviewPeriodFilter", overviewPeriodFilter);
            request.setAttribute("datePresetFilter", datePresetFilter);
            request.setAttribute("fromDateFilter", fromDateFilter);
            request.setAttribute("toDateFilter", toDateFilter);
            request.setAttribute("chartYearFilter", chartYear);
            request.setAttribute("currentYear", today.getYear());
            request.setAttribute("filterError", filterError);

            request.setAttribute("totalProducts", data.getSummary().getTongSanPham());
            request.setAttribute("totalInvoices", data.getSummary().getTongDonHang());
            request.setAttribute("totalCustomers", data.getSummary().getTongKhachHang());
            request.setAttribute("totalEmployees", dashboardService.getTotalEmployees());

            // Chuyển đổi dữ liệu biểu đồ sang JSON để render bằng Chart.js
            List<String> monthlyLabels = new ArrayList<>();
            List<Number> monthlyRevenues = new ArrayList<>();
            for (RevenueByTime item : monthlyRevenue) {
                monthlyLabels.add(item.getThoiGian());
                monthlyRevenues.add(item.getDoanhThu());
            }
            List<String> brandLabels = new ArrayList<>();
            List<Number> brandProfits = new ArrayList<>();
            List<Number> brandRevenues = new ArrayList<>();
            List<Number> brandQuantities = new ArrayList<>();
            for (BrandPerformance brand : brandPerformance) {
                brandLabels.add(brand.getThuongHieu());
                brandProfits.add(brand.getLoiNhuan());
                brandRevenues.add(brand.getDoanhThu());
                brandQuantities.add(brand.getSoLuongBan());
            }
            request.setAttribute("monthlyLabelsJson", gson.toJson(monthlyLabels));
            request.setAttribute("monthlyRevenuesJson", gson.toJson(monthlyRevenues));
            request.setAttribute("brandLabelsJson", gson.toJson(brandLabels));
            request.setAttribute("brandProfitsJson", gson.toJson(brandProfits));
            request.setAttribute("brandRevenuesJson", gson.toJson(brandRevenues));
            request.setAttribute("brandQuantitiesJson", gson.toJson(brandQuantities));

            request.setAttribute("currentDaysFilter", days);
            jakarta.servlet.http.HttpSession session = request.getSession(false);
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

            // Forward tới view
            request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp")
                    .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải dữ liệu Thống kê & Báo cáo: " + e.getMessage());
            request.setAttribute("monthlyLabelsJson", "[]");
            request.setAttribute("monthlyRevenuesJson", "[]");
            request.setAttribute("brandLabelsJson", "[]");
            request.setAttribute("brandProfitsJson", "[]");
            request.setAttribute("brandRevenuesJson", "[]");
            request.setAttribute("brandQuantitiesJson", "[]");
            request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp")
                    .forward(request, response);
        }
    }

    private boolean isKnownDatePreset(String preset) {
        return "today".equals(preset) || "last7".equals(preset)
                || "thisMonth".equals(preset) || "lastMonth".equals(preset)
                || "thisYear".equals(preset) || "custom".equals(preset);
    }
}
