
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
public class Color implements CatalogAttribute {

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

    @Override
    public Integer getId() {
        return mauSacID;
    }

    @Override
    public void setId(Integer id) {
        this.mauSacID = id;
    }

    @Override
    public String getCode() {
        return maMau;
    }

    @Override
    public void setCode(String code) {
        this.maMau = code;
    }

    @Override
    public String getName() {
        return tenMau;
    }

    @Override
    public void setName(String name) {
        this.tenMau = name;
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
