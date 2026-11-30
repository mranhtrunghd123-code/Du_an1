
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

@Entity
@Table(name = "KICH_CO")
@Getter
@Setter
@NoArgsConstructor
public class Size implements CatalogAttribute {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "KichCoID")
    private Integer kichCoID;

    @Column(name = "MaKichCo", length = 20,
            nullable = false, unique = true)
    private String maKichCo;

    @Nationalized
    @Column(name = "TenKichCo", length = 20,
            nullable = false)
    private String tenKichCo;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    @Override
    public Integer getId() {
        return kichCoID;
    }

    @Override
    public void setId(Integer id) {
        this.kichCoID = id;
    }

    @Override
    public String getCode() {
        return maKichCo;
    }

    @Override
    public void setCode(String code) {
        this.maKichCo = code;
    }

    @Override
    public String getName() {
        return tenKichCo;
    }

    @Override
    public void setName(String name) {
        this.tenKichCo = name;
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
