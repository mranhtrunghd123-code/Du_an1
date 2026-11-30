package com.example.Shoe_Shop.service;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

public class EmailService {

    private final Properties mailProperties = new Properties();
    private String username;
    private String password;
    private String fromName;
    private String lastError;

    public EmailService() {
        loadConfig();
    }

    public String getLastError() {
        return lastError;
    }

    private void loadConfig() {
        mailProperties.clear();
        // Load cấu hình từ email.properties trong classpath
        try (InputStream is = getClass().getClassLoader().getResourceAsStream("email.properties")) {
            if (is != null) {
                mailProperties.load(is);
            }
        } catch (Exception e) {
            System.err.println("Không thể đọc email.properties, sử dụng cấu hình mặc định: " + e.getMessage());
        }

        // Đảm bảo các thuộc tính bắt buộc của SMTP
        if (!mailProperties.containsKey("mail.smtp.host")) {
            mailProperties.put("mail.smtp.host", "smtp.gmail.com");
        }
        if (!mailProperties.containsKey("mail.smtp.port")) {
            mailProperties.put("mail.smtp.port", "587");
        }
        if (!mailProperties.containsKey("mail.smtp.auth")) {
            mailProperties.put("mail.smtp.auth", "true");
        }
        if (!mailProperties.containsKey("mail.smtp.starttls.enable")) {
            mailProperties.put("mail.smtp.starttls.enable", "true");
        }
        if (!mailProperties.containsKey("mail.smtp.ssl.protocols")) {
            mailProperties.put("mail.smtp.ssl.protocols", "TLSv1.2");
        }
        if (!mailProperties.containsKey("mail.smtp.connectiontimeout")) {
            mailProperties.put("mail.smtp.connectiontimeout", "10000");
        }
        if (!mailProperties.containsKey("mail.smtp.timeout")) {
            mailProperties.put("mail.smtp.timeout", "10000");
        }

        // Lấy thông tin tài khoản (ưu tiên System Property -> Environment Variable -> file properties)
        this.username = getSetting("mail.username", "MAIL_USERNAME", "shoeshop.dev.contact@gmail.com");
        String rawPass = getSetting("mail.password", "MAIL_PASSWORD", "");
        // Tự động loại bỏ khoảng trắng trong Google App Password 16 ký tự (VD: "abcd efgh ijkl mnop")
        this.password = rawPass != null ? rawPass.replaceAll("\\s+", "") : "";
        this.fromName = getSetting("mail.from.name", "MAIL_FROM_NAME", "Shoe Shop System");
    }

    private String getSetting(String propKey, String envKey, String defaultVal) {
        String val = System.getProperty(propKey);
        if (val != null && !val.trim().isEmpty()) return val.trim();

        val = System.getenv(envKey);
        if (val != null && !val.trim().isEmpty()) return val.trim();

        val = mailProperties.getProperty(propKey);
        if (val != null && !val.trim().isEmpty()) return val.trim();

        return defaultVal;
    }

