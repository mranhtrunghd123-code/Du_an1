package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.dto.StatisticDTO.*;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Date;
import java.time.LocalDate;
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
}
