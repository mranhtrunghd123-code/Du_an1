package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "THANH_TOAN")
@Getter
@Setter
@NoArgsConstructor
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "ThanhToanID")
    private Integer thanhToanID;

    @Column(name = "SoTien", precision = 18, scale = 2, nullable = false)
    private BigDecimal soTien;

    @Column(name = "MaGiaoDich", length = 100)
    private String maGiaoDich;

    @Column(name = "NgayThanhToan")
    private LocalDateTime ngayThanhToan;

    @Nationalized
    @Column(name = "TrangThai", length = 30)
    private String trangThai;

    @Column(name = "TienKhachDua", precision = 18, scale = 2)
    private BigDecimal tienKhachDua;

    @Column(name = "TienThua", precision = 18, scale = 2)
    private BigDecimal tienThua;

    @Nationalized
    @Column(name = "GhiChu", length = 255)
    private String ghiChu;

    @Nationalized
    @Column(name = "NhanVienThucHien", length = 100)
    private String nhanVienThucHien;

    // Thanh toán thuộc một hóa đơn
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "HoaDonID", nullable = false)
    @ToString.Exclude
    private Invoice hoaDon;

    // Thanh toán sử dụng một phương thức
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PhuongThucID", nullable = false)
    private PaymentMethod phuongThuc;
}
