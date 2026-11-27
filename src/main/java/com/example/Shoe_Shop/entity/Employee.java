
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;
import java.time.LocalDate;

@Entity
@Table(name = "NHAN_VIEN")
@Getter
@Setter
@NoArgsConstructor
public class Employee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "NhanVienID")
    private Integer nhanVienID;

    @Column(name = "MaNhanVien", length = 20,
            nullable = false, unique = true)
    private String maNhanVien;
    @Nationalized
    @Column(name = "HoTen", length = 100, nullable = false)
    private String hoTen;
    @Nationalized
    @Column(name = "GioiTinh", length = 10)
    private String gioiTinh;

    @Column(name = "NgaySinh")
    private LocalDate ngaySinh;

    @Column(name = "SoDienThoai", length = 15)
    private String soDienThoai;
    @Nationalized
    @Column(name = "DiaChi", length = 255)
    private String diaChi;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    // Mỗi nhân viên có một tài khoản riêng
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(
            name = "TaiKhoanID",
            nullable = false,
            unique = true
    )
    private Account taiKhoan;
}
