
package com.example.Shoe_Shop.utils;

import com.example.Shoe_Shop.entity.*;

import org.hibernate.SessionFactory;
import org.hibernate.boot.registry.StandardServiceRegistryBuilder;
import org.hibernate.cfg.Configuration;
import org.hibernate.cfg.Environment;
import org.hibernate.service.ServiceRegistry;

import java.util.Properties;

public class HibernateUtil {

    private static final SessionFactory FACTORY;

    static {
        ServiceRegistry registry = null;

        try {
            Configuration conf = new Configuration();

            Properties properties = new Properties();

            // =================================
            // 1. KẾT NỐI SQL SERVER
            // =================================

            properties.put(
                    Environment.DIALECT,
                    "org.hibernate.dialect.SQLServer2016Dialect"
            );

            properties.put(
                    Environment.DRIVER,
                    "com.microsoft.sqlserver.jdbc.SQLServerDriver"
            );

            properties.put(
                    Environment.URL,
                    "jdbc:sqlserver://localhost:1433;"
                            + "databaseName=dang_nhap;"
                            + "encrypt=true;"
                            + "trustServerCertificate=true;"
            );

            // Thay bằng tài khoản SQL Server thực tế
            properties.put(Environment.USER, "sa");
            properties.put(Environment.PASS, "12");

            // =================================
            // 2. CẤU HÌNH HIBERNATE
            // =================================

            properties.put(Environment.SHOW_SQL, "true");
            properties.put(Environment.FORMAT_SQL, "true");

            // Chỉ kiểm tra cấu trúc, không sửa database
            properties.put(Environment.HBM2DDL_AUTO, "validate");

            conf.setProperties(properties);

            // =================================
            // 3. ĐĂNG KÝ 20 ENTITY
            // =================================

            conf.addAnnotatedClass(Account.class);
            conf.addAnnotatedClass(Role.class);
            conf.addAnnotatedClass(Employee.class);
            conf.addAnnotatedClass(Customer.class);
            conf.addAnnotatedClass(CustomerAddress.class);

            conf.addAnnotatedClass(Product.class);
            conf.addAnnotatedClass(ProductDetail.class);
            conf.addAnnotatedClass(Brand.class);
            conf.addAnnotatedClass(Material.class);
            conf.addAnnotatedClass(Color.class);
            conf.addAnnotatedClass(Size.class);
            conf.addAnnotatedClass(Sole.class);
            conf.addAnnotatedClass(UsagePurpose.class);

            conf.addAnnotatedClass(Invoice.class);
            conf.addAnnotatedClass(InvoiceDetail.class);
            conf.addAnnotatedClass(Payment.class);
            conf.addAnnotatedClass(PaymentMethod.class);
            conf.addAnnotatedClass(DiscountVoucher.class);
            conf.addAnnotatedClass(InvoiceHistory.class);
            conf.addAnnotatedClass(InventoryHistory.class);

            // =================================
            // 4. KHỞI TẠO SESSION FACTORY
            // =================================

            registry = new StandardServiceRegistryBuilder()
                    .applySettings(conf.getProperties())
                    .build();

            FACTORY = conf.buildSessionFactory(registry);

            System.out.println("================================");
            System.out.println("HIBERNATE KHOI TAO THANH CONG");
            System.out.println("DATABASE: shoeShop");
            System.out.println("VALIDATE: SUCCESS");
            System.out.println("================================");

        } catch (Exception e) {

            if (registry != null) {
                StandardServiceRegistryBuilder.destroy(registry);
            }

            throw new ExceptionInInitializerError(e);
        }
    }

    // Lấy SessionFactory
    public static SessionFactory getFACTORY() {
        return FACTORY;
    }

    // Đóng SessionFactory
    public static void shutdown() {
        if (FACTORY != null && !FACTORY.isClosed()) {
            FACTORY.close();
        }
    }

    // Chạy kiểm tra
    public static void main(String[] args) {

        try {
            System.out.println("BAT DAU KIEM TRA HIBERNATE");

            System.out.println(getFACTORY());

        } finally {
            shutdown();
        }
    }
}
