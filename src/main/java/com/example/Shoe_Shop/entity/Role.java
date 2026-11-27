
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "VAI_TRO")
@Getter
@Setter
@NoArgsConstructor
public class Role {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "VaiTroID")
    private Integer vaiTroID;

    @Column(name = "MaVaiTro", length = 20,
            nullable = false, unique = true)
    private String maVaiTro;

    @Nationalized
    @Column(name = "TenVaiTro", length = 50,
            nullable = false)
    private String tenVaiTro;

    @Nationalized
    @Column(name = "MoTa", length = 255)
    private String moTa;

    // Một vai trò có nhiều tài khoản
    @OneToMany(mappedBy = "vaiTro", fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<Account> danhSachTaiKhoan = new ArrayList<>();
}
