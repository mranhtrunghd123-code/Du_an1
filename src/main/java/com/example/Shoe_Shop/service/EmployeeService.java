package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.entity.Role;
import com.example.Shoe_Shop.repository.EmployeeRepository;
import org.mindrot.jbcrypt.BCrypt;

import java.security.SecureRandom;
import java.time.LocalDate;
import java.util.List;

public class EmployeeService {

    private static final SecureRandom PASSWORD_RANDOM = new SecureRandom();
    private static final String PASSWORD_CHARACTERS =
            "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#$%";
    private final EmployeeRepository employeeRepository = new EmployeeRepository();

    public static class CreateEmployeeResult {
        private final String error;
        private final String username;
        private final String password;
        private final String email;
        private final String employeeName;

        public CreateEmployeeResult(String error, String username, String password,
                                    String email, String employeeName) {
            this.error = error;
            this.username = username;
            this.password = password;
            this.email = email;
            this.employeeName = employeeName;
        }

        public String getError() { return error; }
        public String getUsername() { return username; }
        public String getPassword() { return password; }
        public String getEmail() { return email; }
        public String getEmployeeName() { return employeeName; }
    }

    public List<Employee> getAllEmployees() {
        return employeeRepository.findAll();
    }

    public List<Employee> getEmployeesPaginated(int page, int pageSize) {
        return employeeRepository.findPaginated(page, pageSize);
    }

    public List<Employee> searchEmployeesPaginated(String keyword, int page, int pageSize) {
        return employeeRepository.searchPaginated(keyword, page, pageSize);
    }

    public List<Employee> searchEmployeesPaginated(String keyword, Integer roleId, String gender, Boolean status,
                                                   int page, int pageSize) {
        return employeeRepository.searchPaginatedWithFilters(keyword, roleId, gender, status, page, pageSize);
    }

    public long countTotalEmployees() {
        return employeeRepository.countAll();
    }

    public long countSearchEmployees(String keyword) {
        return employeeRepository.countSearch(keyword);
    }

    public long countSearchEmployees(String keyword, Integer roleId, String gender, Boolean status) {
        return employeeRepository.countSearchWithFilters(keyword, roleId, gender, status);
    }

    public List<Employee> searchEmployees(String keyword) {
        return employeeRepository.search(keyword);
    }

    public List<Employee> searchEmployees(String keyword, Integer roleId, String gender, Boolean status) {
        return employeeRepository.searchWithFilters(keyword, roleId, gender, status);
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

    // Tạo nhân viên cùng tài khoản với mã và mật khẩu do hệ thống sinh.
    public String createEmployee(
            String maNV, String hoTen, String gioiTinh, String ngaySinhStr,
            String sdt, String diaChi,
            String username, String password, String email, Integer roleId
    ) {
        return createEmployeeWithCredentials(
                maNV, hoTen, gioiTinh, ngaySinhStr, sdt, diaChi,
                username, password, email, roleId
        ).getError();
    }

    public CreateEmployeeResult createEmployeeWithCredentials(
            String maNV, String hoTen, String gioiTinh, String ngaySinhStr,
            String sdt, String diaChi,
            String username, String password, String email, Integer roleId
    ) {
        if (hoTen == null || hoTen.trim().isEmpty()) {
            return new CreateEmployeeResult("Họ tên nhân viên không được để trống!", null, null, null, null);
        }

        maNV = generateNextEmployeeCode();
        if (employeeRepository.existsByMa(maNV, null)) {
            return new CreateEmployeeResult("Không thể tạo mã nhân viên tiếp theo. Vui lòng thử lại.", null, null, null, null);
        }

        if (username == null || username.trim().isEmpty()) {
            username = maNV.toLowerCase();
        } else {
            username = username.trim().toLowerCase();
        }

        if (employeeRepository.existsByUsername(username, null)) {
            return new CreateEmployeeResult("Tên đăng nhập '" + username + "' đã được sử dụng!", null, null, null, null);
        }

        password = generateInitialPassword();
        if (email == null || email.trim().isEmpty()) {
            return new CreateEmployeeResult("Email đăng nhập là bắt buộc!", null, null, null, null);
        }
        email = email.trim();
        if (employeeRepository.existsByEmail(email, null)) {
            return new CreateEmployeeResult("Email '" + email + "' đã được sử dụng cho tài khoản khác!", null, null, null, null);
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
            return new CreateEmployeeResult("Không tìm thấy vai trò phù hợp trong hệ thống!", null, null, null, null);
        }

        // Tạo đối tượng Account
        Account account = new Account();
        account.setTenDangNhap(username);
        account.setMatKhau(BCrypt.hashpw(password, BCrypt.gensalt()));
        account.setEmail(email);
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
        if (!ok) {
            return new CreateEmployeeResult("Lỗi khi lưu nhân viên và tài khoản vào hệ thống!", null, null, null, null);
        }
        return new CreateEmployeeResult(null, username, password, email, employee.getHoTen());
    }

    private String generateInitialPassword() {
        StringBuilder password = new StringBuilder(14);
        for (int i = 0; i < 14; i++) {
            password.append(PASSWORD_CHARACTERS.charAt(
                    PASSWORD_RANDOM.nextInt(PASSWORD_CHARACTERS.length())
            ));
        }
        return password.toString();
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
