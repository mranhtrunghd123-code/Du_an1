package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.PaymentMethod;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class PaymentMethodRepository {

    public List<PaymentMethod> findAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT pm FROM PaymentMethod pm ORDER BY pm.phuongThucID ASC",
                    PaymentMethod.class
            ).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public List<PaymentMethod> findAllActive() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT pm FROM PaymentMethod pm WHERE pm.trangThai = true ORDER BY pm.phuongThucID ASC",
                    PaymentMethod.class
            ).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public PaymentMethod findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.find(PaymentMethod.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public PaymentMethod findByMa(String maPhuongThuc) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT pm FROM PaymentMethod pm WHERE pm.maPhuongThuc = :ma",
                    PaymentMethod.class
            ).setParameter("ma", maPhuongThuc).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void save(PaymentMethod pm) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(pm);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu phương thức thanh toán: " + e.getMessage(), e);
        }
    }

    public void update(PaymentMethod pm) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(pm);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật phương thức thanh toán: " + e.getMessage(), e);
        }
    }
}
