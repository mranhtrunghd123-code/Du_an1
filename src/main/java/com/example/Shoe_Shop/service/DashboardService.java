
package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.repository.DashboardRepository;

public class DashboardService {

    private final DashboardRepository dashboardRepository =
            new DashboardRepository();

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
}
