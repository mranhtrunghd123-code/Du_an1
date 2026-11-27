
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;
@Entity
@Table(name = "THUONG_HIEU")
@Getter
@Setter
@NoArgsConstructor
public class Brand {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "ThuongHieuID")
    private Integer thuongHieuID;

    @Column(name = "MaThuongHieu", length = 20,
            nullable = false, unique = true)
    private String maThuongHieu;
    @Nationalized
    @Column(name = "TenThuongHieu", length = 100,
            nullable = false)
    private String tenThuongHieu;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;
}
