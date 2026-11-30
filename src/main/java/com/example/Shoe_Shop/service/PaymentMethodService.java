package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.PaymentMethod;
import com.example.Shoe_Shop.repository.PaymentMethodRepository;

import java.util.List;

public class PaymentMethodService {

    private final PaymentMethodRepository methodRepo = new PaymentMethodRepository();

    public List<PaymentMethod> getAllPaymentMethods() {
        return methodRepo.findAll();
    }

    public List<PaymentMethod> getActivePaymentMethods() {
        return methodRepo.findAllActive();
    }

    public PaymentMethod getById(Integer id) {
        return methodRepo.findById(id);
    }

    public PaymentMethod getByMa(String ma) {
        return methodRepo.findByMa(ma);
    }

    public void create(PaymentMethod pm) {
        if (methodRepo.findByMa(pm.getMaPhuongThuc()) != null) {
            throw new IllegalArgumentException("Mã phương thức '" + pm.getMaPhuongThuc() + "' đã tồn tại.");
        }
        methodRepo.save(pm);
    }

    public void update(PaymentMethod pm) {
        methodRepo.update(pm);
    }

    public void toggleStatus(Integer id) {
        PaymentMethod pm = methodRepo.findById(id);
        if (pm != null) {
            pm.setTrangThai(!Boolean.TRUE.equals(pm.getTrangThai()));
            methodRepo.update(pm);
        }
    }
}
