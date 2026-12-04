
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Entity
@Table(
        name = "SAN_PHAM_CHI_TIET",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "UQ_SAN_PHAM_CHI_TIET",
                        columnNames = {
                                "SanPhamID",
                                "MauSacID",
                                "KichCoID",
                                "DeGiayID"
                        }
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
public class ProductDetail {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "SPCTID")
    private Integer spctID;

    @Column(name = "GiaNhap",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal giaNhap;

    @Column(name = "GiaBan",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal giaBan;

    @Column(name = "SoLuongTon")
    private Integer soLuongTon = 0;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    @Column(name = "HinhAnh", length = 255)
    private String hinhAnh;

    // Nhiều phiên bản thuộc một sản phẩm
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "SanPhamID", nullable = false)
    private Product sanPham;

    // Màu sắc
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "MauSacID", nullable = false)
    private Color mauSac;

    // Kích cỡ
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "KichCoID", nullable = false)
    private Size kichCo;

    // Đế giày
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "DeGiayID", nullable = false)
    private Sole deGiay;
}
