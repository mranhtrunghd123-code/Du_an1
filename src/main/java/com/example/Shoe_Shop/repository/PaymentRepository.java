package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Payment;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class PaymentRepository {

    public List<Payment> findByInvoiceId(Integer hoaDonId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT p FROM Payment p " +
                            "JOIN FETCH p.phuongThuc " +
                            "WHERE p.hoaDon.hoaDonID = :hoaDonId " +
                            "ORDER BY p.ngayThanhToan ASC",
                    Payment.class
            ).setParameter("hoaDonId", hoaDonId).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public Payment findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(Payment.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public BigDecimal getTotalPaidByInvoiceId(Integer hoaDonId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            BigDecimal sum = session.createQuery(
                    "SELECT COALESCE(SUM(p.soTien), 0) FROM Payment p " +
                            "WHERE p.hoaDon.hoaDonID = :hoaDonId AND p.trangThai = 'Thành công'",
                    BigDecimal.class
            ).setParameter("hoaDonId", hoaDonId).getSingleResult();
            return sum != null ? sum : BigDecimal.ZERO;
        } catch (Exception e) {
            e.printStackTrace();
            return BigDecimal.ZERO;
        }
    }

    public void save(Payment payment) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(payment);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu thông tin thanh toán: " + e.getMessage(), e);
        }
    }

    public void update(Payment payment) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(payment);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật thanh toán: " + e.getMessage(), e);
        }
    }

    public void delete(Payment payment) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.remove(session.contains(payment) ? payment : session.merge(payment));
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi xóa thông tin thanh toán: " + e.getMessage(), e);
        }
    }
}
