package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.repository.CustomerRepository;
import com.example.Shoe_Shop.repository.EmployeeRepository;
import com.example.Shoe_Shop.repository.ProductDetailRepository;
import com.example.Shoe_Shop.service.InvoiceService;
import com.example.Shoe_Shop.service.PaymentMethodService;
import com.example.Shoe_Shop.service.VoucherService;
import com.example.Shoe_Shop.utils.StoreConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

@WebServlet(urlPatterns = {"/admin/pos", "/nhan-vien/pos"})
public class PosServlet extends HttpServlet {

    private final InvoiceService invoiceService = new InvoiceService();
    private final VoucherService voucherService = new VoucherService();
    private final PaymentMethodService paymentMethodService = new PaymentMethodService();
    private final ProductDetailRepository productDetailRepo = new ProductDetailRepository();
    private final CustomerRepository customerRepo = new CustomerRepository();
    private final EmployeeRepository employeeRepo = new EmployeeRepository();
    private final com.example.Shoe_Shop.service.EmailService emailService = new com.example.Shoe_Shop.service.EmailService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        Employee emp = getEmployee(req.getSession(false));
        if ("check_voucher".equals(req.getParameter("action"))) {
            resp.setContentType("application/json;charset=UTF-8");
            Integer checkInvId = getInt(req, "invoiceId");
            String op = (emp != null) ? emp.getHoTen() : "Nhân viên";
            String voucherErr = null;
            if (checkInvId != null) {
                try {
                    voucherErr = invoiceService.validateAndCleanAppliedVoucher(checkInvId, op);
                } catch (Exception ignored) {}
            }
            if (voucherErr != null) {
                HttpSession curSession = req.getSession(true);
                curSession.setAttribute("errorMessage", voucherErr);
                String safeMsg = voucherErr.replace("\\", "\\\\").replace("\"", "\\\"");
                resp.getWriter().write("{\"valid\":false,\"message\":\"" + safeMsg + "\"}");
            } else {
                resp.getWriter().write("{\"valid\":true}");
            }
            return;
        }
        List<Invoice> pendingList = invoiceService.getPendingInvoices();

        // Tự động tạo 1 hóa đơn chờ nếu chưa có
        if (pendingList.isEmpty()) {
            Integer empId = (emp != null) ? emp.getNhanVienID() : 1;
            String op = (emp != null) ? emp.getHoTen() : "Nhân viên";
            Invoice createdInv = invoiceService.createPendingInvoice(empId, null, op);
            pendingList = invoiceService.getPendingInvoices();
        }

        req.setAttribute("pendingInvoices", pendingList);

        java.util.Map<Integer, Integer> pendingItemCounts = new java.util.HashMap<>();
        boolean hasOtherUnpaidWithItems = false;
        for (Invoice pInv : pendingList) {
            int cnt = invoiceService.getInvoiceDetails(pInv.getHoaDonID()).size();
            pendingItemCounts.put(pInv.getHoaDonID(), cnt);
        }
        req.setAttribute("pendingItemCounts", pendingItemCounts);

