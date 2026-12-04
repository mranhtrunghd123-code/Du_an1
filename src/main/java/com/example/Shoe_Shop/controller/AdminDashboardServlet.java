package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.dto.StatisticDTO.*;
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
import java.util.ArrayList;
import java.util.List;

@WebServlet(urlPatterns = {"/admin/dashboard", "/admin/statistics"})
public class AdminDashboardServlet extends HttpServlet {

    private final DashboardService dashboardService = new DashboardService();
    private final UserRepository userRepository = new UserRepository();
    private final EmailService emailService = new EmailService();
    private final ReportEmailTemplate reportEmailTemplate = new ReportEmailTemplate();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        int days = 30;
        try {
            days = Integer.parseInt(request.getParameter("days"));
        } catch (Exception ignored) {}

        List<String> adminEmails = userRepository.findActiveAdminEmails();
        if (adminEmails.isEmpty()) {
            request.getSession().setAttribute("msgError",
                    "Không tìm thấy tài khoản Admin/Quản lý đang hoạt động nào có cấu hình email.");
            response.sendRedirect(request.getContextPath() + "/admin/dashboard?days=" + days);
            return;
        }

        FullDashboardData data = dashboardService.getFullDashboardDataForAdminReport(days, 5, 15);
        boolean sent = emailService.sendReportEmail(
                adminEmails,
                "[Shoe Shop] Báo cáo tổng hợp " + days + " ngày",
                reportEmailTemplate.render(data, days),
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
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?days=" + days);
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            // Tham số bộ lọc (mặc định lấy 30 ngày gần nhất, top 5 bán chạy/chậm, ngưỡng tồn kho 15)
            int days = 30;
            String daysParam = request.getParameter("days");
            if (daysParam != null && !daysParam.trim().isEmpty()) {
                try {
                    days = Integer.parseInt(daysParam);
                } catch (NumberFormatException ignored) {}
            }

            // Lấy toàn bộ dữ liệu thống kê
            FullDashboardData data = dashboardService.getFullDashboardData(days, 5, 15);

            if ("xlsx".equalsIgnoreCase(request.getParameter("format"))) {
                ExcelReportExporter.write(response, data, days);
                return;
            }

            // Gán dữ liệu sang request
            request.setAttribute("summary", data.getSummary());
            request.setAttribute("revenueChartData", data.getRevenueChartData());
            request.setAttribute("topSellingProducts", data.getTopSellingProducts());
            request.setAttribute("slowSellingProducts", data.getSlowSellingProducts());
            request.setAttribute("employeeRevenues", data.getEmployeeRevenues());
            request.setAttribute("inventoryAlerts", data.getInventoryAlerts());

            // Tương thích ngược với các thẻ số lượng cũ
            request.setAttribute("totalProducts", data.getSummary().getTongSanPham());
            request.setAttribute("totalInvoices", data.getSummary().getTongDonHang());
            request.setAttribute("totalCustomers", data.getSummary().getTongKhachHang());
            request.setAttribute("totalEmployees", dashboardService.getTotalEmployees());

            // Chuyển đổi dữ liệu biểu đồ sang JSON để render bằng Chart.js
            List<String> chartLabels = new ArrayList<>();
            List<Number> chartRevenues = new ArrayList<>();
            List<Number> chartProfits = new ArrayList<>();
            List<Number> chartQuantities = new ArrayList<>();

            for (RevenueByTime item : data.getRevenueChartData()) {
                chartLabels.add(item.getThoiGian());
                chartRevenues.add(item.getDoanhThu());
                chartProfits.add(item.getLoiNhuan());
                chartQuantities.add(item.getSoLuongBan());
            }

            // Dữ liệu biểu đồ doanh số theo nhân viên (Pie/Doughnut)
            List<String> empLabels = new ArrayList<>();
            List<Number> empRevenues = new ArrayList<>();
            for (EmployeeRevenue emp : data.getEmployeeRevenues()) {
                empLabels.add(emp.getHoTen());
                empRevenues.add(emp.getTongDoanhThu());
            }

            request.setAttribute("chartLabelsJson", gson.toJson(chartLabels));
            request.setAttribute("chartRevenuesJson", gson.toJson(chartRevenues));
            request.setAttribute("chartProfitsJson", gson.toJson(chartProfits));
            request.setAttribute("chartQuantitiesJson", gson.toJson(chartQuantities));
            request.setAttribute("empLabelsJson", gson.toJson(empLabels));
            request.setAttribute("empRevenuesJson", gson.toJson(empRevenues));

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
            request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp")
                    .forward(request, response);
        }
    }
}
