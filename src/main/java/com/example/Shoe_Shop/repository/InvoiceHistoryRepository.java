package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.InvoiceHistory;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class InvoiceHistoryRepository {

    public List<InvoiceHistory> findByInvoiceId(Integer hoaDonId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT h FROM InvoiceHistory h " +
                            "WHERE h.hoaDon.hoaDonID = :hoaDonId " +
                            "ORDER BY h.thoiGian ASC",
                    InvoiceHistory.class
            ).setParameter("hoaDonId", hoaDonId).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public void save(InvoiceHistory history) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(history);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu lịch sử hóa đơn: " + e.getMessage(), e);
        }
    }
}
