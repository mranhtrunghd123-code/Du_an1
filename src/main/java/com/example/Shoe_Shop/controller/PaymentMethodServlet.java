package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.PaymentMethod;
import com.example.Shoe_Shop.service.PaymentMethodService;
import com.example.Shoe_Shop.utils.StoreConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/payment-methods")
public class PaymentMethodServlet extends HttpServlet {

    private final PaymentMethodService service = new PaymentMethodService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        List<PaymentMethod> methods = service.getAllPaymentMethods();
        request.setAttribute("methods", methods);

        // Truyền thông tin cấu hình tài khoản ngân hàng thụ hưởng VietQR
        request.setAttribute("bankName", StoreConfig.BANK_NAME);
        request.setAttribute("bankShortName", StoreConfig.BANK_SHORT_NAME);
        request.setAttribute("bankAccountNo", StoreConfig.BANK_ACCOUNT_NO);
        request.setAttribute("bankAccountName", StoreConfig.BANK_ACCOUNT_NAME);
        request.setAttribute("previewQrUrl", StoreConfig.generateVietQrUrl(2000000, "THU_NGAN_TEST"));

        request.getRequestDispatcher("/WEB-INF/views/admin/payment-methods.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        String action = request.getParameter("action");

        try {
            if ("toggle".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                service.toggleStatus(id);
                session.setAttribute("successMessage", "Thay đổi trạng thái phương thức thanh toán thành công!");
            } else if ("update_bank".equals(action)) {
                String bankName = request.getParameter("bankName");
                String bankShort = request.getParameter("bankShortName");
                String accNo = request.getParameter("bankAccountNo");
                String accName = request.getParameter("bankAccountName");
                StoreConfig.updateBankConfig(bankName, bankShort, accNo, accName);
                session.setAttribute("successMessage", "Cập nhật tài khoản ngân hàng thụ hưởng VietQR thành công!");
            } else if ("save".equals(action)) {
                String idStr = request.getParameter("id");
                String code = request.getParameter("maPhuongThuc");
                String name = request.getParameter("tenPhuongThuc");

                if (idStr != null && !idStr.trim().isEmpty()) {
                    PaymentMethod pm = service.getById(Integer.parseInt(idStr.trim()));
                    if (pm != null) {
                        pm.setMaPhuongThuc(code.trim().toUpperCase());
                        pm.setTenPhuongThuc(name.trim());
                        service.update(pm);
                        session.setAttribute("successMessage", "Cập nhật phương thức thanh toán thành công!");
                    }
                } else {
                    PaymentMethod pm = new PaymentMethod();
                    pm.setMaPhuongThuc(code.trim().toUpperCase());
                    pm.setTenPhuongThuc(name.trim());
                    pm.setTrangThai(true);
                    service.create(pm);
                    session.setAttribute("successMessage", "Thêm mới phương thức thanh toán thành công!");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/admin/payment-methods");
    }
}
