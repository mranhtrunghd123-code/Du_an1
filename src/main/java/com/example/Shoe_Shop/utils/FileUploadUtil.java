// src/main/java/com/example/Shoe_Shop/utils/FileUploadUtil.java
// Java / FileUploadUtil / Jakarta Servlet 5.0 / Target: Webapp uploads
package com.example.Shoe_Shop.utils;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.List;

public class FileUploadUtil {

    private static final String UPLOAD_SUB_DIR = "uploads" + File.separator + "products";
    private static final String EMPLOYEE_AVATAR_SUB_DIR = "uploads" + File.separator + "employees";
    private static final List<String> ALLOWED_EXTENSIONS = Arrays.asList(".jpg", ".jpeg", ".png", ".webp", ".gif");

    /**
     * Luu file anh upload tu Part cua HttpServletRequest.
     * Tra ve ten file anh duoc luu (hoac null neu khong co file upload).
     */
    public static String saveProductImage(HttpServletRequest request, Part part, String baseCode) throws IOException {
        if (part == null || part.getSize() <= 0) {
            return null;
        }

        String submittedFileName = part.getSubmittedFileName();
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            return null;
        }

        // Lay duoi file
        String ext = "";
        int dotIndex = submittedFileName.lastIndexOf('.');
        if (dotIndex >= 0) {
            ext = submittedFileName.substring(dotIndex).toLowerCase();
        }

        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Dinh dang file khong hop le. Chi chap nhan jpg, jpeg, png, webp, gif.");
        }

        // Thu muc luu tru trong webapp
        String applicationPath = request.getServletContext().getRealPath("");
        String uploadPath = applicationPath + File.separator + UPLOAD_SUB_DIR;

        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // Dat ten file theo ma san pham de de quan ly
        String cleanCode = (baseCode != null ? baseCode.replaceAll("[^a-zA-Z0-9_-]", "") : "sp");
        String finalFileName = cleanCode + "_" + System.currentTimeMillis() + ext;

        Path targetFilePath = Paths.get(uploadPath, finalFileName);

        try (InputStream input = part.getInputStream()) {
            Files.copy(input, targetFilePath, StandardCopyOption.REPLACE_EXISTING);
        }

        return finalFileName;
    }

    /**
     * Lay duong dan hien thi anh. Neu khong co anh hoac file khong ton tai thi tra ve anh mac dinh.
     */
    public static String getImageUrl(HttpServletRequest request, String imageName) {
        if (imageName != null && !imageName.trim().isEmpty()) {
            String appPath = request.getServletContext().getRealPath("");
            File imgFile = new File(appPath + File.separator + UPLOAD_SUB_DIR + File.separator + imageName);
            if (imgFile.exists()) {
                return request.getContextPath() + "/uploads/products/" + imageName;
            }
        }
        return null;
    }

    public static String saveEmployeeAvatar(HttpServletRequest request, Part part, String employeeCode) throws IOException {
        if (part == null || part.getSize() <= 0) {
            return null;
        }
        String submittedFileName = part.getSubmittedFileName();
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            return null;
        }
        String ext = "";
        int dotIndex = submittedFileName.lastIndexOf('.');
        if (dotIndex >= 0) {
            ext = submittedFileName.substring(dotIndex).toLowerCase();
        }
        if (!ALLOWED_EXTENSIONS.contains(ext)) {
            throw new IllegalArgumentException("Định dạng ảnh không hợp lệ. Chỉ chấp nhận jpg, jpeg, png, webp, gif.");
        }
        String cleanCode = (employeeCode != null ? employeeCode.replaceAll("[^a-zA-Z0-9_-]", "") : "nv");
        String appPath = request.getServletContext().getRealPath("");
        File uploadDir = new File(appPath + File.separator + EMPLOYEE_AVATAR_SUB_DIR);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }
        for (String oldExt : ALLOWED_EXTENSIONS) {
            File oldFile = new File(uploadDir, cleanCode + oldExt);
            if (oldFile.exists()) {
                oldFile.delete();
            }
        }
        String finalFileName = cleanCode + ext;
        Path targetFilePath = Paths.get(uploadDir.getAbsolutePath(), finalFileName);
        try (InputStream input = part.getInputStream()) {
            Files.copy(input, targetFilePath, StandardCopyOption.REPLACE_EXISTING);
        }
        return finalFileName;
    }

    public static String getEmployeeAvatarUrl(HttpServletRequest request, String employeeCode) {
        if (employeeCode == null || employeeCode.trim().isEmpty()) {
            return null;
        }
        String cleanCode = employeeCode.replaceAll("[^a-zA-Z0-9_-]", "");
        String appPath = request.getServletContext().getRealPath("");
        if (appPath == null) {
            return null;
        }
        File uploadDir = new File(appPath + File.separator + EMPLOYEE_AVATAR_SUB_DIR);
        for (String ext : ALLOWED_EXTENSIONS) {
            File imgFile = new File(uploadDir, cleanCode + ext);
            if (imgFile.exists()) {
                return request.getContextPath() + "/uploads/employees/" + cleanCode + ext;
            }
        }
        return null;
    }
}
