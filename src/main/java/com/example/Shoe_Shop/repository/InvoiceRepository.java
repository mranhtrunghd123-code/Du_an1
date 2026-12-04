package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Invoice;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class InvoiceRepository {

    public List<Invoice> findAll(String search, String status, LocalDate fromDate, LocalDate toDate, int page, int pageSize) {
        return findAll(search, status, null, null, null, fromDate, toDate, page, pageSize);
    }

    public List<Invoice> findAll(String search, String status, Integer employeeId, Integer customerId,
                                 String priceRange, LocalDate fromDate, LocalDate toDate, int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("SELECT DISTINCT i FROM Invoice i ")
                    .append("LEFT JOIN FETCH i.nhanVien nv ")
                    .append("LEFT JOIN FETCH i.khachHang kh ")
                    .append("LEFT JOIN FETCH i.phieuGiamGia ")
                    .append("WHERE 1=1 ");

            appendFilterConditions(hql, search, status, employeeId, customerId, priceRange, fromDate, toDate);
            hql.append("ORDER BY i.ngayTao DESC");

            Query<Invoice> query = session.createQuery(hql.toString(), Invoice.class);
            bindFilterParameters(query, search, status, employeeId, customerId, fromDate, toDate);

            query.setFirstResult((page - 1) * pageSize);
            query.setMaxResults(pageSize);

            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public long countAll(String search, String status, LocalDate fromDate, LocalDate toDate) {
        return countAll(search, status, null, null, null, fromDate, toDate);
    }

    public long countAll(String search, String status, Integer employeeId, Integer customerId,
                         String priceRange, LocalDate fromDate, LocalDate toDate) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("SELECT COUNT(DISTINCT i) FROM Invoice i ")
                    .append("LEFT JOIN i.nhanVien nv ")
                    .append("LEFT JOIN i.khachHang kh ")
                    .append("WHERE 1=1 ");

            appendFilterConditions(hql, search, status, employeeId, customerId, priceRange, fromDate, toDate);

            Query<Long> query = session.createQuery(hql.toString(), Long.class);
            bindFilterParameters(query, search, status, employeeId, customerId, fromDate, toDate);

            return query.getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    private void appendFilterConditions(StringBuilder hql, String search, String status, Integer employeeId,
                                        Integer customerId, String priceRange, LocalDate fromDate, LocalDate toDate) {
        if (search != null && !search.trim().isEmpty()) {
            hql.append("AND (LOWER(i.maHoaDon) LIKE :search ")
               .append("OR LOWER(kh.hoTen) LIKE :search ")
               .append("OR LOWER(kh.soDienThoai) LIKE :search ")
               .append("OR LOWER(nv.hoTen) LIKE :search ")
               .append("OR LOWER(nv.maNhanVien) LIKE :search) ");
        }
        if (status != null && !status.trim().isEmpty()) {
            hql.append("AND i.trangThai = :status ");
        }
        if (employeeId != null) {
            hql.append("AND nv.nhanVienID = :employeeId ");
        }
        if (customerId != null) {
            if (customerId == -1) {
                hql.append("AND i.khachHang IS NULL ");
            } else {
                hql.append("AND kh.khachHangID = :customerId ");
            }
        }
        if (priceRange != null && !priceRange.trim().isEmpty()) {
            switch (priceRange.trim()) {
                case "lt500k":
                    hql.append("AND i.tongTien < 500000 ");
                    break;
                case "500k_2m":
                    hql.append("AND i.tongTien >= 500000 AND i.tongTien <= 2000000 ");
                    break;
                case "2m_5m":
                    hql.append("AND i.tongTien > 2000000 AND i.tongTien <= 5000000 ");
                    break;
                case "gt5m":
                    hql.append("AND i.tongTien > 5000000 ");
                    break;
                default:
                    break;
            }
        }
        if (fromDate != null) {
            hql.append("AND i.ngayTao >= :fromDate ");
        }
        if (toDate != null) {
            hql.append("AND i.ngayTao <= :toDate ");
        }
    }

    private void bindFilterParameters(Query<?> query, String search, String status, Integer employeeId,
                                      Integer customerId, LocalDate fromDate, LocalDate toDate) {
        if (search != null && !search.trim().isEmpty()) {
            query.setParameter("search", "%" + search.trim().toLowerCase() + "%");
        }
        if (status != null && !status.trim().isEmpty()) {
            query.setParameter("status", status.trim());
        }
        if (employeeId != null) {
            query.setParameter("employeeId", employeeId);
        }
        if (customerId != null && customerId != -1) {
            query.setParameter("customerId", customerId);
        }
        if (fromDate != null) {
            query.setParameter("fromDate", LocalDateTime.of(fromDate, LocalTime.MIN));
        }
        if (toDate != null) {
            query.setParameter("toDate", LocalDateTime.of(toDate, LocalTime.MAX));
        }
    }

    public List<Invoice> findPendingInvoices() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT i FROM Invoice i " +
                            "LEFT JOIN FETCH i.nhanVien " +
                            "LEFT JOIN FETCH i.khachHang " +
                            "LEFT JOIN FETCH i.phieuGiamGia " +
                            "WHERE i.trangThai IN (:s1, :s2) " +
                            "ORDER BY i.ngayTao DESC",
                    Invoice.class
            ).setParameter("s1", "Chờ thanh toán")
             .setParameter("s2", "Thanh toán một phần")
             .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public Invoice findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT i FROM Invoice i " +
                            "LEFT JOIN FETCH i.nhanVien nv " +
                            "LEFT JOIN FETCH nv.taiKhoan " +
                            "LEFT JOIN FETCH i.khachHang " +
                            "LEFT JOIN FETCH i.phieuGiamGia " +
                            "WHERE i.hoaDonID = :id",
                    Invoice.class
            ).setParameter("id", id).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public Invoice findByMa(String maHoaDon) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT i FROM Invoice i " +
                            "LEFT JOIN FETCH i.nhanVien " +
                            "LEFT JOIN FETCH i.khachHang " +
                            "LEFT JOIN FETCH i.phieuGiamGia " +
                            "WHERE i.maHoaDon = :maHoaDon",
                    Invoice.class
            ).setParameter("maHoaDon", maHoaDon).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public void save(Invoice invoice) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.persist(invoice);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi lưu hóa đơn: " + e.getMessage(), e);
        }
    }

    public void update(Invoice invoice) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.merge(invoice);
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi cập nhật hóa đơn: " + e.getMessage(), e);
        }
    }

    public void delete(Invoice invoice) {
        Transaction transaction = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            transaction = session.beginTransaction();
            session.remove(session.contains(invoice) ? invoice : session.merge(invoice));
            transaction.commit();
        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw new RuntimeException("Lỗi xóa hóa đơn: " + e.getMessage(), e);
        }
    }

    public String generateNextMaHoaDon() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Number count = (Number) session.createNativeQuery("SELECT COUNT(*) FROM HOA_DON").getSingleResult();
            int nextNumber = count != null ? count.intValue() + 1 : 1;
            String code = String.format("HD%05d", nextNumber);
            while (findByMa(code) != null) {
                nextNumber++;
                code = String.format("HD%05d", nextNumber);
            }
            return code;
        } catch (Exception e) {
            return "HD" + System.currentTimeMillis();
        }
    }
}
