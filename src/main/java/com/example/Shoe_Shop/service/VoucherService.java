package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.DiscountVoucher;
import com.example.Shoe_Shop.repository.DiscountVoucherRepository;

import java.math.BigDecimal;
import java.util.List;

public class VoucherService {

    private final DiscountVoucherRepository voucherRepo = new DiscountVoucherRepository();
    public List<DiscountVoucher> getVouchers(String keyword, int page, int pageSize) {
        return voucherRepo.findAll(keyword, page, pageSize);
    }

    public long countVouchers(String keyword) {
        return voucherRepo.countAll(keyword);
    }

    public List<DiscountVoucher> getAvailableVouchers(BigDecimal orderTotal) {
        return voucherRepo.findAvailableVouchers(orderTotal);
    }

    public List<DiscountVoucher> getAllActiveVouchers() {
        return voucherRepo.findAllActiveVouchers();
    }

    public DiscountVoucher getVoucherById(Integer id) {
        return voucherRepo.findById(id);
    }

    public DiscountVoucher getVoucherByCode(String code) {
        return voucherRepo.findByCode(code);
    }

    public void createVoucher(DiscountVoucher voucher) {
        if (voucherRepo.findByCode(voucher.getMaPhieu()) != null) {
            throw new IllegalArgumentException("Mã phiếu giảm giá '" + voucher.getMaPhieu() + "' đã tồn tại.");
        }
        voucherRepo.save(voucher);
    }

    public void updateVoucher(DiscountVoucher voucher) {
        DiscountVoucher existing = voucherRepo.findById(voucher.getPhieuGiamGiaID());
        if (existing == null) {
            throw new IllegalArgumentException("Không tìm thấy phiếu giảm giá cần cập nhật.");
        }
        voucherRepo.update(voucher);
    }

    public void toggleStatus(Integer id) {
        DiscountVoucher voucher = voucherRepo.findById(id);
        if (voucher != null) {
            voucher.setTrangThai(!Boolean.TRUE.equals(voucher.getTrangThai()));
            voucherRepo.update(voucher);
        }
    }
}
