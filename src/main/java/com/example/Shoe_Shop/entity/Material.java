
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;
@Entity
@Table(name = "CHAT_LIEU")
@Getter
@Setter
@NoArgsConstructor
public class Material implements CatalogAttribute {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "ChatLieuID")
    private Integer chatLieuID;

    @Column(name = "MaChatLieu", length = 20,
            nullable = false, unique = true)
    private String maChatLieu;
    @Nationalized
    @Column(name = "TenChatLieu", length = 100,
            nullable = false)
    private String tenChatLieu;

    @Column(name = "TrangThai")
    private Boolean trangThai = true;

    @Override
    public Integer getId() {
        return chatLieuID;
    }

    @Override
    public void setId(Integer id) {
        this.chatLieuID = id;
    }

    @Override
    public String getCode() {
        return maChatLieu;
    }

    @Override
    public void setCode(String code) {
        this.maChatLieu = code;
    }

    @Override
    public String getName() {
        return tenChatLieu;
    }

    @Override
    public void setName(String name) {
        this.tenChatLieu = name;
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
