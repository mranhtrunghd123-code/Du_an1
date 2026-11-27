
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

@Entity
@Table(name = "PHUONG_THUC_THANH_TOAN")
@Getter
@Setter
@NoArgsConstructor
public class PaymentMethod {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PhuongThucID")
    private Integer phuongThucID;

    @Column(name = "MaPhuongThuc", length = 20,
            nullable = false, unique = true)
    private String maPhuongThuc;

    @Nationalized
    @Column(name = "TenPhuongThuc", length = 100,
            nullable = false)
    private String tenPhuongThuc;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;
}
