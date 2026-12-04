package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.repository.*;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

public class InvoiceService {

    private final InvoiceRepository invoiceRepo = new InvoiceRepository();
    private final InvoiceDetailRepository detailRepo = new InvoiceDetailRepository();
    private final PaymentRepository paymentRepo = new PaymentRepository();
    private final PaymentMethodRepository paymentMethodRepo = new PaymentMethodRepository();
    private final DiscountVoucherRepository voucherRepo = new DiscountVoucherRepository();
    private final InvoiceHistoryRepository historyRepo = new InvoiceHistoryRepository();
    private final ProductDetailRepository productDetailRepo = new ProductDetailRepository();
    private final CustomerRepository customerRepo = new CustomerRepository();
    private final EmployeeRepository employeeRepo = new EmployeeRepository();

    public List<Invoice> getPendingInvoices() { return invoiceRepo.findPendingInvoices(); }
    public List<Invoice> getInvoices(String kw, String status, LocalDate from, LocalDate to, int p, int size) { return invoiceRepo.findAll(kw, status, from, to, p, size); }
    public List<Invoice> getInvoices(String kw, String status, Integer empId, Integer custId, String priceRange, LocalDate from, LocalDate to, int p, int size) {
        return invoiceRepo.findAll(kw, status, empId, custId, priceRange, from, to, p, size);
    }
    public long countInvoices(String kw, String status, LocalDate from, LocalDate to) { return invoiceRepo.countAll(kw, status, from, to); }
    public long countInvoices(String kw, String status, Integer empId, Integer custId, String priceRange, LocalDate from, LocalDate to) {
        return invoiceRepo.countAll(kw, status, empId, custId, priceRange, from, to);
    }
    public Invoice getInvoiceById(Integer id) { return invoiceRepo.findById(id); }
    public List<InvoiceDetail> getInvoiceDetails(Integer id) { return detailRepo.findByInvoiceId(id); }
    public List<Payment> getPaymentsByInvoiceId(Integer id) { return paymentRepo.findByInvoiceId(id); }
    public List<InvoiceHistory> getHistoriesByInvoiceId(Integer id) { return historyRepo.findByInvoiceId(id); }
    public BigDecimal getTotalPaid(Integer id) { return paymentRepo.getTotalPaidByInvoiceId(id); }

    public BigDecimal getRemainingAmount(Integer invId) {
        Invoice inv = invoiceRepo.findById(invId);
        if (inv == null) return BigDecimal.ZERO;
        BigDecimal total = inv.getTongTien() != null ? inv.getTongTien() : BigDecimal.ZERO;
        BigDecimal paid = getTotalPaid(invId);
        BigDecimal diff = total.subtract(paid);
        return diff.compareTo(BigDecimal.ZERO) > 0 ? diff : BigDecimal.ZERO;
    }

    public static final int MAX_PENDING_INVOICES = 5;

    public synchronized Invoice createPendingInvoice(Integer empId, Integer custId, String operator) {
        List<Invoice> existingPending = invoiceRepo.findPendingInvoices();
        if (existingPending != null && existingPending.size() >= MAX_PENDING_INVOICES) {
            throw new IllegalStateException("Vượt quá số lượng hóa đơn chờ (tối đa " + MAX_PENDING_INVOICES + " hóa đơn)! Vui lòng thanh toán hoặc hủy bớt hóa đơn chờ trước khi tạo mới.");
        }

        Employee emp = employeeRepo.findById(empId);
        if (emp == null) throw new IllegalArgumentException("Nhân viên không tồn tại.");

        Invoice inv = new Invoice();
        inv.setMaHoaDon(invoiceRepo.generateNextMaHoaDon());
        inv.setNhanVien(emp);
        inv.setKhachHang(custId != null ? customerRepo.findById(custId) : null);
        inv.setTienHang(BigDecimal.ZERO);
        inv.setTienGiam(BigDecimal.ZERO);
        inv.setTongTien(BigDecimal.ZERO);
        inv.setNgayTao(LocalDateTime.now());
        inv.setTrangThai("Chờ thanh toán");
        inv.setGhiChu("Bán tại quầy");
        invoiceRepo.save(inv);

        logHistory(inv, operator, "Tạo hóa đơn " + inv.getMaHoaDon());
        return inv;
    }

