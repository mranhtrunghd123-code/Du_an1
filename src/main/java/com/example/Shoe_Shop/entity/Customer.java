
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "KHACH_HANG")
@Getter
@Setter
@NoArgsConstructor
public class Customer {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "KhachHangID")
    private Integer khachHangID;

    @Column(name = "MaKhachHang", length = 20,
            nullable = false, unique = true)
    private String maKhachHang;

    @Nationalized
    @Column(name = "HoTen", length = 100, nullable = false)
    private String hoTen;

    @Column(name = "SoDienThoai", length = 15)
    private String soDienThoai;

    @Column(name = "Email", length = 100)
    private String email;

    @Column(name = "NgayTao")
    private LocalDateTime ngayTao;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    // Một khách hàng có nhiều địa chỉ
    @OneToMany(mappedBy = "khachHang",
            fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<CustomerAddress> danhSachDiaChi = new ArrayList<>();
}
