package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.UsagePurpose;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class UsagePurposeRepository {

    public List<UsagePurpose> findAll(String keyword, int offset, int limit) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "from UsagePurpose e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maMucDich) like :keyword"
                        + " or lower(e.tenMucDich) like :keyword";
            }
            hql += " order by e.maMucDich";

            var query = session.createQuery(hql, UsagePurpose.class);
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
            String hql = "select count(e) from UsagePurpose e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maMucDich) like :keyword"
                        + " or lower(e.tenMucDich) like :keyword";
            }
            var query = session.createQuery(hql, Long.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.getSingleResult();
        }
    }

    public UsagePurpose findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(UsagePurpose.class, id);
        }
    }

    public boolean codeExists(String code, Integer excludedId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from UsagePurpose e"
                    + " where lower(e.maMucDich) = :code";
            if (excludedId != null) {
                hql += " and e.mucDichID <> :excludedId";
            }
            var query = session.createQuery(hql, Long.class)
                    .setParameter("code", code.toLowerCase());
            if (excludedId != null) {
                query.setParameter("excludedId", excludedId);
            }
            return query.getSingleResult() > 0;
        }
    }

    public void save(UsagePurpose entity) {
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
