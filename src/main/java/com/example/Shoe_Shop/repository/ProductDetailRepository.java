package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.ProductDetail;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class ProductDetailRepository extends BaseRepository<ProductDetail, Integer> {

    public ProductDetailRepository() {
        super(ProductDetail.class);
    }

    public List<ProductDetail> searchAvailableProducts(String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT spct FROM ProductDetail spct " +
                            "JOIN FETCH spct.sanPham sp " +
                            "JOIN FETCH spct.mauSac ms " +
                            "JOIN FETCH spct.kichCo kc " +
                            "JOIN FETCH spct.deGiay dg " +
                            "JOIN FETCH sp.thuongHieu th " +
                            "LEFT JOIN FETCH sp.mucDich md " +
                            "WHERE spct.trangThai = true AND sp.trangThai = true "
            );

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (LOWER(sp.maSP) LIKE :kw OR LOWER(sp.tenSP) LIKE :kw OR LOWER(th.tenThuongHieu) LIKE :kw) ");
            }

            hql.append("ORDER BY sp.tenSP ASC, kc.tenKichCo ASC");

            var query = session.createQuery(hql.toString(), ProductDetail.class);
            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.setMaxResults(100).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    @Override
    public ProductDetail findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT spct FROM ProductDetail spct " +
                            "JOIN FETCH spct.sanPham sp " +
                            "JOIN FETCH spct.mauSac ms " +
                            "JOIN FETCH spct.kichCo kc " +
                            "JOIN FETCH spct.deGiay dg " +
                            "JOIN FETCH sp.thuongHieu th " +
                            "WHERE spct.spctID = :id",
                    ProductDetail.class
            ).setParameter("id", id).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void updateStock(Integer spctId, int newQuantity) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.createQuery("UPDATE ProductDetail spct SET spct.soLuongTon = :qty WHERE spct.spctID = :id")
                    .setParameter("qty", newQuantity)
                    .setParameter("id", spctId)
                    .executeUpdate();
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật tồn kho: " + e.getMessage(), e);
        }
    }

    public List<ProductDetail> findAllWithDetails(String keyword, boolean lowStockOnly, int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT ct FROM ProductDetail ct " +
                    "JOIN FETCH ct.sanPham sp " +
                    "LEFT JOIN FETCH ct.mauSac ms " +
                    "LEFT JOIN FETCH ct.kichCo kc " +
                    "LEFT JOIN FETCH ct.deGiay dg " +
                    "WHERE 1=1 "
            );

            if (lowStockOnly) {
                hql.append("AND (ct.soLuongTon IS NULL OR ct.soLuongTon <= 10) ");
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (sp.tenSP LIKE :kw OR sp.maSP LIKE :kw) ");
            }

            hql.append("ORDER BY ct.spctID DESC");

            var query = session.createQuery(hql.toString(), ProductDetail.class);

            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim() + "%");
            }

            query.setFirstResult((page - 1) * pageSize);
            query.setMaxResults(pageSize);

            return query.getResultList();
        }
    }

    public long countWithDetails(String keyword, boolean lowStockOnly) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT COUNT(ct) FROM ProductDetail ct " +
                    "JOIN ct.sanPham sp " +
                    "WHERE 1=1 "
            );

            if (lowStockOnly) {
                hql.append("AND (ct.soLuongTon IS NULL OR ct.soLuongTon <= 10) ");
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (sp.tenSP LIKE :kw OR sp.maSP LIKE :kw) ");
            }

            var query = session.createQuery(hql.toString(), Long.class);

            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim() + "%");
            }

            Long result = query.uniqueResult();
            return result != null ? result : 0L;
        }
    }

    public ProductDetail findByIdWithDetails(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT ct FROM ProductDetail ct " +
                    "JOIN FETCH ct.sanPham sp " +
                    "LEFT JOIN FETCH ct.mauSac ms " +
                    "LEFT JOIN FETCH ct.kichCo kc " +
                    "LEFT JOIN FETCH ct.deGiay dg " +
                    "WHERE ct.spctID = :id",
                    ProductDetail.class
            ).setParameter("id", id).uniqueResult();
        }
    }
}