    public void updateCustomer(Integer invId, Integer custId, String operator) {
        Invoice inv = getPending(invId);
        Customer c = (custId != null && custId > 0) ? customerRepo.findById(custId) : null;
        inv.setKhachHang(c);
        invoiceRepo.update(inv);
        logHistory(inv, operator, "Chọn khách hàng: " + (c != null ? c.getHoTen() : "Khách lẻ"));
    }

    public synchronized void addProductToInvoice(Integer invId, Integer spctId, int qty, String operator) {
        if (qty <= 0) throw new IllegalArgumentException("Số lượng phải > 0");
        Invoice inv = getPending(invId);
        ProductDetail spct = productDetailRepo.findById(spctId);
        if (spct == null) throw new IllegalArgumentException("Sản phẩm không tồn tại.");
        if (spct.getSoLuongTon() < qty) throw new IllegalStateException("Tồn kho không đủ (còn " + spct.getSoLuongTon() + ").");

        productDetailRepo.updateStock(spctId, spct.getSoLuongTon() - qty);

        InvoiceDetail detail = detailRepo.findByInvoiceAndProductDetail(invId, spctId);
        if (detail != null) {
            int newQty = detail.getSoLuong() + qty;
            detail.setSoLuong(newQty);
            detail.setThanhTien(detail.getDonGia().multiply(BigDecimal.valueOf(newQty)));
            detailRepo.update(detail);
        } else {
            detail = new InvoiceDetail();
            detail.setHoaDon(inv);
            detail.setSanPhamChiTiet(spct);
            detail.setSoLuong(qty);
            detail.setDonGia(spct.getGiaBan());
            detail.setThanhTien(spct.getGiaBan().multiply(BigDecimal.valueOf(qty)));
            detailRepo.save(detail);
        }

        applyBestVoucherAuto(inv.getHoaDonID());
        String tenSP = (spct != null && spct.getSanPham() != null) ? spct.getSanPham().getTenSP() : "Sản phẩm";
        logHistory(inv, operator, "Thêm " + qty + " sản phẩm [" + tenSP + "]");
    }

    public synchronized void updateProductQuantity(Integer invId, Integer spctId, int newQty, String operator) {
        if (newQty <= 0) { removeProductFromInvoice(invId, spctId, operator); return; }
        Invoice inv = getPending(invId);
        InvoiceDetail detail = detailRepo.findByInvoiceAndProductDetail(invId, spctId);
        if (detail == null) return;

        ProductDetail spct = productDetailRepo.findById(spctId);
        int diff = newQty - detail.getSoLuong();
        if (diff > 0 && spct.getSoLuongTon() < diff) throw new IllegalStateException("Không đủ tồn kho.");

        productDetailRepo.updateStock(spctId, spct.getSoLuongTon() - diff);
        detail.setSoLuong(newQty);
        detail.setThanhTien(detail.getDonGia().multiply(BigDecimal.valueOf(newQty)));
        detailRepo.update(detail);

        applyBestVoucherAuto(inv.getHoaDonID());
        String tenSP = (spct != null && spct.getSanPham() != null) ? spct.getSanPham().getTenSP() : "Sản phẩm";
        logHistory(inv, operator, "Cập nhật SL [" + tenSP + "] = " + newQty);
    }

    public synchronized void removeProductFromInvoice(Integer invId, Integer spctId, String operator) {
        Invoice inv = getPending(invId);
        InvoiceDetail detail = detailRepo.findByInvoiceAndProductDetail(invId, spctId);
        if (detail == null) return;

        ProductDetail spct = productDetailRepo.findById(spctId);
        String tenSP = "Sản phẩm";
        if (spct != null && spct.getSanPham() != null) {
            tenSP = spct.getSanPham().getTenSP();
        } else if (detail.getSanPhamChiTiet() != null && detail.getSanPhamChiTiet().getSanPham() != null) {
            tenSP = detail.getSanPhamChiTiet().getSanPham().getTenSP();
        }

        if (spct != null) {
            productDetailRepo.updateStock(spctId, spct.getSoLuongTon() + detail.getSoLuong());
        }

        detailRepo.delete(detail);
        applyBestVoucherAuto(inv.getHoaDonID());
        logHistory(inv, operator, "Xóa sản phẩm [" + tenSP + "]");
    }

