
package com.example.Shoe_Shop.utils;

import com.example.Shoe_Shop.entity.Account;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.mindrot.jbcrypt.BCrypt;

import java.util.List;

public class PasswordMigration {

    public static void main(String[] args) {

        Transaction transaction = null;

        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            transaction = session.beginTransaction();

            List<Account> accounts = session.createQuery(
                    "FROM Account", Account.class
            ).getResultList();

            int updated = 0;

            for (Account account : accounts) {

                String password = account.getMatKhau();

                if (password == null || password.isEmpty()) {
                    continue;
                }

                // Bỏ qua mật khẩu đã mã hóa BCrypt
                if (password.startsWith("$2a$") ||
                        password.startsWith("$2b$") ||
                        password.startsWith("$2y$")) {
                    continue;
                }

                String hashedPassword =
                        BCrypt.hashpw(password, BCrypt.gensalt(12));

                account.setMatKhau(hashedPassword);

                // Hibernate tự cập nhật entity đang được quản lý
                updated++;
            }

            transaction.commit();

            System.out.println("Migration thanh cong!");
            System.out.println("So tai khoan da ma hoa: " + updated);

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
