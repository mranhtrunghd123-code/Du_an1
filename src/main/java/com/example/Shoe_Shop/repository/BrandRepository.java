package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Brand;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class BrandRepository {

    public List<Brand> findAll(String keyword, int offset, int limit) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "from Brand e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maThuongHieu) like :keyword"
                        + " or lower(e.tenThuongHieu) like :keyword";
            }
            hql += " order by e.maThuongHieu";

            var query = session.createQuery(hql, Brand.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            query.setFirstResult(offset);
            query.setMaxResults(limit);
            return new ArrayList<>(query.getResultList());
        }
    }

    public List<Brand> findAllActive() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT b FROM Brand b WHERE b.trangThai = true ORDER BY b.tenThuongHieu",
                    Brand.class
            ).getResultList();
        }
    }

    public long count(String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from Brand e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maThuongHieu) like :keyword"
                        + " or lower(e.tenThuongHieu) like :keyword";
            }
            var query = session.createQuery(hql, Long.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.getSingleResult();
        }
    }

    public Brand findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(Brand.class, id);
        }
    }

    public boolean codeExists(String code, Integer excludedId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from Brand e"
                    + " where lower(e.maThuongHieu) = :code";
            if (excludedId != null) {
                hql += " and e.thuongHieuID <> :excludedId";
            }
            var query = session.createQuery(hql, Long.class)
                    .setParameter("code", code.toLowerCase());
            if (excludedId != null) {
                query.setParameter("excludedId", excludedId);
            }
            return query.getSingleResult() > 0;
        }
    }

    public void save(Brand entity) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Transaction transaction = session.beginTransaction();
            try {
                if (entity.getId() == null) {
                    session.persist(entity);
                } else {
                    session.merge(entity);
                }
                transaction.commit();
            } catch (RuntimeException exception) {
                if (transaction.isActive()) {
                    transaction.rollback();
                }
                throw exception;
            }
        }
    }
}