    public void applyVoucher(Integer invId, String code, String operator) {
        Invoice inv = getPending(invId);
        if (code == null || code.trim().isEmpty()) { removeVoucher(invId, operator); return; }

        DiscountVoucher v = voucherRepo.findByCode(code.trim());
        if (v == null || !Boolean.TRUE.equals(v.getTrangThai())) throw new IllegalArgumentException("Mã voucher không hợp lệ.");

        LocalDateTime now = LocalDateTime.now();
        if (now.isBefore(v.getNgayBatDau()) || now.isAfter(v.getNgayKetThuc()) || v.getSoLuong() <= 0) {
            throw new IllegalStateException("Voucher đã hết hạn hoặc hết lượt.");
        }
        if (v.getDonToiThieu() != null && inv.getTienHang().compareTo(v.getDonToiThieu()) < 0) {
            throw new IllegalStateException("Đơn hàng chưa đạt mức tối thiểu " + v.getDonToiThieu() + " ₫");
        }

        inv.setPhieuGiamGia(v);
        calcTotals(inv);
        logHistory(inv, operator, "Áp dụng voucher " + v.getMaPhieu());
    }

    public void removeVoucher(Integer invId, String operator) {
        Invoice inv = getPending(invId);
        if (inv.getPhieuGiamGia() != null) {
            inv.setPhieuGiamGia(null);
            calcTotals(inv);
            logHistory(inv, operator, "Hủy áp dụng voucher");
        }
    }

    /**
     * Kiểm tra lại phiếu giảm giá đang gắn trên hóa đơn trước khi thanh toán.
     * Nếu phiếu đã bị khóa, hết hạn, hết lượt hoặc không còn đủ điều kiện đơn tối thiểu
     * thì tự động gỡ khỏi hóa đơn, tính lại tổng tiền và trả về thông báo lỗi.
     */
    public String validateAndCleanAppliedVoucher(Integer invId, String operator) {
        Invoice inv = getPending(invId);
        if (inv.getPhieuGiamGia() == null) {
            return null;
        }
        DiscountVoucher v = voucherRepo.findById(inv.getPhieuGiamGia().getPhieuGiamGiaID());
        LocalDateTime now = LocalDateTime.now();
        boolean valid = v != null
                && Boolean.TRUE.equals(v.getTrangThai())
                && (v.getNgayBatDau() == null || !now.isBefore(v.getNgayBatDau()))
                && (v.getNgayKetThuc() == null || !now.isAfter(v.getNgayKetThuc()))
                && (v.getSoLuong() != null && v.getSoLuong() > 0)
                && (v.getDonToiThieu() == null || inv.getTienHang().compareTo(v.getDonToiThieu()) >= 0);
        if (!valid) {
            String code = (v != null && v.getMaPhieu() != null) ? v.getMaPhieu() : "";
            inv.setPhieuGiamGia(null);
            calcTotals(inv);
            logHistory(inv, operator, "Tự động gỡ phiếu giảm giá hết hạn/bị khóa " + code);
            return "Phiếu giảm giá hết hạn" + (!code.isEmpty() ? " (" + code + " đã hết hạn hoặc bị khóa)" : "") + ". Vui lòng kiểm tra lại tổng tiền trước khi thanh toán!";
        }
        return null;
    }

