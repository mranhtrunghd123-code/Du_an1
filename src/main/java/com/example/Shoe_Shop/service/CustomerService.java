package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Customer;
import com.example.Shoe_Shop.entity.CustomerAddress;
import com.example.Shoe_Shop.repository.CustomerRepository;

import java.time.LocalDateTime;
import java.util.List;

public class CustomerService {

    private final CustomerRepository customerRepository = new CustomerRepository();

    // Lấy toàn bộ danh sách khách hàng
    public List<Customer> getAllCustomers() {
        return customerRepository.findAll();
    }

    // Lấy danh sách khách hàng có phân trang
    public List<Customer> getCustomersPaginated(int page, int pageSize) {
        return customerRepository.findPaginated(page, pageSize);
    }

    // Tìm kiếm khách hàng có phân trang
    public List<Customer> searchCustomersPaginated(String keyword, int page, int pageSize) {
        return customerRepository.searchPaginated(keyword, page, pageSize);
    }

    // Đếm tổng số khách hàng
    public long countTotalCustomers() {
        return customerRepository.countAll();
    }

    // Đếm số khách hàng theo từ khóa
    public long countSearchCustomers(String keyword) {
        return customerRepository.countSearch(keyword);
    }

    // Tìm kiếm khách hàng theo từ khóa
    public List<Customer> searchCustomers(String keyword) {
        return customerRepository.search(keyword);
    }

    // Lấy chi tiết khách hàng theo ID
    public Customer getCustomerById(Integer id) {
        return customerRepository.findById(id);
    }

    // Tự sinh mã khách hàng tiếp theo (ví dụ KH005)
    public String generateNextCustomerCode() {
        List<Customer> list = customerRepository.findAll();
        int max = 0;
        for (Customer c : list) {
            String ma = c.getMaKhachHang();
            if (ma != null && ma.toUpperCase().startsWith("KH")) {
                try {
                    int num = Integer.parseInt(ma.substring(2));
                    if (num > max) max = num;
                } catch (NumberFormatException ignored) {}
            }
        }
        return String.format("KH%03d", max + 1);
    }

    // Thêm mới khách hàng
    public String createCustomer(Customer customer, String diaChiChiTiet, String phuongXa, String tinhThanhPho) {
        if (customer.getHoTen() == null || customer.getHoTen().trim().isEmpty()) {
            return "Họ tên khách hàng không được để trống!";
        }

        if (customer.getMaKhachHang() == null || customer.getMaKhachHang().trim().isEmpty()) {
            customer.setMaKhachHang(generateNextCustomerCode());
        } else {
            customer.setMaKhachHang(customer.getMaKhachHang().trim().toUpperCase());
            if (customerRepository.existsByMa(customer.getMaKhachHang(), null)) {
                return "Mã khách hàng '" + customer.getMaKhachHang() + "' đã tồn tại!";
            }
        }

        if (customer.getNgayTao() == null) {
            customer.setNgayTao(LocalDateTime.now());
        }
        if (customer.getTrangThai() == null) {
            customer.setTrangThai(true);
        }

        boolean saved = customerRepository.save(customer);
        if (!saved) {
            return "Lỗi khi lưu khách hàng vào cơ sở dữ liệu!";
        }

        // Nếu có nhập địa chỉ ban đầu thì lưu địa chỉ mặc định
        if (diaChiChiTiet != null && !diaChiChiTiet.trim().isEmpty()) {
            CustomerAddress address = new CustomerAddress();
            address.setKhachHang(customer);
            address.setDiaChiChiTiet(diaChiChiTiet.trim());
            address.setPhuongXa(phuongXa != null ? phuongXa.trim() : "");
            address.setTinhThanhPho(tinhThanhPho != null ? tinhThanhPho.trim() : "");
            address.setMacDinh(true);
            customerRepository.addAddress(address);
        }

        return null; // Không có lỗi
    }

    // Cập nhật thông tin khách hàng
    public String updateCustomer(Customer customer) {
        if (customer.getKhachHangID() == null) {
            return "ID khách hàng không hợp lệ!";
        }
        if (customer.getHoTen() == null || customer.getHoTen().trim().isEmpty()) {
            return "Họ tên khách hàng không được để trống!";
        }

        Customer existing = customerRepository.findById(customer.getKhachHangID());
        if (existing == null) {
            return "Khách hàng không tồn tại!";
        }

        if (customer.getMaKhachHang() != null && !customer.getMaKhachHang().trim().isEmpty()) {
            customer.setMaKhachHang(customer.getMaKhachHang().trim().toUpperCase());
            if (customerRepository.existsByMa(customer.getMaKhachHang(), customer.getKhachHangID())) {
                return "Mã khách hàng '" + customer.getMaKhachHang() + "' đã được sử dụng!";
            }
            existing.setMaKhachHang(customer.getMaKhachHang());
        }

        existing.setHoTen(customer.getHoTen().trim());
        existing.setSoDienThoai(customer.getSoDienThoai() != null ? customer.getSoDienThoai().trim() : null);
        existing.setEmail(customer.getEmail() != null ? customer.getEmail().trim() : null);
        if (customer.getTrangThai() != null) {
            existing.setTrangThai(customer.getTrangThai());
        }

        boolean updated = customerRepository.update(existing);
        return updated ? null : "Lỗi khi cập nhật khách hàng!";
    }

    // Đổi trạng thái khách hàng (Kích hoạt / Khóa)
    public boolean toggleStatus(Integer id) {
        return customerRepository.toggleStatus(id);
    }

    // Thêm địa chỉ cho khách hàng
    public String addAddress(Integer customerId, String diaChiChiTiet, String phuongXa, String tinhThanhPho, boolean macDinh) {
        if (customerId == null) return "Khách hàng không hợp lệ!";
        if (diaChiChiTiet == null || diaChiChiTiet.trim().isEmpty()) {
            return "Địa chỉ chi tiết không được để trống!";
        }
        Customer customer = customerRepository.findById(customerId);
        if (customer == null) return "Không tìm thấy khách hàng!";

        CustomerAddress address = new CustomerAddress();
        address.setKhachHang(customer);
        address.setDiaChiChiTiet(diaChiChiTiet.trim());
        address.setPhuongXa(phuongXa != null ? phuongXa.trim() : "");
        address.setTinhThanhPho(tinhThanhPho != null ? tinhThanhPho.trim() : "");
        // Nếu là địa chỉ đầu tiên thì tự động là mặc định
        if (customer.getDanhSachDiaChi() == null || customer.getDanhSachDiaChi().isEmpty()) {
            address.setMacDinh(true);
        } else {
            address.setMacDinh(macDinh);
        }

        boolean ok = customerRepository.addAddress(address);
        return ok ? null : "Lỗi khi thêm địa chỉ!";
    }

    // Xóa địa chỉ
    public boolean deleteAddress(Integer addressId) {
        return customerRepository.deleteAddress(addressId);
    }

    // Đặt địa chỉ làm mặc định
    public boolean setDefaultAddress(Integer customerId, Integer addressId) {
        return customerRepository.setDefaultAddress(customerId, addressId);
    }
}
