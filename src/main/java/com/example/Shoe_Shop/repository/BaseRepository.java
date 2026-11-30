package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.io.Serializable;
import java.util.List;

public abstract class BaseRepository<T, ID extends Serializable> {

    protected final Class<T> entityClass;

    public BaseRepository(Class<T> entityClass) {
        this.entityClass = entityClass;
    }

    public T findById(ID id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(entityClass, id);
        }
    }

    public List<T> findAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("FROM " + entityClass.getSimpleName(), entityClass).getResultList();
        }
    }

    public List<T> findAll(int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("FROM " + entityClass.getSimpleName(), entityClass)
                    .setFirstResult((page - 1) * pageSize)
                    .setMaxResults(pageSize)
                    .getResultList();
        }
    }

    public long count() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Long count = session.createQuery("SELECT COUNT(e) FROM " + entityClass.getSimpleName() + " e", Long.class)
                    .uniqueResult();
            return count != null ? count : 0L;
        }
    }

    public T save(T entity) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.persist(entity);
            tx.commit();
            return entity;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Lỗi khi thêm mới " + entityClass.getSimpleName() + ": " + e.getMessage(), e);
        }
    }

    public T update(T entity) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            T merged = (T) session.merge(entity);
            tx.commit();
            return merged;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Lỗi khi cập nhật " + entityClass.getSimpleName() + ": " + e.getMessage(), e);
        }
    }

    public void delete(T entity) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.remove(session.contains(entity) ? entity : session.merge(entity));
            tx.commit();
        } catch (Exception e) {
            if (tx != null && tx.isActive()) {
                tx.rollback();
            }
            throw new RuntimeException("Lỗi khi xóa " + entityClass.getSimpleName() + ": " + e.getMessage(), e);
        }
    }

    public void deleteById(ID id) {
        T entity = findById(id);
        if (entity != null) {
            delete(entity);
        }
    }

    public List<T> findByProperty(String propertyName, Object value) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("FROM " + entityClass.getSimpleName() + " WHERE " + propertyName + " = :val", entityClass)
                    .setParameter("val", value)
                    .getResultList();
        }
    }

    public T findOneByProperty(String propertyName, Object value) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<T> list = session.createQuery("FROM " + entityClass.getSimpleName() + " WHERE " + propertyName + " = :val", entityClass)
                    .setParameter("val", value)
                    .setMaxResults(1)
                    .getResultList();
            return list.isEmpty() ? null : list.get(0);
        }
    }
}
