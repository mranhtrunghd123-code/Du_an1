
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
public class Material {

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
}
