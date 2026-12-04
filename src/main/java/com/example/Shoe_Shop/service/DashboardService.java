package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.dto.StatisticDTO.*;
import com.example.Shoe_Shop.repository.DashboardRepository;

import java.time.LocalDate;
import java.util.List;

public class DashboardService {

    private final DashboardRepository dashboardRepository = new DashboardRepository();

    public long getTotalProducts() {
        return dashboardRepository.countProducts();
    }

    public long getTotalInvoices() {
        return dashboardRepository.countInvoices();
    }

    public long getTotalCustomers() {
        return dashboardRepository.countCustomers();
    }

    public long getTotalEmployees() {
        return dashboardRepository.countEmployees();
    }

    public SummaryOverview getSummaryOverview() {
        return dashboardRepository.getSummaryOverview();
    }

    public List<RevenueByTime> getRevenueByDays(int days) {
        return dashboardRepository.getRevenueByDays(days);
    }

    public List<TopProduct> getTopSellingProducts(int limit) {
        return dashboardRepository.getTopSellingProducts(limit);
    }

    public List<SlowProduct> getSlowSellingProducts(int limit) {
        return dashboardRepository.getSlowSellingProducts(limit);
    }

    public List<EmployeeRevenue> getEmployeeRevenues() {
        return dashboardRepository.getEmployeeRevenues();
    }

    public List<RevenueByTime> getMonthlyRevenueByYear(int year, Integer brandId) {
        return dashboardRepository.getMonthlyRevenueByYear(year, brandId);
    }

    public List<BrandPerformance> getBrandPerformance(
            LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        return dashboardRepository.getBrandPerformance(fromDate, toDate, brandId);
    }

    public List<InventoryAlert> getInventoryAlerts(int threshold) {
        return dashboardRepository.getInventoryAlerts(threshold);
    }

    public FullDashboardData getFullDashboardData(int days, int topLimit, int alertThreshold) {
        return getFullDashboardData(days, topLimit, alertThreshold, false);
    }

    public FullDashboardData getFullDashboardDataForAdminReport(int days, int topLimit, int alertThreshold) {
        return getFullDashboardData(days, topLimit, alertThreshold, true);
    }

    public FullDashboardData getFullDashboardData(
            LocalDate fromDate, LocalDate toDate, Integer brandId, int topLimit, int alertThreshold
    ) {
        return getFullDashboardData(fromDate, toDate, brandId, topLimit, alertThreshold, false);
    }

    public FullDashboardData getFullDashboardDataForAdminReport(
            LocalDate fromDate, LocalDate toDate, Integer brandId, int topLimit, int alertThreshold
    ) {
        return getFullDashboardData(fromDate, toDate, brandId, topLimit, alertThreshold, true);
    }

    private FullDashboardData getFullDashboardData(
            LocalDate fromDate, LocalDate toDate, Integer brandId,
            int topLimit, int alertThreshold, boolean excludeAdminEmployees
    ) {
        SummaryOverview summary = dashboardRepository.getSummaryOverview(fromDate, toDate, brandId);
        List<RevenueByTime> revenueChartData =
                dashboardRepository.getRevenueByRange(fromDate, toDate, brandId);
        List<TopProduct> topSelling =
                dashboardRepository.getTopSellingProducts(topLimit, fromDate, toDate, brandId);
        List<SlowProduct> slowSelling =
                dashboardRepository.getSlowSellingProducts(topLimit, fromDate, toDate, brandId);
        List<EmployeeRevenue> employeeRevenues = excludeAdminEmployees
                ? dashboardRepository.getEmployeeRevenuesExcludingAdmin(fromDate, toDate, brandId)
                : dashboardRepository.getEmployeeRevenues(fromDate, toDate, brandId);
        List<InventoryAlert> inventoryAlerts = dashboardRepository.getInventoryAlerts(alertThreshold, brandId);

        return new FullDashboardData(
                summary,
                revenueChartData,
                topSelling,
                slowSelling,
                employeeRevenues,
                inventoryAlerts
        );
    }

    private FullDashboardData getFullDashboardData(int days, int topLimit, int alertThreshold, boolean excludeAdminEmployees) {
        SummaryOverview summary = dashboardRepository.getSummaryOverview();
        List<RevenueByTime> revenueChartData = dashboardRepository.getRevenueByDays(days);
        List<TopProduct> topSelling = dashboardRepository.getTopSellingProducts(topLimit);
        List<SlowProduct> slowSelling = dashboardRepository.getSlowSellingProducts(topLimit);
        List<EmployeeRevenue> employeeRevenues = excludeAdminEmployees
                ? dashboardRepository.getEmployeeRevenuesExcludingAdmin()
                : dashboardRepository.getEmployeeRevenues();
        List<InventoryAlert> inventoryAlerts = dashboardRepository.getInventoryAlerts(alertThreshold);

        return new FullDashboardData(
                summary,
                revenueChartData,
                topSelling,
                slowSelling,
                employeeRevenues,
                inventoryAlerts
        );
    }
}
