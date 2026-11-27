
package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.repository.UserRepository;

public class AuthService {

    private final UserRepository userRepository =
            new UserRepository();

    public Account login(String email, String password) {

        if (email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            return null;
        }

        Account account =
                userRepository.findByEmail(email.trim());

        if (account == null) {
            return null;
        }

        // Kiểm tra tài khoản đang hoạt động
        if (!Boolean.TRUE.equals(account.getTrangThai())) {
            return null;
        }

        // Kiểm tra mật khẩu dạng văn bản thông thường
        String savedPassword = account.getMatKhau();

        if (savedPassword == null
                || !password.equals(savedPassword)) {
            return null;
        }

        // Kiểm tra vai trò
        if (account.getVaiTro() == null) {
            return null;
        }

        String roleCode = account.getVaiTro().getMaVaiTro();

        if (!"QL".equalsIgnoreCase(roleCode)
                && !"NV".equalsIgnoreCase(roleCode)) {
            return null;
        }

        return account;
    }
}
