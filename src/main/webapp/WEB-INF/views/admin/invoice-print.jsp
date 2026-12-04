<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hóa đơn bán hàng - ${invoice.maHoaDon}</title>
    <style>
        body { font-family: 'Courier New', Courier, monospace; font-size: 13px; line-height: 1.4; color: #000; margin: 0; padding: ${param.modal == '1' ? '12px' : '20px'}; background: ${param.modal == '1' ? '#f8f9fa' : '#fff'}; }
        .receipt { max-width: 400px; margin: 0 auto; border: 1px dashed #ccc; padding: 15px; background: #fff; border-radius: 6px; box-shadow: ${param.modal == '1' ? '0 2px 8px rgba(0,0,0,0.06)' : 'none'}; }
        .text-center { text-align: center; }
        .text-right { text-align: right; }
        .font-bold { font-weight: bold; }
        .divider { border-top: 1px dashed #000; margin: 10px 0; }
        .table { width: 100%; border-collapse: collapse; margin: 10px 0; }
        .table th, .table td { padding: 4px 0; }
        @media print {
            body { background: #fff !important; padding: 0 !important; }
            .no-print { display: none !important; }
            .receipt { border: none !important; box-shadow: none !important; padding: 0 !important; width: 100% !important; max-width: none !important; }
        }
    </style>
</head>
<body>

<c:if test="${param.modal != '1'}">
<div class="no-print text-center" style="margin-bottom: 20px;">
    <button onclick="window.print()" style="padding: 8px 16px; font-weight: bold; cursor: pointer;">
        🖨️ In hóa đơn
    </button>
    <button onclick="window.close()" style="padding: 8px 16px; cursor: pointer; margin-left: 10px;">
        Đóng
    </button>
</div>
</c:if>

<div class="receipt">
    <div class="text-center font-bold" style="font-size: 16px;">SHOE SHOP - RUNMAX</div>
    <div class="text-center">Địa chỉ: Số 12 Nguyễn Trãi, Thanh Xuân, Hà Nội</div>
    <div class="text-center">Hotline: 0912 345 678</div>
    
    <div class="divider"></div>
    <div class="text-center font-bold" style="font-size: 15px;">HÓA ĐƠN BÁN HÀNG</div>
    <div class="text-center">Mã HĐ: ${invoice.maHoaDon}</div>
    <div class="text-center">Ngày tạo: ${invoice.ngayTao}</div>
    <div class="divider"></div>

    <div><strong>Thu ngân:</strong> ${invoice.nhanVien.hoTen}</div>
    <div><strong>Khách hàng:</strong> ${invoice.khachHang != null ? invoice.khachHang.hoTen : 'Khách lẻ'}</div>
    <c:if test="${not empty invoice.khachHang.soDienThoai}">
        <div><strong>SĐT:</strong> ${invoice.khachHang.soDienThoai}</div>
    </c:if>

    <div class="divider"></div>

    <table class="table">
        <thead>
            <tr>
                <th style="text-align: left;">Sản phẩm</th>
                <th class="text-center">SL</th>
                <th class="text-right">Đ.Giá</th>
                <th class="text-right">T.Tiền</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach items="${details}" var="d">
                <tr>
                    <td colspan="4" class="font-bold">${d.sanPhamChiTiet.sanPham.tenSP}</td>
                </tr>
                <tr>
                    <td style="font-size: 11px;">Màu: ${d.sanPhamChiTiet.mauSac.tenMau} - Size: ${d.sanPhamChiTiet.kichCo.tenKichCo}</td>
                    <td class="text-center">${d.soLuong}</td>
                    <td class="text-right"><fmt:formatNumber value="${d.donGia}" type="number"/></td>
                    <td class="text-right font-bold"><fmt:formatNumber value="${d.thanhTien}" type="number"/></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>

    <div class="divider"></div>

    <table class="table">
        <tr>
            <td>Tiền hàng:</td>
            <td class="text-right font-bold"><fmt:formatNumber value="${invoice.tienHang}" type="number"/> ₫</td>
        </tr>
        <tr>
            <td>Tiền giảm:</td>
            <td class="text-right font-bold">- <fmt:formatNumber value="${invoice.tienGiam}" type="number"/> ₫</td>
        </tr>
        <tr style="font-size: 14px;">
            <td class="font-bold">TỔNG TIỀN:</td>
            <td class="text-right font-bold"><fmt:formatNumber value="${invoice.tongTien}" type="number"/> ₫</td>
        </tr>
    </table>

    <div class="divider"></div>

    <c:forEach items="${payments}" var="p">
        <div><strong>Phương thức:</strong> ${p.phuongThuc.tenPhuongThuc}</div>
        <div><strong>Số tiền đã trả:</strong> <fmt:formatNumber value="${p.soTien}" type="number"/> ₫</div>
        <c:if test="${not empty p.maGiaoDich}">
            <div><strong>Mã giao dịch:</strong> ${p.maGiaoDich}</div>
        </c:if>
    </c:forEach>

    <div class="divider"></div>
    <div class="text-center font-bold">CẢM ƠN QUÝ KHÁCH VÀ HẸN GẶP LẠI!</div>
    <div class="text-center" style="font-size: 11px; margin-top: 4px;">Quý khách vui lòng giữ hóa đơn để đổi hàng trong vòng 7 ngày.</div>
</div>

<script>
    window.onload = function() {
        // Tự động mở hộp thoại in khi xem
        // window.print();
    };
</script>
</body>
</html>
