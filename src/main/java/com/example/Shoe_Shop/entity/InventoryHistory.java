
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

@Entity
@Table(name = "LICH_SU_KHO")
@Getter
@Setter
@NoArgsConstructor
public class InventoryHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "LichSuKhoID")
    private Integer lichSuKhoID;

    @Nationalized
    @Column(name = "LoaiGiaoDich", length = 30,
            nullable = false)
    private String loaiGiaoDich;

    @Column(name = "SoLuong", nullable = false)
    private Integer soLuong;

    @Column(name = "TonTruoc", nullable = false)
    private Integer tonTruoc;

    @Column(name = "TonSau", nullable = false)
    private Integer tonSau;

    @Column(name = "NgayTao")
    private LocalDateTime ngayTao;

    @Nationalized
    @Column(name = "GhiChu", length = 255)
    private String ghiChu;

    // Lịch sử kho thuộc một phiên bản sản phẩm
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "SPCTID", nullable = false)
    @ToString.Exclude
    private ProductDetail sanPhamChiTiet;
}
