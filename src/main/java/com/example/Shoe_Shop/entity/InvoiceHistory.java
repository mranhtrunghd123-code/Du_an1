
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

@Entity
@Table(name = "LICH_SU_HOA_DON")
@Getter
@Setter
@NoArgsConstructor
public class InvoiceHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "LichSuHoaDonID")
    private Integer lichSuHoaDonID;

    @Nationalized
    @Column(name = "NguoiThaoTac", length = 100,
            nullable = false)
    private String nguoiThaoTac;

    @Nationalized
    @Column(name = "HanhDong", length = 255,
            nullable = false)
    private String hanhDong;

    @Column(name = "ThoiGian")
    private LocalDateTime thoiGian;

    // Lịch sử thuộc một hóa đơn
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "HoaDonID", nullable = false)
    @ToString.Exclude
    private Invoice hoaDon;
}
