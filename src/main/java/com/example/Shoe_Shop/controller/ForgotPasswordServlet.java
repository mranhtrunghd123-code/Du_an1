package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.service.AuthService;
import com.example.Shoe_Shop.service.AuthService.ForgotPasswordResult;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password", "/quen-mat-khau"})
public class ForgotPasswordServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/forgot-password.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        ForgotPasswordResult result = authService.resetPassword(email, phone);

        if (result.isSuccess()) {
            request.setAttribute("successMessage", result.getMessage());
            request.setAttribute("newPassword", result.getNewPassword());
            request.setAttribute("emailSent", result.isEmailSent());
        } else {
            request.setAttribute("errorMessage", result.getMessage());
        }

        request.setAttribute("emailInput", email);
        request.setAttribute("phoneInput", phone);

        request.getRequestDispatcher("/WEB-INF/views/forgot-password.jsp")
                .forward(request, response);
    }
}
