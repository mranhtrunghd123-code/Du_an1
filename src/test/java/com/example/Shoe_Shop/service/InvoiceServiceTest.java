package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.repository.*;
import org.junit.jupiter.api.*;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class InvoiceServiceTest {

    private static InvoiceService invoiceService;
    private static ProductDetailRepository productDetailRepo;
    private static EmployeeRepository employeeRepo;
    private static CustomerRepository customerRepo;
    private static VoucherService voucherService;
    private static PaymentMethodService paymentMethodService;

    private static Invoice testInvoice;
    private static Employee testEmployee;
    private static Customer testCustomer;
    private static ProductDetail testProductDetail;
    private static DiscountVoucher testVoucher;
    private static PaymentMethod testPaymentMethod;

    @BeforeAll
    public static void setUp() {
        invoiceService = new InvoiceService();
        productDetailRepo = new ProductDetailRepository();
        employeeRepo = new EmployeeRepository();
        customerRepo = new CustomerRepository();
        voucherService = new VoucherService();
        paymentMethodService = new PaymentMethodService();

        // Lấy nhân viên mẫu
        List<Employee> employees = employeeRepo.findAllActive();
        assertFalse(employees.isEmpty(), "Cần có ít nhất 1 nhân viên trong database.");
        testEmployee = employees.get(0);

        // Lấy khách hàng mẫu
        List<Customer> customers = customerRepo.findAllActive(null);
        assertFalse(customers.isEmpty(), "Cần có ít nhất 1 khách hàng trong database.");
        testCustomer = customers.get(0);

        // Lấy sản phẩm có sẵn
        List<ProductDetail> products = productDetailRepo.searchAvailableProducts(null);
        assertFalse(products.isEmpty(), "Cần có ít nhất 1 sản phẩm chi tiết trong database.");
        testProductDetail = products.get(0);
        // Đảm bảo tồn kho luôn đủ lớn để test không bị phụ thuộc vào dữ liệu bán hàng
        if (testProductDetail.getSoLuongTon() < 10) {
            productDetailRepo.updateStock(testProductDetail.getSpctID(), 50);
            testProductDetail.setSoLuongTon(50);
        }

        // Lấy phương thức thanh toán
        List<PaymentMethod> methods = paymentMethodService.getActivePaymentMethods();
        assertFalse(methods.isEmpty(), "Cần có ít nhất 1 phương thức thanh toán.");
        testPaymentMethod = methods.get(0);
    }

    @Test
    @Order(1)
    @DisplayName("1. Tạo hóa đơn chờ mới")
    public void testCreatePendingInvoice() {
        testInvoice = invoiceService.createPendingInvoice(
                testEmployee.getNhanVienID(),
                null,
                "Phan Trung - Nhóm trưởng"
        );

        assertNotNull(testInvoice);
        assertNotNull(testInvoice.getHoaDonID());
        assertTrue(testInvoice.getMaHoaDon().startsWith("HD"));
        assertEquals("Chờ thanh toán", testInvoice.getTrangThai());
        assertEquals(0, BigDecimal.ZERO.compareTo(testInvoice.getTienHang()));
        assertEquals(0, BigDecimal.ZERO.compareTo(testInvoice.getTongTien()));

        // Kiểm tra lịch sử
        List<InvoiceHistory> histories = invoiceService.getHistoriesByInvoiceId(testInvoice.getHoaDonID());
        assertFalse(histories.isEmpty());
        assertTrue(histories.get(0).getHanhDong().contains("Tạo hóa đơn"));
    }

    @Test
    @Order(2)
    @DisplayName("2. Chọn khách hàng cho hóa đơn")
    public void testSelectCustomer() {
        assertNotNull(testInvoice);

        invoiceService.updateCustomer(testInvoice.getHoaDonID(), testCustomer.getKhachHangID(), "Phan Trung");
        Invoice updated = invoiceService.getInvoiceById(testInvoice.getHoaDonID());

        assertNotNull(updated.getKhachHang());
        assertEquals(testCustomer.getKhachHangID(), updated.getKhachHang().getKhachHangID());
    }

    @Test
    @Order(3)
    @DisplayName("3. Thêm sản phẩm vào hóa đơn và kiểm tra tính tiền + trừ tồn kho")
    public void testAddProductToInvoice() {
        assertNotNull(testInvoice);

        int initialStock = testProductDetail.getSoLuongTon();
        assertTrue(initialStock >= 2, "Cần có ít nhất 2 sản phẩm tồn kho để chạy test.");

        invoiceService.addProductToInvoice(testInvoice.getHoaDonID(), testProductDetail.getSpctID(), 2, "Phan Trung");

        // Kiểm tra tồn kho đã bị trừ
        ProductDetail updatedProduct = productDetailRepo.findById(testProductDetail.getSpctID());
        assertEquals(initialStock - 2, updatedProduct.getSoLuongTon().intValue());

        // Kiểm tra chi tiết hóa đơn
        List<InvoiceDetail> details = invoiceService.getInvoiceDetails(testInvoice.getHoaDonID());
        assertFalse(details.isEmpty());
        assertEquals(2, details.get(0).getSoLuong().intValue());

        // Kiểm tra tiền hàng
        Invoice updatedInvoice = invoiceService.getInvoiceById(testInvoice.getHoaDonID());
        BigDecimal expectedTotal = testProductDetail.getGiaBan().multiply(BigDecimal.valueOf(2));
        assertEquals(0, expectedTotal.compareTo(updatedInvoice.getTienHang()));
        assertEquals(0, expectedTotal.compareTo(updatedInvoice.getTongTien()));
    }

    @Test
    @Order(4)
    @DisplayName("4. Cập nhật số lượng sản phẩm trong hóa đơn")
    public void testUpdateProductQuantity() {
        assertNotNull(testInvoice);

        // Giảm số lượng từ 2 về 1
        invoiceService.updateProductQuantity(testInvoice.getHoaDonID(), testProductDetail.getSpctID(), 1, "Phan Trung");

        List<InvoiceDetail> details = invoiceService.getInvoiceDetails(testInvoice.getHoaDonID());
        assertEquals(1, details.get(0).getSoLuong().intValue());

        Invoice updatedInvoice = invoiceService.getInvoiceById(testInvoice.getHoaDonID());
        assertEquals(0, testProductDetail.getGiaBan().compareTo(updatedInvoice.getTienHang()));
    }

    @Test
    @Order(5)
    @DisplayName("5. Áp dụng phiếu giảm giá")
    public void testApplyVoucher() {
        assertNotNull(testInvoice);

        List<DiscountVoucher> availableVouchers = voucherService.getVouchers(null, 1, 10);
        if (!availableVouchers.isEmpty()) {
            DiscountVoucher v = availableVouchers.get(0);
            try {
                invoiceService.applyVoucher(testInvoice.getHoaDonID(), v.getMaPhieu(), "Phan Trung");
                Invoice updated = invoiceService.getInvoiceById(testInvoice.getHoaDonID());
                assertNotNull(updated.getPhieuGiamGia());
                assertTrue(updated.getTienGiam().compareTo(BigDecimal.ZERO) >= 0);
            } catch (IllegalStateException ignored) {
                // Đơn hàng có thể chưa đạt mức tối thiểu của voucher mẫu
            }
        }
    }

    @Test
    @Order(6)
    @DisplayName("6. Xử lý thanh toán hóa đơn và phương thức thanh toán")
    public void testProcessPayment() {
        assertNotNull(testInvoice);

        Invoice current = invoiceService.getInvoiceById(testInvoice.getHoaDonID());
        Payment payment = invoiceService.processPayment(
                testInvoice.getHoaDonID(),
                testPaymentMethod.getPhuongThucID(),
                current.getTongTien(),
                "TEST_TXN_001",
                "Thanh toán test tự động",
                "Phan Trung"
        );

        assertNotNull(payment);
        assertEquals("Thành công", payment.getTrangThai());

        Invoice paidInvoice = invoiceService.getInvoiceById(testInvoice.getHoaDonID());
        assertEquals("Đã thanh toán", paidInvoice.getTrangThai());

        // Kiểm tra lịch sử hóa đơn
        List<InvoiceHistory> histories = invoiceService.getHistoriesByInvoiceId(testInvoice.getHoaDonID());
        boolean hasPaymentLog = histories.stream().anyMatch(h -> h.getHanhDong().contains("Thanh toán"));
        assertTrue(hasPaymentLog);
    }
}
