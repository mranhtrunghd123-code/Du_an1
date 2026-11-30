package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.InventoryHistory;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;

import java.util.List;

public class InventoryHistoryRepository extends BaseRepository<InventoryHistory, Integer> {

    public InventoryHistoryRepository() {
        super(InventoryHistory.class);
    }

    public List<InventoryHistory> search(String loaiGiaoDich, String keyword, int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT h FROM InventoryHistory h " +
                    "JOIN FETCH h.sanPhamChiTiet ct " +
                    "JOIN FETCH ct.sanPham sp " +
                    "LEFT JOIN FETCH ct.mauSac ms " +
                    "LEFT JOIN FETCH ct.kichCo kc " +
                    "LEFT JOIN FETCH ct.deGiay dg " +
                    "WHERE 1=1 "
            );

            if (loaiGiaoDich != null && !loaiGiaoDich.trim().isEmpty() && !"all".equalsIgnoreCase(loaiGiaoDich)) {
                hql.append("AND h.loaiGiaoDich = :loai ");
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (sp.tenSP LIKE :kw OR sp.maSP LIKE :kw) ");
            }

            hql.append("ORDER BY h.lichSuKhoID DESC");

            var query = session.createQuery(hql.toString(), InventoryHistory.class);

            if (loaiGiaoDich != null && !loaiGiaoDich.trim().isEmpty() && !"all".equalsIgnoreCase(loaiGiaoDich)) {
                query.setParameter("loai", loaiGiaoDich.trim());
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim() + "%");
            }

            query.setFirstResult((page - 1) * pageSize);
            query.setMaxResults(pageSize);

            return query.getResultList();
        }
    }

    public long countSearch(String loaiGiaoDich, String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT COUNT(h) FROM InventoryHistory h " +
                    "JOIN h.sanPhamChiTiet ct " +
                    "JOIN ct.sanPham sp " +
                    "WHERE 1=1 "
            );

            if (loaiGiaoDich != null && !loaiGiaoDich.trim().isEmpty() && !"all".equalsIgnoreCase(loaiGiaoDich)) {
                hql.append("AND h.loaiGiaoDich = :loai ");
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (sp.tenSP LIKE :kw OR sp.maSP LIKE :kw) ");
            }

            var query = session.createQuery(hql.toString(), Long.class);

            if (loaiGiaoDich != null && !loaiGiaoDich.trim().isEmpty() && !"all".equalsIgnoreCase(loaiGiaoDich)) {
                query.setParameter("loai", loaiGiaoDich.trim());
            }

            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim() + "%");
            }

            Long result = query.uniqueResult();
            return result != null ? result : 0L;
        }
    }
}
