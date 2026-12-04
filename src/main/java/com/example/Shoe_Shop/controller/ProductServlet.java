// src/main/java/com/example/Shoe_Shop/controller/ProductServlet.java
// Java / ProductServlet / Jakarta Servlet 5.0 / Target: /admin/products
package com.example.Shoe_Shop.controller;

import com.example.Shoe_Shop.entity.*;
import com.example.Shoe_Shop.service.ProductService;
import com.example.Shoe_Shop.utils.FileUploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet(name = "ProductServlet", urlPatterns = {"/admin/products", "/admin/products/*"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class ProductServlet extends HttpServlet {

    private final ProductService productService = new ProductService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "add":
                    showAddForm(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "toggle":
                    handleToggleStatus(request, response);
                    break;
                case "detail":
                    showProductDetail(request, response);
                    break;
                case "toggle-detail":
                    handleToggleDetailStatus(request, response);
                    break;
                case "list":
                default:
                    listProducts(request, response);
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Đã xảy ra lỗi: " + e.getMessage());
            listProducts(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "add":
                    handleAddProduct(request, response);
                    break;
                case "edit":
                    handleEditProduct(request, response);
                    break;
                case "add-detail":
                    handleAddDetail(request, response);
                    break;
                case "edit-detail":
                    handleEditDetail(request, response);
                    break;
                case "quick-price":
                    handleQuickUpdatePrice(request, response);
                    break;
                case "upload-image":
                    handleUploadProductImage(request, response);
                    break;
                case "adjust-stock":
                    handleAdjustStock(request, response);
                    break;
                default:
                    response.sendRedirect(request.getContextPath() + "/admin/products");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            String redirectUrl = request.getContextPath() + "/admin/products?error="
                    + URLEncoder.encode(e.getMessage() != null ? e.getMessage() : "Lỗi xử lý yêu cầu", StandardCharsets.UTF_8);
            response.sendRedirect(redirectUrl);
        }
    }

    // ==========================================
    // GET ACTIONS
    // ==========================================

    private void listProducts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String brandIdStr = request.getParameter("brandId");
        String statusStr = request.getParameter("status");
        String priceRange = request.getParameter("priceRange");
        String minPriceStr = request.getParameter("minPrice");
        String maxPriceStr = request.getParameter("maxPrice");

        Integer brandId = (brandIdStr != null && !brandIdStr.isEmpty()) ? Integer.parseInt(brandIdStr) : null;
        Boolean status = null;
        if ("1".equals(statusStr)) status = true;
        else if ("0".equals(statusStr)) status = false;

        BigDecimal rawMaxPrice = productService.getMaxSellingPrice();
        long maxPriceLong = rawMaxPrice != null ? rawMaxPrice.longValue() : 10000000L;
        // Làm tròn lên bội số 100.000đ (hoặc 1.000.000đ nếu >= 10 triệu) cho thanh kéo mượt
        long stepUnit = (maxPriceLong >= 10000000L) ? 1000000L : 100000L;
        long catalogMaxPrice = ((maxPriceLong + stepUnit - 1) / stepUnit) * stepUnit;
        if (catalogMaxPrice < 5000000L) catalogMaxPrice = 5000000L;

        BigDecimal minPrice = null;
        BigDecimal maxPrice = null;

        // Xử lý khoảng giá chọn sẵn hoặc kéo thanh trượt
        if ("1".equals(priceRange)) {
            maxPrice = new BigDecimal("1000000");
        } else if ("2".equals(priceRange)) {
            minPrice = new BigDecimal("1000000");
            maxPrice = new BigDecimal("2000000");
        } else if ("3".equals(priceRange)) {
            minPrice = new BigDecimal("2000000");
            maxPrice = new BigDecimal("3000000");
        } else if ("4".equals(priceRange)) {
            minPrice = new BigDecimal("3000000");
        } else {
            try {
                if (minPriceStr != null && !minPriceStr.trim().isEmpty()) {
                    BigDecimal parsedMin = new BigDecimal(minPriceStr.trim());
                    if (parsedMin.compareTo(BigDecimal.ZERO) > 0) {
                        minPrice = parsedMin;
                    }
                }
                if (maxPriceStr != null && !maxPriceStr.trim().isEmpty()) {
                    BigDecimal parsedMax = new BigDecimal(maxPriceStr.trim());
                    if (parsedMax.longValue() > 0 && parsedMax.longValue() < catalogMaxPrice) {
                        maxPrice = parsedMax;
                    }
                }
            } catch (NumberFormatException ignored) {}
        }

        List<Product> products = productService.getAllProducts(keyword, brandId, status, minPrice, maxPrice);
        List<Brand> brands = productService.getAllBrands();
        java.util.Map<String, Object> stats = productService.getProductStatistics();
        loadCategoryAttributes(request);

        request.setAttribute("products", products);
        request.setAttribute("brands", brands);
        request.setAttribute("stats", stats);
        request.setAttribute("catalogMaxPrice", catalogMaxPrice);
        request.setAttribute("selectedKeyword", keyword);
        request.setAttribute("selectedBrandId", brandId);
        request.setAttribute("selectedStatus", statusStr);
        request.setAttribute("selectedPriceRange", priceRange);
        request.setAttribute("selectedMinPrice", minPrice != null ? minPrice.longValue() : 0L);
        request.setAttribute("selectedMaxPrice", maxPrice != null ? maxPrice.longValue() : catalogMaxPrice);

        request.getRequestDispatcher("/WEB-INF/views/admin/product/list.jsp").forward(request, response);
    }

    private void handleQuickUpdatePrice(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int sanPhamId = Integer.parseInt(request.getParameter("sanPhamID"));
        BigDecimal giaNhap = new BigDecimal(request.getParameter("giaNhap").trim());
        BigDecimal giaBan = new BigDecimal(request.getParameter("giaBan").trim());

        productService.updatePriceForAllVariants(sanPhamId, giaNhap, giaBan);

        response.sendRedirect(request.getContextPath() + "/admin/products?success="
                + URLEncoder.encode("Cập nhật giá sản phẩm thành công cho tất cả các biến thể!", StandardCharsets.UTF_8));
    }

    private void handleUploadProductImage(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int productId = Integer.parseInt(request.getParameter("sanPhamID"));
        Product product = productService.getProductById(productId);
        if (product == null) {
            throw new IllegalArgumentException("Không tìm thấy sản phẩm.");
        }

        Part filePart = request.getPart("imageFile");
        if (filePart != null && filePart.getSize() > 0) {
            String savedFileName = FileUploadUtil.saveProductImage(request, filePart, product.getMaSP());
            product.setHinhAnh(savedFileName);
            productService.updateProduct(product);
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?action=detail&id=" + productId + "&success="
                + URLEncoder.encode("Cập nhật ảnh sản phẩm thành công!", StandardCharsets.UTF_8));
    }

    private void handleAdjustStock(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int spctId = Integer.parseInt(request.getParameter("spctID"));
        int productId = Integer.parseInt(request.getParameter("sanPhamID"));
        int adjustment = Integer.parseInt(request.getParameter("adjustment").trim());

        ProductDetail detail = productService.getDetailById(spctId);
        if (detail != null) {
            int currentStock = detail.getSoLuongTon() != null ? detail.getSoLuongTon() : 0;
            int newStock = Math.max(0, currentStock + adjustment);
            detail.setSoLuongTon(newStock);
            productService.updateProductDetail(detail);
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?action=detail&id=" + productId + "&success="
                + URLEncoder.encode("Điều chỉnh số lượng tồn kho thành công!", StandardCharsets.UTF_8));
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        loadCategoryAttributes(request);
        request.setAttribute("nextMaSP", productService.generateNextMaSP());
        request.setAttribute("isEdit", false);
        request.getRequestDispatcher("/WEB-INF/views/admin/product/form.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        int id = Integer.parseInt(idStr);
        Product product = productService.getProductById(id);
        if (product == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error="
                    + URLEncoder.encode("Không tìm thấy sản phẩm", StandardCharsets.UTF_8));
            return;
        }

        loadCategoryAttributes(request);

        BigDecimal currentGiaNhap = null;
        BigDecimal currentGiaBan = null;
        List<ProductDetail> details = productService.getProductDetails(id);
        if (details != null && !details.isEmpty()) {
            currentGiaNhap = details.get(0).getGiaNhap();
            currentGiaBan = details.get(0).getGiaBan();
        }

        request.setAttribute("product", product);
        request.setAttribute("currentGiaNhap", currentGiaNhap);
        request.setAttribute("currentGiaBan", currentGiaBan);
        request.setAttribute("isEdit", true);
        request.getRequestDispatcher("/WEB-INF/views/admin/product/form.jsp").forward(request, response);
    }

    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            int id = Integer.parseInt(idStr);
            productService.toggleProductStatus(id);
        }
        response.sendRedirect(request.getContextPath() + "/admin/products?success="
                + URLEncoder.encode("Đã thay đổi trạng thái sản phẩm thành công", StandardCharsets.UTF_8));
    }

    private void showProductDetail(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        int productId = Integer.parseInt(idStr);
        Product product = productService.getProductById(productId);
        if (product == null) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error="
                    + URLEncoder.encode("Sản phẩm không tồn tại", StandardCharsets.UTF_8));
            return;
        }

        List<ProductDetail> details = productService.getProductDetails(productId);
        List<Color> colors = productService.getAllColors();
        List<Size> sizes = productService.getAllSizes();
        List<Sole> soles = productService.getAllSoles();

        int totalStock = 0;
        for (ProductDetail d : details) {
            if (d.getSoLuongTon() != null) {
                totalStock += d.getSoLuongTon();
            }
        }

        request.setAttribute("product", product);
        request.setAttribute("details", details);
        request.setAttribute("totalStock", totalStock);
        request.setAttribute("colors", colors);
        request.setAttribute("sizes", sizes);
        request.setAttribute("soles", soles);

        request.getRequestDispatcher("/WEB-INF/views/admin/product/detail.jsp").forward(request, response);
    }

    private void handleToggleDetailStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String spctIdStr = request.getParameter("id");
        String productIdStr = request.getParameter("productId");

        if (spctIdStr != null && !spctIdStr.isEmpty()) {
            int spctId = Integer.parseInt(spctIdStr);
            productService.toggleDetailStatus(spctId);
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?action=detail&id=" + productIdStr + "&success="
                + URLEncoder.encode("Cập nhật trạng thái biến thể thành công", StandardCharsets.UTF_8));
    }

    // ==========================================
    // POST ACTIONS
    // ==========================================

    private void handleAddProduct(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        String maSP = request.getParameter("maSP");
        String tenSP = request.getParameter("tenSP");
        String moTa = request.getParameter("moTa");
        String brandIdStr = request.getParameter("thuongHieuID");
        String materialIdStr = request.getParameter("chatLieuID");
        String purposeIdStr = request.getParameter("mucDichID");
        String trangThaiStr = request.getParameter("trangThai");

        Product product = new Product();
        // Tự động sinh mã sản phẩm tăng dần để tránh trùng lặp
        String autoMaSP = (maSP != null && !maSP.trim().isEmpty()) ? maSP.trim().toUpperCase() : productService.generateNextMaSP();
        if (productService.getProductByMaSP(autoMaSP) != null) {
            autoMaSP = productService.generateNextMaSP();
        }
        product.setMaSP(autoMaSP);
        product.setTenSP(tenSP != null ? tenSP.trim() : "");
        product.setMoTa(moTa != null ? moTa.trim() : "");
        product.setTrangThai("1".equals(trangThaiStr));

        Brand brand = new Brand();
        brand.setThuongHieuID(Integer.parseInt(brandIdStr));
        product.setThuongHieu(brand);

        Material material = new Material();
        material.setChatLieuID(Integer.parseInt(materialIdStr));
        product.setChatLieu(material);

        int purposeId = 1;
        if (purposeIdStr != null && !purposeIdStr.trim().isEmpty()) {
            try {
                purposeId = Integer.parseInt(purposeIdStr.trim());
            } catch (Exception ignored) {}
        }
        UsagePurpose purpose = new UsagePurpose();
        purpose.setMucDichID(purposeId);
        product.setMucDich(purpose);

        // Upload anh neu co
        Part filePart = request.getPart("imageFile");
        if (filePart != null && filePart.getSize() > 0) {
            String savedFileName = FileUploadUtil.saveProductImage(request, filePart, product.getMaSP());
            product.setHinhAnh(savedFileName);
        }

        productService.createProduct(product);

        // Khởi tạo biến thể và giá ban đầu nếu người dùng nhập
        String giaBanStr = request.getParameter("giaBan");
        String giaNhapStr = request.getParameter("giaNhap");
        String mauSacIdStr = request.getParameter("mauSacID");
        String kichCoIdStr = request.getParameter("kichCoID");
        String deGiayIdStr = request.getParameter("deGiayID");
        String soLuongTonStr = request.getParameter("soLuongTon");

        if (giaBanStr != null && !giaBanStr.trim().isEmpty()
                && mauSacIdStr != null && !mauSacIdStr.trim().isEmpty()
                && kichCoIdStr != null && !kichCoIdStr.trim().isEmpty()
                && deGiayIdStr != null && !deGiayIdStr.trim().isEmpty()) {
            try {
                BigDecimal giaBan = new BigDecimal(giaBanStr.trim());
                BigDecimal giaNhap = (giaNhapStr != null && !giaNhapStr.trim().isEmpty()) 
                        ? new BigDecimal(giaNhapStr.trim()) : BigDecimal.ZERO;
                int soLuongTon = (soLuongTonStr != null && !soLuongTonStr.trim().isEmpty()) 
                        ? Integer.parseInt(soLuongTonStr.trim()) : 10;

                ProductDetail detail = new ProductDetail();
                detail.setSanPham(product);

                Color c = new Color();
                c.setMauSacID(Integer.parseInt(mauSacIdStr));
                detail.setMauSac(c);

                Size s = new Size();
                s.setKichCoID(Integer.parseInt(kichCoIdStr));
                detail.setKichCo(s);

                Sole sol = new Sole();
                sol.setDeGiayID(Integer.parseInt(deGiayIdStr));
                detail.setDeGiay(sol);

                detail.setGiaNhap(giaNhap);
                detail.setGiaBan(giaBan);
                detail.setSoLuongTon(soLuongTon);
                detail.setTrangThai(true);

                productService.createProductDetail(detail);
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?success="
                + URLEncoder.encode("Thêm sản phẩm mới và thiết lập giá thành công!", StandardCharsets.UTF_8));
    }

    private void handleEditProduct(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int id = Integer.parseInt(request.getParameter("sanPhamID"));
        Product product = productService.getProductById(id);
        if (product == null) {
            throw new IllegalArgumentException("Sản phẩm không tồn tại để cập nhật.");
        }

        String maSP = request.getParameter("maSP");
        String tenSP = request.getParameter("tenSP");
        String moTa = request.getParameter("moTa");
        String brandIdStr = request.getParameter("thuongHieuID");
        String materialIdStr = request.getParameter("chatLieuID");
        String purposeIdStr = request.getParameter("mucDichID");
        String trangThaiStr = request.getParameter("trangThai");

        product.setMaSP(maSP != null ? maSP.trim().toUpperCase() : "");
        product.setTenSP(tenSP != null ? tenSP.trim() : "");
        product.setMoTa(moTa != null ? moTa.trim() : "");
        product.setTrangThai("1".equals(trangThaiStr));

        Brand brand = new Brand();
        brand.setThuongHieuID(Integer.parseInt(brandIdStr));
        product.setThuongHieu(brand);

        Material material = new Material();
        material.setChatLieuID(Integer.parseInt(materialIdStr));
        product.setChatLieu(material);

        int purposeId = 1;
        if (purposeIdStr != null && !purposeIdStr.trim().isEmpty()) {
            try {
                purposeId = Integer.parseInt(purposeIdStr.trim());
            } catch (Exception ignored) {}
        } else if (product.getMucDich() != null && product.getMucDich().getMucDichID() != null) {
            purposeId = product.getMucDich().getMucDichID();
        }
        UsagePurpose purpose = new UsagePurpose();
        purpose.setMucDichID(purposeId);
        product.setMucDich(purpose);

        // Upload anh moi neu co
        Part filePart = request.getPart("imageFile");
        if (filePart != null && filePart.getSize() > 0) {
            String savedFileName = FileUploadUtil.saveProductImage(request, filePart, product.getMaSP());
            product.setHinhAnh(savedFileName);
        }

        productService.updateProduct(product);

        // Chỉnh sửa giá nhập & giá bán đồng bộ nếu có nhập
        String giaBanStr = request.getParameter("giaBan");
        String giaNhapStr = request.getParameter("giaNhap");
        if (giaBanStr != null && !giaBanStr.trim().isEmpty()) {
            try {
                BigDecimal giaBan = new BigDecimal(giaBanStr.trim());
                BigDecimal giaNhap = (giaNhapStr != null && !giaNhapStr.trim().isEmpty()) 
                        ? new BigDecimal(giaNhapStr.trim()) : BigDecimal.ZERO;
                productService.updatePriceForAllVariants(product.getSanPhamID(), giaNhap, giaBan);
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?success="
                + URLEncoder.encode("Cập nhật thông tin và giá sản phẩm '" + product.getTenSP() + "' thành công!", StandardCharsets.UTF_8));
    }

    private void handleAddDetail(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int sanPhamId = Integer.parseInt(request.getParameter("sanPhamID"));
        int mauSacId = Integer.parseInt(request.getParameter("mauSacID"));
        int kichCoId = Integer.parseInt(request.getParameter("kichCoID"));
        int deGiayId = Integer.parseInt(request.getParameter("deGiayID"));

        BigDecimal giaNhap = new BigDecimal(request.getParameter("giaNhap").trim());
        BigDecimal giaBan = new BigDecimal(request.getParameter("giaBan").trim());
        int soLuongTon = Integer.parseInt(request.getParameter("soLuongTon").trim());
        boolean trangThai = "1".equals(request.getParameter("trangThai"));

        Product product = productService.getProductById(sanPhamId);
        if (product == null) {
            throw new IllegalArgumentException("Sản phẩm không hợp lệ.");
        }

        ProductDetail detail = new ProductDetail();
        detail.setSanPham(product);

        Color color = new Color();
        color.setMauSacID(mauSacId);
        detail.setMauSac(color);

        Size size = new Size();
        size.setKichCoID(kichCoId);
        detail.setKichCo(size);

        Sole sole = new Sole();
        sole.setDeGiayID(deGiayId);
        detail.setDeGiay(sole);

        detail.setGiaNhap(giaNhap);
        detail.setGiaBan(giaBan);
        detail.setSoLuongTon(soLuongTon);
        detail.setTrangThai(trangThai);

        if (request.getContentType() != null && request.getContentType().toLowerCase().startsWith("multipart/")) {
            Part filePart = request.getPart("detailImageFile");
            if (filePart != null && filePart.getSize() > 0) {
                String baseCode = (product.getMaSP() != null && !product.getMaSP().isEmpty()) ? product.getMaSP() + "_CT" : "SP_" + sanPhamId + "_CT";
                String savedFileName = FileUploadUtil.saveProductImage(request, filePart, baseCode);
                detail.setHinhAnh(savedFileName);
            }
        }

        productService.createProductDetail(detail);

        response.sendRedirect(request.getContextPath() + "/admin/products?action=detail&id=" + sanPhamId + "&success="
                + URLEncoder.encode("Thêm biến thể sản phẩm thành công", StandardCharsets.UTF_8));
    }

    private void handleEditDetail(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int spctId = Integer.parseInt(request.getParameter("spctID"));
        int sanPhamId = Integer.parseInt(request.getParameter("sanPhamID"));
        int mauSacId = Integer.parseInt(request.getParameter("mauSacID"));
        int kichCoId = Integer.parseInt(request.getParameter("kichCoID"));
        int deGiayId = Integer.parseInt(request.getParameter("deGiayID"));

        BigDecimal giaNhap = new BigDecimal(request.getParameter("giaNhap").trim());
        BigDecimal giaBan = new BigDecimal(request.getParameter("giaBan").trim());
        int soLuongTon = Integer.parseInt(request.getParameter("soLuongTon").trim());
        boolean trangThai = "1".equals(request.getParameter("trangThai"));

        ProductDetail detail = productService.getDetailById(spctId);
        if (detail == null) {
            throw new IllegalArgumentException("Biến thể không tồn tại.");
        }

        Product product = new Product();
        product.setSanPhamID(sanPhamId);
        detail.setSanPham(product);

        Color color = new Color();
        color.setMauSacID(mauSacId);
        detail.setMauSac(color);

        Size size = new Size();
        size.setKichCoID(kichCoId);
        detail.setKichCo(size);

        Sole sole = new Sole();
        sole.setDeGiayID(deGiayId);
        detail.setDeGiay(sole);

        detail.setGiaNhap(giaNhap);
        detail.setGiaBan(giaBan);
        detail.setSoLuongTon(soLuongTon);
        detail.setTrangThai(trangThai);

        if (request.getContentType() != null && request.getContentType().toLowerCase().startsWith("multipart/")) {
            Part filePart = request.getPart("detailImageFile");
            if (filePart != null && filePart.getSize() > 0) {
                String savedFileName = FileUploadUtil.saveProductImage(request, filePart, "SPCT_" + spctId);
                detail.setHinhAnh(savedFileName);
            }
        }

        productService.updateProductDetail(detail);

        response.sendRedirect(request.getContextPath() + "/admin/products?action=detail&id=" + sanPhamId + "&success="
                + URLEncoder.encode("Cập nhật biến thể thành công", StandardCharsets.UTF_8));
    }

    private void loadCategoryAttributes(HttpServletRequest request) {
        request.setAttribute("brands", productService.getAllBrands());
        request.setAttribute("materials", productService.getAllMaterials());
        request.setAttribute("purposes", productService.getAllUsagePurposes());
        request.setAttribute("colors", productService.getAllColors());
        request.setAttribute("sizes", productService.getAllSizes());
        request.setAttribute("soles", productService.getAllSoles());
    }
}
