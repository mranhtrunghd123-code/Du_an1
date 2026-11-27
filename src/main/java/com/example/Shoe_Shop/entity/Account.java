
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;

@Entity
@Table(name = "TAI_KHOAN")
@Getter
@Setter
@NoArgsConstructor
public class Account {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "TaiKhoanID")
    private Integer taiKhoanID;

    @Column(name = "TenDangNhap", length = 50,
            nullable = false, unique = true)
    private String tenDangNhap;

    @Column(name = "MatKhau", length = 255, nullable = false)
    private String matKhau;

    @Column(name = "Email", length = 100)
    private String email;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    // Nhiều tài khoản thuộc một vai trò
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "VaiTroID", nullable = false)
    private Role vaiTro;

    // Một tài khoản có tối đa một nhân viên
    @OneToOne(mappedBy = "taiKhoan", fetch = FetchType.LAZY)
    @ToString.Exclude
    private Employee nhanVien;
}
