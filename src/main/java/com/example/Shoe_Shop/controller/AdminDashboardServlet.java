
package com.example.Shoe_Shop.servlet;

import com.example.Shoe_Shop.service.DashboardService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final DashboardService dashboardService =
            new DashboardService();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        try {
            // Lấy số liệu từ database
            request.setAttribute(
                    "totalProducts",
                    dashboardService.getTotalProducts()
            );

            request.setAttribute(
                    "totalInvoices",
                    dashboardService.getTotalInvoices()
            );

            request.setAttribute(
                    "totalCustomers",
                    dashboardService.getTotalCustomers()
            );

            request.setAttribute(
                    "totalEmployees",
                    dashboardService.getTotalEmployees()
            );

            // Hiển thị Dashboard
            request.getRequestDispatcher(
                    "/WEB-INF/views/admin/dashboard.jsp"
            ).forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            request.setAttribute(
                    "error",
                    "Không thể tải dữ liệu Dashboard."
            );

            request.getRequestDispatcher(
                    "/WEB-INF/views/admin/dashboard.jsp"
            ).forward(request, response);
        }
    }
}
