package com.example.Shoe_Shop.utils;

import com.example.Shoe_Shop.dto.StatisticDTO.EmployeeRevenue;
import com.example.Shoe_Shop.dto.StatisticDTO.FullDashboardData;
import com.example.Shoe_Shop.dto.StatisticDTO.InventoryAlert;
import com.example.Shoe_Shop.dto.StatisticDTO.RevenueByTime;
import com.example.Shoe_Shop.dto.StatisticDTO.SlowProduct;
import com.example.Shoe_Shop.dto.StatisticDTO.SummaryOverview;
import com.example.Shoe_Shop.dto.StatisticDTO.TopProduct;
import com.example.Shoe_Shop.entity.Employee;
import jakarta.servlet.ServletOutputStream;
import jakarta.servlet.http.HttpServletResponse;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

public final class ExcelReportExporter {

    private ExcelReportExporter() {
    }

    public static void write(HttpServletResponse response, FullDashboardData data, int days)
            throws IOException {
        write(response, data, days, "all");
    }

    public static void write(HttpServletResponse response, FullDashboardData data, int days, String section)
            throws IOException {
        String normalizedSection = normalizeSection(section);
        byte[] workbook = toBytes(data, days, normalizedSection);
        writeWorkbookResponse(response, workbook, resolveFilename(normalizedSection, days));
    }

    public static void writeEmployees(HttpServletResponse response, List<Employee> employees)
            throws IOException {
        Sheet sheet = new Sheet("Danh sách nhân viên",
                "Danh sách nhân viên Shoe Shop",
                10, 7, 14, 24, 18, 28, 12, 16, 32, 18, 18);
        sheet.addHeaders("STT", "Mã NV", "Họ tên", "Tên tài khoản", "Email",
                "Giới tính", "Số điện thoại", "Địa chỉ", "Vai trò", "Trạng thái");
        int idx = 1;
        for (Employee emp : safe(employees)) {
            String username = emp.getTaiKhoan() != null ? emp.getTaiKhoan().getTenDangNhap() : "";
            String email = emp.getTaiKhoan() != null ? emp.getTaiKhoan().getEmail() : "";
            String role = (emp.getTaiKhoan() != null && emp.getTaiKhoan().getVaiTro() != null)
                    ? emp.getTaiKhoan().getVaiTro().getTenVaiTro() : "Nhân viên";
            String status = Boolean.TRUE.equals(emp.getTrangThai()) ? "Hoạt động" : "Ngừng hoạt động";
            sheet.addRow(
                    Cell.number(idx++),
                    Cell.text(emp.getMaNhanVien()),
                    Cell.text(emp.getHoTen()),
                    Cell.text(username),
                    Cell.text(email),
                    Cell.text(emp.getGioiTinh()),
                    Cell.text(emp.getSoDienThoai()),
                    Cell.text(emp.getDiaChi()),
                    Cell.text(role),
                    Cell.text(status)
            );
        }
        sheet.addRow(
                Cell.totalText(""),
                Cell.totalText("TỔNG CỘNG"),
                Cell.totalText((idx - 1) + " nhân viên"),
                Cell.totalText(""), Cell.totalText(""), Cell.totalText(""),
                Cell.totalText(""), Cell.totalText(""), Cell.totalText(""), Cell.totalText("")
        );
        byte[] workbook = buildWorkbookBytes(Collections.singletonList(sheet));
        writeWorkbookResponse(response, workbook, "danh-sach-nhan-vien.xlsx");
    }