        // Lấy hóa đơn được chọn
        Invoice currentInvoice = null;
        String idParam = req.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            try {
                Invoice inv = invoiceService.getInvoiceById(Integer.parseInt(idParam));
                if (inv != null && ("Chờ thanh toán".equals(inv.getTrangThai()) || "Thanh toán một phần".equals(inv.getTrangThai()))) {
                    currentInvoice = inv;
                }
            } catch (Exception ignored) {}
        }
        if (currentInvoice == null && !pendingList.isEmpty()) {
            currentInvoice = pendingList.get(0);
        }

        if (currentInvoice != null) {
            Integer invId = currentInvoice.getHoaDonID();
            for (Invoice pInv : pendingList) {
                if (!pInv.getHoaDonID().equals(invId) && pendingItemCounts.getOrDefault(pInv.getHoaDonID(), 0) > 0) {
                    hasOtherUnpaidWithItems = true;
                    break;
                }
            }
            req.setAttribute("hasOtherUnpaidWithItems", hasOtherUnpaidWithItems);

            HttpSession curSession = req.getSession(false);
            @SuppressWarnings("unchecked")
            java.util.Set<Integer> skippedVouchers = (curSession != null)
                    ? (java.util.Set<Integer>) curSession.getAttribute("skippedAutoVoucherIds")
                    : null;

            // Tự động áp dụng voucher có lợi nhất cho khách hàng nếu hóa đơn đang chờ và chưa bị nhân viên tắt thủ công
            if ("Chờ thanh toán".equals(currentInvoice.getTrangThai())
                    && (skippedVouchers == null || !skippedVouchers.contains(invId))) {
                currentInvoice = invoiceService.applyBestVoucherAuto(invId);
            }

            req.setAttribute("currentInvoice", currentInvoice);
            req.setAttribute("invoiceDetails", invoiceService.getInvoiceDetails(invId));
            List<DiscountVoucher> availVouchers = voucherService.getAvailableVouchers(currentInvoice.getTienHang());
            req.setAttribute("availableVouchers", availVouchers);

            // Tìm voucher tốt nhất khả dụng (để hiển thị gợi ý khôi phục nếu nhân viên vừa bấm × gỡ bỏ)
            DiscountVoucher bestAvail = null;
            BigDecimal bestDisc = BigDecimal.ZERO;
            for (DiscountVoucher v : availVouchers) {
                BigDecimal d = invoiceService.calculateDiscountForVoucher(v, currentInvoice.getTienHang());
                if (d.compareTo(bestDisc) > 0) {
                    bestDisc = d;
                    bestAvail = v;
                }
            }
            req.setAttribute("bestAvailableVoucher", bestAvail);
            req.setAttribute("bestAvailableDiscount", bestDisc);

            // Gợi ý mua thêm để đạt ngưỡng voucher có mức giảm nhiều hơn hiện tại
            BigDecimal curTienHang = currentInvoice.getTienHang() != null ? currentInvoice.getTienHang() : BigDecimal.ZERO;
            BigDecimal curDiscount = currentInvoice.getTienGiam() != null ? currentInvoice.getTienGiam() : BigDecimal.ZERO;
            if (curTienHang.compareTo(BigDecimal.ZERO) > 0) {
                DiscountVoucher upsellVoucher = null;
                BigDecimal upsellMissing = null;
                BigDecimal upsellPotentialDisc = BigDecimal.ZERO;
                BigDecimal upsellExtra = BigDecimal.ZERO;

                for (DiscountVoucher v : voucherService.getAllActiveVouchers()) {
                    if (v.getDonToiThieu() != null && v.getDonToiThieu().compareTo(curTienHang) > 0) {
                        BigDecimal missing = v.getDonToiThieu().subtract(curTienHang);
                        BigDecimal potentialDisc = invoiceService.calculateDiscountForVoucher(v, v.getDonToiThieu());
                        BigDecimal extraBenefit = potentialDisc.subtract(curDiscount);
                        if (extraBenefit.compareTo(BigDecimal.ZERO) > 0) {
                            boolean better = upsellVoucher == null
                                    || extraBenefit.compareTo(upsellExtra) > 0
                                    || (extraBenefit.compareTo(upsellExtra) == 0 && missing.compareTo(upsellMissing) < 0);
                            if (better) {
                                upsellVoucher = v;
                                upsellMissing = missing;
                                upsellPotentialDisc = potentialDisc;
                                upsellExtra = extraBenefit;
                            }
                        }
                    }
                }
                if (upsellVoucher != null) {
                    req.setAttribute("upsellVoucher", upsellVoucher);
                    req.setAttribute("upsellMissingAmount", upsellMissing);
                    req.setAttribute("upsellPotentialDiscount", upsellPotentialDisc);
                    req.setAttribute("upsellExtraBenefit", upsellExtra);
                }
            }

            List<Payment> currentPayments = invoiceService.getPaymentsByInvoiceId(invId);
            req.setAttribute("currentPayments", currentPayments);

            BigDecimal totalPaid = invoiceService.getTotalPaid(invId);
            req.setAttribute("totalPaid", totalPaid);

            BigDecimal remaining = currentInvoice.getTongTien().subtract(totalPaid);
            if (remaining.compareTo(BigDecimal.ZERO) < 0) remaining = BigDecimal.ZERO;
            req.setAttribute("remainingAmount", remaining);

            // Sinh URL VietQR tương ứng với số tiền còn thiếu và mã đơn
            long qrAmount = remaining.longValue();
            long finalAmt = qrAmount > 0 ? qrAmount : currentInvoice.getTongTien().longValue();
            String qrUrl = StoreConfig.generateVietQrUrl(finalAmt, currentInvoice.getMaHoaDon());
            req.setAttribute("vietQrUrl", qrUrl);
            req.setAttribute("vietQrEmvCo", StoreConfig.buildEmvCoString(finalAmt, currentInvoice.getMaHoaDon()));
        }

        // Cấu hình ngân hàng cho JSP
        req.setAttribute("bankName", StoreConfig.BANK_NAME);
        req.setAttribute("bankShortName", StoreConfig.BANK_SHORT_NAME);
        req.setAttribute("bankBin", StoreConfig.getBankBin());
        req.setAttribute("bankAccountNo", StoreConfig.BANK_ACCOUNT_NO);
        req.setAttribute("bankAccountName", StoreConfig.BANK_ACCOUNT_NAME);

        req.setAttribute("availableProducts", productDetailRepo.searchAvailableProducts(req.getParameter("pKeyword")));
        req.setAttribute("allActiveVariants", productDetailRepo.searchAvailableProducts(null));
        req.setAttribute("customers", customerRepo.findAllActive(null));
        req.setAttribute("paymentMethods", paymentMethodService.getActivePaymentMethods());
        req.setAttribute("posUrl", req.getRequestURI());

        // Nếu vừa thanh toán xong đơn hàng, nạp thông tin chi tiết hóa đơn vừa trả để hiển thị popup xem & in
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("lastPaidInvoiceId") != null) {
            Integer lastPaidId = (Integer) session.getAttribute("lastPaidInvoiceId");
            Invoice lastInv = invoiceService.getInvoiceById(lastPaidId);
            if (lastInv != null) {
                req.setAttribute("lastPaidInvoice", lastInv);
                req.setAttribute("lastPaidDetails", invoiceService.getInvoiceDetails(lastPaidId));
                req.setAttribute("lastPaidPayments", invoiceService.getPaymentsByInvoiceId(lastPaidId));
            }
            session.removeAttribute("lastPaidInvoiceId");
            session.removeAttribute("lastPaidInvoiceCode");
        }

        req.getRequestDispatcher("/WEB-INF/views/admin/pos.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        Employee emp = getEmployee(session);
        String operator = (emp != null) ? emp.getHoTen() : "Nhân viên";
        String action = req.getParameter("action");
        String posUrl = req.getRequestURI();
        Integer invId = getInt(req, "invoiceId");

        try {
            switch (action != null ? action : "") {
                case "create_invoice":
                    Invoice newInv = invoiceService.createPendingInvoice(emp.getNhanVienID(), null, operator);
                    session.setAttribute("successMessage", "Tạo hóa đơn mới: " + newInv.getMaHoaDon());
                    resp.sendRedirect(posUrl + "?id=" + newInv.getHoaDonID());
                    return;

                case "select_customer":
                    invoiceService.updateCustomer(invId, getInt(req, "customerId"), operator);
                    session.setAttribute("successMessage", "Đã chọn khách hàng.");
                    break;

                case "quick_add_customer":
                    String name = req.getParameter("customerName");
                    if (name == null || name.trim().isEmpty()) throw new IllegalArgumentException("Vui lòng nhập tên khách.");
                    Customer c = new Customer();
                    c.setMaKhachHang(customerRepo.generateNextCustomerCode());
                    c.setHoTen(name.trim());
                    c.setSoDienThoai(req.getParameter("customerPhone"));
                    c.setEmail(req.getParameter("customerEmail"));
                    c.setTrangThai(true);
                    customerRepo.save(c);
                    invoiceService.updateCustomer(invId, c.getKhachHangID(), operator);
                    session.setAttribute("successMessage", "Thêm nhanh khách hàng thành công!");
                    break;

                case "add_product":
                    int qty = Math.max(1, getInt(req, "quantity") != null ? getInt(req, "quantity") : 1);
                    clearSkippedVoucher(session, invId);
                    invoiceService.addProductToInvoice(invId, getInt(req, "spctId"), qty, operator);
                    session.setAttribute("successMessage", "Đã thêm sản phẩm và tự động áp dụng voucher tốt nhất.");
                    break;

                case "update_quantity":
                    clearSkippedVoucher(session, invId);
                    invoiceService.updateProductQuantity(invId, getInt(req, "spctId"), getInt(req, "quantity"), operator);
                    session.setAttribute("successMessage", "Đã cập nhật số lượng và tính lại voucher tốt nhất.");
                    break;

                case "remove_product":
                    clearSkippedVoucher(session, invId);
                    invoiceService.removeProductFromInvoice(invId, getInt(req, "spctId"), operator);
                    session.setAttribute("successMessage", "Đã xóa sản phẩm khỏi giỏ.");
                    break;

                case "apply_voucher":
                    clearSkippedVoucher(session, invId);
                    invoiceService.applyVoucher(invId, req.getParameter("voucherCode"), operator);
                    session.setAttribute("successMessage", "Đã áp dụng mã giảm giá.");
                    break;

                case "apply_best_voucher":
                    clearSkippedVoucher(session, invId);
                    invoiceService.applyBestVoucherAuto(invId);
                    session.setAttribute("successMessage", "Đã tự động áp dụng voucher có lợi nhất cho khách hàng.");
                    break;

                case "remove_voucher":
                    markSkippedVoucher(session, invId);
                    invoiceService.removeVoucher(invId, operator);
                    session.setAttribute("successMessage", "Đã hủy áp dụng voucher.");
                    break;

                case "pay":
                    // Thanh toán toàn bộ số tiền còn thiếu của hóa đơn
                    String cashGivenStr = req.getParameter("cashGiven");
                    if (cashGivenStr == null || cashGivenStr.trim().isEmpty()) {
                        cashGivenStr = req.getParameter("amountPaid");
                    }
                    BigDecimal cashGiven = parseBigDecimal(cashGivenStr);
                    Payment p = invoiceService.processPayment(
                            invId,
                            getInt(req, "paymentMethodId"),
                            cashGiven,
                            req.getParameter("transactionCode"),
                            req.getParameter("note"),
                            operator
                    );
                    session.setAttribute("successMessage", "Thanh toán thành công hóa đơn " + p.getHoaDon().getMaHoaDon() + "!");
                    session.setAttribute("lastPaidInvoiceId", invId);
                    session.setAttribute("lastPaidInvoiceCode", p.getHoaDon().getMaHoaDon());
                    resp.sendRedirect(posUrl);
                    return;

                case "pay_combo":
                    // Thanh toán kết hợp: Tiền mặt + Chuyển khoản QR
                    BigDecimal comboCash = parseBigDecimal(req.getParameter("comboCashAmount"));
                    if (comboCash == null) comboCash = BigDecimal.ZERO;
                    BigDecimal comboCashGiven = parseBigDecimal(req.getParameter("comboCashGiven"));
                    if (comboCashGiven == null || comboCashGiven.compareTo(BigDecimal.ZERO) <= 0) {
                        comboCashGiven = comboCash;
                    }
                    BigDecimal comboQr = parseBigDecimal(req.getParameter("comboQrAmount"));
                    if (comboQr == null) comboQr = BigDecimal.ZERO;

                    Integer cMethodId = getInt(req, "cashMethodId");
                    int cashMethodId = (cMethodId != null) ? cMethodId : 1;
                    Integer qMethodId = getInt(req, "qrMethodId");
                    int qrMethodId = (qMethodId != null) ? qMethodId : 3;
                    String comboTxnCode = req.getParameter("transactionCode");
                    String senderBank = req.getParameter("senderBank");
                    String senderName = req.getParameter("senderName");
                    if (senderName == null || senderName.trim().isEmpty()) {
                        Invoice curInv = invoiceService.getInvoiceById(invId);
                        senderName = (curInv != null && curInv.getKhachHang() != null) ? curInv.getKhachHang().getHoTen() : "Khách lẻ";
                    }
                    String comboUserNote = req.getParameter("note");

                    String qrFullNote = "CK VietQR [" + (senderBank != null && !senderBank.trim().isEmpty() ? senderBank.trim() : "Vietcombank") + " - " + senderName + "]";
                    if (comboUserNote != null && !comboUserNote.trim().isEmpty()) {
                        qrFullNote += " | " + comboUserNote.trim();
                    }

                    if (comboCash.compareTo(BigDecimal.ZERO) > 0) {
                        invoiceService.addPartialPayment(invId, cashMethodId, comboCash, comboCashGiven, null, "Thanh toán kết hợp: Tiền mặt", operator);
                    }
                    if (comboQr.compareTo(BigDecimal.ZERO) > 0) {
                        invoiceService.addPartialPayment(invId, qrMethodId, comboQr, comboQr, comboTxnCode, qrFullNote, operator);
                    }

                    Invoice finishedComboInv = invoiceService.getInvoiceById(invId);
                    String finishedCode = (finishedComboInv != null) ? finishedComboInv.getMaHoaDon() : ("HD" + invId);
                    session.setAttribute("successMessage", "Thanh toán kết hợp thành công hóa đơn " + finishedCode + "!");
                    session.setAttribute("lastPaidInvoiceId", invId);
                    session.setAttribute("lastPaidInvoiceCode", finishedCode);
                    resp.sendRedirect(posUrl);
                    return;

                case "add_partial_payment":
                    // Thanh toán kết hợp từng phần (Split Payment)
                    BigDecimal payAmount = parseBigDecimal(req.getParameter("payAmount"));
                    BigDecimal partialCashGiven = parseBigDecimal(req.getParameter("cashGiven"));
                    Payment partP = invoiceService.addPartialPayment(
                            invId,
                            getInt(req, "paymentMethodId"),
                            payAmount,
                            partialCashGiven,
                            req.getParameter("transactionCode"),
                            req.getParameter("note"),
                            operator
                    );
                    Invoice updatedInv = invoiceService.getInvoiceById(invId);
                    if ("Đã thanh toán".equals(updatedInv.getTrangThai())) {
                        session.setAttribute("successMessage", "Đã thanh toán đủ 100% hóa đơn " + updatedInv.getMaHoaDon() + "!");
                        session.setAttribute("lastPaidInvoiceId", invId);
                        session.setAttribute("lastPaidInvoiceCode", updatedInv.getMaHoaDon());
                        resp.sendRedirect(posUrl);
                        return;
                    } else {
                        BigDecimal remaining = updatedInv.getTongTien().subtract(invoiceService.getTotalPaid(invId));
                        session.setAttribute("successMessage", "Đã ghi nhận thanh toán " + partP.getSoTien() + " ₫. Số tiền còn thiếu: " + remaining + " ₫");
                    }
                    break;

                case "remove_partial_payment":
                    Integer paymentId = getInt(req, "paymentId");
                    invoiceService.removePayment(invId, paymentId, operator);
                    session.setAttribute("successMessage", "Đã hủy khoản thanh toán.");
                    break;

                case "cancel_invoice":
                    invoiceService.cancelInvoice(invId, req.getParameter("cancelReason"), operator);
                    session.setAttribute("successMessage", "Đã hủy hóa đơn.");
                    resp.sendRedirect(posUrl);
                    return;

                case "send_invoice_email":
                    String emailTo = req.getParameter("email");
                    if (emailTo == null || emailTo.trim().isEmpty()) {
                        throw new IllegalArgumentException("Vui lòng nhập địa chỉ Gmail nhận hóa đơn.");
                    }
                    Invoice mailInv = invoiceService.getInvoiceById(invId);
                    if (mailInv == null) {
                        throw new IllegalArgumentException("Hóa đơn không tồn tại.");
                    }
                    List<InvoiceDetail> mailDetails = invoiceService.getInvoiceDetails(invId);
                    List<Payment> mailPayments = invoiceService.getPaymentsByInvoiceId(invId);

                    boolean sent = emailService.sendInvoiceEmail(emailTo.trim(), mailInv, mailDetails, mailPayments);

                    boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));
                    if (isAjax) {
                        resp.setContentType("application/json;charset=UTF-8");
                        if (sent) {
                            resp.getWriter().write("{\"success\":true,\"message\":\"Đã gửi hóa đơn điện tử về Gmail: " + emailTo.trim() + " thành công!\"}");
                        } else {
                            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                            String errDetail = emailService.getLastError();
                            String safeErr = (errDetail != null && !errDetail.isEmpty())
                                    ? errDetail.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", "")
                                    : "Không thể gửi email qua SMTP. Vui lòng kiểm tra cấu hình email.properties!";
                            resp.getWriter().write("{\"success\":false,\"message\":\"" + safeErr + "\"}");
                        }
                        return;
                    }

                    if (sent) {
                        session.setAttribute("successMessage", "Đã gửi hóa đơn điện tử về Gmail: " + emailTo.trim() + " thành công!");
                    } else {
                        String errDetail = emailService.getLastError();
                        session.setAttribute("errorMessage", errDetail != null ? errDetail : "Không thể gửi email qua SMTP. Vui lòng kiểm tra lại cấu hình email.properties.");
                    }
                    resp.sendRedirect(posUrl);
                    return;
            }
            String pMode = req.getParameter("paymentMode");
            String pModeParam = (pMode != null && !pMode.trim().isEmpty()) ? "&mode=" + pMode.trim() : "";
            resp.sendRedirect(posUrl + (invId != null ? "?id=" + invId : "") + pModeParam);
        } catch (Exception e) {
            e.printStackTrace();
            String msg = e.getMessage();
            if (msg == null || msg.trim().isEmpty()) {
                msg = "Đã xảy ra lỗi không xác định. Vui lòng thử lại!";
            } else if (msg.contains("could not initialize proxy") || msg.contains("no Session")) {
                msg = "Lỗi kết nối phiên làm việc của sản phẩm. Vui lòng tải lại trang!";
            }
            if ("XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"))) {
                resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                resp.setContentType("application/json;charset=UTF-8");
                String safeMsg = msg.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", "");
                resp.getWriter().write("{\"success\":false,\"message\":\"" + safeMsg + "\"}");
                return;
            }
            session.setAttribute("errorMessage", msg);
            String pMode = req.getParameter("paymentMode");
            String pModeParam = (pMode != null && !pMode.trim().isEmpty()) ? "&mode=" + pMode.trim() : "";
            resp.sendRedirect(posUrl + (invId != null ? "?id=" + invId : "") + pModeParam);
        }
    }

    @SuppressWarnings("unchecked")
    private void markSkippedVoucher(HttpSession session, Integer invId) {
        if (session == null || invId == null) return;
        java.util.Set<Integer> set = (java.util.Set<Integer>) session.getAttribute("skippedAutoVoucherIds");
        if (set == null) {
            set = new java.util.HashSet<>();
            session.setAttribute("skippedAutoVoucherIds", set);
        }
        set.add(invId);
    }

    @SuppressWarnings("unchecked")
    private void clearSkippedVoucher(HttpSession session, Integer invId) {
        if (session == null || invId == null) return;
        java.util.Set<Integer> set = (java.util.Set<Integer>) session.getAttribute("skippedAutoVoucherIds");
        if (set != null) {
            set.remove(invId);
        }
    }

    private Employee getEmployee(HttpSession session) {
        if (session == null) return null;
        Integer accId = (Integer) session.getAttribute("accountID");
        if (accId != null) {
            Employee emp = employeeRepo.findByAccountId(accId);
            if (emp != null) return emp;
        }
        List<Employee> list = employeeRepo.findAllActive();
        return list.isEmpty() ? null : list.get(0);
    }

    private Integer getInt(HttpServletRequest req, String name) {
        String val = req.getParameter(name);
        try {
            return (val != null && !val.trim().isEmpty()) ? Integer.parseInt(val.trim()) : null;
        } catch (Exception e) {
            return null;
        }
    }

    private BigDecimal parseBigDecimal(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        try {
            return new BigDecimal(val.trim().replace(",", ""));
        } catch (Exception e) {
            return null;
        }
    }
}
