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
}
