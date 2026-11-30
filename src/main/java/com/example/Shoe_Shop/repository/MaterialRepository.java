package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Material;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.ArrayList;
import java.util.List;

public class MaterialRepository {

    public List<Material> findAll(String keyword, int offset, int limit) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "from Material e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maChatLieu) like :keyword"
                        + " or lower(e.tenChatLieu) like :keyword";
            }
            hql += " order by e.maChatLieu";

            var query = session.createQuery(hql, Material.class);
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
            String hql = "select count(e) from Material e";
            boolean hasKeyword = keyword != null && !keyword.isBlank();
            if (hasKeyword) {
                hql += " where lower(e.maChatLieu) like :keyword"
                        + " or lower(e.tenChatLieu) like :keyword";
            }
            var query = session.createQuery(hql, Long.class);
            if (hasKeyword) {
                query.setParameter("keyword", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.getSingleResult();
        }
    }

    public Material findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(Material.class, id);
        }
    }

    public boolean codeExists(String code, Integer excludedId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "select count(e) from Material e"
                    + " where lower(e.maChatLieu) = :code";
            if (excludedId != null) {
                hql += " and e.chatLieuID <> :excludedId";
            }
            var query = session.createQuery(hql, Long.class)
                    .setParameter("code", code.toLowerCase());
            if (excludedId != null) {
                query.setParameter("excludedId", excludedId);
            }
            return query.getSingleResult() > 0;
        }
    }

    public void save(Material entity) {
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