    /**
     * Thanh toán nhanh toàn bộ số tiền còn thiếu của hóa đơn (Hỗ trợ cả 4 phương thức)
     */
    public synchronized Payment processPayment(Integer invId, Integer methodId, BigDecimal cashGiven, String txn, String note, String operator) {
        Invoice inv = getPending(invId);
        List<InvoiceDetail> details = detailRepo.findByInvoiceId(invId);
        if (details.isEmpty()) throw new IllegalStateException("Hóa đơn chưa có sản phẩm nào.");

        String voucherError = validateAndCleanAppliedVoucher(invId, operator);
        if (voucherError != null) {
            throw new IllegalStateException(voucherError);
        }
        inv = getPending(invId);

        PaymentMethod method = (methodId != null) ? paymentMethodRepo.findById(methodId) : null;
        if (method == null) {
            List<PaymentMethod> list = paymentMethodRepo.findAllActive();
            method = list.isEmpty() ? null : list.get(0);
        }

        calcTotals(inv);
        BigDecimal alreadyPaid = paymentRepo.getTotalPaidByInvoiceId(invId);
        BigDecimal remaining = inv.getTongTien().subtract(alreadyPaid);
        if (remaining.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalStateException("Hóa đơn này đã được thanh toán đủ.");
        }

        BigDecimal payAmount = remaining;
        BigDecimal actualCashGiven = cashGiven;
        BigDecimal change = BigDecimal.ZERO;

        String methodCode = (method != null && method.getMaPhuongThuc() != null) ? method.getMaPhuongThuc().toUpperCase() : "PT01";
        if ("PT01".equals(methodCode) || methodCode.contains("TM") || (method != null && method.getTenPhuongThuc().contains("Tiền"))) {
            if (actualCashGiven == null || actualCashGiven.compareTo(BigDecimal.ZERO) <= 0) {
                actualCashGiven = payAmount;
            }
            if (actualCashGiven.compareTo(payAmount) < 0) {
                throw new IllegalStateException("Tiền khách đưa (" + actualCashGiven + " ₫) chưa đủ số tiền cần thanh toán (" + payAmount + " ₫)!");
            }
            change = actualCashGiven.subtract(payAmount);
        } else {
            actualCashGiven = payAmount;
            change = BigDecimal.ZERO;
        }

        Payment payment = new Payment();
        payment.setHoaDon(inv);
        payment.setPhuongThuc(method);
        payment.setSoTien(payAmount);
        payment.setTienKhachDua(actualCashGiven);
        payment.setTienThua(change);
        payment.setMaGiaoDich(txn != null && !txn.trim().isEmpty() ? txn.trim() : null);
        payment.setGhiChu(note != null && !note.trim().isEmpty() ? note.trim() : null);
        payment.setNhanVienThucHien(operator);
        payment.setNgayThanhToan(LocalDateTime.now());
        payment.setTrangThai("Thành công");
        paymentRepo.save(payment);

        if (inv.getPhieuGiamGia() != null) {
            DiscountVoucher v = voucherRepo.findById(inv.getPhieuGiamGia().getPhieuGiamGiaID());
            if (v != null && v.getSoLuong() > 0) {
                v.setSoLuong(v.getSoLuong() - 1);
                voucherRepo.update(v);
            }
        }

        inv.setTrangThai("Đã thanh toán");
        if (note != null && !note.trim().isEmpty()) inv.setGhiChu(note.trim());
        invoiceRepo.update(inv);

        String methodName = method != null ? method.getTenPhuongThuc() : "Tiền mặt";
        logHistory(inv, operator, "Hoàn tất thanh toán " + methodName + ": " + payAmount + " ₫ (Đưa: " + actualCashGiven + " ₫, Thừa: " + change + " ₫)");
        return payment;
    }

