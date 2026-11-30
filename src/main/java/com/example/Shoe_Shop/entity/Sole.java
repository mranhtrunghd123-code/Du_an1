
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
public class Sole implements CatalogAttribute {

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

    @Override
    public Integer getId() {
        return deGiayID;
    }

    @Override
    public void setId(Integer id) {
        this.deGiayID = id;
    }

    @Override
    public String getCode() {
        return maDeGiay;
    }

    @Override
    public void setCode(String code) {
        this.maDeGiay = code;
    }

    @Override
    public String getName() {
        return tenDeGiay;
    }

    @Override
    public void setName(String name) {
        this.tenDeGiay = name;
    }

    @Override
    public Boolean getActive() {
        return trangThai;
    }

    @Override
    public void setActive(Boolean active) {
        this.trangThai = active;
    }
}
