package com.example.Shoe_Shop.utils;

import java.io.*;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;
import java.util.regex.Pattern;

public class StoreConfig {

    public static final String STORE_NAME = "SHOE SHOP - RUNMAX";
    public static final String STORE_PHONE = "0988.888.999";
    public static final String STORE_ADDRESS = "123 Cầu Giấy, Hà Nội";

    // Cấu hình ngân hàng mặc định của shop (đặt sẵn theo tài khoản thực tế của bạn)
    public static String BANK_NAME = "Vietcombank (Ngân hàng TMCP Ngoại thương Việt Nam)";
    public static String BANK_SHORT_NAME = "VCB";
    public static String BANK_ACCOUNT_NO = "9374103939";
    public static String BANK_ACCOUNT_NAME = "PHAN NGOC TRUNG";

    private static final String CONFIG_FILE_PATH = "C:/Users/Admin/.gemini/antigravity/bank-config.properties";

    // Bảng tra cứu mã BIN ngân hàng chuẩn NAPAS 247
    private static final Map<String, String> BANK_BIN_MAP = new HashMap<>();

    static {
        BANK_BIN_MAP.put("VCB", "970436");
        BANK_BIN_MAP.put("VIETCOMBANK", "970436");
        BANK_BIN_MAP.put("MB", "970422");
        BANK_BIN_MAP.put("MBBANK", "970422");
        BANK_BIN_MAP.put("TCB", "970407");
        BANK_BIN_MAP.put("TECHCOMBANK", "970407");
        BANK_BIN_MAP.put("CTG", "970415");
        BANK_BIN_MAP.put("VIETINBANK", "970415");
        BANK_BIN_MAP.put("BIDV", "970418");
        BANK_BIN_MAP.put("VBA", "970405");
        BANK_BIN_MAP.put("AGRIBANK", "970405");
        BANK_BIN_MAP.put("VPB", "970432");
        BANK_BIN_MAP.put("VPBANK", "970432");
        BANK_BIN_MAP.put("ACB", "970416");
        BANK_BIN_MAP.put("TPB", "970423");
        BANK_BIN_MAP.put("TPBANK", "970423");
        BANK_BIN_MAP.put("HDB", "970437");
        BANK_BIN_MAP.put("HDBANK", "970437");
        BANK_BIN_MAP.put("STB", "970403");
        BANK_BIN_MAP.put("SACOMBANK", "970403");
        BANK_BIN_MAP.put("VIB", "970441");
        BANK_BIN_MAP.put("SHB", "970443");
        BANK_BIN_MAP.put("OCB", "970448");
        BANK_BIN_MAP.put("MSB", "970426");

        loadConfig();
    }

    public static String removeAccents(String text) {
        if (text == null) return "";
        String nfd = Normalizer.normalize(text, Normalizer.Form.NFD);
        Pattern pattern = Pattern.compile("\\p{InCombiningDiacriticalMarks}+");
        return pattern.matcher(nfd).replaceAll("").replace('Đ', 'D').replace('đ', 'd').toUpperCase().trim();
    }

    public static String getBankBin() {
        if (BANK_SHORT_NAME != null) {
            String upper = BANK_SHORT_NAME.trim().toUpperCase();
            if (BANK_BIN_MAP.containsKey(upper)) {
                return BANK_BIN_MAP.get(upper);
            }
        }
        if (BANK_NAME != null) {
            String upper = BANK_NAME.trim().toUpperCase();
            for (Map.Entry<String, String> entry : BANK_BIN_MAP.entrySet()) {
                if (upper.contains(entry.getKey())) {
                    return entry.getValue();
                }
            }
        }
        return "970436"; // Mặc định Vietcombank
    }

    public static void updateBankConfig(String bankName, String bankShortName, String accountNo, String accountName) {
        if (bankName != null && !bankName.trim().isEmpty()) {
            BANK_NAME = bankName.trim();
        }
        if (bankShortName != null && !bankShortName.trim().isEmpty()) {
            BANK_SHORT_NAME = bankShortName.trim().toUpperCase();
        }
        if (accountNo != null && !accountNo.trim().isEmpty()) {
            BANK_ACCOUNT_NO = accountNo.trim();
        }
        if (accountName != null && !accountName.trim().isEmpty()) {
            BANK_ACCOUNT_NAME = removeAccents(accountName);
        }
        saveConfig();
    }

