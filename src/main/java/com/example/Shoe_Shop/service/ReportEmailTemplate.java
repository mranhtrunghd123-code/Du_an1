package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.dto.StatisticDTO.EmployeeRevenue;
import com.example.Shoe_Shop.dto.StatisticDTO.FullDashboardData;
import com.example.Shoe_Shop.dto.StatisticDTO.RevenueByTime;
import com.example.Shoe_Shop.dto.StatisticDTO.SummaryOverview;
import com.example.Shoe_Shop.dto.StatisticDTO.TopProduct;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public class ReportEmailTemplate {

    private final String template;

    public ReportEmailTemplate() {
        this.template = loadTemplate();
    }

    public String render(FullDashboardData data, int days) {
        return render(data, days + " ngày gần nhất");
    }

    public String render(FullDashboardData data, LocalDate fromDate, LocalDate toDate) {
        return render(data, fromDate + " - " + toDate);
    }

    private String render(FullDashboardData data, String period) {
        List<RevenueByTime> revenueRows = data.getRevenueChartData() == null
                ? Collections.emptyList() : data.getRevenueChartData();
        BigDecimal revenue = BigDecimal.ZERO;
        BigDecimal cost = BigDecimal.ZERO;
        BigDecimal profit = BigDecimal.ZERO;
        long invoices = 0;
        long shoesSold = 0;
        for (RevenueByTime row : revenueRows) {
            revenue = revenue.add(valueOrZero(row.getDoanhThu()));
            cost = cost.add(valueOrZero(row.getGiaVon()));
            profit = profit.add(valueOrZero(row.getLoiNhuan()));
            invoices += row.getSoDonHang();
            shoesSold += row.getSoLuongBan();
        }

        SummaryOverview summary = data.getSummary();
        Map<String, String> values = new HashMap<>();
        values.put("period", period);
        values.put("revenue", formatMoney(revenue));
        values.put("profit", formatMoney(profit));
        values.put("paidInvoices", formatNumber(invoices));
        values.put("shoesSold", formatNumber(shoesSold));
        values.put("cost", formatMoney(cost));
        values.put("margin", formatPercent(revenue, profit));
        values.put("stockQuantity", formatNumber(summary.getTongTonKho()));
        values.put("stockValue", formatMoney(summary.getGiaTriTonKho()));
        values.put("topProductRows", renderTopProducts(data.getTopSellingProducts()));
        values.put("employeeRows", renderEmployees(data.getEmployeeRevenues()));

        String unresolvedTemplate = template;
        for (String key : values.keySet()) {
            unresolvedTemplate = unresolvedTemplate.replace("{{" + key + "}}", "");
        }
        if (unresolvedTemplate.contains("{{")) {
            throw new IllegalStateException("Email report template contains unknown placeholders.");
        }

        String rendered = template;
        for (Map.Entry<String, String> value : values.entrySet()) {
            rendered = rendered.replace("{{" + value.getKey() + "}}", value.getValue());
        }
        return rendered;
    }

    private String renderTopProducts(List<TopProduct> products) {
        if (products == null || products.isEmpty()) {
            return emptyRow(3, "Chưa có dữ liệu sản phẩm bán chạy.");
        }
        StringBuilder rows = new StringBuilder();
        for (TopProduct product : products) {
            rows.append("<tr><td style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(escapeHtml(product.getTenSP()))
                    .append("</td><td align='right' style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(formatNumber(product.getTongDaBan())).append(" đôi")
                    .append("</td><td align='right' style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(formatMoney(product.getTongDoanhThu())).append("</td></tr>");
        }
        return rows.toString();
    }

    private String renderEmployees(List<EmployeeRevenue> employees) {
        if (employees == null || employees.isEmpty()) {
            return emptyRow(3, "Chưa có dữ liệu doanh số nhân viên.");
        }
        StringBuilder rows = new StringBuilder();
        for (EmployeeRevenue employee : employees) {
            if (employee == null || employee.isAdminRole()) {
                continue;
            }
            rows.append("<tr><td style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(escapeHtml(employee.getHoTen()))
                    .append("</td><td align='right' style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(formatNumber(employee.getSoHoaDon()))
                    .append("</td><td align='right' style='padding:9px;border:1px solid #e6ebf2'>")
                    .append(formatMoney(employee.getTongDoanhThu())).append("</td></tr>");
        }
        if (rows.length() == 0) {
            return emptyRow(3, "Chưa có dữ liệu doanh số nhân viên.");
        }
        return rows.toString();
    }

    private String emptyRow(int columns, String message) {
        return "<tr><td colspan='" + columns
                + "' style='padding:9px;border:1px solid #e6ebf2;color:#64748b'>"
                + message + "</td></tr>";
    }

    private String loadTemplate() {
        try (InputStream input = getClass().getClassLoader()
                .getResourceAsStream("email-templates/report-summary.html")) {
            if (input == null) {
                throw new IllegalStateException("Missing email template: email-templates/report-summary.html");
            }
            return new String(input.readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new IllegalStateException("Unable to read report email template.", e);
        }
    }

    private BigDecimal valueOrZero(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private String formatMoney(BigDecimal value) {
        return formatNumber(valueOrZero(value)) + " đ";
    }

    private String formatNumber(BigDecimal value) {
        NumberFormat formatter = NumberFormat.getNumberInstance(Locale.forLanguageTag("vi-VN"));
        formatter.setMaximumFractionDigits(0);
        return formatter.format(value);
    }

    private String formatNumber(long value) {
        NumberFormat formatter = NumberFormat.getNumberInstance(Locale.forLanguageTag("vi-VN"));
        formatter.setMaximumFractionDigits(0);
        return formatter.format(value);
    }

    private String formatPercent(BigDecimal revenue, BigDecimal profit) {
        if (revenue.signum() == 0) return "0%";
        BigDecimal percentage = profit.multiply(BigDecimal.valueOf(100))
                .divide(revenue, 2, java.math.RoundingMode.HALF_UP);
        NumberFormat formatter = NumberFormat.getNumberInstance(Locale.forLanguageTag("vi-VN"));
        formatter.setMinimumFractionDigits(2);
        formatter.setMaximumFractionDigits(2);
        return formatter.format(percentage) + "%";
    }

    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
