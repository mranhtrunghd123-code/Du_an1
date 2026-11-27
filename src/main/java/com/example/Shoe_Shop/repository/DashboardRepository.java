
package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;

public class DashboardRepository {

    public long countProducts() {
        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            return session.createQuery(
                    "SELECT COUNT(p) FROM Product p",
                    Long.class
            ).getSingleResult();
        }
    }

    public long countInvoices() {
        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            return session.createQuery(
                    "SELECT COUNT(i) FROM Invoice i",
                    Long.class
            ).getSingleResult();
        }
    }

    public long countCustomers() {
        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            return session.createQuery(
                    "SELECT COUNT(c) FROM Customer c",
                    Long.class
            ).getSingleResult();
        }
    }

    public long countEmployees() {
        try (Session session =
                     HibernateUtil.getFACTORY().openSession()) {

            return session.createQuery(
                    "SELECT COUNT(e) FROM Employee e",
                    Long.class
            ).getSingleResult();
        }
    }
}
