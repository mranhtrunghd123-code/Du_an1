package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.InventoryHistory;
import com.example.Shoe_Shop.entity.ProductDetail;
import com.example.Shoe_Shop.repository.InventoryHistoryRepository;
import com.example.Shoe_Shop.repository.ProductDetailRepository;

import java.time.LocalDateTime;
import java.util.List;

public class InventoryService {

    private final InventoryHistoryRepository historyRepo = new InventoryHistoryRepository();
    private final ProductDetailRepository productDetailRepo = new ProductDetailRepository();

    public List<InventoryHistory> getHistory(String loaiGiaoDich, String keyword, int page, int pageSize) {
        return historyRepo.search(loaiGiaoDich, keyword, page, pageSize);
    }

    public long countHistory(String loaiGiaoDich, String keyword) {
        return historyRepo.countSearch(loaiGiaoDich, keyword);
    }

    public List<ProductDetail> getStockList(String keyword, boolean lowStockOnly, int page, int pageSize) {
        return productDetailRepo.findAllWithDetails(keyword, lowStockOnly, page, pageSize);
    }

    public long countStock(String keyword, boolean lowStockOnly) {
        return productDetailRepo.countWithDetails(keyword, lowStockOnly);
    }

    public ProductDetail getProductDetail(int id) {
        return productDetailRepo.findByIdWithDetails(id);
    }

    public void importStock(int spctId, int quantity, String ghiChu) {
        if (quantity <= 0) {
            throw new IllegalArgumentException("Số lượng nhập phải lớn hơn 0!");
        }

        ProductDetail pd = productDetailRepo.findById(spctId);
        if (pd == null) {
            throw new IllegalArgumentException("Không tìm thấy sản phẩm chi tiết ID: " + spctId);
        }

        int tonTruoc = (pd.getSoLuongTon() != null) ? pd.getSoLuongTon() : 0;
        int tonSau = tonTruoc + quantity;

        pd.setSoLuongTon(tonSau);
        productDetailRepo.update(pd);

        InventoryHistory history = new InventoryHistory();
        history.setSanPhamChiTiet(pd);
        history.setLoaiGiaoDich("Nhập kho");
        history.setSoLuong(quantity);
        history.setTonTruoc(tonTruoc);
        history.setTonSau(tonSau);
        history.setNgayTao(LocalDateTime.now());
        history.setGhiChu(ghiChu != null && !ghiChu.trim().isEmpty() ? ghiChu.trim() : "Nhập hàng vào kho");

        historyRepo.save(history);
    }

    public void adjustStock(int spctId, int newQuantity, String ghiChu) {
        if (newQuantity < 0) {
            throw new IllegalArgumentException("Số lượng tồn mới không được âm!");
        }

        ProductDetail pd = productDetailRepo.findById(spctId);
        if (pd == null) {
            throw new IllegalArgumentException("Không tìm thấy sản phẩm chi tiết ID: " + spctId);
        }

        int tonTruoc = (pd.getSoLuongTon() != null) ? pd.getSoLuongTon() : 0;
        int diff = Math.abs(newQuantity - tonTruoc);

        pd.setSoLuongTon(newQuantity);
        productDetailRepo.update(pd);

        InventoryHistory history = new InventoryHistory();
        history.setSanPhamChiTiet(pd);
        history.setLoaiGiaoDich("Điều chỉnh");
        history.setSoLuong(diff);
        history.setTonTruoc(tonTruoc);
        history.setTonSau(newQuantity);
        history.setNgayTao(LocalDateTime.now());
        history.setGhiChu(ghiChu != null && !ghiChu.trim().isEmpty() ? ghiChu.trim() : "Điều chỉnh tồn kho kiểm kê");

        historyRepo.save(history);
    }
}
