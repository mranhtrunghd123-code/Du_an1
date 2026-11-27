
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;

import java.math.BigDecimal;

@Entity
@Table(name = "HOA_DON_CHI_TIET")
@Getter
@Setter
@NoArgsConstructor
public class InvoiceDetail {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "HoaDonChiTietID")
    private Integer hoaDonChiTietID;

    @Column(name = "SoLuong", nullable = false)
    private Integer soLuong;

    @Column(name = "DonGia",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal donGia;

    @Column(name = "ThanhTien",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal thanhTien;

    // Chi tiết thuộc một hóa đơn
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "HoaDonID", nullable = false)
    @ToString.Exclude
    private Invoice hoaDon;

    // Chi tiết tham chiếu một phiên bản sản phẩm
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "SPCTID", nullable = false)
    private ProductDetail sanPhamChiTiet;
}