    public static void saveConfig() {
        try {
            File file = new File(CONFIG_FILE_PATH);
            file.getParentFile().mkdirs();
            Properties props = new Properties();
            props.setProperty("bankName", BANK_NAME);
            props.setProperty("bankShortName", BANK_SHORT_NAME);
            props.setProperty("bankAccountNo", BANK_ACCOUNT_NO);
            props.setProperty("bankAccountName", BANK_ACCOUNT_NAME);
            try (FileOutputStream fos = new FileOutputStream(file)) {
                props.store(fos, "Shoe Shop Bank Config");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static void loadConfig() {
        try {
            File file = new File(CONFIG_FILE_PATH);
            if (file.exists()) {
                Properties props = new Properties();
                try (FileInputStream fis = new FileInputStream(file)) {
                    props.load(fis);
                    BANK_NAME = props.getProperty("bankName", BANK_NAME);
                    BANK_SHORT_NAME = props.getProperty("bankShortName", BANK_SHORT_NAME);
                    BANK_ACCOUNT_NO = props.getProperty("bankAccountNo", BANK_ACCOUNT_NO);
                    BANK_ACCOUNT_NAME = removeAccents(props.getProperty("bankAccountName", BANK_ACCOUNT_NAME));
                }
            } else {
                saveConfig();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Sinh link ảnh mã VietQR chuẩn xác nhất.
     * Sử dụng định danh BIN ngân hàng (VD: 970436 cho Vietcombank) để đảm bảo 100% app ngân hàng nhận diện được.
     */
    public static String generateVietQrUrl(long amount, String content) {
        String bin = getBankBin();
        String accNo = (BANK_ACCOUNT_NO != null) ? BANK_ACCOUNT_NO.trim() : "9374103939";
        String cleanName = removeAccents(BANK_ACCOUNT_NAME);
        String encodedAccountName = "";
        String encodedContent = "";
        try {
            encodedAccountName = URLEncoder.encode(cleanName, StandardCharsets.UTF_8);
            encodedContent = URLEncoder.encode(content != null && !content.trim().isEmpty() ? content.trim() : "THANH TOAN", StandardCharsets.UTF_8);
        } catch (Exception ignored) {}

        // Template qr_only giúp mã QR to rõ nhất, vừa vặn khung 140x140 để khách quét cực nhạy
        return String.format(
                "https://img.vietqr.io/image/%s-%s-qr_only.png?amount=%d&addInfo=%s&accountName=%s",
                bin, accNo, amount, encodedContent, encodedAccountName
        );
    }

    /**
     * Tạo chuỗi dữ liệu chuẩn EMVCo VietQR (NAPAS 247) hoàn chỉnh.
     * Dùng làm fallback độc lập 100% offline nếu đường truyền tới img.vietqr.io bị chậm,
     * đảm bảo khi quét mã QR này, ứng dụng Vietcombank hoặc bất kỳ ngân hàng nào đều nhảy đúng STK và số tiền!
     */
    public static String buildEmvCoString(long amount, String content) {
        String bin = getBankBin();
        String accNo = (BANK_ACCOUNT_NO != null) ? BANK_ACCOUNT_NO.trim() : "9374103939";
        String memo = (content != null && !content.trim().isEmpty()) ? content.trim() : "THANH TOAN";

        // Tag 38: Merchant Account Information
        // Subtag 00: GUID = A000000727
        String guid = "0010A000000727";
        // Subtag 01: Beneficiary info (Subtag 00: BIN, Subtag 01: AccNo)
        String subBin = "00" + String.format("%02d", bin.length()) + bin;
        String subAcc = "01" + String.format("%02d", accNo.length()) + accNo;
        String beneficiary = subBin + subAcc;
        String sub01 = "01" + String.format("%02d", beneficiary.length()) + beneficiary;
        // Subtag 02: Service code QRIBFTTA
        String sub02 = "0208QRIBFTTA";

        String tag38Val = guid + sub01 + sub02;
        String tag38 = "38" + String.format("%02d", tag38Val.length()) + tag38Val;

        // Tag 54: Amount
        String amtStr = String.valueOf(amount);
        String tag54 = (amount > 0) ? ("54" + String.format("%02d", amtStr.length()) + amtStr) : "";

        // Tag 62: Additional data (Memo)
        String sub08 = "08" + String.format("%02d", memo.length()) + memo;
        String tag62 = "62" + String.format("%02d", sub08.length()) + sub08;

        String raw = "000201" + // Payload Format Indicator
                "010212" + // Point of Initiation (12: dynamic)
                tag38 +
                "5303704" + // Currency: VND (704)
                tag54 +
                "5802VN" + // Country Code: VN
                tag62 +
                "6304"; // CRC placeholder

        String crc = calculateCrc16(raw);
        return raw + crc;
    }

    /**
     * Tính mã CRC16-CCITT chuẩn EMVCo (Polynomial: 0x1021, Initial: 0xFFFF)
     */
    private static String calculateCrc16(String str) {
        int crc = 0xFFFF;
        int polynomial = 0x1021;
        byte[] bytes = str.getBytes(StandardCharsets.US_ASCII);
        for (byte b : bytes) {
            for (int i = 0; i < 8; i++) {
                boolean bit = ((b >> (7 - i) & 1) == 1);
                boolean c15 = ((crc >> 15 & 1) == 1);
                crc <<= 1;
                if (c15 ^ bit) {
                    crc ^= polynomial;
                }
            }
        }
        crc &= 0xFFFF;
        return String.format("%04X", crc);
    }
}
