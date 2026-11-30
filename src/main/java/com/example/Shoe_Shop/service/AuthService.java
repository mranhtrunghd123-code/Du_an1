package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.repository.UserRepository;
import org.mindrot.jbcrypt.BCrypt;

import java.util.Random;

public class AuthService {

    private final UserRepository userRepository = new UserRepository();
    private final EmailService emailService = new EmailService();

    public static class LoginResult {
        private final boolean success;
        private final String errorMessage;
        private final Account account;

        public LoginResult(boolean success, String errorMessage, Account account) {
            this.success = success;
            this.errorMessage = errorMessage;
            this.account = account;
        }

        public boolean isSuccess() {
            return success;
        }

        public String getErrorMessage() {
            return errorMessage;
        }

        public Account getAccount() {
            return account;
        }
    }

    public static class ForgotPasswordResult {
        private final boolean success;
        private final String message;
        private final String newPassword;
        private final boolean emailSent;

        public ForgotPasswordResult(boolean success, String message, String newPassword, boolean emailSent) {
            this.success = success;
            this.message = message;
            this.newPassword = newPassword;
            this.emailSent = emailSent;
        }

        public boolean isSuccess() {
            return success;
        }

        public String getMessage() {
            return message;
        }

        public String getNewPassword() {
            return newPassword;
        }

        public boolean isEmailSent() {
            return emailSent;
        }
    }

    /**
     * Đăng nhập với email, mật khẩu và vai trò được chọn (QL hoặc NV)
     */
    public LoginResult authenticate(String email, String password, String selectedRole) {
        if (email == null || email.trim().isEmpty() || password == null || password.isEmpty()) {
            return new LoginResult(false, "Vui lòng nhập đầy đủ email và mật khẩu.", null);
        }

        Account account = userRepository.findByEmail(email.trim());
        if (account == null) {
            return new LoginResult(false, "Email hoặc mật khẩu không chính xác.", null);
        }

        if (!Boolean.TRUE.equals(account.getTrangThai())) {
            return new LoginResult(false, "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản lý.", null);
        }

        String savedPassword = account.getMatKhau();
        if (savedPassword == null || !checkPassword(password, savedPassword)) {
            return new LoginResult(false, "Email hoặc mật khẩu không chính xác.", null);
        }

        if (account.getVaiTro() == null) {
            return new LoginResult(false, "Tài khoản chưa được phân quyền trong hệ thống.", null);
        }

        String actualRole = account.getVaiTro().getMaVaiTro();

        // ===== PHÂN QUYỀN NGHIÊM NGẶT =====
        // QL chỉ được đăng nhập với role QL, NV chỉ được đăng nhập với role NV
        if (selectedRole != null && !selectedRole.trim().isEmpty()) {
            String roleUpper = selectedRole.trim().toUpperCase();
            if ("QL".equals(roleUpper) || "ADMIN".equals(roleUpper)) {
                // Chọn Quản lý → tài khoản PHẢI là QL
                if (!"QL".equalsIgnoreCase(actualRole) && !"ADMIN".equalsIgnoreCase(actualRole)) {
                    return new LoginResult(false,
                        "❌ Tài khoản này là tài khoản Nhân viên. Vui lòng chọn vai trò 'Nhân viên' để đăng nhập.", null);
                }
            } else if ("NV".equals(roleUpper) || "STAFF".equals(roleUpper)) {
                // Chọn Nhân viên → tài khoản PHẢI là NV (QL KHÔNG được đăng nhập vai trò NV)
                if (!"NV".equalsIgnoreCase(actualRole) && !"STAFF".equalsIgnoreCase(actualRole)) {
                    return new LoginResult(false,
                        "❌ Tài khoản này là tài khoản Quản lý. Vui lòng chọn vai trò 'Quản lý (Admin)' để đăng nhập.", null);
                }
            }
        }

        return new LoginResult(true, null, account);
    }

