package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.DiscountVoucher;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class DiscountVoucherRepository {

    public List<DiscountVoucher> findAll(String keyword, int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("SELECT v FROM DiscountVoucher v WHERE 1=1 ");
            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (LOWER(v.maPhieu) LIKE :kw OR LOWER(v.tenPhieu) LIKE :kw) ");
            }
            hql.append("ORDER BY v.phieuGiamGiaID DESC");

            Query<DiscountVoucher> query = session.createQuery(hql.toString(), DiscountVoucher.class);
            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            query.setFirstResult((page - 1) * pageSize);
            query.setMaxResults(pageSize);

            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public long countAll(String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("SELECT COUNT(v) FROM DiscountVoucher v WHERE 1=1 ");
            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (LOWER(v.maPhieu) LIKE :kw OR LOWER(v.tenPhieu) LIKE :kw) ");
            }
            Query<Long> query = session.createQuery(hql.toString(), Long.class);
            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public List<DiscountVoucher> findAvailableVouchers(BigDecimal orderTotal) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            LocalDateTime now = LocalDateTime.now();
            String hql = "SELECT v FROM DiscountVoucher v " +
                    "WHERE v.trangThai = true " +
                    "AND v.soLuong > 0 " +
                    "AND v.ngayBatDau <= :now " +
                    "AND v.ngayKetThuc >= :now " +
                    "AND (v.donToiThieu IS NULL OR v.donToiThieu <= :orderTotal) " +
                    "ORDER BY v.giaTriGiam DESC";

            return session.createQuery(hql, DiscountVoucher.class)
                    .setParameter("now", now)
                    .setParameter("orderTotal", orderTotal != null ? orderTotal : BigDecimal.ZERO)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public List<DiscountVoucher> findAllActiveVouchers() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            LocalDateTime now = LocalDateTime.now();
            String hql = "SELECT v FROM DiscountVoucher v " +
                    "WHERE v.trangThai = true " +
                    "AND v.soLuong > 0 " +
                    "AND v.ngayBatDau <= :now " +
                    "AND v.ngayKetThuc >= :now " +
                    "ORDER BY v.donToiThieu ASC";
            return session.createQuery(hql, DiscountVoucher.class)
                    .setParameter("now", now)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public DiscountVoucher findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.find(DiscountVoucher.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public DiscountVoucher findByCode(String code) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT v FROM DiscountVoucher v WHERE LOWER(v.maPhieu) = LOWER(:code)",
                    DiscountVoucher.class
            ).setParameter("code", code.trim()).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void save(DiscountVoucher voucher) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(voucher);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu phiếu giảm giá: " + e.getMessage(), e);
        }
    }

    public void update(DiscountVoucher voucher) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(voucher);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật phiếu giảm giá: " + e.getMessage(), e);
        }
    }
}
