
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "PHIEU_GIAM_GIA")
@Getter
@Setter
@NoArgsConstructor
public class DiscountVoucher {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PhieuGiamGiaID")
    private Integer phieuGiamGiaID;

    @Column(name = "MaPhieu", length = 20,
            nullable = false, unique = true)
    private String maPhieu;

    @Nationalized
    @Column(name = "TenPhieu", length = 100,
            nullable = false)
    private String tenPhieu;

    @Column(name = "LoaiGiam", length = 20,
            nullable = false)
    private String loaiGiam;

    @Column(name = "GiaTriGiam",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal giaTriGiam;

    @Column(name = "GiamToiDa",
            precision = 18, scale = 2)
    private BigDecimal giamToiDa;

    @Column(name = "DonToiThieu",
            precision = 18, scale = 2)
    private BigDecimal donToiThieu;

    @Column(name = "SoLuong", nullable = false)
    private Integer soLuong;

    @Column(name = "NgayBatDau", nullable = false)
    private LocalDateTime ngayBatDau;

    @Column(name = "NgayKetThuc", nullable = false)
    private LocalDateTime ngayKetThuc;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;
}
