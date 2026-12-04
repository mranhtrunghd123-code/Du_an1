// src/main/java/com/example/Shoe_Shop/repository/ProductRepository.java
// Java / ProductRepository / Hibernate 5.6 / Target: shoeShop database
package com.example.Shoe_Shop.repository;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.utils.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.util.Collections;
import java.util.List;

public class ProductRepository {

    // ==========================================
    // 1. TRUY VẤN VÀ TÌM KIẾM SẢN PHẨM
    // ==========================================

    /**
     * Lấy danh sách sản phẩm theo bộ lọc tìm kiếm (từ khóa mã/tên, thương hiệu, trạng thái, khoảng giá).
     */
    public List<Product> findAll(String keyword, Integer brandId, Boolean status, java.math.BigDecimal minPrice, java.math.BigDecimal maxPrice) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT DISTINCT p FROM Product p " +
                    "LEFT JOIN FETCH p.thuongHieu " +
                    "LEFT JOIN FETCH p.chatLieu " +
                    "LEFT JOIN FETCH p.mucDich " +
                    "LEFT JOIN FETCH p.danhSachChiTiet " +
                    "WHERE 1=1 "
            );

            if (keyword != null && !keyword.trim().isEmpty()) {
                hql.append("AND (LOWER(p.maSP) LIKE :kw OR LOWER(p.tenSP) LIKE :kw) ");
            }
            if (brandId != null && brandId > 0) {
                hql.append("AND p.thuongHieu.thuongHieuID = :brandId ");
            }
            if (status != null) {
                hql.append("AND p.trangThai = :status ");
            }
            boolean hasMin = (minPrice != null && minPrice.compareTo(java.math.BigDecimal.ZERO) > 0);
            boolean hasMax = (maxPrice != null && maxPrice.compareTo(java.math.BigDecimal.ZERO) > 0);
            if (hasMin && hasMax) {
                hql.append("AND EXISTS (SELECT 1 FROM ProductDetail d WHERE d.sanPham = p AND d.giaBan >= :minPrice AND d.giaBan <= :maxPrice) ");
            } else if (hasMin) {
                hql.append("AND EXISTS (SELECT 1 FROM ProductDetail d WHERE d.sanPham = p AND d.giaBan >= :minPrice) ");
            } else if (hasMax) {
                hql.append("AND EXISTS (SELECT 1 FROM ProductDetail d WHERE d.sanPham = p AND d.giaBan <= :maxPrice) ");
            }

            hql.append("ORDER BY p.sanPhamID DESC");

            Query<Product> query = session.createQuery(hql.toString(), Product.class);

            if (keyword != null && !keyword.trim().isEmpty()) {
                query.setParameter("kw", "%" + keyword.trim().toLowerCase() + "%");
            }
            if (brandId != null && brandId > 0) {
                query.setParameter("brandId", brandId);
            }
            if (status != null) {
                query.setParameter("status", status);
            }
            if (hasMin) {
                query.setParameter("minPrice", minPrice);
            }
            if (hasMax) {
                query.setParameter("maxPrice", maxPrice);
            }

            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<Product> findAll(String keyword, Integer brandId, Boolean status) {
        return findAll(keyword, brandId, status, null, null);
    }

    /**
     * Lấy giá bán cao nhất hiện có trong toàn bộ biến thể sản phẩm (dùng cho thanh kéo khoảng giá).
     */
    public java.math.BigDecimal getMaxSellingPrice() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            java.math.BigDecimal max = session.createQuery(
                    "SELECT MAX(d.giaBan) FROM ProductDetail d",
                    java.math.BigDecimal.class
            ).uniqueResult();
            if (max == null || max.compareTo(new java.math.BigDecimal("5000000")) < 0) {
                return new java.math.BigDecimal("5000000");
            }
            return max;
        } catch (Exception e) {
            e.printStackTrace();
            return new java.math.BigDecimal("10000000");
        }
    }

    /**
     * Tìm sản phẩm theo ID (fetch đầy đủ thương hiệu, chất liệu, mục đích, danh sách chi tiết).
     */
    public Product findById(Integer id) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            Product p = session.createQuery(
                    "SELECT p FROM Product p " +
                    "LEFT JOIN FETCH p.thuongHieu " +
                    "LEFT JOIN FETCH p.chatLieu " +
                    "LEFT JOIN FETCH p.mucDich " +
                    "WHERE p.sanPhamID = :id",
                    Product.class
            ).setParameter("id", id).uniqueResult();

            if (p != null) {
                // Khởi tạo danh sách chi tiết trong session để tránh LazyInitializationException
                List<ProductDetail> details = session.createQuery(
                        "SELECT d FROM ProductDetail d " +
                        "LEFT JOIN FETCH d.mauSac " +
                        "LEFT JOIN FETCH d.kichCo " +
                        "LEFT JOIN FETCH d.deGiay " +
                        "WHERE d.sanPham.sanPhamID = :id",
                        ProductDetail.class
                ).setParameter("id", id).getResultList();
                p.setDanhSachChiTiet(details);
            }
            return p;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Tìm sản phẩm theo Mã sản phẩm.
     */
    public Product findByMaSP(String maSP) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT p FROM Product p WHERE p.maSP = :maSP",
                    Product.class
            ).setParameter("maSP", maSP).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Sinh mã sản phẩm tự động tăng dạng SP001, SP002, ...
     */
    public String generateNextMaSP() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            List<String> codes = session.createQuery(
                    "SELECT p.maSP FROM Product p WHERE p.maSP LIKE 'SP%'",
                    String.class
            ).getResultList();
            int maxNum = 0;
            for (String code : codes) {
                if (code != null && code.length() > 2) {
                    try {
                        int num = Integer.parseInt(code.substring(2).replaceAll("[^0-9]", ""));
                        if (num > maxNum) {
                            maxNum = num;
                        }
                    } catch (NumberFormatException ignored) {
                    }
                }
            }
            return String.format("SP%03d", maxNum + 1);
        } catch (Exception e) {
            e.printStackTrace();
            return "SP" + System.currentTimeMillis() % 10000;
        }
    }

    /**
     * Kiểm tra mã sản phẩm đã tồn tại hay chưa (loại trừ ID hiện tại khi cập nhật).
     */
    public boolean existsByMaSP(String maSP, Integer excludeId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            String hql = "SELECT COUNT(p) FROM Product p WHERE p.maSP = :maSP" +
                    (excludeId != null ? " AND p.sanPhamID != :excludeId" : "");
            Query<Long> query = session.createQuery(hql, Long.class)
                    .setParameter("maSP", maSP);
            if (excludeId != null) {
                query.setParameter("excludeId", excludeId);
            }
            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================
    // 2. THÊM, CẬP NHẬT, ĐỔI TRẠNG THÁI SẢN PHẨM
    // ==========================================

    public boolean save(Product product) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.persist(product);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public boolean update(Product product) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.merge(product);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public boolean toggleStatus(Integer id) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            Product p = session.get(Product.class, id);
            if (p != null) {
                p.setTrangThai(!Boolean.TRUE.equals(p.getTrangThai()));
                session.merge(p);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================
    // 3. QUẢN LÝ BIẾN THỂ & CHỈNH GIÁ
    // ==========================================

    /**
     * Chỉnh sửa nhanh giá bán và giá nhập cho tất cả biến thể của sản phẩm.
     */
    public boolean updatePriceForAllVariants(Integer sanPhamId, java.math.BigDecimal giaNhap, java.math.BigDecimal giaBan) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            String hql = "UPDATE ProductDetail d SET d.giaNhap = :giaNhap, d.giaBan = :giaBan WHERE d.sanPham.sanPhamID = :sanPhamId";
            session.createQuery(hql)
                    .setParameter("giaNhap", giaNhap)
                    .setParameter("giaBan", giaBan)
                    .setParameter("sanPhamId", sanPhamId)
                    .executeUpdate();
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Lấy dữ liệu thống kê sản phẩm tổng hợp.
     */
    public java.util.Map<String, Object> getProductStatistics() {
        java.util.Map<String, Object> stats = new java.util.HashMap<>();
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            // Tổng số sản phẩm
            Long total = session.createQuery("SELECT COUNT(p) FROM Product p", Long.class).getSingleResult();
            stats.put("totalProducts", total != null ? total : 0L);

            // Đang kinh doanh
            Long active = session.createQuery("SELECT COUNT(p) FROM Product p WHERE p.trangThai = true", Long.class).getSingleResult();
            stats.put("activeProducts", active != null ? active : 0L);

            // Ngừng kinh doanh
            Long inactive = session.createQuery("SELECT COUNT(p) FROM Product p WHERE p.trangThai = false", Long.class).getSingleResult();
            stats.put("inactiveProducts", inactive != null ? inactive : 0L);

            // Tổng tồn kho
            Long totalStock = session.createQuery("SELECT COALESCE(SUM(d.soLuongTon), 0) FROM ProductDetail d", Long.class).getSingleResult();
            stats.put("totalStock", totalStock != null ? totalStock : 0L);

            // Số biến thể sắp hết hàng hoặc hết hàng (tồn <= 5)
            Long lowStock = session.createQuery("SELECT COUNT(d) FROM ProductDetail d WHERE d.soLuongTon <= 5", Long.class).getSingleResult();
            stats.put("lowStockCount", lowStock != null ? lowStock : 0L);

            // Thống kê theo từng thương hiệu
            List<Object[]> brandStats = session.createQuery(
                    "SELECT b.tenThuongHieu, COUNT(p), COALESCE(SUM(d.soLuongTon), 0) " +
                    "FROM Brand b " +
                    "LEFT JOIN Product p ON p.thuongHieu = b " +
                    "LEFT JOIN ProductDetail d ON d.sanPham = p " +
                    "WHERE b.trangThai = true " +
                    "GROUP BY b.tenThuongHieu " +
                    "ORDER BY COUNT(p) DESC",
                    Object[].class
            ).getResultList();
            stats.put("brandStats", brandStats);

        } catch (Exception e) {
            e.printStackTrace();
        }
        return stats;
    }

    /**
     * Lấy danh sách biến thể của sản phẩm.
     */
    public List<ProductDetail> findDetailsByProductId(Integer productId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT d FROM ProductDetail d " +
                    "LEFT JOIN FETCH d.mauSac " +
                    "LEFT JOIN FETCH d.kichCo " +
                    "LEFT JOIN FETCH d.deGiay " +
                    "WHERE d.sanPham.sanPhamID = :productId " +
                    "ORDER BY d.spctID ASC",
                    ProductDetail.class
            ).setParameter("productId", productId).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public ProductDetail findDetailById(Integer spctId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery(
                    "SELECT d FROM ProductDetail d " +
                    "LEFT JOIN FETCH d.sanPham " +
                    "LEFT JOIN FETCH d.mauSac " +
                    "LEFT JOIN FETCH d.kichCo " +
                    "LEFT JOIN FETCH d.deGiay " +
                    "WHERE d.spctID = :spctId",
                    ProductDetail.class
            ).setParameter("spctId", spctId).uniqueResult();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Kiểm tra biến thể trùng lặp (cùng Sản phẩm, Màu sắc, Kích cỡ, Đế giày).
     */
    public boolean existsDetail(Integer sanPhamId, Integer mauSacId, Integer kichCoId, Integer deGiayId, Integer excludeSpctId) {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            StringBuilder hql = new StringBuilder(
                    "SELECT COUNT(d) FROM ProductDetail d " +
                    "WHERE d.sanPham.sanPhamID = :sanPhamId " +
                    "AND d.mauSac.mauSacID = :mauSacId " +
                    "AND d.kichCo.kichCoID = :kichCoId " +
                    "AND d.deGiay.deGiayID = :deGiayId "
            );
            if (excludeSpctId != null) {
                hql.append("AND d.spctID != :excludeSpctId ");
            }

            Query<Long> query = session.createQuery(hql.toString(), Long.class)
                    .setParameter("sanPhamId", sanPhamId)
                    .setParameter("mauSacId", mauSacId)
                    .setParameter("kichCoId", kichCoId)
                    .setParameter("deGiayId", deGiayId);

            if (excludeSpctId != null) {
                query.setParameter("excludeSpctId", excludeSpctId);
            }

            return query.getSingleResult() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean saveDetail(ProductDetail detail) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.persist(detail);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateDetail(ProductDetail detail) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            session.merge(detail);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public boolean toggleDetailStatus(Integer spctId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            tx = session.beginTransaction();
            ProductDetail d = session.get(ProductDetail.class, spctId);
            if (d != null) {
                d.setTrangThai(!Boolean.TRUE.equals(d.getTrangThai()));
                session.merge(d);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // ==========================================
    // 4. LẤY DANH MỤC THUỘC TÍNH CHO FORM
    // ==========================================

    public List<Brand> getAllBrands() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT b FROM Brand b WHERE b.trangThai = true ORDER BY b.tenThuongHieu ASC", Brand.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<Material> getAllMaterials() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT m FROM Material m WHERE m.trangThai = true ORDER BY m.tenChatLieu ASC", Material.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<UsagePurpose> getAllUsagePurposes() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT u FROM UsagePurpose u WHERE u.trangThai = true ORDER BY u.tenMucDich ASC", UsagePurpose.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<Color> getAllColors() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT c FROM Color c WHERE c.trangThai = true ORDER BY c.tenMau ASC", Color.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<Size> getAllSizes() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT s FROM Size s WHERE s.trangThai = true ORDER BY s.tenKichCo ASC", Size.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }

    public List<Sole> getAllSoles() {
        try (Session session = HibernateUtil.getFACTORY().openSession()) {
            return session.createQuery("SELECT sol FROM Sole sol WHERE sol.trangThai = true ORDER BY sol.tenDeGiay ASC", Sole.class).getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }
}