    private static void writeWorkbookResponse(HttpServletResponse response, byte[] workbook, String filename)
            throws IOException {
        response.setContentType(
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setHeader("Content-Disposition",
                "attachment; filename=\"" + filename + "\"");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setContentLength(workbook.length);
        ServletOutputStream output = response.getOutputStream();
        output.write(workbook);
        output.flush();
    }

    public static byte[] toBytes(FullDashboardData data, int days) throws IOException {
        return toBytes(data, days, "all");
    }

    public static byte[] toBytes(FullDashboardData data, int days, String section) throws IOException {
        List<Sheet> sheets = createSheets(data, days, normalizeSection(section));
        return buildWorkbookBytes(sheets);
    }

    private static byte[] buildWorkbookBytes(List<Sheet> sheets) throws IOException {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        try (ZipOutputStream zip = new ZipOutputStream(output)) {
            addEntry(zip, "[Content_Types].xml", contentTypes(sheets.size()));
            addEntry(zip, "_rels/.rels", rootRelationships());
            addEntry(zip, "xl/workbook.xml", workbook(sheets));
            addEntry(zip, "xl/_rels/workbook.xml.rels", workbookRelationships(sheets.size()));
            addEntry(zip, "xl/styles.xml", styles());
            for (int i = 0; i < sheets.size(); i++) {
                addEntry(zip, "xl/worksheets/sheet" + (i + 1) + ".xml",
                        worksheet(sheets.get(i)));
            }
        }
        return output.toByteArray();
    }

    private static String normalizeSection(String section) {
        if ("employees".equalsIgnoreCase(section)) return "employees";
        if ("products".equalsIgnoreCase(section)) return "products";
        return "all";
    }

    private static String resolveFilename(String section, int days) {
        if ("employees".equals(section)) {
            return "bao-cao-doanh-thu-nhan-vien-" + days + "-ngay.xlsx";
        }
        if ("products".equals(section)) {
            return "bao-cao-tong-quan-san-pham-" + days + "-ngay.xlsx";
        }
        return "bao-cao-thong-ke-" + days + "-ngay.xlsx";
    }

    private static List<Sheet> createSheets(FullDashboardData data, int days, String section) {
        if ("employees".equals(section)) {
            return Collections.singletonList(buildEmployeeOverviewSheet(data, days));
        }
        if ("products".equals(section)) {
            return Collections.singletonList(buildProductOverviewSheet(data, days));
        }
        SummaryOverview summary = data.getSummary();
        List<Sheet> sheets = new ArrayList<>();

        Sheet overview = new Sheet("Tổng quan", "Tổng quan - " + days + " ngày", 3, 30, 20, 14);
        overview.addHeaders("Chỉ số", "Giá trị", "Đơn vị");
        overview.addRow(Cell.text("Tổng doanh thu toàn hệ thống"), Cell.money(summary.getTongDoanhThu()), Cell.text("VND"));
        overview.addRow(Cell.text("Doanh thu hôm nay"), Cell.money(summary.getDoanhThuHomNay()), Cell.text("VND"));
        overview.addRow(Cell.text("Doanh thu tháng này"), Cell.money(summary.getDoanhThuThangNay()), Cell.text("VND"));
        overview.addRow(Cell.text("Doanh thu năm nay"), Cell.money(summary.getDoanhThuNamNay()), Cell.text("VND"));
        overview.addRow(Cell.text("Tổng lợi nhuận gộp toàn hệ thống"), Cell.money(summary.getTongLoiNhuan()), Cell.text("VND"));
        overview.addRow(Cell.text("Lợi nhuận tháng này"), Cell.money(summary.getLoiNhuanThangNay()), Cell.text("VND"));
        overview.addRow(Cell.text("Tỷ suất lợi nhuận"), Cell.percent(summary.getTySuatLoiNhuan()), Cell.text("%"));
        overview.addRow(Cell.text("Tổng hóa đơn"), Cell.number(summary.getTongDonHang()), Cell.text("hóa đơn"));
        overview.addRow(Cell.text("Hóa đơn hôm nay"), Cell.number(summary.getDonHangHomNay()), Cell.text("hóa đơn"));
        overview.addRow(Cell.text("Tổng khách hàng"), Cell.number(summary.getTongKhachHang()), Cell.text("khách"));
        overview.addRow(Cell.text("Tổng sản phẩm"), Cell.number(summary.getTongSanPham()), Cell.text("sản phẩm"));
        overview.addRow(Cell.text("Tổng tồn kho"), Cell.number(summary.getTongTonKho()), Cell.text("đôi"));
        overview.addRow(Cell.text("Giá trị tồn kho"), Cell.money(summary.getGiaTriTonKho()), Cell.text("VND"));
        overview.addRow(Cell.text("Tổng số đôi đã bán"), Cell.number(summary.getTongDoiGiayDaBan()), Cell.text("đôi"));
        overview.addRow(Cell.text("Số đôi bán hôm nay"), Cell.number(summary.getSoDoiGiayBanHomNay()), Cell.text("đôi"));
        overview.addRow(Cell.text("Khoảng thời gian lọc doanh thu"), Cell.number(days), Cell.text("ngày"));
        sheets.add(overview);

        Sheet revenue = new Sheet("Doanh thu", "Doanh thu - " + days + " ngày", 6, 20, 14, 14, 20, 20);
        revenue.addHeaders("Thời gian", "Số hóa đơn", "Số đôi bán", "Doanh thu (VND)",
                "Giá vốn (VND)", "Lợi nhuận (VND)");
        for (RevenueByTime row : safe(data.getRevenueChartData())) {
            revenue.addRow(Cell.text(row.getThoiGian()), Cell.number(row.getSoDonHang()),
                    Cell.number(row.getSoLuongBan()), Cell.money(row.getDoanhThu()),
                    Cell.money(row.getGiaVon()), Cell.money(row.getLoiNhuan()));
        }
        sheets.add(revenue);

        Sheet bestSellers = new Sheet("Sản phẩm bán chạy", "Sản phẩm bán chạy toàn thời gian",
                9, 10, 18, 30, 20, 18, 20, 20, 16);
        bestSellers.addHeaders("Hạng", "Mã sản phẩm", "Tên sản phẩm", "Thương hiệu",
                "Đã bán (đôi)", "Doanh thu (VND)", "Giá vốn TB (VND)",
                "Lợi nhuận (VND)", "Tồn kho (đôi)");
        int rank = 1;
        for (TopProduct row : safe(data.getTopSellingProducts())) {
            bestSellers.addRow(Cell.number(rank++), Cell.text(row.getMaSP()), Cell.text(row.getTenSP()),
                    Cell.text(row.getThuongHieu()), Cell.number(row.getTongDaBan()),
                    Cell.money(row.getTongDoanhThu()), Cell.money(row.getGiaNhapTrungBinh()),
                    Cell.money(row.getLoiNhuan()), Cell.number(row.getTonKhoHienTai()));
        }
        sheets.add(bestSellers);

        Sheet slowSellers = new Sheet("Sản phẩm bán chậm", "Sản phẩm bán chậm toàn thời gian",
                7, 18, 30, 18, 18, 18, 20);
        slowSellers.addHeaders("Mã sản phẩm", "Tên sản phẩm", "Thương hiệu", "Đã bán (đôi)",
                "Tồn kho (đôi)", "Giá bán hiện tại (VND)", "Đánh giá");
        for (SlowProduct row : safe(data.getSlowSellingProducts())) {
            slowSellers.addRow(Cell.text(row.getMaSP()), Cell.text(row.getTenSP()),
                    Cell.text(row.getThuongHieu()), Cell.number(row.getTongDaBan()),
                    Cell.number(row.getTonKhoHienTai()), Cell.money(row.getGiaBanHienTai()),
                    Cell.text(row.getDanhGia()));
        }
        sheets.add(slowSellers);

        Sheet employees = new Sheet("Doanh số nhân viên", "Doanh số nhân viên toàn thời gian",
                5, 18, 26, 18, 22, 18);
        employees.addHeaders("Mã nhân viên", "Họ tên", "Số hóa đơn", "Doanh thu (VND)",
                "Tỷ lệ đóng góp (%)");
        for (EmployeeRevenue row : safe(data.getEmployeeRevenues())) {
            employees.addRow(Cell.text(row.getMaNhanVien()), Cell.text(row.getHoTen()),
                    Cell.number(row.getSoHoaDon()), Cell.money(row.getTongDoanhThu()),
                    Cell.percent(row.getTyLeDongGop()));
        }
        sheets.add(employees);

        Sheet alerts = new Sheet("Cảnh báo tồn kho", "Cảnh báo tồn kho", 7, 18, 28, 18, 14, 16, 20);
        alerts.addHeaders("Mã sản phẩm", "Tên sản phẩm", "Màu sắc", "Kích cỡ",
                "Số lượng tồn", "Giá bán (VND)", "Mức cảnh báo");
        for (InventoryAlert row : safe(data.getInventoryAlerts())) {
            alerts.addRow(Cell.text(row.getMaSP()), Cell.text(row.getTenSP()),
                    Cell.text(row.getMauSac()), Cell.text(row.getKichCo()),
                    Cell.number(row.getSoLuongTon()), Cell.money(row.getGiaBan()),
                    Cell.text(row.getMucDo()));
        }
        sheets.add(alerts);
        return sheets;
    }

    private static Sheet buildEmployeeOverviewSheet(FullDashboardData data, int days) {
        Sheet sheet = new Sheet("Doanh thu nhân viên",
                "Tổng quan doanh thu nhân viên (" + days + " ngày)",
                7, 8, 18, 28, 22, 14, 16, 22);
        sheet.addHeaders("STT", "Mã nhân viên", "Nhân viên", "Chức vụ",
                "Đơn hàng", "Tỷ trọng (%)", "Doanh thu (VND)");
        int index = 1;
        long totalOrders = 0;
        double totalShare = 0.0;
        BigDecimal totalRevenue = BigDecimal.ZERO;
        for (EmployeeRevenue row : safe(data.getEmployeeRevenues())) {
            String role = row.isAdminRole() ? "Quản lý" : "Nhân viên bán hàng";
            BigDecimal rev = row.getTongDoanhThu() != null ? row.getTongDoanhThu() : BigDecimal.ZERO;
            totalOrders += row.getSoHoaDon();
            totalShare += row.getTyLeDongGop();
            totalRevenue = totalRevenue.add(rev);
            sheet.addRow(
                    Cell.number(index++),
                    Cell.text(row.getMaNhanVien()),
                    Cell.text(row.getHoTen()),
                    Cell.text(role),
                    Cell.number(row.getSoHoaDon()),
                    Cell.percent(row.getTyLeDongGop()),
                    Cell.money(rev)
            );
        }
        sheet.addRow(
                Cell.totalText(""),
                Cell.totalText("TỔNG CỘNG"),
                Cell.totalText((index - 1) + " nhân viên"),
                Cell.totalText(""),
                Cell.totalNumber(totalOrders),
                Cell.totalPercent(totalShare),
                Cell.totalMoney(totalRevenue)
        );
        return sheet;
    }

    private static Sheet buildProductOverviewSheet(FullDashboardData data, int days) {
        Sheet sheet = new Sheet("Tổng quan sản phẩm",
                "Tổng quan sản phẩm (" + days + " ngày)",
                7, 8, 18, 34, 18, 16, 22, 16);
        sheet.addHeaders("STT", "Mã sản phẩm", "Tên sản phẩm", "Thương hiệu",
                "Đã bán (đôi)", "Doanh thu (VND)", "Tồn kho (đôi)");
        Set<String> seenCodes = new LinkedHashSet<>();
        int index = 1;
        long totalSold = 0;
        long totalStock = 0;
        BigDecimal totalRevenue = BigDecimal.ZERO;

        for (TopProduct p : safe(data.getTopSellingProducts())) {
            if (p.getMaSP() != null && !seenCodes.add(p.getMaSP())) continue;
            BigDecimal rev = p.getTongDoanhThu() != null ? p.getTongDoanhThu() : BigDecimal.ZERO;
            totalSold += p.getTongDaBan();
            totalStock += p.getTonKhoHienTai();
            totalRevenue = totalRevenue.add(rev);
            sheet.addRow(
                    Cell.number(index++),
                    Cell.text(p.getMaSP()),
                    Cell.text(p.getTenSP()),
                    Cell.text(p.getThuongHieu()),
                    Cell.number(p.getTongDaBan()),
                    Cell.money(rev),
                    Cell.number(p.getTonKhoHienTai())
            );
        }
        for (SlowProduct sp : safe(data.getSlowSellingProducts())) {
            if (sp.getMaSP() != null && !seenCodes.add(sp.getMaSP())) continue;
            totalSold += sp.getTongDaBan();
            totalStock += sp.getTonKhoHienTai();
            sheet.addRow(
                    Cell.number(index++),
                    Cell.text(sp.getMaSP()),
                    Cell.text(sp.getTenSP()),
                    Cell.text(sp.getThuongHieu()),
                    Cell.number(sp.getTongDaBan()),
                    Cell.money(BigDecimal.ZERO),
                    Cell.number(sp.getTonKhoHienTai())
            );
        }
        sheet.addRow(
                Cell.totalText(""),
                Cell.totalText("TỔNG CỘNG"),
                Cell.totalText((index - 1) + " sản phẩm"),
                Cell.totalText(""),
                Cell.totalNumber(totalSold),
                Cell.totalMoney(totalRevenue),
                Cell.totalNumber(totalStock)
        );
        return sheet;
    }

    private static <T> List<T> safe(List<T> values) {
        return values == null ? Collections.emptyList() : values;
    }

    private static String contentTypes(int sheetCount) {
        StringBuilder xml = new StringBuilder(
                "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
                + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
                + "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
                + "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
                + "<Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/>");
        for (int i = 1; i <= sheetCount; i++) {
            xml.append("<Override PartName=\"/xl/worksheets/sheet").append(i)
                    .append(".xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>");
        }
        return xml.append("</Types>").toString();
    }

    private static String rootRelationships() {
        return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                + "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>"
                + "</Relationships>";
    }

    private static String workbook(List<Sheet> sheets) {
        StringBuilder xml = new StringBuilder(
                "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" "
                + "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
                + "<bookViews><workbookView/></bookViews><sheets>");
        for (int i = 0; i < sheets.size(); i++) {
            xml.append("<sheet name=\"").append(xmlEscape(sheets.get(i).name))
                    .append("\" sheetId=\"").append(i + 1).append("\" r:id=\"rId")
                    .append(i + 1).append("\"/>");
        }
        return xml.append("</sheets></workbook>").toString();
    }

    private static String workbookRelationships(int sheetCount) {
        StringBuilder xml = new StringBuilder(
                "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">");
        for (int i = 1; i <= sheetCount; i++) {
            xml.append("<Relationship Id=\"rId").append(i)
                    .append("\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet")
                    .append(i).append(".xml\"/>");
        }
        xml.append("<Relationship Id=\"rId").append(sheetCount + 1)
                .append("\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/>");
        return xml.append("</Relationships>").toString();
    }

    private static String styles() {
        return "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
                + "<numFmts count=\"2\"><numFmt numFmtId=\"164\" formatCode=\"#,##0 &quot;VND&quot;\"/>"
                + "<numFmt numFmtId=\"165\" formatCode=\"0.00%\"/></numFmts>"
                + "<fonts count=\"4\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font>"
                + "<font><b/><color rgb=\"FFFFFFFF\"/><sz val=\"15\"/><name val=\"Calibri\"/></font>"
                + "<font><b/><color rgb=\"FFFFFFFF\"/><sz val=\"11\"/><name val=\"Calibri\"/></font>"
                + "<font><b/><color rgb=\"FF991B1B\"/><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts>"
                + "<fills count=\"5\"><fill><patternFill patternType=\"none\"/></fill>"
                + "<fill><patternFill patternType=\"gray125\"/></fill>"
                + "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"FF991B1B\"/><bgColor indexed=\"64\"/></patternFill></fill>"
                + "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"FFDC2626\"/><bgColor indexed=\"64\"/></patternFill></fill>"
                + "<fill><patternFill patternType=\"solid\"><fgColor rgb=\"FFFEF2F2\"/><bgColor indexed=\"64\"/></patternFill></fill></fills>"
                + "<borders count=\"2\"><border><left/><right/><top/><bottom/><diagonal/></border>"
                + "<border><left style=\"thin\"><color rgb=\"FFE2E8F0\"/></left><right style=\"thin\"><color rgb=\"FFE2E8F0\"/></right>"
                + "<top style=\"thin\"><color rgb=\"FFE2E8F0\"/></top><bottom style=\"thin\"><color rgb=\"FFE2E8F0\"/></bottom><diagonal/></border></borders>"
                + "<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>"
                + "<cellXfs count=\"9\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\"/>"
                + "<xf numFmtId=\"0\" fontId=\"1\" fillId=\"2\" borderId=\"1\" xfId=\"0\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\" applyAlignment=\"1\"><alignment horizontal=\"left\" vertical=\"center\"/></xf>"
                + "<xf numFmtId=\"0\" fontId=\"2\" fillId=\"3\" borderId=\"1\" xfId=\"0\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\" applyAlignment=\"1\"><alignment horizontal=\"center\" vertical=\"center\"/></xf>"
                + "<xf numFmtId=\"164\" fontId=\"0\" fillId=\"0\" borderId=\"1\" xfId=\"0\" applyNumberFormat=\"1\" applyBorder=\"1\"/>"
                + "<xf numFmtId=\"165\" fontId=\"0\" fillId=\"0\" borderId=\"1\" xfId=\"0\" applyNumberFormat=\"1\" applyBorder=\"1\"/>"
                + "<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"1\" xfId=\"0\" applyBorder=\"1\"/>"
                + "<xf numFmtId=\"0\" fontId=\"3\" fillId=\"4\" borderId=\"1\" xfId=\"0\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\"/>"
                + "<xf numFmtId=\"164\" fontId=\"3\" fillId=\"4\" borderId=\"1\" xfId=\"0\" applyNumberFormat=\"1\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\"/>"
                + "<xf numFmtId=\"165\" fontId=\"3\" fillId=\"4\" borderId=\"1\" xfId=\"0\" applyNumberFormat=\"1\" applyFont=\"1\" applyFill=\"1\" applyBorder=\"1\"/></cellXfs>"
                + "<cellStyles count=\"1\"><cellStyle name=\"Normal\" xfId=\"0\" builtinId=\"0\"/></cellStyles>"
                + "</styleSheet>";
    }

    private static String worksheet(Sheet sheet) {
        StringBuilder xml = new StringBuilder(
                "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
                + "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
                + "<sheetViews><sheetView workbookViewId=\"0\"><pane ySplit=\"2\" topLeftCell=\"A3\" "
                + "activePane=\"bottomLeft\" state=\"frozen\"/></sheetView></sheetViews>"
                + "<sheetFormatPr defaultRowHeight=\"18\"/><cols>");
        for (int i = 0; i < sheet.columnWidths.length; i++) {
            xml.append("<col min=\"").append(i + 1).append("\" max=\"").append(i + 1)
                    .append("\" width=\"").append(sheet.columnWidths[i]).append("\" customWidth=\"1\"/>");
        }
        xml.append("</cols><sheetData>");

        int rowNumber = 1;
        xml.append("<row r=\"").append(rowNumber).append("\" ht=\"28\" customHeight=\"1\">");
        for (int i = 0; i < sheet.columnCount; i++) {
            String value = i == 0 ? sheet.title + " - Báo cáo thống kê" : "";
            xml.append(Cell.text(value).toXml(cellReference(i + 1, rowNumber), 1));
        }
        xml.append("</row>");

        rowNumber++;
        xml.append("<row r=\"").append(rowNumber).append("\">");
        for (int i = 0; i < sheet.headers.size(); i++) {
            xml.append(Cell.text(sheet.headers.get(i)).toXml(cellReference(i + 1, rowNumber), 2));
        }
        xml.append("</row>");

        for (List<Cell> row : sheet.rows) {
            rowNumber++;
            xml.append("<row r=\"").append(rowNumber).append("\">");
            for (int i = 0; i < row.size(); i++) {
                Cell cell = row.get(i);
                xml.append(cell.toXml(cellReference(i + 1, rowNumber), cell.style));
            }
            xml.append("</row>");
        }
        xml.append("</sheetData>");
        if (sheet.columnCount > 1) {
            xml.append("<mergeCells count=\"1\"><mergeCell ref=\"A1:")
                    .append(columnName(sheet.columnCount)).append("1\"/></mergeCells>");
        }
        if (rowNumber >= 2 && !sheet.headers.isEmpty()) {
            xml.append("<autoFilter ref=\"A2:")
                    .append(columnName(sheet.headers.size())).append(rowNumber).append("\"/>");
        }
        return xml.append("<pageMargins left=\"0.25\" right=\"0.25\" top=\"0.5\" bottom=\"0.5\" header=\"0.2\" footer=\"0.2\"/></worksheet>")
                .toString();
    }

    private static String cellReference(int column, int row) {
        return columnName(column) + row;
    }

    private static String columnName(int column) {
        StringBuilder name = new StringBuilder();
        while (column > 0) {
            int remainder = (column - 1) % 26;
            name.insert(0, (char) ('A' + remainder));
            column = (column - 1) / 26;
        }
        return name.toString();
    }

    private static String xmlEscape(String value) {
        if (value == null) return "";
        StringBuilder escaped = new StringBuilder();
        for (int i = 0; i < value.length(); i++) {
            char ch = value.charAt(i);
            if (ch == '\t' || ch == '\n' || ch == '\r' || ch >= 0x20) {
                switch (ch) {
                    case '&': escaped.append("&amp;"); break;
                    case '<': escaped.append("&lt;"); break;
                    case '>': escaped.append("&gt;"); break;
                    case '"': escaped.append("&quot;"); break;
                    case '\'': escaped.append("&apos;"); break;
                    default: escaped.append(ch);
                }
            }
        }
        return escaped.toString();
    }

    private static void addEntry(ZipOutputStream zip, String name, String contents) throws IOException {
        zip.putNextEntry(new ZipEntry(name));
        zip.write(contents.getBytes(StandardCharsets.UTF_8));
        zip.closeEntry();
    }

    private static final class Sheet {
        private final String name;
        private final String title;
        private final int columnCount;
        private final int[] columnWidths;
        private final List<String> headers = new ArrayList<>();
        private final List<List<Cell>> rows = new ArrayList<>();

        private Sheet(String name, String title, int columnCount, int... columnWidths) {
            this.name = name;
            this.title = title;
            this.columnCount = columnCount;
            this.columnWidths = columnWidths;
        }

        private void addHeaders(String... values) {
            headers.addAll(Arrays.asList(values));
        }

        private void addRow(Cell... values) {
            rows.add(Arrays.asList(values));
        }
    }

    private static final class Cell {
        private final String value;
        private final boolean numeric;
        private final int style;

        private Cell(String value, boolean numeric, int style) {
            this.value = value;
            this.numeric = numeric;
            this.style = style;
        }

        private static Cell text(String value) {
            return new Cell(value, false, 5);
        }

        private static Cell number(long value) {
            return new Cell(Long.toString(value), true, 5);
        }

        private static Cell money(BigDecimal value) {
            return new Cell(value == null ? "0" : value.toPlainString(), true, 3);
        }

        private static Cell percent(double value) {
            String fraction = BigDecimal.valueOf(value)
                    .divide(BigDecimal.valueOf(100), 8, RoundingMode.HALF_UP)
                    .stripTrailingZeros()
                    .toPlainString();
            return new Cell(fraction, true, 4);
        }

        private static Cell totalText(String value) {
            return new Cell(value, false, 6);
        }

        private static Cell totalNumber(long value) {
            return new Cell(Long.toString(value), true, 6);
        }

        private static Cell totalMoney(BigDecimal value) {
            return new Cell(value == null ? "0" : value.toPlainString(), true, 7);
        }

        private static Cell totalPercent(double value) {
            String fraction = BigDecimal.valueOf(value)
                    .divide(BigDecimal.valueOf(100), 8, RoundingMode.HALF_UP)
                    .stripTrailingZeros()
                    .toPlainString();
            return new Cell(fraction, true, 8);
        }

        private String toXml(String reference, int cellStyle) {
            String styleAttribute = cellStyle == 0 ? "" : " s=\"" + cellStyle + "\"";
            if (numeric) {
                return "<c r=\"" + reference + "\"" + styleAttribute + "><v>"
                        + xmlEscape(value == null ? "0" : value) + "</v></c>";
            }
            return "<c r=\"" + reference + "\" t=\"inlineStr\"" + styleAttribute
                    + "><is><t xml:space=\"preserve\">" + xmlEscape(value)
                    + "</t></is></c>";
        }
    }
}
