package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Customer;
import com.example.Shoe_Shop.entity.CustomerAddress;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.Collections;
import java.util.List;

public class CustomerRepository {

    // Lấy tất cả khách hàng
    public List<Customer> findAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT c FROM Customer c " +
                    "LEFT JOIN FETCH c.danhSachDiaChi " +
                    "ORDER BY c.khachHangID DESC",
                    Customer.class
            ).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Đếm tổng số khách hàng
    public long countAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(c) FROM Customer c", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Đếm số lượng khách hàng theo từ khóa tìm kiếm
    public long countSearch(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return countAll();
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            return session.createQuery(
                    "SELECT COUNT(c) FROM Customer c " +
                    "WHERE LOWER(c.hoTen) LIKE :kw " +
                    "   OR LOWER(c.soDienThoai) LIKE :kw " +
                    "   OR LOWER(c.maKhachHang) LIKE :kw",
                    Long.class
            ).setParameter("kw", kw).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Lấy danh sách khách hàng có phân trang
    public List<Customer> findPaginated(int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            int offset = Math.max(0, (page - 1) * pageSize);
            List<Customer> list = session.createQuery(
                    "SELECT c FROM Customer c ORDER BY c.khachHangID DESC",
                    Customer.class
            ).setFirstResult(offset).setMaxResults(pageSize).getResultList();

            // Khởi tạo danh sách địa chỉ nếu có khách hàng
            if (!list.isEmpty()) {
                session.createQuery(
                        "SELECT DISTINCT c FROM Customer c " +
                        "LEFT JOIN FETCH c.danhSachDiaChi " +
                        "WHERE c IN :customers",
                        Customer.class
                ).setParameter("customers", list).getResultList();
            }
            return list;
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Tìm kiếm khách hàng có phân trang
    public List<Customer> searchPaginated(String keyword, int page, int pageSize) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return findPaginated(page, pageSize);
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            int offset = Math.max(0, (page - 1) * pageSize);
            List<Customer> list = session.createQuery(
                    "SELECT c FROM Customer c " +
                    "WHERE LOWER(c.hoTen) LIKE :kw " +
                    "   OR LOWER(c.soDienThoai) LIKE :kw " +
                    "   OR LOWER(c.maKhachHang) LIKE :kw " +
                    "ORDER BY c.khachHangID DESC",
                    Customer.class
            ).setParameter("kw", kw).setFirstResult(offset).setMaxResults(pageSize).getResultList();

            if (!list.isEmpty()) {
                session.createQuery(
                        "SELECT DISTINCT c FROM Customer c " +
                        "LEFT JOIN FETCH c.danhSachDiaChi " +
                        "WHERE c IN :customers",
                        Customer.class
                ).setParameter("customers", list).getResultList();
            }
            return list;
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Tìm khách hàng theo ID kèm địa chỉ
    public Customer findById(Integer id) {
        if (id == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT c FROM Customer c " +
                    "LEFT JOIN FETCH c.danhSachDiaChi " +
                    "WHERE c.khachHangID = :id",
                    Customer.class
            ).setParameter("id", id).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Tìm kiếm khách hàng theo từ khóa (tất cả)
    public List<Customer> search(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return findAll();
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            return session.createQuery(
                    "SELECT DISTINCT c FROM Customer c " +
                    "LEFT JOIN FETCH c.danhSachDiaChi " +
                    "WHERE LOWER(c.hoTen) LIKE :kw " +
                    "   OR LOWER(c.soDienThoai) LIKE :kw " +
                    "   OR LOWER(c.maKhachHang) LIKE :kw " +
                    "ORDER BY c.khachHangID DESC",
                    Customer.class
            ).setParameter("kw", kw).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Thêm mới khách hàng
    public boolean save(Customer customer) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.save(customer);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Cập nhật thông tin khách hàng
    public boolean update(Customer customer) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.update(customer);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Đổi trạng thái hoạt động (bật / tắt)
    public boolean toggleStatus(Integer id) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            Customer customer = session.get(Customer.class, id);
            if (customer != null) {
                customer.setTrangThai(!Boolean.TRUE.equals(customer.getTrangThai()));
                session.update(customer);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Kiểm tra trùng mã khách hàng
    public boolean existsByMa(String maKhachHang, Integer excludeId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "SELECT COUNT(c) FROM Customer c WHERE c.maKhachHang = :ma";
            if (excludeId != null) {
                hql += " AND c.khachHangID != :excludeId";
            }
            var query = session.createQuery(hql, Long.class)
                    .setParameter("ma", maKhachHang);
            if (excludeId != null) {
                query.setParameter("excludeId", excludeId);
            }
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Thêm địa chỉ mới cho khách hàng
    public boolean addAddress(CustomerAddress address) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            // Nếu địa chỉ mới là mặc định, reset các địa chỉ cũ về không mặc định
            if (Boolean.TRUE.equals(address.getMacDinh()) && address.getKhachHang() != null) {
                session.createQuery(
                        "UPDATE CustomerAddress a SET a.macDinh = false WHERE a.khachHang.khachHangID = :cId"
                ).setParameter("cId", address.getKhachHang().getKhachHangID()).executeUpdate();
            }
            session.save(address);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Xóa một địa chỉ
    public boolean deleteAddress(Integer diaChiID) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            CustomerAddress address = session.get(CustomerAddress.class, diaChiID);
            if (address != null) {
                session.delete(address);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Đặt địa chỉ làm mặc định
    public boolean setDefaultAddress(Integer customerId, Integer addressId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            // Reset tất cả địa chỉ của khách hàng về false
            session.createQuery(
                    "UPDATE CustomerAddress a SET a.macDinh = false WHERE a.khachHang.khachHangID = :cId"
            ).setParameter("cId", customerId).executeUpdate();

            // Set địa chỉ được chọn thành true
            session.createQuery(
                    "UPDATE CustomerAddress a SET a.macDinh = true WHERE a.diaChiID = :aId AND a.khachHang.khachHangID = :cId"
            ).setParameter("aId", addressId).setParameter("cId", customerId).executeUpdate();

            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public List<Customer> findAllActive(String keyword) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder("SELECT c FROM Customer c WHERE c.trangThai = true ");
            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (LOWER(c.maKhachHang) LIKE :kw OR LOWER(c.hoTen) LIKE :kw OR c.soDienThoai LIKE :kw) ");
            }
            hql.append("ORDER BY c.hoTen ASC");

            var query = session.createQuery(hql.toString(), Customer.class);
            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            return query.setMaxResults(50).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new java.util.ArrayList<>();
        }
    }

    public Customer findByPhone(String phone) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT c FROM Customer c WHERE c.soDienThoai = :phone",
                    Customer.class
            ).setParameter("phone", phone.trim()).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public String generateNextCustomerCode() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Number count = (Number) session.createNativeQuery("SELECT COUNT(*) FROM KHACH_HANG").getSingleResult();
            int nextNumber = count != null ? count.intValue() + 1 : 1;
            return String.format("KH%03d", nextNumber);
        } catch (Exception e) {
            return "KH" + System.currentTimeMillis();
        }
    }
}
