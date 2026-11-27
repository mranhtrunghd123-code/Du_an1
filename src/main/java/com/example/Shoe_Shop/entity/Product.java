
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
}
