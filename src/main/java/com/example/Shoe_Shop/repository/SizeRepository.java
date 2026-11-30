package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Size;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class SizeRepository {

    public List<Size> findAll(String keyword, int offset, int limit) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "from Size e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maKichCo) like :keyword"
                        + " or lower(e.tenKichCo) like :keyword";
            }
            hql += " order by e.maKichCo";

            var query = session.createQuery(hql, Size.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            query.setFirstResult(offset);
            query.setMaxResults(limit);
            return new ArrayList<>(query.getResultList());
        }
    }

    public long count(String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from Size e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maKichCo) like :keyword"
                        + " or lower(e.tenKichCo) like :keyword";
            }
            var query = session.createQuery(hql, Long.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.getSingleResult();
        }
    }

    public Size findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(Size.class, id);
        }
    }

    public boolean codeExists(String code, Integer excludedId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from Size e"
                    + " where lower(e.maKichCo) = :code";
            if (excludedId != null) {
                hql += " and e.kichCoID <> :excludedId";
            }
            var query = session.createQuery(hql, Long.class)
                    .setParameter("code", code.toLowerCase());
            if (excludedId != null) {
                query.setParameter("excludedId", excludedId);
            }
            return query.getSingleResult() > 0;
        }
    }

    public void save(Size entity) {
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
