
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

@Entity
@Table(name = "DIA_CHI_KHACH_HANG")
@Getter
@Setter
@NoArgsConstructor
public class CustomerAddress {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "DiaChiID")
    private Integer diaChiID;

    @Nationalized
    @Column(name = "DiaChiChiTiet",
            length = 255, nullable = false)
    private String diaChiChiTiet;

    @Nationalized
    @Column(name = "PhuongXa", length = 100)
    private String phuongXa;

    @Nationalized
    @Column(name = "TinhThanhPho", length = 100)
    private String tinhThanhPho;

    @Column(name = "MacDinh")
    private Boolean macDinh = false;

    // Nhiều địa chỉ thuộc một khách hàng
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "KhachHangID", nullable = false)
    @ToString.Exclude
    private Customer khachHang;
}
