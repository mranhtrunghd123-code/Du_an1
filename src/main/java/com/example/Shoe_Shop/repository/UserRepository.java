package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class UserRepository {

    // Tìm tài khoản theo email
    public Account findByEmail(String email) {
        if (email == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT a FROM Account a " +
                            "LEFT JOIN FETCH a.vaiTro " +
                            "WHERE LOWER(a.email) = :email",
                    Account.class
            )
                    .setParameter("email", email.trim().toLowerCase())
                    .uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Tìm tài khoản kèm nhân viên và vai trò
    public Account findByEmailWithEmployee(String email) {
        if (email == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT a FROM Account a " +
                            "LEFT JOIN FETCH a.vaiTro " +
                            "LEFT JOIN FETCH a.nhanVien " +
                            "WHERE LOWER(a.email) = :email",
                    Account.class
            )
                    .setParameter("email", email.trim().toLowerCase())
                    .uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Lấy danh sách email của các tài khoản đang hoạt động có vai trò Quản lý / Admin
    public List<String> findActiveAdminEmails() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<String> rawEmails = session.createQuery(
                    "SELECT a.email FROM Account a " +
                            "JOIN a.vaiTro r " +
                            "WHERE a.trangThai = true " +
                            "AND UPPER(r.maVaiTro) IN ('QL', 'ADMIN') " +
                            "AND a.email IS NOT NULL",
                    String.class
            ).getResultList();

            Map<String, String> uniqueEmails = new LinkedHashMap<>();
            for (String email : rawEmails) {
                if (email != null) {
                    String trimmed = email.trim();
                    if (!trimmed.isEmpty()) {
                        uniqueEmails.putIfAbsent(trimmed.toLowerCase(), trimmed);
                    }
                }
            }
            return new ArrayList<>(uniqueEmails.values());
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Cập nhật mật khẩu mới cho tài khoản
    public boolean updatePassword(Integer accountId, String newPassword) {
        if (accountId == null || newPassword == null) return false;
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            Account acc = session.get(Account.class, accountId);
            if (acc != null) {
                acc.setMatKhau(newPassword);
                session.update(acc);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }
}
