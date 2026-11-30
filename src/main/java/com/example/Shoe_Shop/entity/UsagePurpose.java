
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

@Entity
@Table(name = "MUC_DICH_SU_DUNG")
@Getter
@Setter
@NoArgsConstructor
public class UsagePurpose implements CatalogAttribute {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "MucDichID")
    private Integer mucDichID;

    @Column(name = "MaMucDich", length = 20,
            nullable = false, unique = true)
    private String maMucDich;

    @Nationalized
    @Column(name = "TenMucDich", length = 100,
            nullable = false)
    private String tenMucDich;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    @Override
    public Integer getId() {
        return mucDichID;
    }

    @Override
    public void setId(Integer id) {
        this.mucDichID = id;
    }

    @Override
    public String getCode() {
        return maMucDich;
    }

    @Override
    public void setCode(String code) {
        this.maMucDich = code;
    }

    @Override
    public String getName() {
        return tenMucDich;
    }

    @Override
    public void setName(String name) {
        this.tenMucDich = name;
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
