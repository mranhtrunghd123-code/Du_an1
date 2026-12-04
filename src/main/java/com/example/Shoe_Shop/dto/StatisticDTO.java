package com.example.Shoe_Shop.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.List;

public class StatisticDTO {

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SummaryOverview {
        private BigDecimal tongDoanhThu = BigDecimal.ZERO;
        private BigDecimal doanhThuHomNay = BigDecimal.ZERO;
        private BigDecimal doanhThuTuanNay = BigDecimal.ZERO;
        private BigDecimal doanhThuThangNay = BigDecimal.ZERO;
        private BigDecimal doanhThuNamNay = BigDecimal.ZERO;
        private BigDecimal doanhThuTienMat = BigDecimal.ZERO;
        private BigDecimal doanhThuChuyenKhoan = BigDecimal.ZERO;
        private BigDecimal tongLoiNhuan = BigDecimal.ZERO;
        private BigDecimal loiNhuanThangNay = BigDecimal.ZERO;
        private double tySuatLoiNhuan = 0.0; // %
        private long tongDonHang = 0;
        private long donHangHomNay = 0;
        private long tongKhachHang = 0;
        private long khachHangMoi = 0;
        private long tongSanPham = 0;
        private long soSanPhamDaBan = 0;
        private long tongTonKho = 0;
        private BigDecimal giaTriTonKho = BigDecimal.ZERO;
        private long soDoiGiayBanHomNay = 0;
        private long tongDoiGiayDaBan = 0;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RevenueByTime {
        private String thoiGian;      // Ví dụ: "27/11/2026" hoặc "Tháng 11/2026"
        private long soDonHang;
        private long soLuongBan;      // Số đôi giày bán
        private BigDecimal doanhThu = BigDecimal.ZERO;
        private BigDecimal giaVon = BigDecimal.ZERO;
        private BigDecimal loiNhuan = BigDecimal.ZERO;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class BrandPerformance {
        private String thuongHieu;
        private BigDecimal doanhThu = BigDecimal.ZERO;
        private BigDecimal loiNhuan = BigDecimal.ZERO;
        private long soLuongBan;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TopProduct {
        private Integer sanPhamID;
        private String maSP;
        private String tenSP;
        private String thuongHieu;
        private long tongDaBan;
        private BigDecimal tongDoanhThu = BigDecimal.ZERO;
        private BigDecimal giaNhapTrungBinh = BigDecimal.ZERO;
        private BigDecimal loiNhuan = BigDecimal.ZERO;
        private long tonKhoHienTai = 0;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SlowProduct {
        private Integer sanPhamID;
        private String maSP;
        private String tenSP;
        private String thuongHieu;
        private long tongDaBan;
        private long tonKhoHienTai;
        private BigDecimal giaBanHienTai = BigDecimal.ZERO;
        private String danhGia; // Ví dụ: "Chưa bán được cái nào", "Bán rất chậm"
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class EmployeeRevenue {
        private Integer nhanVienID;
        private String maNhanVien;
        private String hoTen;
        private long soHoaDon;
        private BigDecimal tongDoanhThu = BigDecimal.ZERO;
        private double tyLeDongGop = 0.0; // %
        private String maVaiTro;

        public EmployeeRevenue(Integer nhanVienID, String maNhanVien, String hoTen,
                               long soHoaDon, BigDecimal tongDoanhThu, double tyLeDongGop) {
            this(nhanVienID, maNhanVien, hoTen, soHoaDon, tongDoanhThu, tyLeDongGop, null);
        }

        public boolean isAdminRole() {
            if (maVaiTro == null) return false;
            String role = maVaiTro.trim().toUpperCase();
            return "QL".equals(role) || "ADMIN".equals(role);
        }
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class InventoryAlert {
        private Integer spctID;
        private String maSP;
        private String tenSP;
        private String mauSac;
        private String kichCo;
        private int soLuongTon;
        private BigDecimal giaBan = BigDecimal.ZERO;
        private String mucDo; // "Nguy cấp" (<= 5) hoặc "Cảnh báo" (<= 10)
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FullDashboardData {
        private SummaryOverview summary;
        private List<RevenueByTime> revenueChartData;
        private List<TopProduct> topSellingProducts;
        private List<SlowProduct> slowSellingProducts;
        private List<EmployeeRevenue> employeeRevenues;
        private List<InventoryAlert> inventoryAlerts;
    }
}