    /**
     * Thêm một khoản thanh toán từng phần (Split Payment)
     */
    public synchronized Payment addPartialPayment(Integer invId, Integer methodId, BigDecimal payAmount, BigDecimal cashGiven, String txn, String note, String operator) {
        Invoice inv = getPending(invId);
        List<InvoiceDetail> details = detailRepo.findByInvoiceId(invId);
        if (details.isEmpty()) throw new IllegalStateException("Hóa đơn chưa có sản phẩm nào.");

        String voucherError = validateAndCleanAppliedVoucher(invId, operator);
        if (voucherError != null) {
            throw new IllegalStateException(voucherError);
        }
        inv = getPending(invId);

        if (payAmount == null || payAmount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Số tiền thanh toán phải lớn hơn 0.");
        }

        calcTotals(inv);
        BigDecimal alreadyPaid = paymentRepo.getTotalPaidByInvoiceId(invId);
        BigDecimal remaining = inv.getTongTien().subtract(alreadyPaid);
        if (remaining.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalStateException("Hóa đơn đã được thanh toán đủ 100%.");
        }

        if (payAmount.compareTo(remaining) > 0) {
            throw new IllegalStateException("Số tiền thanh toán (" + payAmount + " ₫) vượt quá số tiền còn thiếu (" + remaining + " ₫).");
        }

        PaymentMethod method = (methodId != null) ? paymentMethodRepo.findById(methodId) : null;
        if (method == null) {
            List<PaymentMethod> list = paymentMethodRepo.findAllActive();
            method = list.isEmpty() ? null : list.get(0);
        }

        BigDecimal actualCashGiven = cashGiven;
        BigDecimal change = BigDecimal.ZERO;
        String methodCode = (method != null && method.getMaPhuongThuc() != null) ? method.getMaPhuongThuc().toUpperCase() : "PT01";
        if ("PT01".equals(methodCode) || methodCode.contains("TM") || (method != null && method.getTenPhuongThuc().contains("Tiền"))) {
            if (actualCashGiven == null || actualCashGiven.compareTo(BigDecimal.ZERO) <= 0) {
                actualCashGiven = payAmount;
            }
            if (actualCashGiven.compareTo(payAmount) < 0) {
                throw new IllegalStateException("Tiền khách đưa (" + actualCashGiven + " ₫) chưa đủ số tiền giao dịch (" + payAmount + " ₫)!");
            }
            change = actualCashGiven.subtract(payAmount);
        } else {
            actualCashGiven = payAmount;
            change = BigDecimal.ZERO;
        }

        Payment payment = new Payment();
        payment.setHoaDon(inv);
        payment.setPhuongThuc(method);
        payment.setSoTien(payAmount);
        payment.setTienKhachDua(actualCashGiven);
        payment.setTienThua(change);
        payment.setMaGiaoDich(txn != null && !txn.trim().isEmpty() ? txn.trim() : null);
        payment.setGhiChu(note != null && !note.trim().isEmpty() ? note.trim() : null);
        payment.setNhanVienThucHien(operator);
        payment.setNgayThanhToan(LocalDateTime.now());
        payment.setTrangThai("Thành công");
        paymentRepo.save(payment);

        BigDecimal newTotalPaid = alreadyPaid.add(payAmount);
        String methodName = method != null ? method.getTenPhuongThuc() : "Giao dịch";

        if (newTotalPaid.compareTo(inv.getTongTien()) >= 0) {
            // Đã trả đủ 100%
            if (inv.getPhieuGiamGia() != null) {
                DiscountVoucher v = voucherRepo.findById(inv.getPhieuGiamGia().getPhieuGiamGiaID());
                if (v != null && v.getSoLuong() > 0) {
                    v.setSoLuong(v.getSoLuong() - 1);
                    voucherRepo.update(v);
                }
            }
            inv.setTrangThai("Đã thanh toán");
            invoiceRepo.update(inv);
            logHistory(inv, operator, "Hoàn tất thanh toán toàn bộ (Khoản cuối " + methodName + ": " + payAmount + " ₫)");
        } else {
            // Chưa đủ 100%
            inv.setTrangThai("Thanh toán một phần");
            invoiceRepo.update(inv);
            BigDecimal stillNeed = inv.getTongTien().subtract(newTotalPaid);
            logHistory(inv, operator, "Thanh toán từng phần qua " + methodName + ": " + payAmount + " ₫ (Còn thiếu: " + stillNeed + " ₫)");
        }

        return payment;
    }

    /**
     * Hủy/Xóa một khoản thanh toán từng phần trước khi chốt đơn
     */
    public synchronized void removePayment(Integer invId, Integer paymentId, String operator) {
        Invoice inv = getPending(invId);
        Payment p = paymentRepo.findById(paymentId);
        if (p == null || !p.getHoaDon().getHoaDonID().equals(invId)) {
            throw new IllegalArgumentException("Giao dịch thanh toán không tồn tại hoặc không thuộc hóa đơn này.");
        }

        paymentRepo.delete(p);
        BigDecimal newTotalPaid = paymentRepo.getTotalPaidByInvoiceId(invId);
        if (newTotalPaid.compareTo(BigDecimal.ZERO) == 0) {
            inv.setTrangThai("Chờ thanh toán");
        } else {
            inv.setTrangThai("Thanh toán một phần");
        }
        invoiceRepo.update(inv);
        logHistory(inv, operator, "Hủy giao dịch thanh toán #" + p.getThanhToanID() + " (" + p.getSoTien() + " ₫)");
    }

    public synchronized void cancelInvoice(Integer invId, String reason, String operator) {
        Invoice inv = getPending(invId);
        for (InvoiceDetail d : detailRepo.findByInvoiceId(invId)) {
            ProductDetail spct = productDetailRepo.findById(d.getSanPhamChiTiet().getSpctID());
            if (spct != null) productDetailRepo.updateStock(spct.getSpctID(), spct.getSoLuongTon() + d.getSoLuong());
        }
        // Cập nhật trạng thái các lần thanh toán tạm thành Đã hủy
        List<Payment> payments = paymentRepo.findByInvoiceId(invId);
        for (Payment p : payments) {
            p.setTrangThai("Đã hủy");
            paymentRepo.update(p);
        }
        inv.setTrangThai("Đã hủy");
        inv.setGhiChu(reason);
        invoiceRepo.update(inv);
        logHistory(inv, operator, "Hủy hóa đơn: " + reason);
    }

