<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:choose><c:when test="${formItem.id ne null}">Cập nhật</c:when><c:otherwise>Thêm</c:otherwise></c:choose> thương hiệu | Shoe Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/admin.css?v=red5" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/attributes/brand.css" rel="stylesheet">
</head>
<body class="admin-page"><div class="d-flex"><jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>
<div class="flex-grow-1 min-vh-100"><jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>
<main class="container-fluid admin-content">
    <nav aria-label="breadcrumb" class="mb-3"><ol class="breadcrumb admin-breadcrumb mb-0">
        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/dashboard">Tổng quan</a></li>
        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/admin/brands">Thương hiệu</a></li>
        <li class="breadcrumb-item active"><c:choose><c:when test="${formItem.id ne null}">Cập nhật</c:when><c:otherwise>Thêm mới</c:otherwise></c:choose></li>
    </ol></nav>
    <div class="attribute-heading attribute-heading-form"><div><span class="attribute-eyebrow">DANH MỤC SẢN PHẨM</span>
        <h1><c:choose><c:when test="${formItem.id ne null}">Cập nhật thương hiệu</c:when><c:otherwise>Thêm thương hiệu mới</c:otherwise></c:choose></h1>
        <p>Điền thông tin thương hiệu bên dưới.</p></div></div>
    <c:if test="${not empty error}"><div class="alert alert-danger"><c:out value="${error}"/></div></c:if>
    <section class="attribute-form-card"><div class="attribute-form-intro"><div class="attribute-form-icon"><i class="bi bi-award"></i></div>
        <div><h2>Thông tin thương hiệu</h2><p>Các trường có dấu <span>*</span> là bắt buộc.</p></div></div>
        <form method="post" action="${pageContext.request.contextPath}/admin/brands">
            <input type="hidden" name="action" value="save"><input type="hidden" name="id" value="<c:out value='${formItem.id}'/>">
            <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
            <div class="row g-4"><div class="col-12 col-md-6"><label for="code" class="form-label">Mã thương hiệu <span>*</span></label>
                <input id="code" name="code" class="form-control form-control-lg" value="<c:out value='${formItem.code}'/>" maxlength="20" required><div class="form-text">Mã tối đa 20 ký tự và cần duy nhất.</div></div>
                <div class="col-12 col-md-6"><label for="name" class="form-label">Tên thương hiệu <span>*</span></label>
                    <input id="name" name="name" class="form-control form-control-lg" value="<c:out value='${formItem.name}'/>" maxlength="100" required></div>
                <div class="col-12 col-md-6"><label for="active" class="form-label">Trạng thái <span>*</span></label>
                    <select id="active" name="active" class="form-select form-select-lg" required><option value="true" ${formItem.active ? 'selected' : ''}>Đang sử dụng</option><option value="false" ${not formItem.active ? 'selected' : ''}>Ngừng sử dụng</option></select></div>
            </div><div class="attribute-form-actions"><a class="btn btn-light" href="${pageContext.request.contextPath}/admin/brands">Quay lại danh sách</a>
                <button class="btn btn-primary" type="submit"><c:choose><c:when test="${formItem.id ne null}">Lưu thay đổi</c:when><c:otherwise>Tạo thương hiệu</c:otherwise></c:choose></button></div>
        </form>
    </section>
</main></div></div></body></html>
