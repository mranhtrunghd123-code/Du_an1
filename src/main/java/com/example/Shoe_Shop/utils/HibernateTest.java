
package com.example.Shoe_Shop.utils;

import com.example.Shoe_Shop.entity.Account;
import org.hibernate.Session;
import org.hibernate.Transaction;

public class HibernateTest {

    public static void main(String[] args) {

        Transaction transaction = null;

        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            transaction = session.beginTransaction();

            // Lấy tài khoản có ID = 1
            Account account = session.get(Account.class, 1);

            if (account != null) {
                System.out.println("Tai khoan tim thay:");
                System.out.println("ID: " + account.getTaiKhoanID());
                System.out.println("Username: " + account.getTenDangNhap());
            } else {
                System.out.println("Khong tim thay tai khoan ID = 1");
            }

            transaction.commit();

        } catch (Exception e) {

            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }

            e.printStackTrace();

        } finally {
            HibernateUtil.shutdown();
        }
    }
}
