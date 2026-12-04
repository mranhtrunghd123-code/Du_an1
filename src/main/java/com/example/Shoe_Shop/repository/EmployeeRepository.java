package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.Account;
import com.example.Shoe_Shop.entity.Employee;
import com.example.Shoe_Shop.entity.Role;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class EmployeeRepository {

    // Lấy toàn bộ danh sách nhân viên kèm tài khoản và vai trò
    public List<Employee> findAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "ORDER BY e.nhanVienID DESC",
                    Employee.class
            ).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Đếm tổng số nhân viên
    public long countAll() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT COUNT(e) FROM Employee e", Long.class).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Đếm số lượng nhân viên theo từ khóa tìm kiếm
    public long countSearch(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return countAll();
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            return session.createQuery(
                    "SELECT COUNT(e) FROM Employee e " +
                    "LEFT JOIN e.taiKhoan a " +
                    "WHERE LOWER(e.hoTen) LIKE :kw " +
                    "   OR LOWER(e.maNhanVien) LIKE :kw " +
                    "   OR LOWER(e.soDienThoai) LIKE :kw " +
                    "   OR (a IS NOT NULL AND LOWER(a.tenDangNhap) LIKE :kw) " +
                    "   OR (a IS NOT NULL AND LOWER(a.email) LIKE :kw)",
                    Long.class
            ).setParameter("kw", kw).getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Lấy danh sách nhân viên có phân trang
    public List<Employee> findPaginated(int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            int offset = Math.max(0, (page - 1) * pageSize);
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "ORDER BY e.nhanVienID DESC",
                    Employee.class
            ).setFirstResult(offset).setMaxResults(pageSize).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Tìm kiếm nhân viên có phân trang
    public List<Employee> searchPaginated(String keyword, int page, int pageSize) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return findPaginated(page, pageSize);
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            int offset = Math.max(0, (page - 1) * pageSize);
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "WHERE LOWER(e.hoTen) LIKE :kw " +
                    "   OR LOWER(e.maNhanVien) LIKE :kw " +
                    "   OR LOWER(e.soDienThoai) LIKE :kw " +
                    "   OR (a IS NOT NULL AND LOWER(a.tenDangNhap) LIKE :kw) " +
                    "   OR (a IS NOT NULL AND LOWER(a.email) LIKE :kw) " +
                    "ORDER BY e.nhanVienID DESC",
                    Employee.class
            ).setParameter("kw", kw).setFirstResult(offset).setMaxResults(pageSize).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Đếm số lượng nhân viên theo từ khóa và bộ lọc (vai trò, giới tính, trạng thái)
    public long countSearchWithFilters(String keyword, Integer roleId, String gender, Boolean status) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Map<String, Object> params = new LinkedHashMap<>();
            String where = buildFilterWhere(keyword, roleId, gender, status, params);
            var query = session.createQuery(
                    "SELECT COUNT(DISTINCT e) FROM Employee e " +
                    "LEFT JOIN e.taiKhoan a " +
                    "LEFT JOIN a.vaiTro v " + where,
                    Long.class
            );
            params.forEach(query::setParameter);
            return query.getSingleResult();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // Tìm kiếm nhân viên có bộ lọc và phân trang
    public List<Employee> searchPaginatedWithFilters(String keyword, Integer roleId, String gender, Boolean status,
                                                     int page, int pageSize) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Map<String, Object> params = new LinkedHashMap<>();
            String where = buildFilterWhere(keyword, roleId, gender, status, params);
            int offset = Math.max(0, (page - 1) * pageSize);
            var query = session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro v " +
                    where + " ORDER BY e.nhanVienID DESC",
                    Employee.class
            );
            params.forEach(query::setParameter);
            return query.setFirstResult(offset).setMaxResults(pageSize).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Tìm kiếm toàn bộ nhân viên theo bộ lọc (dùng cho xuất Excel)
    public List<Employee> searchWithFilters(String keyword, Integer roleId, String gender, Boolean status) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Map<String, Object> params = new LinkedHashMap<>();
            String where = buildFilterWhere(keyword, roleId, gender, status, params);
            var query = session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro v " +
                    where + " ORDER BY e.nhanVienID DESC",
                    Employee.class
            );
            params.forEach(query::setParameter);
            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    private String buildFilterWhere(String keyword, Integer roleId, String gender, Boolean status,
                                    Map<String, Object> params) {
        StringBuilder sb = new StringBuilder("WHERE 1=1");
        if (keyword != null && !keyword.trim().isEmpty()) {
            params.put("kw", "%" + keyword.trim().toLowerCase() + "%");
            sb.append(" AND (LOWER(e.hoTen) LIKE :kw "
                    + "OR LOWER(e.maNhanVien) LIKE :kw "
                    + "OR LOWER(e.soDienThoai) LIKE :kw "
                    + "OR (a IS NOT NULL AND LOWER(a.tenDangNhap) LIKE :kw) "
                    + "OR (a IS NOT NULL AND LOWER(a.email) LIKE :kw))");
        }
        if (roleId != null) {
            params.put("roleId", roleId);
            sb.append(" AND (v IS NOT NULL AND v.vaiTroID = :roleId)");
        }
        if (gender != null && !gender.trim().isEmpty()) {
            params.put("gender", gender.trim());
            sb.append(" AND e.gioiTinh = :gender");
        }
        if (status != null) {
            params.put("status", status);
            sb.append(" AND e.trangThai = :status");
        }
        return sb.toString();
    }

    // Tìm nhân viên theo ID
    public Employee findById(Integer id) {
        if (id == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "WHERE e.nhanVienID = :id",
                    Employee.class
            ).setParameter("id", id).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Tìm kiếm nhân viên theo từ khóa (tên, mã, SĐT, username)
    public List<Employee> search(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return findAll();
        }
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String kw = "%" + keyword.trim().toLowerCase() + "%";
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "WHERE LOWER(e.hoTen) LIKE :kw " +
                    "   OR LOWER(e.maNhanVien) LIKE :kw " +
                    "   OR LOWER(e.soDienThoai) LIKE :kw " +
                    "   OR (a IS NOT NULL AND LOWER(a.tenDangNhap) LIKE :kw) " +
                    "   OR (a IS NOT NULL AND LOWER(a.email) LIKE :kw) " +
                    "ORDER BY e.nhanVienID DESC",
                    Employee.class
            ).setParameter("kw", kw).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Lấy danh sách tất cả vai trò
    public List<Role> findAllRoles() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT r FROM Role r ORDER BY r.vaiTroID ASC", Role.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    // Tìm vai trò theo ID
    public Role findRoleById(Integer id) {
        if (id == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.get(Role.class, id);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Tìm vai trò theo mã (ví dụ "NV", "QL")
    public Role findRoleByCode(String code) {
        if (code == null) return null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT r FROM Role r WHERE UPPER(r.maVaiTro) = :code",
                    Role.class
            ).setParameter("code", code.trim().toUpperCase()).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Kiểm tra trùng mã nhân viên
    public boolean existsByMa(String maNhanVien, Integer excludeId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "SELECT COUNT(e) FROM Employee e WHERE e.maNhanVien = :ma";
            if (excludeId != null) {
                hql += " AND e.nhanVienID != :excludeId";
            }
            var query = session.createQuery(hql, Long.class).setParameter("ma", maNhanVien);
            if (excludeId != null) {
                query.setParameter("excludeId", excludeId);
            }
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Kiểm tra trùng tên đăng nhập
    public boolean existsByUsername(String username, Integer excludeAccountId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "SELECT COUNT(a) FROM Account a WHERE a.tenDangNhap = :username";
            if (excludeAccountId != null) {
                hql += " AND a.taiKhoanID != :excludeId";
            }
            var query = session.createQuery(hql, Long.class).setParameter("username", username);
            if (excludeAccountId != null) {
                query.setParameter("excludeId", excludeAccountId);
            }
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Kiểm tra trùng email tài khoản
    public boolean existsByEmail(String email, Integer excludeAccountId) {
        if (email == null || email.trim().isEmpty()) return false;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "SELECT COUNT(a) FROM Account a WHERE LOWER(a.email) = :email";
            if (excludeAccountId != null) {
                hql += " AND a.taiKhoanID != :excludeId";
            }
            var query = session.createQuery(hql, Long.class).setParameter("email", email.trim().toLowerCase());
            if (excludeAccountId != null) {
                query.setParameter("excludeId", excludeAccountId);
            }
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Thêm nhân viên và tạo tài khoản liên kết (phối hợp TV1)
    public boolean saveWithAccount(Employee employee, Account account) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();

            // 1. Lưu tài khoản trước
            session.save(account);

            // 2. Gán tài khoản cho nhân viên rồi lưu nhân viên
            employee.setTaiKhoan(account);
            session.save(employee);

            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Cập nhật thông tin nhân viên và tài khoản
    public boolean updateWithAccount(Employee employee, Account account) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();

            if (account != null) {
                session.update(account);
            }
            session.update(employee);

            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null && tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Đổi trạng thái nhân viên và đồng bộ khóa/mở tài khoản
    public boolean toggleStatus(Integer nhanVienID) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();

            Employee employee = session.createQuery(
                    "SELECT e FROM Employee e LEFT JOIN FETCH e.taiKhoan WHERE e.nhanVienID = :id",
                    Employee.class
            ).setParameter("id", nhanVienID).uniqueResult();

            if (employee != null) {
                boolean newStatus = !Boolean.TRUE.equals(employee.getTrangThai());
                employee.setTrangThai(newStatus);
                session.update(employee);

                // Khóa hoặc mở tài khoản đồng bộ
                if (employee.getTaiKhoan() != null) {
                    employee.getTaiKhoan().setTrangThai(newStatus);
                    session.update(employee.getTaiKhoan());
                }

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

    // Đổi mật khẩu tài khoản nhân viên
    public boolean resetPassword(Integer nhanVienID, String newPassword) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            Employee employee = session.createQuery(
                    "SELECT e FROM Employee e LEFT JOIN FETCH e.taiKhoan WHERE e.nhanVienID = :id",
                    Employee.class
            ).setParameter("id", nhanVienID).uniqueResult();

            if (employee != null && employee.getTaiKhoan() != null) {
                employee.getTaiKhoan().setMatKhau(newPassword);
                session.update(employee.getTaiKhoan());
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

    public Employee findByAccountId(Integer accountId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT e FROM Employee e " +
                            "JOIN FETCH e.taiKhoan tk " +
                            "LEFT JOIN FETCH tk.vaiTro " +
                            "WHERE tk.taiKhoanID = :accId",
                    Employee.class
            ).setParameter("accId", accountId).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public List<Employee> findAllActive() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT e FROM Employee e " +
                    "LEFT JOIN FETCH e.taiKhoan a " +
                    "LEFT JOIN FETCH a.vaiTro " +
                    "WHERE e.trangThai = true " +
                    "ORDER BY e.hoTen ASC",
                    Employee.class
            ).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }
}
