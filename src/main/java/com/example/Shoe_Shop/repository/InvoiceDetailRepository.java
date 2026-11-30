package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.InvoiceDetail;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class InvoiceDetailRepository {

    public List<InvoiceDetail> findByInvoiceId(Integer hoaDonId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT d FROM InvoiceDetail d " +
                            "JOIN FETCH d.sanPhamChiTiet spct " +
                            "JOIN FETCH spct.sanPham sp " +
                            "JOIN FETCH spct.mauSac ms " +
                            "JOIN FETCH spct.kichCo kc " +
                            "JOIN FETCH spct.deGiay dg " +
                            "JOIN FETCH sp.thuongHieu th " +
                            "WHERE d.hoaDon.hoaDonID = :hoaDonId",
                    InvoiceDetail.class
            ).setParameter("hoaDonId", hoaDonId).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public InvoiceDetail findByInvoiceAndProductDetail(Integer hoaDonId, Integer spctId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT d FROM InvoiceDetail d " +
                            "LEFT JOIN FETCH d.sanPhamChiTiet spct " +
                            "LEFT JOIN FETCH spct.sanPham sp " +
                            "WHERE d.hoaDon.hoaDonID = :hoaDonId AND d.sanPhamChiTiet.spctID = :spctId",
                    InvoiceDetail.class
            ).setParameter("hoaDonId", hoaDonId)
                    .setParameter("spctId", spctId)
                    .uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public InvoiceDetail findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.find(InvoiceDetail.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void save(InvoiceDetail detail) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(detail);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu chi tiết hóa đơn: " + e.getMessage(), e);
        }
    }

    public void update(InvoiceDetail detail) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(detail);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật chi tiết hóa đơn: " + e.getMessage(), e);
        }
    }

    public void delete(InvoiceDetail detail) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.remove(session.contains(detail) ? detail : session.merge(detail));
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi xóa chi tiết hóa đơn: " + e.getMessage(), e);
        }
    }
}
