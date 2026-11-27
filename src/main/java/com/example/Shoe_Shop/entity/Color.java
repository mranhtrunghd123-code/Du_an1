
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;
@Entity
@Table(name = "MAU_SAC")
@Getter
@Setter
@NoArgsConstructor
public class Color {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MauSacID")
    private Integer mauSacID;

    @Column(name = "MaMau", length = 20,
            nullable = false, unique = true)
    private String maMau;
    @Nationalized
    @Column(name = "TenMau", length = 50,
            nullable = false)
    private String tenMau;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;
}
