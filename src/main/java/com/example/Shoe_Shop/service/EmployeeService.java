package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.entity.Role;
import com.example.Shoe_Shop.repository.EmployeeRepository;

import java.time.LocalDate;
import java.util.List;

public class EmployeeService {

    private final EmployeeRepository employeeRepository = new EmployeeRepository();

    public List<Employee> getAllEmployees() {
        return employeeRepository.findAll();
    }

    public List<Employee> getEmployeesPaginated(int page, int pageSize) {
        return employeeRepository.findPaginated(page, pageSize);
    }

    public List<Employee> searchEmployeesPaginated(String keyword, int page, int pageSize) {
        return employeeRepository.searchPaginated(keyword, page, pageSize);
    }

    public long countTotalEmployees() {
        return employeeRepository.countAll();
    }

    public long countSearchEmployees(String keyword) {
        return employeeRepository.countSearch(keyword);
    }

    public List<Employee> searchEmployees(String keyword) {
        return employeeRepository.search(keyword);
    }

    public Employee getEmployeeById(Integer id) {
        return employeeRepository.findById(id);
    }

    public List<Role> getAllRoles() {
        return employeeRepository.findAllRoles();
    }

    // Tự sinh mã nhân viên tiếp theo (ví dụ NV004)
    public String generateNextEmployeeCode() {
        List<Employee> list = employeeRepository.findAll();
        int max = 0;
        for (Employee e : list) {
            String ma = e.getMaNhanVien();
            if (ma != null && ma.toUpperCase().startsWith("NV")) {
                try {
                    int num = Integer.parseInt(ma.substring(2));
                    if (num > max) max = num;
                } catch (NumberFormatException ignored) {}
            }
        }
        return String.format("NV%03d", max + 1);
    }

    // Thêm mới nhân viên và tạo tài khoản (phối hợp TV1)
    public String createEmployee(
            String maNV, String hoTen, String gioiTinh, String ngaySinhStr,
            String sdt, String diaChi,
            String username, String password, String email, Integer roleId
    ) {
        if (hoTen == null || hoTen.trim().isEmpty()) {
            return "Họ tên nhân viên không được để trống!";
        }

        if (maNV == null || maNV.trim().isEmpty()) {
            maNV = generateNextEmployeeCode();
        } else {
            maNV = maNV.trim().toUpperCase();
            if (employeeRepository.existsByMa(maNV, null)) {
                return "Mã nhân viên '" + maNV + "' đã tồn tại!";
            }
        }

        if (username == null || username.trim().isEmpty()) {
            username = maNV.toLowerCase();
        } else {
            username = username.trim().toLowerCase();
        }

        if (employeeRepository.existsByUsername(username, null)) {
            return "Tên đăng nhập '" + username + "' đã được sử dụng!";
        }

        if (password == null || password.trim().isEmpty()) {
            password = "123456"; // Mật khẩu mặc định
        }

        // Tìm vai trò
        Role role = null;
        if (roleId != null) {
            role = employeeRepository.findRoleById(roleId);
        }
        if (role == null) {
            role = employeeRepository.findRoleByCode("NV");
        }
        if (role == null) {
            return "Không tìm thấy vai trò phù hợp trong hệ thống!";
        }

        // Tạo đối tượng Account
        Account account = new Account();
        account.setTenDangNhap(username);
        account.setMatKhau(password);
        account.setEmail(email != null && !email.trim().isEmpty() ? email.trim() : null);
        account.setVaiTro(role);
        account.setTrangThai(true);

        // Tạo đối tượng Employee
        Employee employee = new Employee();
        employee.setMaNhanVien(maNV);
        employee.setHoTen(hoTen.trim());
        employee.setGioiTinh(gioiTinh != null ? gioiTinh.trim() : "Nam");
        employee.setSoDienThoai(sdt != null && !sdt.trim().isEmpty() ? sdt.trim() : null);
        employee.setDiaChi(diaChi != null && !diaChi.trim().isEmpty() ? diaChi.trim() : null);
        employee.setTrangThai(true);

        if (ngaySinhStr != null && !ngaySinhStr.trim().isEmpty()) {
            try {
                employee.setNgaySinh(LocalDate.parse(ngaySinhStr.trim()));
            } catch (Exception ignored) {}
        }

        boolean ok = employeeRepository.saveWithAccount(employee, account);
        return ok ? null : "Lỗi khi lưu nhân viên và tài khoản vào hệ thống!";
    }

    // Cập nhật thông tin nhân viên
    public String updateEmployee(
            Integer nhanVienID, String maNV, String hoTen, String gioiTinh,
            String ngaySinhStr, String sdt, String diaChi,
            String email, Integer roleId, Boolean trangThai
    ) {
        if (nhanVienID == null) return "ID nhân viên không hợp lệ!";
        if (hoTen == null || hoTen.trim().isEmpty()) return "Họ tên không được để trống!";

        Employee existing = employeeRepository.findById(nhanVienID);
        if (existing == null) return "Nhân viên không tồn tại!";

        if (maNV != null && !maNV.trim().isEmpty()) {
            maNV = maNV.trim().toUpperCase();
            if (employeeRepository.existsByMa(maNV, nhanVienID)) {
                return "Mã nhân viên '" + maNV + "' đã được sử dụng!";
            }
            existing.setMaNhanVien(maNV);
        }

        existing.setHoTen(hoTen.trim());
        existing.setGioiTinh(gioiTinh != null ? gioiTinh.trim() : existing.getGioiTinh());
        existing.setSoDienThoai(sdt != null && !sdt.trim().isEmpty() ? sdt.trim() : null);
        existing.setDiaChi(diaChi != null && !diaChi.trim().isEmpty() ? diaChi.trim() : null);

        if (trangThai != null) {
            existing.setTrangThai(trangThai);
        }

        if (ngaySinhStr != null && !ngaySinhStr.trim().isEmpty()) {
            try {
                existing.setNgaySinh(LocalDate.parse(ngaySinhStr.trim()));
            } catch (Exception ignored) {}
        }

        Account account = existing.getTaiKhoan();
        if (account != null) {
            if (email != null) {
                account.setEmail(email.trim().isEmpty() ? null : email.trim());
            }
            if (roleId != null) {
                Role role = employeeRepository.findRoleById(roleId);
                if (role != null) {
                    account.setVaiTro(role);
                }
            }
            if (trangThai != null) {
                account.setTrangThai(trangThai);
            }
        }

        boolean ok = employeeRepository.updateWithAccount(existing, account);
        return ok ? null : "Lỗi khi cập nhật nhân viên!";
    }

    // Bật/tắt trạng thái hoạt động (đồng bộ khóa/mở tài khoản)
    public boolean toggleStatus(Integer nhanVienID) {
        return employeeRepository.toggleStatus(nhanVienID);
    }

    // Đặt lại mật khẩu
    public boolean resetPassword(Integer nhanVienID, String newPassword) {
        if (newPassword == null || newPassword.trim().isEmpty()) {
            newPassword = "123456";
        }
        return employeeRepository.resetPassword(nhanVienID, newPassword.trim());
    }
}
