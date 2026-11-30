package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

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
