
package com.example.Shoe_Shop.service;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.repository.UserRepository;

import org.mindrot.jbcrypt.BCrypt;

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

        String hashedPassword = account.getMatKhau();

        if (hashedPassword == null ||
                !(hashedPassword.startsWith("$2a$") ||
                        hashedPassword.startsWith("$2b$") ||
                        hashedPassword.startsWith("$2y$"))) {
            return null;
        }

        try {
            if (!BCrypt.checkpw(password, hashedPassword)) {
                return null;
            }
        } catch (IllegalArgumentException e) {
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
