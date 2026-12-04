// src/main/java/com/example/Shoe_Shop/service/ProductService.java
// Java / ProductService / Business layer / Target: Shoe Shop product operations
package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.repository.ProductRepository;

import java.math.BigDecimal;
import java.util.List;

public class ProductService {

    private final ProductRepository productRepository = new ProductRepository();

    // ==========================================
    // SẢN PHẨM
    // ==========================================

    public List<Product> getAllProducts(String keyword, Integer brandId, Boolean status) {
        return productRepository.findAll(keyword, brandId, status, null, null);
    }

    public List<Product> getAllProducts(String keyword, Integer brandId, Boolean status, BigDecimal minPrice, BigDecimal maxPrice) {
        return productRepository.findAll(keyword, brandId, status, minPrice, maxPrice);
    }

    public boolean updatePriceForAllVariants(Integer sanPhamId, BigDecimal giaNhap, BigDecimal giaBan) {
        if (sanPhamId == null || sanPhamId <= 0) {
            throw new IllegalArgumentException("Sản phẩm không hợp lệ.");
        }
        if (giaNhap == null || giaNhap.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá nhập phải lớn hơn hoặc bằng 0.");
        }
        if (giaBan == null || giaBan.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn hoặc bằng 0.");
        }
        return productRepository.updatePriceForAllVariants(sanPhamId, giaNhap, giaBan);
    }

    public java.util.Map<String, Object> getProductStatistics() {
        return productRepository.getProductStatistics();
    }

    public String generateNextMaSP() {
        return productRepository.generateNextMaSP();
    }

    public BigDecimal getMaxSellingPrice() {
        return productRepository.getMaxSellingPrice();
    }

    public Product getProductById(Integer id) {
        if (id == null || id <= 0) return null;
        return productRepository.findById(id);
    }

    public Product getProductByMaSP(String maSP) {
        if (maSP == null || maSP.trim().isEmpty()) return null;
        return productRepository.findByMaSP(maSP.trim());
    }

    public boolean createProduct(Product product) {
        if (product == null) return false;
        if (product.getMaSP() == null || product.getMaSP().trim().isEmpty()) {
            throw new IllegalArgumentException("Mã sản phẩm không được để trống.");
        }
        if (product.getTenSP() == null || product.getTenSP().trim().isEmpty()) {
            throw new IllegalArgumentException("Tên sản phẩm không được để trống.");
        }
        if (productRepository.existsByMaSP(product.getMaSP().trim(), null)) {
            throw new IllegalArgumentException("Mã sản phẩm '" + product.getMaSP().trim() + "' đã tồn tại.");
        }
        return productRepository.save(product);
    }

    public boolean updateProduct(Product product) {
        if (product == null || product.getSanPhamID() == null) return false;
        if (product.getMaSP() == null || product.getMaSP().trim().isEmpty()) {
            throw new IllegalArgumentException("Mã sản phẩm không được để trống.");
        }
        if (product.getTenSP() == null || product.getTenSP().trim().isEmpty()) {
            throw new IllegalArgumentException("Tên sản phẩm không được để trống.");
        }
        if (productRepository.existsByMaSP(product.getMaSP().trim(), product.getSanPhamID())) {
            throw new IllegalArgumentException("Mã sản phẩm '" + product.getMaSP().trim() + "' đã tồn tại ở sản phẩm khác.");
        }
        return productRepository.update(product);
    }

    public boolean toggleProductStatus(Integer id) {
        if (id == null || id <= 0) return false;
        return productRepository.toggleStatus(id);
    }

    // ==========================================
    // BIẾN THỂ (CHI TIẾT SẢN PHẨM)
    // ==========================================

    public List<ProductDetail> getProductDetails(Integer productId) {
        if (productId == null || productId <= 0) return List.of();
        return productRepository.findDetailsByProductId(productId);
    }

    public ProductDetail getDetailById(Integer spctId) {
        if (spctId == null || spctId <= 0) return null;
        return productRepository.findDetailById(spctId);
    }

    public boolean createProductDetail(ProductDetail detail) {
        validateDetail(detail);

        Integer sanPhamId = detail.getSanPham().getSanPhamID();
        Integer mauSacId = detail.getMauSac().getMauSacID();
        Integer kichCoId = detail.getKichCo().getKichCoID();
        Integer deGiayId = detail.getDeGiay().getDeGiayID();

        if (productRepository.existsDetail(sanPhamId, mauSacId, kichCoId, deGiayId, null)) {
            throw new IllegalArgumentException("Biến thể với Màu sắc, Kích cỡ và Đế giày này đã tồn tại!");
        }

        return productRepository.saveDetail(detail);
    }

    public boolean updateProductDetail(ProductDetail detail) {
        validateDetail(detail);

        Integer sanPhamId = detail.getSanPham().getSanPhamID();
        Integer mauSacId = detail.getMauSac().getMauSacID();
        Integer kichCoId = detail.getKichCo().getKichCoID();
        Integer deGiayId = detail.getDeGiay().getDeGiayID();

        if (productRepository.existsDetail(sanPhamId, mauSacId, kichCoId, deGiayId, detail.getSpctID())) {
            throw new IllegalArgumentException("Biến thể với Màu sắc, Kích cỡ và Đế giày này đã trùng với bản ghi khác!");
        }

        return productRepository.updateDetail(detail);
    }

    public boolean toggleDetailStatus(Integer spctId) {
        if (spctId == null || spctId <= 0) return false;
        return productRepository.toggleDetailStatus(spctId);
    }

    private void validateDetail(ProductDetail detail) {
        if (detail == null) throw new IllegalArgumentException("Thông tin biến thể không hợp lệ.");
        if (detail.getSanPham() == null || detail.getSanPham().getSanPhamID() == null) {
            throw new IllegalArgumentException("Chưa chỉ định sản phẩm cha.");
        }
        if (detail.getMauSac() == null || detail.getMauSac().getMauSacID() == null) {
            throw new IllegalArgumentException("Vui lòng chọn màu sắc.");
        }
        if (detail.getKichCo() == null || detail.getKichCo().getKichCoID() == null) {
            throw new IllegalArgumentException("Vui lòng chọn kích cỡ.");
        }
        if (detail.getDeGiay() == null || detail.getDeGiay().getDeGiayID() == null) {
            throw new IllegalArgumentException("Vui lòng chọn đế giày.");
        }
        if (detail.getGiaNhap() == null || detail.getGiaNhap().compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá nhập phải lớn hơn hoặc bằng 0.");
        }
        if (detail.getGiaBan() == null || detail.getGiaBan().compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá bán phải lớn hơn hoặc bằng 0.");
        }
        if (detail.getSoLuongTon() == null || detail.getSoLuongTon() < 0) {
            throw new IllegalArgumentException("Số lượng tồn phải lớn hơn hoặc bằng 0.");
        }
    }

    // ==========================================
    // DANH MỤC THUỘC TÍNH
    // ==========================================

    public List<Brand> getAllBrands() {
        return productRepository.getAllBrands();
    }

    public List<Material> getAllMaterials() {
        return productRepository.getAllMaterials();
    }

    public List<UsagePurpose> getAllUsagePurposes() {
        return productRepository.getAllUsagePurposes();
    }

    public List<Color> getAllColors() {
        return productRepository.getAllColors();
    }

    public List<Size> getAllSizes() {
        return productRepository.getAllSizes();
    }

    public List<Sole> getAllSoles() {
        return productRepository.getAllSoles();
    }
}