    private Invoice getPending(Integer id) {
        Invoice inv = invoiceRepo.findById(id);
        if (inv == null || (!"Chờ thanh toán".equals(inv.getTrangThai()) && !"Thanh toán một phần".equals(inv.getTrangThai()))) {
            throw new IllegalStateException("Hóa đơn không tồn tại hoặc không ở trạng thái Chờ thanh toán.");
        }
        return inv;
    }

    /**
     * Tính số tiền giảm thực tế mà 1 voucher mang lại cho tổng tiền hàng.
     */
    public BigDecimal calculateDiscountForVoucher(DiscountVoucher v, BigDecimal total) {
        if (v == null || total == null || total.compareTo(BigDecimal.ZERO) <= 0) {
            return BigDecimal.ZERO;
        }
        if (v.getDonToiThieu() != null && total.compareTo(v.getDonToiThieu()) < 0) {
            return BigDecimal.ZERO;
        }
        BigDecimal discount;
        if ("PERCENT".equalsIgnoreCase(v.getLoaiGiam()) || "PHAN_TRAM".equalsIgnoreCase(v.getLoaiGiam())) {
            discount = total.multiply(v.getGiaTriGiam()).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
            if (v.getGiamToiDa() != null && v.getGiamToiDa().compareTo(BigDecimal.ZERO) > 0 && discount.compareTo(v.getGiamToiDa()) > 0) {
                discount = v.getGiamToiDa();
            }
        } else {
            discount = v.getGiaTriGiam().min(total);
        }
        return discount.max(BigDecimal.ZERO).min(total);
    }

    /**
     * Tự động tìm và áp dụng voucher có lợi nhất (giảm nhiều tiền nhất) cho hóa đơn chờ.
     */
    public synchronized Invoice applyBestVoucherAuto(Integer invId) {
        Invoice inv = getPending(invId);
        BigDecimal total = BigDecimal.ZERO;
        for (InvoiceDetail d : detailRepo.findByInvoiceId(inv.getHoaDonID())) {
            total = total.add(d.getThanhTien());
        }
        inv.setTienHang(total);

        DiscountVoucher bestVoucher = null;
        BigDecimal bestDiscount = BigDecimal.ZERO;

        if (total.compareTo(BigDecimal.ZERO) > 0) {
            List<DiscountVoucher> available = voucherRepo.findAvailableVouchers(total);
            for (DiscountVoucher v : available) {
                BigDecimal disc = calculateDiscountForVoucher(v, total);
                if (disc.compareTo(bestDiscount) > 0) {
                    bestDiscount = disc;
                    bestVoucher = v;
                }
            }
        }

        inv.setPhieuGiamGia(bestVoucher);
        inv.setTienGiam(bestDiscount);
        inv.setTongTien(total.subtract(bestDiscount).max(BigDecimal.ZERO));
        invoiceRepo.update(inv);
        return inv;
    }

    private void calcTotals(Invoice inv) {
        BigDecimal total = BigDecimal.ZERO;
        for (InvoiceDetail d : detailRepo.findByInvoiceId(inv.getHoaDonID())) {
            total = total.add(d.getThanhTien());
        }
        inv.setTienHang(total);

        BigDecimal discount = BigDecimal.ZERO;
        DiscountVoucher v = inv.getPhieuGiamGia();
        if (v != null && (v.getDonToiThieu() == null || total.compareTo(v.getDonToiThieu()) >= 0)) {
            if ("PERCENT".equalsIgnoreCase(v.getLoaiGiam()) || "PHAN_TRAM".equalsIgnoreCase(v.getLoaiGiam())) {
                discount = total.multiply(v.getGiaTriGiam()).divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
                if (v.getGiamToiDa() != null && discount.compareTo(v.getGiamToiDa()) > 0) discount = v.getGiamToiDa();
            } else {
                discount = v.getGiaTriGiam().min(total);
            }
        } else {
            inv.setPhieuGiamGia(null);
        }

        inv.setTienGiam(discount);
        inv.setTongTien(total.subtract(discount).max(BigDecimal.ZERO));
        invoiceRepo.update(inv);
    }

    private void logHistory(Invoice inv, String operator, String action) {
        InvoiceHistory h = new InvoiceHistory();
        h.setHoaDon(inv);
        h.setNguoiThaoTac(operator != null ? operator : "Hệ thống");
        h.setHanhDong(action);
        h.setThoiGian(LocalDateTime.now());
        historyRepo.save(h);
    }
}