    /**
     * Gửi email thông báo mật khẩu mới cho người dùng qua giao thức SMTP Gmail
     * @param toEmail Địa chỉ email nhận (Gmail)
     * @param fullName Tên nhân viên / người dùng
     * @param newPassword Mật khẩu mới vừa được tạo
     * @return true nếu gửi thành công qua SMTP, false nếu có lỗi mạng / xác thực
     */
    public boolean sendNewPasswordEmail(String toEmail, String fullName, String newPassword) {
        if (toEmail == null || toEmail.trim().isEmpty()) {
            return false;
        }

        try {
            Session session = Session.getInstance(mailProperties, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(username, password);
                }
            });

            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(username, fromName, StandardCharsets.UTF_8.name()));
            message.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail.trim()));
            message.setSubject("[Shoe Shop] Mật khẩu mới cho tài khoản của bạn", StandardCharsets.UTF_8.name());

            String displayName = (fullName != null && !fullName.trim().isEmpty()) ? fullName.trim() : "Quý khách";

            String htmlContent = "<div style=\"font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e3e6f0; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.08);\">"
                    + "<div style=\"background: linear-gradient(135deg, #4e73df 0%, #224abe 100%); color: #ffffff; padding: 25px; text-align: center;\">"
                    + "  <h2 style=\"margin: 0; font-size: 26px; font-weight: bold; letter-spacing: 1px;\">SHOE SHOP</h2>"
                    + "  <p style=\"margin: 6px 0 0 0; opacity: 0.9; font-size: 14px;\">Hệ Thống Quản Lý Cửa Hàng Giày Thể Thao Cao Cấp</p>"
                    + "</div>"
                    + "<div style=\"padding: 30px; background-color: #ffffff; color: #333333; line-height: 1.6;\">"
                    + "  <p style=\"font-size: 16px; margin-top: 0;\">Xin chào <strong>" + displayName + "</strong>,</p>"
                    + "  <p>Hệ thống nhận được yêu cầu cấp lại mật khẩu cho tài khoản liên kết với địa chỉ Gmail và số điện thoại của bạn.</p>"
                    + "  <div style=\"background-color: #f8f9fc; border-left: 5px solid #4e73df; padding: 18px 22px; margin: 25px 0; border-radius: 6px;\">"
                    + "    <p style=\"margin: 0; color: #5a5c69; font-size: 13px; text-transform: uppercase; font-weight: bold;\">Mật khẩu đăng nhập mới:</p>"
                    + "    <h2 style=\"margin: 10px 0; color: #4e73df; font-size: 28px; letter-spacing: 2px;\">" + newPassword + "</h2>"
                    + "    <small style=\"color: #858796; display: block;\">Vui lòng sử dụng mật khẩu này để đăng nhập và đổi lại mật khẩu cá nhân trong hệ thống.</small>"
                    + "  </div>"
                    + "  <p style=\"font-size: 14px; color: #e74a3b;\"><i style=\"font-weight: bold;\">Lưu ý:</i> Tuyệt đối không chia sẻ mật khẩu này với bất kỳ ai để bảo vệ tài khoản của bạn.</p>"
                    + "  <div style=\"margin-top: 35px; padding-top: 20px; border-top: 1px solid #eeeeee; font-size: 13px; color: #888888; text-align: center;\">"
                    + "    &copy; 2026 Shoe Shop System. Tất cả các quyền được bảo lưu."
                    + "  </div>"
                    + "</div>"
                    + "</div>";

            message.setContent(htmlContent, "text/html; charset=UTF-8");

            Transport.send(message);
            System.out.println("Email mật khẩu mới đã được gửi thành công đến: " + toEmail);
            return true;
        } catch (Exception e) {
            System.err.println("Gặp sự cố khi gửi email qua SMTP: " + e.getMessage());
            return false;
        }
    }

    /**
     * Gửi hóa đơn điện tử bán hàng chi tiết về Gmail cho khách hàng
     * @param toEmail Địa chỉ email nhận (Gmail khách)
     * @param invoice Thông tin hóa đơn
     * @param details Danh sách chi tiết sản phẩm đã mua
     * @param payments Danh sách phương thức thanh toán
     * @return true nếu gửi thành công, false nếu có lỗi
     */
    public boolean sendInvoiceEmail(String toEmail,
                                    com.example.Shoe_Shop.entity.Invoice invoice,
                                    java.util.List<com.example.Shoe_Shop.entity.InvoiceDetail> details,
                                    java.util.List<com.example.Shoe_Shop.entity.Payment> payments) {
        this.lastError = null;
        loadConfig();
        if (toEmail == null || toEmail.trim().isEmpty() || invoice == null) {
            this.lastError = "Thiếu địa chỉ email nhận hoặc thông tin hóa đơn.";
            return false;
        }
        if (username == null || username.isEmpty() || password == null || password.isEmpty()
                || "xgpnqmrztdykabcd".equalsIgnoreCase(password)) {
            this.lastError = "Chưa cấu hình tài khoản Gmail / App Password thật trong email.properties.";
            return false;
        }

        try {
            Session session = Session.getInstance(mailProperties, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(username, password);
                }
            });

            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(username, fromName, StandardCharsets.UTF_8.name()));
            message.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail.trim()));
            message.setSubject("[Shoe Shop] Hóa đơn điện tử mua hàng - Mã: " + invoice.getMaHoaDon(), StandardCharsets.UTF_8.name());

            String customerName = (invoice.getKhachHang() != null && invoice.getKhachHang().getHoTen() != null)
                    ? invoice.getKhachHang().getHoTen() : "Quý khách";

            String cashierName = (invoice.getNhanVien() != null && invoice.getNhanVien().getHoTen() != null)
                    ? invoice.getNhanVien().getHoTen() : "Nhân viên bán hàng";

            java.text.DecimalFormat df = new java.text.DecimalFormat("#,###");

            // Tạo các dòng sản phẩm trong bảng HTML
            StringBuilder itemRows = new StringBuilder();
            if (details != null) {
                int stt = 1;
                for (com.example.Shoe_Shop.entity.InvoiceDetail d : details) {
                    String spName = (d.getSanPhamChiTiet() != null && d.getSanPhamChiTiet().getSanPham() != null)
                            ? d.getSanPhamChiTiet().getSanPham().getTenSP() : "Giày thể thao";
                    String color = (d.getSanPhamChiTiet() != null && d.getSanPhamChiTiet().getMauSac() != null)
                            ? d.getSanPhamChiTiet().getMauSac().getTenMau() : "-";
                    String size = (d.getSanPhamChiTiet() != null && d.getSanPhamChiTiet().getKichCo() != null)
                            ? d.getSanPhamChiTiet().getKichCo().getTenKichCo() : "-";

                    String donGiaStr = d.getDonGia() != null ? df.format(d.getDonGia()) : "0";
                    String thanhTienStr = d.getThanhTien() != null ? df.format(d.getThanhTien()) : "0";

                    itemRows.append("<tr style=\"border-bottom: 1px solid #eeeeee;\">")
                            .append("<td style=\"padding: 10px 8px; text-align: center;\">").append(stt++).append("</td>")
                            .append("<td style=\"padding: 10px 8px;\">")
                            .append("  <div style=\"font-weight: bold; color: #333;\">").append(spName).append("</div>")
                            .append("  <div style=\"font-size: 12px; color: #777;\">Màu: ").append(color).append(" | Size: ").append(size).append("</div>")
                            .append("</td>")
                            .append("<td style=\"padding: 10px 8px; text-align: center;\">").append(d.getSoLuong()).append("</td>")
                            .append("<td style=\"padding: 10px 8px; text-align: right;\">").append(donGiaStr).append(" đ</td>")
                            .append("<td style=\"padding: 10px 8px; text-align: right; font-weight: bold;\">").append(thanhTienStr).append(" đ</td>")
                            .append("</tr>");
                }
            }

            String tienHangStr = invoice.getTienHang() != null ? df.format(invoice.getTienHang()) : "0";
            String tienGiamStr = invoice.getTienGiam() != null ? df.format(invoice.getTienGiam()) : "0";
            String tongTienStr = invoice.getTongTien() != null ? df.format(invoice.getTongTien()) : "0";

            // Phương thức thanh toán
            StringBuilder pMethods = new StringBuilder();
            if (payments != null && !payments.isEmpty()) {
                for (com.example.Shoe_Shop.entity.Payment p : payments) {
                    if (p.getPhuongThuc() != null) {
                        pMethods.append(p.getPhuongThuc().getTenPhuongThuc()).append(" ");
                    }
                }
            } else {
                pMethods.append("Tiền mặt");
            }

            String htmlContent = "<div style=\"font-family: Arial, sans-serif; max-width: 650px; margin: 0 auto; border: 1px solid #e3e6f0; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.08);\">"
                    + "<div style=\"background: linear-gradient(135deg, #1cc88a 0%, #13855c 100%); color: #ffffff; padding: 25px; text-align: center;\">"
                    + "  <h2 style=\"margin: 0; font-size: 26px; font-weight: bold; letter-spacing: 1px;\">SHOE SHOP - RUNMAX</h2>"
                    + "  <p style=\"margin: 6px 0 0 0; opacity: 0.95; font-size: 14px;\">Hóa Đơn Điện Tử Bán Hàng Tại Quầy</p>"
                    + "</div>"
                    + "<div style=\"padding: 25px; background-color: #ffffff;\">"
                    + "  <div style=\"background: #f8f9fc; padding: 15px; border-radius: 6px; margin-bottom: 20px; font-size: 14px;\">"
                    + "    <table style=\"width: 100%; border-collapse: collapse;\">"
                    + "      <tr><td style=\"padding: 4px 0; color: #666;\">Mã hóa đơn:</td><td style=\"font-weight: bold; color: #4e73df;\">" + invoice.getMaHoaDon() + "</td></tr>"
                    + "      <tr><td style=\"padding: 4px 0; color: #666;\">Khách hàng:</td><td style=\"font-weight: bold;\">" + customerName + "</td></tr>"
                    + "      <tr><td style=\"padding: 4px 0; color: #666;\">Thu ngân:</td><td>" + cashierName + "</td></tr>"
                    + "      <tr><td style=\"padding: 4px 0; color: #666;\">Thời gian:</td><td>" + (invoice.getNgayTao() != null ? invoice.getNgayTao().toString() : "") + "</td></tr>"
                    + "      <tr><td style=\"padding: 4px 0; color: #666;\">Hình thức thanh toán:</td><td style=\"color: #1cc88a; font-weight: bold;\">" + pMethods.toString().trim() + "</td></tr>"
                    + "    </table>"
                    + "  </div>"
                    + "  <table style=\"width: 100%; border-collapse: collapse; font-size: 14px; margin-bottom: 20px;\">"
                    + "    <thead>"
                    + "      <tr style=\"background-color: #f1f3f9; border-bottom: 2px solid #e3e6f0; color: #4e73df;\">"
                    + "        <th style=\"padding: 10px 8px; text-align: center; width: 40px;\">#</th>"
                    + "        <th style=\"padding: 10px 8px; text-align: left;\">Sản phẩm</th>"
                    + "        <th style=\"padding: 10px 8px; text-align: center; width: 50px;\">SL</th>"
                    + "        <th style=\"padding: 10px 8px; text-align: right; width: 100px;\">Đơn giá</th>"
                    + "        <th style=\"padding: 10px 8px; text-align: right; width: 110px;\">Thành tiền</th>"
                    + "      </tr>"
                    + "    </thead>"
                    + "    <tbody>"
                    + itemRows.toString()
                    + "    </tbody>"
                    + "  </table>"
                    + "  <div style=\"border-top: 2px dashed #dddfeb; padding-top: 15px; margin-bottom: 25px;\">"
                    + "    <table style=\"width: 100%; font-size: 14px;\">"
                    + "      <tr><td style=\"text-align: right; padding: 4px 0; color: #666;\">Tiền hàng:</td><td style=\"text-align: right; font-weight: bold; width: 140px;\">" + tienHangStr + " đ</td></tr>"
                    + "      <tr><td style=\"text-align: right; padding: 4px 0; color: #e74a3b;\">Giảm giá voucher:</td><td style=\"text-align: right; font-weight: bold; color: #e74a3b;\">- " + tienGiamStr + " đ</td></tr>"
                    + "      <tr style=\"font-size: 17px;\"><td style=\"text-align: right; padding: 8px 0; font-weight: bold; color: #2e59d9;\">TỔNG CỘNG:</td><td style=\"text-align: right; font-weight: bold; color: #2e59d9;\">" + tongTienStr + " đ</td></tr>"
                    + "    </table>"
                    + "  </div>"
                    + "  <div style=\"background-color: #fcf8e3; border: 1px solid #faebcc; color: #8a6d3b; padding: 12px; border-radius: 6px; font-size: 13px; text-align: center;\">"
                    + "    <strong>Cảm ơn quý khách đã mua sắm tại Shoe Shop!</strong><br>Quý khách vui lòng giữ hóa đơn này để đổi size/đổi mẫu trong vòng 7 ngày kể từ ngày mua."
                    + "  </div>"
                    + "  <div style=\"margin-top: 25px; border-top: 1px solid #eeeeee; padding-top: 15px; font-size: 12px; color: #888; text-align: center;\">"
                    + "    Địa chỉ cửa hàng: Số 12 Nguyễn Trãi, Thanh Xuân, Hà Nội &bull; Hotline: 0912 345 678"
                    + "  </div>"
                    + "</div>"
                    + "</div>";

            message.setContent(htmlContent, "text/html; charset=UTF-8");

            Transport.send(message);
            System.out.println("Email hóa đơn điện tử đã gửi thành công đến: " + toEmail);
            return true;
        } catch (AuthenticationFailedException e) {
            this.lastError = "Xác thực Gmail thất bại (sai Gmail hoặc Mật khẩu ứng dụng 16 ký tự trong email.properties).";
            System.err.println("Gặp sự cố xác thực SMTP Gmail: " + e.getMessage());
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            this.lastError = "Lỗi gửi SMTP: " + e.getMessage();
            System.err.println("Gặp sự cố khi gửi email hóa đơn: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}
