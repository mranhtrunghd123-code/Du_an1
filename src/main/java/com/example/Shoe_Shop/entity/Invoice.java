
package com.example.Shoe_Shop.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.ToString;
import org.hibernate.annotations.Nationalized;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "HOA_DON")
@Getter
@Setter
@NoArgsConstructor
public class Invoice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "HoaDonID")
    private Integer hoaDonID;

    @Column(name = "MaHoaDon", length = 20,
            nullable = false, unique = true)
    private String maHoaDon;

    @Column(name = "TienHang",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal tienHang;

    @Column(name = "TienGiam",
            precision = 18, scale = 2)
    private BigDecimal tienGiam;

    @Column(name = "TongTien",
            precision = 18, scale = 2, nullable = false)
    private BigDecimal tongTien;

    @Column(name = "NgayTao")
    private LocalDateTime ngayTao;

    @Nationalized
    @Column(name = "TrangThai", length = 30)
    private String trangThai;

    @Nationalized
    @Column(name = "GhiChu", length = 255)
    private String ghiChu;

    // Hóa đơn có thể không có khách hàng
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "KhachHangID")
    private Customer khachHang;

    // Hóa đơn bắt buộc có nhân viên
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "NhanVienID", nullable = false)
    private Employee nhanVien;

    // Hóa đơn có thể không sử dụng phiếu giảm giá
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "PhieuGiamGiaID")
    private DiscountVoucher phieuGiamGia;

    // Một hóa đơn có nhiều dòng chi tiết
    @OneToMany(mappedBy = "hoaDon",
            fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<InvoiceDetail> danhSachChiTiet = new ArrayList<>();

    // Một hóa đơn có nhiều lần thanh toán
    @OneToMany(mappedBy = "hoaDon",
            fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<Payment> danhSachThanhToan = new ArrayList<>();

    // Lịch sử thao tác hóa đơn
    @OneToMany(mappedBy = "hoaDon",
            fetch = FetchType.LAZY)
    @ToString.Exclude
    private List<InvoiceHistory> danhSachLichSu = new ArrayList<>();

    @Transient
    public BigDecimal getTongDaThanhToan() {
        if (danhSachThanhToan == null || danhSachThanhToan.isEmpty()) {
            return BigDecimal.ZERO;
        }
        return danhSachThanhToan.stream()
                .filter(p -> "Thành công".equalsIgnoreCase(p.getTrangThai()))
                .map(Payment::getSoTien)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    @Transient
    public BigDecimal getSoTienConThieu() {
        BigDecimal total = getTongTien() != null ? getTongTien() : BigDecimal.ZERO;
        BigDecimal paid = getTongDaThanhToan();
        BigDecimal diff = total.subtract(paid);
        return diff.compareTo(BigDecimal.ZERO) > 0 ? diff : BigDecimal.ZERO;
    }
}
