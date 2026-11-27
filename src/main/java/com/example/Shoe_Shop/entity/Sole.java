
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

@Entity
@Table(name = "DE_GIAY")
@Getter
@Setter
@NoArgsConstructor
public class Sole {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "DeGiayID")
    private Integer deGiayID;

    @Column(name = "MaDeGiay", length = 20,
            nullable = false, unique = true)
    private String maDeGiay;

    @Nationalized
    @Column(name = "TenDeGiay", length = 100,
            nullable = false)
    private String tenDeGiay;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;
}