    /**
     * Giữ lại hàm login cũ để tương thích
     */
    public Account login(String email, String password) {
        LoginResult res = authenticate(email, password, null);
        return res.isSuccess() ? res.getAccount() : null;
    }

    /**
     * Kiểm tra mật khẩu — hỗ trợ cả BCrypt lẫn plain text
     * (plain text dùng cho admin, BCrypt dùng cho nhân viên được hash sẵn)
     */
    private boolean checkPassword(String inputPassword, String savedPassword) {
        if (savedPassword == null || inputPassword == null) return false;
        // Nếu mật khẩu trong DB bắt đầu bằng "$2a$" hoặc "$2b$" → là BCrypt
        if (savedPassword.startsWith("$2a$") || savedPassword.startsWith("$2b$") || savedPassword.startsWith("$2y$")) {
            try {
                return BCrypt.checkpw(inputPassword, savedPassword);
            } catch (Exception e) {
                return false;
            }
        }
        // Không phải BCrypt → so sánh plain text thông thường
        return inputPassword.equals(savedPassword);
    }

    /**
     * Xử lý Quên mật khẩu: kiểm tra Gmail + Số điện thoại, sinh mật khẩu mới và gửi email
     */
    public ForgotPasswordResult resetPassword(String email, String phone) {
        if (email == null || email.trim().isEmpty() || phone == null || phone.trim().isEmpty()) {
            return new ForgotPasswordResult(false, "Vui lòng nhập đầy đủ Gmail và số điện thoại.", null, false);
        }

        Account account = userRepository.findByEmailWithEmployee(email.trim());
        if (account == null) {
            return new ForgotPasswordResult(false, "Không tìm thấy tài khoản liên kết với Gmail này.", null, false);
        }

        if (!Boolean.TRUE.equals(account.getTrangThai())) {
            return new ForgotPasswordResult(false, "Tài khoản này đang bị khóa, vui lòng liên hệ quản lý.", null, false);
        }

        Employee employee = account.getNhanVien();
        if (employee == null) {
            return new ForgotPasswordResult(false, "Tài khoản không liên kết với thông tin nhân viên nào.", null, false);
        }

        // So khớp số điện thoại
        String inputPhone = phone.replaceAll("[^0-9]", "");
        String empPhone = employee.getSoDienThoai() != null ? employee.getSoDienThoai().replaceAll("[^0-9]", "") : "";

        if (inputPhone.isEmpty() || !inputPhone.equals(empPhone)) {
            return new ForgotPasswordResult(false, "Số điện thoại không trùng khớp với số điện thoại đã đăng ký của nhân viên!", null, false);
        }

        // Tạo mật khẩu mới ngẫu nhiên: Shoe@ + 6 chữ số ngẫu nhiên
        int randomCode = 100000 + new Random().nextInt(900000);
        String newPassword = "Shoe@" + randomCode;

        // Lưu mật khẩu mới vào cơ sở dữ liệu
        boolean updated = userRepository.updatePassword(account.getTaiKhoanID(), newPassword);
        if (!updated) {
            return new ForgotPasswordResult(false, "Có lỗi xảy ra khi cập nhật mật khẩu mới vào hệ thống.", null, false);
        }

        // Gửi email chứa mật khẩu mới
        boolean emailSent = emailService.sendNewPasswordEmail(account.getEmail(), employee.getHoTen(), newPassword);

        String successMsg;
        if (emailSent) {
            successMsg = "Mật khẩu mới đã được gửi thành công đến Gmail: " + account.getEmail() + ". Vui lòng kiểm tra hộp thư đến (và thư mục Spam).";
        } else {
            // Trường hợp mạng offline hoặc chưa cấu hình App Password SMTP, vẫn thông báo mật khẩu cho người dùng
            successMsg = "Mật khẩu mới của bạn đã được khởi tạo: " + newPassword + ". (Hệ thống đã lưu vào CSDL, hãy dùng mật khẩu này để đăng nhập ngay).";
        }

        return new ForgotPasswordResult(true, successMsg, newPassword, emailSent);
    }
}
