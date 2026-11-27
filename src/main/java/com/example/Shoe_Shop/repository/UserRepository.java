
package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.utils.HibernateUtil;

import org.hibernate.Session;

public class UserRepository {

    // Tìm tài khoản theo email
    public Account findByEmail(String email) {

        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            return session.createQuery(
                    "SELECT a FROM Account a " +
                            "LEFT JOIN FETCH a.vaiTro " +
                            "WHERE a.email = :email",
                    Account.class
            )
                    .setParameter("email", email)
                    .uniqueResult();
        }
    }
}
