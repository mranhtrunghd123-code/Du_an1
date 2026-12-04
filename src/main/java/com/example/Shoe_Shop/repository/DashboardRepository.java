package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.dto.StatisticDTO.*;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.time.DayOfWeek;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class DashboardRepository {

    public long countProducts() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(p) FROM Product p", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public long countInvoices() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(i) FROM Invoice i", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public long countCustomers() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(c) FROM Customer c", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public long countEmployees() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(e) FROM Employee e", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * 1. Tổng quan các chỉ số KPI doanh thu, lợi nhuận, đơn hàng, khách hàng, tồn kho
     */
    public SummaryOverview getSummaryOverview() {
        SummaryOverview summary = new SummaryOverview();
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            // Đếm các thực thể cơ bản
            summary.setTongSanPham(countProducts());
            summary.setTongKhachHang(countCustomers());
            summary.setTongDonHang(countInvoices());

            // Đơn hàng hôm nay
            String sqlTodayOrders = "SELECT COUNT(*) FROM HOA_DON WHERE CAST(NgayTao AS DATE) = CAST(GETDATE() AS DATE)";
            Object todayOrdersObj = session.createNativeQuery(sqlTodayOrders).getSingleResult();
            if (todayOrdersObj != null) {
                summary.setDonHangHomNay(((Number) todayOrdersObj).longValue());
            }

            // Doanh thu tổng (các hóa đơn đã thanh toán)
            String sqlTotalRev = "SELECT ISNULL(SUM(TongTien), 0) FROM HOA_DON WHERE TrangThai = N'Đã thanh toán'";
            Object totalRevObj = session.createNativeQuery(sqlTotalRev).getSingleResult();
            if (totalRevObj != null) {
                summary.setTongDoanhThu((BigDecimal) totalRevObj);
            }

            // Doanh thu hôm nay
            String sqlTodayRev = "SELECT ISNULL(SUM(TongTien), 0) FROM HOA_DON WHERE TrangThai = N'Đã thanh toán' AND CAST(NgayTao AS DATE) = CAST(GETDATE() AS DATE)";
            Object todayRevObj = session.createNativeQuery(sqlTodayRev).getSingleResult();
            if (todayRevObj != null) {
                summary.setDoanhThuHomNay((BigDecimal) todayRevObj);
            }

            // Doanh thu tháng này
            String sqlMonthRev = "SELECT ISNULL(SUM(TongTien), 0) FROM HOA_DON WHERE TrangThai = N'Đã thanh toán' AND MONTH(NgayTao) = MONTH(GETDATE()) AND YEAR(NgayTao) = YEAR(GETDATE())";
            Object monthRevObj = session.createNativeQuery(sqlMonthRev).getSingleResult();
            if (monthRevObj != null) {
                summary.setDoanhThuThangNay((BigDecimal) monthRevObj);
            }

            // Doanh thu năm nay
            String sqlYearRev = "SELECT ISNULL(SUM(TongTien), 0) FROM HOA_DON WHERE TrangThai = N'Đã thanh toán' AND YEAR(NgayTao) = YEAR(GETDATE())";
            Object yearRevObj = session.createNativeQuery(sqlYearRev).getSingleResult();
            if (yearRevObj != null) {
                summary.setDoanhThuNamNay((BigDecimal) yearRevObj);
            }

            // Tổng giá vốn và lợi nhuận toàn bộ
            String sqlProfit = "SELECT " +
                    "ISNULL(SUM(ct.ThanhTien), 0) AS TongDoanhThuHang, " +
                    "ISNULL(SUM(ct.SoLuong * spct.GiaNhap), 0) AS TongGiaVon " +
                    "FROM HOA_DON_CHI_TIET ct " +
                    "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                    "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                    "WHERE hd.TrangThai = N'Đã thanh toán'";
            List<Object[]> profitList = session.createNativeQuery(sqlProfit).getResultList();
            if (!profitList.isEmpty()) {
                Object[] row = profitList.get(0);
                BigDecimal dtHang = (BigDecimal) row[0];
                BigDecimal giaVon = (BigDecimal) row[1];
                BigDecimal profit = dtHang.subtract(giaVon);
                summary.setTongLoiNhuan(profit);

                if (dtHang.compareTo(BigDecimal.ZERO) > 0) {
                    double margin = profit.multiply(BigDecimal.valueOf(100))
                            .divide(dtHang, 2, RoundingMode.HALF_UP).doubleValue();
                    summary.setTySuatLoiNhuan(margin);
                }
            }

            // Lợi nhuận tháng này
            String sqlMonthProfit = "SELECT " +
                    "ISNULL(SUM(ct.ThanhTien), 0) AS TongDoanhThuHang, " +
                    "ISNULL(SUM(ct.SoLuong * spct.GiaNhap), 0) AS TongGiaVon " +
                    "FROM HOA_DON_CHI_TIET ct " +
                    "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                    "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                    "WHERE hd.TrangThai = N'Đã thanh toán' AND MONTH(hd.NgayTao) = MONTH(GETDATE()) AND YEAR(hd.NgayTao) = YEAR(GETDATE())";
            List<Object[]> monthProfitList = session.createNativeQuery(sqlMonthProfit).getResultList();
            if (!monthProfitList.isEmpty()) {
                Object[] row = monthProfitList.get(0);
                BigDecimal dtHang = (BigDecimal) row[0];
                BigDecimal giaVon = (BigDecimal) row[1];
                summary.setLoiNhuanThangNay(dtHang.subtract(giaVon));
            }

            // Tồn kho tổng quan (được alias đầy đủ và tính toán chuẩn xác)
            String sqlStock = "SELECT " +
                    "ISNULL(SUM(SoLuongTon), 0) AS TongTonKho, " +
                    "ISNULL(SUM(CAST(SoLuongTon AS DECIMAL(18,2)) * GiaBan), 0) AS GiaTriTonKho " +
                    "FROM SAN_PHAM_CHI_TIET";
            List<Object[]> stockList = session.createNativeQuery(sqlStock).getResultList();
            if (!stockList.isEmpty()) {
                Object[] row = stockList.get(0);
                summary.setTongTonKho(row[0] != null ? ((Number) row[0]).longValue() : 0L);
                summary.setGiaTriTonKho(row[1] != null ? new BigDecimal(row[1].toString()) : BigDecimal.ZERO);
            }

            // Số đôi giày bán hôm nay
            try {
                String sqlTodayShoes = "SELECT ISNULL(SUM(ct.SoLuong), 0) AS SoLuongBanHomNay " +
                        "FROM HOA_DON_CHI_TIET ct " +
                        "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                        "WHERE hd.TrangThai = N'Đã thanh toán' AND CAST(hd.NgayTao AS DATE) = CAST(GETDATE() AS DATE)";
                Object todayShoesObj = session.createNativeQuery(sqlTodayShoes).getSingleResult();
                if (todayShoesObj != null) {
                    summary.setSoDoiGiayBanHomNay(((Number) todayShoesObj).longValue());
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

            // Tổng số đôi giày đã bán toàn thời gian
            try {
                String sqlTotalShoes = "SELECT ISNULL(SUM(ct.SoLuong), 0) AS TongDoiGiayDaBan " +
                        "FROM HOA_DON_CHI_TIET ct " +
                        "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                        "WHERE hd.TrangThai = N'Đã thanh toán'";
                Object totalShoesObj = session.createNativeQuery(sqlTotalShoes).getSingleResult();
                if (totalShoesObj != null) {
                    summary.setTongDoiGiayDaBan(((Number) totalShoesObj).longValue());
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return summary;
    }

    public SummaryOverview getSummaryOverview(LocalDate fromDate, LocalDate toDate, Integer brandId) {
        SummaryOverview summary = new SummaryOverview();
        String brandInvoiceFilter = brandId == null ? "" :
                " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET brandCt " +
                "JOIN SAN_PHAM_CHI_TIET brandSpct ON brandCt.SPCTID = brandSpct.SPCTID " +
                "JOIN SAN_PHAM brandSp ON brandSpct.SanPhamID = brandSp.SanPhamID " +
                "WHERE brandCt.HoaDonID = hd.HoaDonID AND brandSp.ThuongHieuID = :brandId) ";
        String salesSql = "WITH Sales AS ( " +
                "SELECT hd.HoaDonID, hd.TongTien, " +
                "SUM(ct.SoLuong) AS SoLuongBan, " +
                "SUM(ct.SoLuong * spct.GiaNhap) AS GiaVon " +
                "FROM HOA_DON hd " +
                "JOIN HOA_DON_CHI_TIET ct ON hd.HoaDonID = ct.HoaDonID " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandInvoiceFilter +
                "GROUP BY hd.HoaDonID, hd.TongTien) " +
                "SELECT COUNT(*) AS SoDonHang, ISNULL(SUM(TongTien), 0) AS TongDoanhThu, " +
                "ISNULL(SUM(SoLuongBan), 0) AS SoLuongBan, " +
                "ISNULL(SUM(GiaVon), 0) AS GiaVon FROM Sales";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var salesQuery = session.createNativeQuery(salesSql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                salesQuery.setParameter("brandId", brandId);
            }
            Object[] sales = (Object[]) salesQuery.getSingleResult();
            summary.setTongDonHang(((Number) sales[0]).longValue());
            BigDecimal revenue = new BigDecimal(sales[1].toString());
            BigDecimal cost = new BigDecimal(sales[3].toString());
            BigDecimal profit = revenue.subtract(cost);
            summary.setTongDoanhThu(revenue);
            summary.setTongLoiNhuan(profit);
            if (revenue.signum() > 0) {
                summary.setTySuatLoiNhuan(profit.multiply(BigDecimal.valueOf(100))
                        .divide(revenue, 2, RoundingMode.HALF_UP).doubleValue());
            }
            summary.setSoSanPhamDaBan(((Number) sales[2]).longValue());

            String productSql = "SELECT COUNT(DISTINCT sp.SanPhamID) " +
                    "FROM HOA_DON hd " +
                    "JOIN HOA_DON_CHI_TIET ct ON hd.HoaDonID = ct.HoaDonID " +
                    "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                    "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                    "WHERE hd.TrangThai = N'Đã thanh toán' " +
                    "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandInvoiceFilter;
            var productQuery = session.createNativeQuery(productSql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                productQuery.setParameter("brandId", brandId);
            }
            summary.setTongSanPham(((Number) productQuery.getSingleResult()).longValue());

            String stockSql = "SELECT ISNULL(SUM(spct.SoLuongTon), 0) AS TongTonKho, " +
                    "ISNULL(SUM(CAST(spct.SoLuongTon AS DECIMAL(18,2)) * spct.GiaBan), 0) AS GiaTriTonKho " +
                    "FROM SAN_PHAM_CHI_TIET spct " +
                    "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                    (brandId == null ? "" : "WHERE sp.ThuongHieuID = :brandId");
            var stockQuery = session.createNativeQuery(stockSql);
            if (brandId != null) {
                stockQuery.setParameter("brandId", brandId);
            }
            Object[] stock = (Object[]) stockQuery.getSingleResult();
            summary.setTongTonKho(((Number) stock[0]).longValue());
            summary.setGiaTriTonKho(new BigDecimal(stock[1].toString()));

            String paymentBrandFilter = brandId == null ? "" :
                    " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET ct " +
                    "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                    "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                    "WHERE ct.HoaDonID = hd.HoaDonID AND sp.ThuongHieuID = :brandId) ";
            String paymentSql = "SELECT " +
                    "ISNULL(SUM(CASE WHEN UPPER(pm.MaPhuongThuc) = 'PT01' " +
                    "OR LOWER(pm.TenPhuongThuc) LIKE N'%tiền mặt%' THEN tt.SoTien ELSE 0 END), 0) AS TienMat, " +
                    "ISNULL(SUM(CASE WHEN UPPER(pm.MaPhuongThuc) IN ('PT02', 'QR') " +
                    "OR LOWER(pm.TenPhuongThuc) LIKE N'%chuyển khoản%' " +
                    "OR LOWER(pm.TenPhuongThuc) LIKE N'%qr%' THEN tt.SoTien ELSE 0 END), 0) AS ChuyenKhoan " +
                    "FROM THANH_TOAN tt " +
                    "JOIN PHUONG_THUC_THANH_TOAN pm ON tt.PhuongThucID = pm.PhuongThucID " +
                    "JOIN HOA_DON hd ON tt.HoaDonID = hd.HoaDonID " +
                    "WHERE tt.TrangThai = N'Thành công' AND hd.TrangThai = N'Đã thanh toán' " +
                    "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + paymentBrandFilter;
            var paymentQuery = session.createNativeQuery(paymentSql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                paymentQuery.setParameter("brandId", brandId);
            }
            Object[] payments = (Object[]) paymentQuery.getSingleResult();
            summary.setDoanhThuTienMat(new BigDecimal(payments[0].toString()));
            summary.setDoanhThuChuyenKhoan(new BigDecimal(payments[1].toString()));

            String customerBrandFilter = brandId == null ? "" :
                    " AND EXISTS (SELECT 1 FROM HOA_DON hd " +
                    "JOIN HOA_DON_CHI_TIET ct ON hd.HoaDonID = ct.HoaDonID " +
                    "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                    "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                    "WHERE hd.KhachHangID = kh.KhachHangID " +
                    "AND hd.TrangThai = N'Đã thanh toán' " +
                    "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " +
                    "AND sp.ThuongHieuID = :brandId) ";
            String customerSql = "SELECT COUNT(*) FROM KHACH_HANG kh " +
                    "WHERE kh.NgayTao >= :fromDate AND kh.NgayTao < :toDate " + customerBrandFilter;
            var customerQuery = session.createNativeQuery(customerSql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                customerQuery.setParameter("brandId", brandId);
            }
            long newCustomers = ((Number) customerQuery.getSingleResult()).longValue();
            summary.setKhachHangMoi(newCustomers);
            summary.setTongKhachHang(newCustomers);

            LocalDate today = LocalDate.now();
            summary.setDoanhThuHomNay(getRevenueForPeriod(session, today, today, brandId));
            summary.setDoanhThuTuanNay(getRevenueForPeriod(
                    session, today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY)), today, brandId));
            summary.setDoanhThuThangNay(getRevenueForPeriod(
                    session, today.withDayOfMonth(1), today, brandId));
            summary.setDoanhThuNamNay(getRevenueForPeriod(
                    session, today.withDayOfYear(1), today, brandId));
        }
        return summary;
    }

    private BigDecimal getRevenueForPeriod(
            Session session, LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        String brandFilter = brandId == null ? "" :
                " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET brandCt " +
                "JOIN SAN_PHAM_CHI_TIET brandSpct ON brandCt.SPCTID = brandSpct.SPCTID " +
                "JOIN SAN_PHAM brandSp ON brandSpct.SanPhamID = brandSp.SanPhamID " +
                "WHERE brandCt.HoaDonID = hd.HoaDonID AND brandSp.ThuongHieuID = :brandId) ";
        String sql = "SELECT ISNULL(SUM(hd.TongTien), 0) AS TongDoanhThu " +
                "FROM HOA_DON hd WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandFilter;
        var query = session.createNativeQuery(sql)
                .setParameter("fromDate", fromDate)
                .setParameter("toDate", toDate.plusDays(1));
        if (brandId != null) {
            query.setParameter("brandId", brandId);
        }
        Object revenue = query.getSingleResult();
        return revenue == null ? BigDecimal.ZERO : new BigDecimal(revenue.toString());
    }

    public List<RevenueByTime> getMonthlyRevenueByYear(int year, Integer brandId) {
        List<RevenueByTime> months = new ArrayList<>();
        for (int month = 1; month <= 12; month++) {
            months.add(new RevenueByTime(
                    "Tháng " + month, 0, 0, BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO));
        }

        String brandFilter = brandId == null ? "" :
                " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET brandCt " +
                "JOIN SAN_PHAM_CHI_TIET brandSpct ON brandCt.SPCTID = brandSpct.SPCTID " +
                "JOIN SAN_PHAM brandSp ON brandSpct.SanPhamID = brandSp.SanPhamID " +
                "WHERE brandCt.HoaDonID = hd.HoaDonID AND brandSp.ThuongHieuID = :brandId) ";
        String sql = "WITH ItemAgg AS ( " +
                "SELECT ct.HoaDonID, SUM(ct.SoLuong * spct.GiaNhap) AS GiaVon, " +
                "SUM(ct.SoLuong) AS SoLuongBan " +
                "FROM HOA_DON_CHI_TIET ct " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "GROUP BY ct.HoaDonID) " +
                "SELECT MONTH(hd.NgayTao) AS Thang, COUNT(DISTINCT hd.HoaDonID) AS SoDonHang, " +
                "SUM(hd.TongTien) AS DoanhThu, ISNULL(SUM(itemAgg.GiaVon), 0) AS GiaVon, " +
                "ISNULL(SUM(itemAgg.SoLuongBan), 0) AS SoLuongBan " +
                "FROM HOA_DON hd JOIN ItemAgg itemAgg ON hd.HoaDonID = itemAgg.HoaDonID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandFilter +
                "GROUP BY MONTH(hd.NgayTao) ORDER BY Thang";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", LocalDate.of(year, 1, 1))
                    .setParameter("toDate", LocalDate.of(year + 1, 1, 1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            for (Object result : query.getResultList()) {
                Object[] row = (Object[]) result;
                int month = ((Number) row[0]).intValue();
                BigDecimal revenue = new BigDecimal(row[2].toString());
                BigDecimal cost = new BigDecimal(row[3].toString());
                months.set(month - 1, new RevenueByTime(
                        "Tháng " + month,
                        ((Number) row[1]).longValue(),
                        ((Number) row[4]).longValue(),
                        revenue,
                        cost,
                        revenue.subtract(cost)
                ));
            }
        }
        return months;
    }

    public List<BrandPerformance> getBrandPerformance(
            LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        List<BrandPerformance> performance = new ArrayList<>();
        String brandFilter = brandId == null ? "" : " AND sp.ThuongHieuID = :brandId ";
        String selectedBrandFilter = brandId == null ? "" : " AND th.ThuongHieuID = :brandId ";
        String sql = "WITH BrandSales AS ( " +
                "SELECT sp.ThuongHieuID, SUM(ct.ThanhTien) AS DoanhThu, " +
                "SUM(ct.SoLuong * spct.GiaNhap) AS GiaVon, SUM(ct.SoLuong) AS SoLuongBan " +
                "FROM HOA_DON hd " +
                "JOIN HOA_DON_CHI_TIET ct ON hd.HoaDonID = ct.HoaDonID " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandFilter +
                "GROUP BY sp.ThuongHieuID) " +
                "SELECT th.TenThuongHieu AS TenThuongHieu, " +
                "ISNULL(BrandSales.DoanhThu, 0) AS DoanhThu, " +
                "ISNULL(BrandSales.GiaVon, 0) AS GiaVon, " +
                "ISNULL(BrandSales.SoLuongBan, 0) AS SoLuongBan " +
                "FROM THUONG_HIEU th LEFT JOIN BrandSales " +
                "ON th.ThuongHieuID = BrandSales.ThuongHieuID " +
                "WHERE th.TrangThai = 1 AND ISNULL(BrandSales.SoLuongBan, 0) > 0 " + selectedBrandFilter +
                "ORDER BY DoanhThu DESC, th.TenThuongHieu";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            for (Object result : query.getResultList()) {
                Object[] row = (Object[]) result;
                BigDecimal revenue = new BigDecimal(row[1].toString());
                BigDecimal cost = new BigDecimal(row[2].toString());
                performance.add(new BrandPerformance(
                        (String) row[0],
                        revenue,
                        revenue.subtract(cost),
                        ((Number) row[3]).longValue()
                ));
            }
        }
        return performance;
    }

    /**
     * 2. Doanh thu & lợi nhuận theo ngày (7 ngày gần nhất hoặc theo filter) để vẽ biểu đồ
     */
    public List<RevenueByTime> getRevenueByDays(int days) {
        List<RevenueByTime> list = new ArrayList<>();
        String sql = "SELECT " +
                "CAST(hd.NgayTao AS DATE) AS Ngay, " +
                "COUNT(DISTINCT hd.HoaDonID) AS SoDonHang, " +
                "ISNULL(SUM(hd.TongTien), 0) AS DoanhThu, " +
                "ISNULL(SUM(itemAgg.GiaVon), 0) AS GiaVon, " +
                "ISNULL(SUM(itemAgg.SoLuongBan), 0) AS SoLuongBan " +
                "FROM HOA_DON hd " +
                "LEFT JOIN ( " +
                "    SELECT " +
                "        ct.HoaDonID, " +
                "        SUM(ct.SoLuong * spct.GiaNhap) AS GiaVon, " +
                "        SUM(ct.SoLuong) AS SoLuongBan " +
                "    FROM HOA_DON_CHI_TIET ct " +
                "    JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "    GROUP BY ct.HoaDonID " +
                ") itemAgg ON hd.HoaDonID = itemAgg.HoaDonID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' ";

        if (days > 0) {
            sql += "AND hd.NgayTao >= DATEADD(DAY, -" + days + ", GETDATE()) ";
        }

        sql += "GROUP BY CAST(hd.NgayTao AS DATE) " +
               "ORDER BY Ngay ASC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<Object[]> rows = session.createNativeQuery(sql).getResultList();
            DateTimeFormatter dtf = DateTimeFormatter.ofPattern("dd/MM/yyyy");

            for (Object[] r : rows) {
                Date sqlDate = (Date) r[0];
                LocalDate localDate = sqlDate.toLocalDate();
                long soDon = ((Number) r[1]).longValue();
                BigDecimal doanhThu = (BigDecimal) r[2];
                BigDecimal giaVon = (BigDecimal) r[3];
                long soLuongBan = ((Number) r[4]).longValue();
                BigDecimal loiNhuan = doanhThu.subtract(giaVon);

                RevenueByTime item = new RevenueByTime(
                        localDate.format(dtf),
                        soDon,
                        soLuongBan,
                        doanhThu,
                        giaVon,
                        loiNhuan
                );
                list.add(item);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<RevenueByTime> getRevenueByRange(LocalDate fromDate, LocalDate toDate, Integer brandId) {
        List<RevenueByTime> list = new ArrayList<>();
        long days = java.time.temporal.ChronoUnit.DAYS.between(fromDate, toDate) + 1;
        String periodExpression;
        DateTimeFormatter formatter;
        if (days <= 14) {
            periodExpression = "CAST(hd.NgayTao AS DATE)";
            formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        } else if (days <= 90) {
            periodExpression = "CAST(DATEADD(WEEK, DATEDIFF(WEEK, 0, hd.NgayTao), 0) AS DATE)";
            formatter = DateTimeFormatter.ofPattern("'Tuần 'dd/MM");
        } else {
            periodExpression = "DATEFROMPARTS(YEAR(hd.NgayTao), MONTH(hd.NgayTao), 1)";
            formatter = DateTimeFormatter.ofPattern("MM/yyyy");
        }
        String brandInvoiceFilter = brandId == null ? "" :
                " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET brandCt " +
                "JOIN SAN_PHAM_CHI_TIET brandSpct ON brandCt.SPCTID = brandSpct.SPCTID " +
                "JOIN SAN_PHAM brandSp ON brandSpct.SanPhamID = brandSp.SanPhamID " +
                "WHERE brandCt.HoaDonID = hd.HoaDonID AND brandSp.ThuongHieuID = :brandId) ";
        String sql = "WITH ItemAgg AS ( " +
                "SELECT ct.HoaDonID, SUM(ct.SoLuong * spct.GiaNhap) AS GiaVon, " +
                "SUM(ct.SoLuong) AS SoLuongBan " +
                "FROM HOA_DON_CHI_TIET ct " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "GROUP BY ct.HoaDonID) " +
                "SELECT " + periodExpression + " AS Ky, " +
                "COUNT(DISTINCT hd.HoaDonID) AS SoDonHang, " +
                "SUM(hd.TongTien) AS DoanhThu, " +
                "ISNULL(SUM(itemAgg.GiaVon), 0) AS GiaVon, " +
                "ISNULL(SUM(itemAgg.SoLuongBan), 0) AS SoLuongBan " +
                "FROM HOA_DON hd JOIN ItemAgg itemAgg ON hd.HoaDonID = itemAgg.HoaDonID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandInvoiceFilter +
                "GROUP BY " + periodExpression + " ORDER BY Ky";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            List<?> rows = query.getResultList();
            for (Object result : rows) {
                Object[] row = (Object[]) result;
                LocalDate period = ((Date) row[0]).toLocalDate();
                BigDecimal revenue = new BigDecimal(row[2].toString());
                BigDecimal cost = new BigDecimal(row[3].toString());
                list.add(new RevenueByTime(
                        period.format(formatter),
                        ((Number) row[1]).longValue(),
                        ((Number) row[4]).longValue(),
                        revenue,
                        cost,
                        revenue.subtract(cost)
                ));
            }
        }
        return list;
    }

    /**
     * 3. Top sản phẩm bán chạy nhất
     */
    public List<TopProduct> getTopSellingProducts(int limit) {
        List<TopProduct> list = new ArrayList<>();
        String sql = "SELECT TOP " + limit + " " +
                "sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, " +
                "SUM(ct.SoLuong) AS TongDaBan, " +
                "SUM(ct.ThanhTien) AS TongDoanhThu, " +
                "AVG(spct.GiaNhap) AS GiaNhapTB, " +
                "SUM(ct.ThanhTien) - SUM(ct.SoLuong * spct.GiaNhap) AS LoiNhuan, " +
                "ISNULL(tonKho.TongTonKho, 0) AS TonKhoHienTai " +
                "FROM HOA_DON_CHI_TIET ct " +
                "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "LEFT JOIN THUONG_HIEU th ON sp.ThuongHieuID = th.ThuongHieuID " +
                "LEFT JOIN ( " +
                "    SELECT SanPhamID, SUM(SoLuongTon) AS TongTonKho " +
                "    FROM SAN_PHAM_CHI_TIET " +
                "    GROUP BY SanPhamID " +
                ") tonKho ON sp.SanPhamID = tonKho.SanPhamID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "GROUP BY sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, tonKho.TongTonKho " +
                "ORDER BY TongDaBan DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<Object[]> rows = session.createNativeQuery(sql).getResultList();
            for (Object[] r : rows) {
                TopProduct p = new TopProduct(
                        (Integer) r[0],
                        (String) r[1],
                        (String) r[2],
                        r[3] != null ? (String) r[3] : "N/A",
                        ((Number) r[4]).longValue(),
                        (BigDecimal) r[5],
                        (BigDecimal) r[6],
                        (BigDecimal) r[7],
                        ((Number) r[8]).longValue()
                );
                list.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<TopProduct> getTopSellingProducts(
            int limit, LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        List<TopProduct> list = new ArrayList<>();
        String brandFilter = brandId == null ? "" : " AND sp.ThuongHieuID = :brandId ";
        String sql = "SELECT TOP " + limit + " " +
                "sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, " +
                "SUM(ct.SoLuong) AS TongDaBan, SUM(ct.ThanhTien) AS TongDoanhThu, " +
                "AVG(spct.GiaNhap) AS GiaNhapTB, " +
                "SUM(ct.ThanhTien) - SUM(ct.SoLuong * spct.GiaNhap) AS LoiNhuan, " +
                "ISNULL(tonKho.TongTonKho, 0) AS TonKhoHienTai " +
                "FROM HOA_DON_CHI_TIET ct " +
                "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "LEFT JOIN THUONG_HIEU th ON sp.ThuongHieuID = th.ThuongHieuID " +
                "LEFT JOIN (SELECT SanPhamID, SUM(SoLuongTon) AS TongTonKho " +
                "FROM SAN_PHAM_CHI_TIET GROUP BY SanPhamID) tonKho " +
                "ON sp.SanPhamID = tonKho.SanPhamID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandFilter +
                "GROUP BY sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, tonKho.TongTonKho " +
                "ORDER BY TongDaBan DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            List<?> rows = query.getResultList();
            for (Object result : rows) {
                Object[] row = (Object[]) result;
                list.add(new TopProduct(
                        (Integer) row[0],
                        (String) row[1],
                        (String) row[2],
                        row[3] != null ? (String) row[3] : "N/A",
                        ((Number) row[4]).longValue(),
                        new BigDecimal(row[5].toString()),
                        new BigDecimal(row[6].toString()),
                        new BigDecimal(row[7].toString()),
                        ((Number) row[8]).longValue()
                ));
            }
        }
        return list;
    }

    /**
     * 4. Top sản phẩm bán chậm (tồn kho nhiều nhưng bán ít hoặc chưa bán)
     */
    public List<SlowProduct> getSlowSellingProducts(int limit) {
        List<SlowProduct> list = new ArrayList<>();
        String sql = "SELECT TOP " + limit + " " +
                "sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, " +
                "ISNULL(daBan.TongDaBan, 0) AS TongDaBan, " +
                "ISNULL(tonKho.TongTonKho, 0) AS TonKhoHienTai, " +
                "ISNULL(tonKho.GiaBan, 0) AS GiaBanHienTai " +
                "FROM SAN_PHAM sp " +
                "LEFT JOIN THUONG_HIEU th ON sp.ThuongHieuID = th.ThuongHieuID " +
                "LEFT JOIN ( " +
                "    SELECT spct.SanPhamID, SUM(ct.SoLuong) AS TongDaBan " +
                "    FROM HOA_DON_CHI_TIET ct " +
                "    JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                "    JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "    WHERE hd.TrangThai = N'Đã thanh toán' " +
                "    GROUP BY spct.SanPhamID " +
                ") daBan ON sp.SanPhamID = daBan.SanPhamID " +
                "LEFT JOIN ( " +
                "    SELECT SanPhamID, SUM(SoLuongTon) AS TongTonKho, AVG(GiaBan) AS GiaBan " +
                "    FROM SAN_PHAM_CHI_TIET " +
                "    GROUP BY SanPhamID " +
                ") tonKho ON sp.SanPhamID = tonKho.SanPhamID " +
                "ORDER BY TongDaBan ASC, TonKhoHienTai DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<Object[]> rows = session.createNativeQuery(sql).getResultList();
            for (Object[] r : rows) {
                long daBan = ((Number) r[4]).longValue();
                long ton = ((Number) r[5]).longValue();
                String danhGia;
                if (daBan == 0) {
                    danhGia = "Chưa phát sinh lượt bán nào (Cần ưu đãi)";
                } else if (daBan <= 5) {
                    danhGia = "Bán chậm, tốc độ tiêu thụ thấp";
                } else {
                    danhGia = "Tồn kho tương đối cao so với sức mua";
                }

                SlowProduct p = new SlowProduct(
                        (Integer) r[0],
                        (String) r[1],
                        (String) r[2],
                        r[3] != null ? (String) r[3] : "N/A",
                        daBan,
                        ton,
                        (BigDecimal) r[6],
                        danhGia
                );
                list.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<SlowProduct> getSlowSellingProducts(
            int limit, LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        List<SlowProduct> list = new ArrayList<>();
        String brandFilter = brandId == null ? "" : " AND sp.ThuongHieuID = :brandId ";
        String soldBrandFilter = brandId == null ? "" : " AND sp.ThuongHieuID = :brandId ";
        String sql = "SELECT TOP " + limit + " " +
                "sp.SanPhamID, sp.MaSP, sp.TenSP, th.TenThuongHieu, " +
                "ISNULL(daBan.TongDaBan, 0) AS TongDaBan, " +
                "ISNULL(tonKho.TongTonKho, 0) AS TonKhoHienTai, " +
                "ISNULL(tonKho.GiaBan, 0) AS GiaBanHienTai " +
                "FROM SAN_PHAM sp " +
                "LEFT JOIN THUONG_HIEU th ON sp.ThuongHieuID = th.ThuongHieuID " +
                "LEFT JOIN (SELECT spct.SanPhamID, SUM(ct.SoLuong) AS TongDaBan " +
                "FROM HOA_DON_CHI_TIET ct " +
                "JOIN HOA_DON hd ON ct.HoaDonID = hd.HoaDonID " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "WHERE hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + soldBrandFilter +
                "GROUP BY spct.SanPhamID) daBan ON sp.SanPhamID = daBan.SanPhamID " +
                "LEFT JOIN (SELECT SanPhamID, SUM(SoLuongTon) AS TongTonKho, AVG(GiaBan) AS GiaBan " +
                "FROM SAN_PHAM_CHI_TIET GROUP BY SanPhamID) tonKho ON sp.SanPhamID = tonKho.SanPhamID " +
                "WHERE 1 = 1 " + brandFilter +
                "ORDER BY TongDaBan ASC, TonKhoHienTai DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            List<?> rows = query.getResultList();
            for (Object result : rows) {
                Object[] row = (Object[]) result;
                long sold = ((Number) row[4]).longValue();
                String rating = sold == 0 ? "Chưa phát sinh lượt bán nào (Cần ưu đãi)"
                        : sold <= 5 ? "Bán chậm, tốc độ tiêu thụ thấp"
                        : "Tồn kho tương đối cao so với sức mua";
                list.add(new SlowProduct(
                        (Integer) row[0],
                        (String) row[1],
                        (String) row[2],
                        row[3] != null ? (String) row[3] : "N/A",
                        sold,
                        ((Number) row[5]).longValue(),
                        new BigDecimal(row[6].toString()),
                        rating
                ));
            }
        }
        return list;
    }

    /**
     * 5. Doanh thu theo từng nhân viên
     */
    public List<EmployeeRevenue> getEmployeeRevenues() {
        return getEmployeeRevenues(false);
    }

    /**
     * 5b. Doanh thu theo nhân viên (không bao gồm tài khoản có vai trò Admin/QL)
     */
    public List<EmployeeRevenue> getEmployeeRevenuesExcludingAdmin() {
        return getEmployeeRevenues(true);
    }

    public List<EmployeeRevenue> getEmployeeRevenues(
            LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        return getEmployeeRevenues(fromDate, toDate, brandId, false);
    }

    public List<EmployeeRevenue> getEmployeeRevenuesExcludingAdmin(
            LocalDate fromDate, LocalDate toDate, Integer brandId
    ) {
        return getEmployeeRevenues(fromDate, toDate, brandId, true);
    }

    private List<EmployeeRevenue> getEmployeeRevenues(
            LocalDate fromDate, LocalDate toDate, Integer brandId, boolean excludeAdmin
    ) {
        List<EmployeeRevenue> list = new ArrayList<>();
        String brandFilter = brandId == null ? "" :
                " AND EXISTS (SELECT 1 FROM HOA_DON_CHI_TIET ct " +
                "JOIN SAN_PHAM_CHI_TIET spct ON ct.SPCTID = spct.SPCTID " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "WHERE ct.HoaDonID = hd.HoaDonID AND sp.ThuongHieuID = :brandId) ";
        String sql = "SELECT nv.NhanVienID, nv.MaNhanVien, nv.HoTen, " +
                "COUNT(DISTINCT hd.HoaDonID) AS SoHoaDon, " +
                "ISNULL(SUM(hd.TongTien), 0) AS TongDoanhThu, vt.MaVaiTro " +
                "FROM NHAN_VIEN nv " +
                "LEFT JOIN TAI_KHOAN tk ON nv.TaiKhoanID = tk.TaiKhoanID " +
                "LEFT JOIN VAI_TRO vt ON tk.VaiTroID = vt.VaiTroID " +
                "LEFT JOIN HOA_DON hd ON nv.NhanVienID = hd.NhanVienID " +
                "AND hd.TrangThai = N'Đã thanh toán' " +
                "AND hd.NgayTao >= :fromDate AND hd.NgayTao < :toDate " + brandFilter +
                (excludeAdmin
                        ? "WHERE vt.MaVaiTro IS NULL OR UPPER(LTRIM(RTRIM(vt.MaVaiTro))) NOT IN ('QL', 'ADMIN') "
                        : "") +
                "GROUP BY nv.NhanVienID, nv.MaNhanVien, nv.HoTen, vt.MaVaiTro " +
                "HAVING COUNT(DISTINCT hd.HoaDonID) > 0 ORDER BY TongDoanhThu DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("fromDate", fromDate)
                    .setParameter("toDate", toDate.plusDays(1));
            if (brandId != null) {
                query.setParameter("brandId", brandId);
            }
            List<Object[]> rows = new ArrayList<>();
            BigDecimal totalRevenue = BigDecimal.ZERO;
            for (Object result : query.getResultList()) {
                Object[] row = (Object[]) result;
                rows.add(row);
                totalRevenue = totalRevenue.add(new BigDecimal(row[4].toString()));
            }
            for (Object[] row : rows) {
                BigDecimal revenue = new BigDecimal(row[4].toString());
                double share = totalRevenue.signum() > 0
                        ? revenue.multiply(BigDecimal.valueOf(100))
                        .divide(totalRevenue, 2, RoundingMode.HALF_UP).doubleValue()
                        : 0.0;
                list.add(new EmployeeRevenue(
                        (Integer) row[0],
                        (String) row[1],
                        (String) row[2],
                        ((Number) row[3]).longValue(),
                        revenue,
                        share,
                        row[5] != null ? (String) row[5] : null
                ));
            }
        }
        return list;
    }

    private List<EmployeeRevenue> getEmployeeRevenues(boolean excludeAdmin) {
        List<EmployeeRevenue> list = new ArrayList<>();
        String sql = "SELECT " +
                "nv.NhanVienID, nv.MaNhanVien, nv.HoTen, " +
                "COUNT(hd.HoaDonID) AS SoHoaDon, " +
                "ISNULL(SUM(hd.TongTien), 0) AS TongDoanhThu, " +
                "vt.MaVaiTro " +
                "FROM NHAN_VIEN nv " +
                "LEFT JOIN TAI_KHOAN tk ON nv.TaiKhoanID = tk.TaiKhoanID " +
                "LEFT JOIN VAI_TRO vt ON tk.VaiTroID = vt.VaiTroID " +
                "LEFT JOIN HOA_DON hd ON nv.NhanVienID = hd.NhanVienID AND hd.TrangThai = N'Đã thanh toán' " +
                (excludeAdmin ? "WHERE vt.MaVaiTro IS NULL OR UPPER(LTRIM(RTRIM(vt.MaVaiTro))) NOT IN ('QL', 'ADMIN') " : "") +
                "GROUP BY nv.NhanVienID, nv.MaNhanVien, nv.HoTen, vt.MaVaiTro " +
                "ORDER BY TongDoanhThu DESC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<Object[]> rows = session.createNativeQuery(sql).getResultList();
            BigDecimal totalAll = BigDecimal.ZERO;
            for (Object[] r : rows) {
                totalAll = totalAll.add((BigDecimal) r[4]);
            }

            for (Object[] r : rows) {
                BigDecimal dt = (BigDecimal) r[4];
                double tyLe = 0.0;
                if (totalAll.compareTo(BigDecimal.ZERO) > 0) {
                    tyLe = dt.multiply(BigDecimal.valueOf(100))
                            .divide(totalAll, 2, RoundingMode.HALF_UP).doubleValue();
                }

                EmployeeRevenue e = new EmployeeRevenue(
                        (Integer) r[0],
                        (String) r[1],
                        (String) r[2],
                        ((Number) r[3]).longValue(),
                        dt,
                        tyLe,
                        r[5] != null ? (String) r[5] : null
                );
                list.add(e);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * 6. Cảnh báo tồn kho sắp hết hàng (ngưỡng threshold)
     */
    public List<InventoryAlert> getInventoryAlerts(int threshold) {
        List<InventoryAlert> list = new ArrayList<>();
        String sql = "SELECT " +
                "spct.SPCTID, sp.MaSP, sp.TenSP, ms.TenMau, kc.TenKichCo, " +
                "spct.SoLuongTon, spct.GiaBan " +
                "FROM SAN_PHAM_CHI_TIET spct " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "LEFT JOIN MAU_SAC ms ON spct.MauSacID = ms.MauSacID " +
                "LEFT JOIN KICH_CO kc ON spct.KichCoID = kc.KichCoID " +
                "WHERE spct.SoLuongTon <= " + threshold + " " +
                "ORDER BY spct.SoLuongTon ASC";

        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<Object[]> rows = session.createNativeQuery(sql).getResultList();
            for (Object[] r : rows) {
                int ton = ((Number) r[5]).intValue();
                String mucDo = ton <= 5 ? "Nguy cấp (Cần nhập gấp)" : "Cảnh báo (Sắp hết)";

                InventoryAlert alert = new InventoryAlert(
                        (Integer) r[0],
                        (String) r[1],
                        (String) r[2],
                        r[3] != null ? (String) r[3] : "N/A",
                        r[4] != null ? (String) r[4] : "N/A",
                        ton,
                        (BigDecimal) r[6],
                        mucDo
                );
                list.add(alert);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<InventoryAlert> getInventoryAlerts(int threshold, Integer brandId) {
        if (brandId == null) {
            return getInventoryAlerts(threshold);
        }
        List<InventoryAlert> list = new ArrayList<>();
        String sql = "SELECT spct.SPCTID, sp.MaSP, sp.TenSP, ms.TenMau, kc.TenKichCo, " +
                "spct.SoLuongTon, spct.GiaBan " +
                "FROM SAN_PHAM_CHI_TIET spct " +
                "JOIN SAN_PHAM sp ON spct.SanPhamID = sp.SanPhamID " +
                "LEFT JOIN MAU_SAC ms ON spct.MauSacID = ms.MauSacID " +
                "LEFT JOIN KICH_CO kc ON spct.KichCoID = kc.KichCoID " +
                "WHERE spct.SoLuongTon <= :threshold AND sp.ThuongHieuID = :brandId " +
                "ORDER BY spct.SoLuongTon ASC";
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            var query = session.createNativeQuery(sql)
                    .setParameter("threshold", threshold)
                    .setParameter("brandId", brandId);
            List<?> rows = query.getResultList();
            for (Object result : rows) {
                Object[] row = (Object[]) result;
                int quantity = ((Number) row[5]).intValue();
                list.add(new InventoryAlert(
                        ((Number) row[0]).intValue(),
                        (String) row[1],
                        (String) row[2],
                        (String) row[3],
                        (String) row[4],
                        quantity,
                        new BigDecimal(row[6].toString()),
                        quantity <= 5 ? "Nguy cấp (Cần nhập gấp)" : "Cảnh báo (Sắp hết)"
                ));
            }
        }
        return list;
    }
}
