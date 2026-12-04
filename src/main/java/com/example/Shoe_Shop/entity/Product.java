
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

import org.hibernate.annotations.Nationalized;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "SAN_PHAM")
@Getter
@Setter
@NoArgsConstructor
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "SanPhamID")
    private Integer sanPhamID;

    @Column(name = "MaSP", length = 20,
            nullable = false, unique = true)
    private String maSP;
    @Nationalized
    @Column(name = "TenSP", length = 150, nullable = false)
    private String tenSP;
    @Nationalized
    @Column(name = "MoTa", length = 500)
    private String moTa;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    // Nhiều sản phẩm thuộc một thương hiệu
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ThuongHieuID", nullable = false)
    private Brand thuongHieu;

    // Nhiều sản phẩm có thể dùng chung một chất liệu
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "ChatLieuID", nullable = false)
    private Material chatLieu;

    // Nhiều sản phẩm có thể có cùng mục đích sử dụng
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "MucDichID", nullable = false)
    private UsagePurpose mucDich;

    // Một sản phẩm có nhiều phiên bản chi tiết
    @OneToMany(mappedBy = "sanPham",
            fetch = FetchType.LAZY)
    private List<ProductDetail> danhSachChiTiet = new ArrayList<>();

    @Column(name = "HinhAnh", length = 255)
    private String hinhAnh;

    public int getTongSoLuongTon() {
        try {
            if (danhSachChiTiet == null || danhSachChiTiet.isEmpty()) return 0;
            int total = 0;
            for (ProductDetail d : danhSachChiTiet) {
                if (d != null && d.getSoLuongTon() != null) {
                    total += d.getSoLuongTon();
                }
            }
            return total;
        } catch (Exception e) {
            return 0;
        }
    }

    public java.math.BigDecimal getGiaBanThapNhat() {
        try {
            if (danhSachChiTiet == null || danhSachChiTiet.isEmpty()) return null;
            java.math.BigDecimal min = null;
            for (ProductDetail d : danhSachChiTiet) {
                if (d != null && d.getGiaBan() != null) {
                    if (min == null || d.getGiaBan().compareTo(min) < 0) {
                        min = d.getGiaBan();
                    }
                }
            }
            return min;
        } catch (Exception e) {
            return null;
        }
    }

    public java.math.BigDecimal getGiaBanCaoNhat() {
        try {
            if (danhSachChiTiet == null || danhSachChiTiet.isEmpty()) return null;
            java.math.BigDecimal max = null;
            for (ProductDetail d : danhSachChiTiet) {
                if (d != null && d.getGiaBan() != null) {
                    if (max == null || d.getGiaBan().compareTo(max) > 0) {
                        max = d.getGiaBan();
                    }
                }
            }
            return max;
        } catch (Exception e) {
            return null;
        }
    }
}
