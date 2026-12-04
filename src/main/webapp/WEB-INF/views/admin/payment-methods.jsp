<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Phương Thức Thanh Toán | Shoe Shop Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css?v=red6">
    <style>
        .bank-card-gradient {
            background: linear-gradient(135deg, #1e1b4b 0%, #312e81 50%, #4338ca 100%);
            border-radius: 16px;
            color: #ffffff;
            position: relative;
            overflow: hidden;
        }
        .bank-card-gradient::after {
            content: '';
            position: absolute;
            top: -50%;
            right: -20%;
            width: 300px;
            height: 300px;
            background: radial-gradient(circle, rgba(255,255,255,0.15) 0%, transparent 70%);
            border-radius: 50%;
            pointer-events: none;
        }
        .method-icon-box {
            width: 42px;
            height: 42px;
            border-radius: 10px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
        }
    </style>
</head>
<body class="bg-light">

<div class="d-flex">
    <jsp:include page="/WEB-INF/views/admin/layout/sidebar.jsp"/>

    <div class="flex-grow-1 min-vh-100">
        <jsp:include page="/WEB-INF/views/admin/layout/header.jsp"/>

        <main class="container-fluid p-4">

            <!-- HEADER TIÊU ĐỀ -->
            <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
                <div>
                    <h3 class="fw-bold mb-1 text-dark">Phương thức thanh toán</h3>
                    <p class="text-secondary mb-0">Cấu hình các phương thức thanh toán thực tế tại quầy (Tiền mặt, Chuyển khoản VietQR tự động).</p>
                </div>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-outline-primary fw-bold" onclick="openBankModal()">
                        <i class="bi bi-bank2 me-1"></i> Cấu hình tài khoản nhận QR
                    </button>
                    <button type="button" class="btn btn-primary fw-bold shadow-sm" onclick="openCreateModal()">
                        <i class="bi bi-plus-circle me-1"></i> Thêm phương thức
                    </button>
                </div>
            </div>

            <!-- THẺ THÔNG TIN TÀI KHOẢN NGÂN HÀNG THỤ HƯỞNG (VIETQR STORE ACCOUNT) -->
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-body p-4">
                    <div class="row align-items-center g-4">
                        <div class="col-lg-7 col-xl-8">
                            <div class="bank-card-gradient p-4 shadow-sm">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="badge bg-warning text-dark fw-bold px-2 py-1"><i class="bi bi-qr-code-scan me-1"></i> VietQR &bull; NAPAS 247</span>
                                        <span class="badge bg-white bg-opacity-25 text-white fw-normal">Tài khoản nhận tiền cửa hàng</span>
                                    </div>
                                    <button type="button" class="btn btn-sm btn-light fw-bold text-primary shadow-sm" onclick="openBankModal()">
                                        <i class="bi bi-pencil-square me-1"></i> Thay đổi tài khoản
                                    </button>
                                </div>

                                <div class="row g-3">
                                    <div class="col-sm-6">
                                        <small class="text-white-50 text-uppercase d-block mb-1" style="font-size: 11px;">Ngân hàng thụ hưởng</small>
                                        <h5 class="fw-bold mb-0 text-white">${bankName}</h5>
                                        <span class="badge bg-primary-subtle text-primary mt-1 fw-semibold">Mã NH: ${bankShortName}</span>
                                    </div>
                                    <div class="col-sm-6">
                                        <small class="text-white-50 text-uppercase d-block mb-1" style="font-size: 11px;">Số tài khoản (STK)</small>
                                        <h4 class="fw-bold mb-0 text-warning font-monospace">${bankAccountNo}</h4>
                                    </div>
                                    <div class="col-12 mt-3 pt-3 border-top border-white border-opacity-25">
                                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                                            <div>
                                                <small class="text-white-50 text-uppercase d-block" style="font-size: 11px;">Chủ tài khoản</small>
                                                <div class="fw-bold text-white text-uppercase" style="letter-spacing: 1px;">${bankAccountName}</div>
                                            </div>
                                            <div class="text-end">
                                                <small class="text-white-50 text-uppercase d-block" style="font-size: 11px;">Cú pháp nội dung QR</small>
                                                <span class="badge bg-white text-dark font-monospace fw-bold">[Mã Hóa Đơn]</span>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- CỘT PHẢI: MÃ QR KIỂM TRA THỰC TẾ -->
                        <div class="col-lg-5 col-xl-4 text-center">
                            <div class="bg-light p-3 rounded-4 border d-inline-block shadow-sm">
                                <div class="fw-bold text-dark mb-2 small"><i class="bi bi-shield-check text-success me-1"></i> Mã VietQR kiểm tra quét thử:</div>
                                <img src="${previewQrUrl}" alt="VietQR Test" class="img-fluid rounded border bg-white p-2" style="width: 140px; height: 140px; object-fit: contain;"
                                     onerror="this.onerror=null; this.src='https://img.vietqr.io/image/VCB-${bankAccountNo}-compact2.png?amount=2000000&addInfo=TEST';">
                                <div class="mt-2 text-muted" style="font-size: 11.5px;">
                                    Tự động điền đúng STK <strong>${bankAccountNo}</strong> và tiền tại quầy POS
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- BẢNG DANH SÁCH PHƯƠNG THỨC HỖ TRỢ -->
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                    <h6 class="mb-0 fw-bold text-primary"><i class="bi bi-credit-card-2-front me-2"></i> Danh sách phương thức thanh toán</h6>
                    <span class="badge bg-light text-secondary border">2 Phương thức thực tế: Tiền mặt & Chuyển khoản QR</span>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="text-center" style="width: 50px;">#</th>
                                    <th>Phương thức</th>
                                    <th>Mã hệ thống</th>
                                    <th>Cơ chế hoạt động tại quầy POS</th>
                                    <th class="text-center">Trạng thái</th>
                                    <th class="text-center" style="width: 120px;">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${methods}" var="m" varStatus="loop">
                                    <tr>
                                        <td class="text-center font-weight-bold text-muted">${loop.index + 1}</td>
                                        <td>
                                            <div class="d-flex align-items-center gap-3">
                                                <c:choose>
                                                    <c:when test="${m.maPhuongThuc eq 'PT01' or m.tenPhuongThuc.contains('Tiền')}">
                                                        <div class="method-icon-box bg-success-subtle text-success">
                                                            <i class="bi bi-cash-stack"></i>
                                                        </div>
                                                    </c:when>
                                                    <c:when test="${m.maPhuongThuc eq 'QR' or m.tenPhuongThuc.contains('QR') or m.tenPhuongThuc.contains('Chuyển')}">
                                                        <div class="method-icon-box bg-primary-subtle text-primary">
                                                            <i class="bi bi-qr-code-scan"></i>
                                                        </div>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <div class="method-icon-box bg-secondary-subtle text-secondary">
                                                            <i class="bi bi-credit-card"></i>
                                                        </div>
                                                    </c:otherwise>
                                                </c:choose>
                                                <div>
                                                    <div class="fw-bold text-dark">${m.tenPhuongThuc}</div>
                                                    <c:if test="${m.maPhuongThuc eq 'PT01' or m.maPhuongThuc eq 'QR'}">
                                                        <span class="badge bg-primary-subtle text-primary" style="font-size: 10px;">Khuyên dùng tại quầy</span>
                                                    </c:if>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge bg-light border text-dark font-monospace">${m.maPhuongThuc}</span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${m.maPhuongThuc eq 'PT01'}">
                                                    <small class="text-muted"><i class="bi bi-check2-circle text-success me-1"></i>Thu tiền mặt trực tiếp, gợi ý phím tiền nhanh, tự động tính tiền thừa trả khách.</small>
                                                </c:when>
                                                <c:when test="${m.maPhuongThuc eq 'QR'}">
                                                    <small class="text-muted"><i class="bi bi-check2-circle text-success me-1"></i>Mã VietQR động tự điền số tiền + STK ${bankAccountNo}, tích hợp xác nhận ngân hàng & mã GD người chuyển.</small>
                                                </c:when>
                                                <c:when test="${m.maPhuongThuc eq 'PT02'}">
                                                    <small class="text-muted">Chuyển khoản thủ công qua ngân hàng.</small>
                                                </c:when>
                                                <c:otherwise>
                                                    <small class="text-muted">Thanh toán quẹt thẻ qua máy POS di động.</small>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <c:choose>
                                                <c:when test="${m.trangThai}">
                                                    <span class="badge bg-success-subtle text-success px-3 py-2">
                                                        <i class="bi bi-check-circle-fill me-1"></i> Đang kích hoạt
                                                    </span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge bg-secondary-subtle text-secondary px-3 py-2">
                                                        <i class="bi bi-dash-circle me-1"></i> Ngừng hỗ trợ
                                                    </span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="text-center">
                                            <div class="btn-group btn-group-sm">
                                                <button type="button" class="btn btn-outline-primary"
                                                        onclick="openEditModal('${m.phuongThucID}', '${m.maPhuongThuc}', '${m.tenPhuongThuc}')"
                                                        title="Chỉnh sửa">
                                                    <i class="bi bi-pencil"></i>
                                                </button>
                                                <form action="" method="post" class="d-inline m-0" onsubmit="return confirm('Bạn có chắc chắn muốn thay đổi trạng thái phương thức này?');">
                                                    <input type="hidden" name="action" value="toggle">
                                                    <input type="hidden" name="id" value="${m.phuongThucID}">
                                                    <button type="submit" class="btn btn-outline-${m.trangThai ? 'danger' : 'success'}"
                                                            title="${m.trangThai ? 'Ngừng kích hoạt' : 'Kích hoạt lại'}">
                                                        <i class="bi bi-${m.trangThai ? 'lock' : 'unlock'}"></i>
                                                    </button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>

<!-- ============================================================== -->
<!-- MODAL CẤU HÌNH TÀI KHOẢN NGÂN HÀNG THỤ HƯỞNG VIETQR           -->
<!-- ============================================================== -->
<div class="modal fade" id="bankModal" tabindex="-1" aria-labelledby="bankModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <form action="" method="post">
                <input type="hidden" name="action" value="update_bank">
                <div class="modal-header bg-primary text-white py-2">
                    <h5 class="modal-title fw-bold" id="bankModalLabel">
                        <i class="bi bi-bank me-2"></i> Cấu hình tài khoản nhận tiền QR
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4 bg-light">
                    <div class="alert alert-info py-2 small mb-3">
                        <i class="bi bi-info-circle-fill me-1"></i> Thông tin này sẽ tự động tạo mã <strong>VietQR chuẩn NAPAS 247</strong> tại màn hình bán hàng POS để khách quét và chuyển tiền.
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold text-dark small">Tên ngân hàng thụ hưởng:</label>
                        <select name="bankName" id="bankNameSelect" class="form-select" onchange="syncBankShortName(this)">
                            <option value="MBBank (Ngân hàng TMCP Quân Đội)" data-short="MB" ${bankShortName eq 'MB' ? 'selected' : ''}>MBBank (Ngân hàng TMCP Quân Đội)</option>
                            <option value="Vietcombank (Ngân hàng Ngoại Thương)" data-short="VCB" ${bankShortName eq 'VCB' ? 'selected' : ''}>Vietcombank (Ngân hàng Ngoại Thương)</option>
                            <option value="Techcombank (Ngân hàng Kỹ Thương)" data-short="TCB" ${bankShortName eq 'TCB' ? 'selected' : ''}>Techcombank (Ngân hàng Kỹ Thương)</option>
                            <option value="VietinBank (Ngân hàng Công Thương)" data-short="CTG" ${bankShortName eq 'CTG' ? 'selected' : ''}>VietinBank (Ngân hàng Công Thương)</option>
                            <option value="BIDV (Ngân hàng Đầu Tư & Phát Triển)" data-short="BIDV" ${bankShortName eq 'BIDV' ? 'selected' : ''}>BIDV (Ngân hàng Đầu Tư & Phát Triển)</option>
                            <option value="ACB (Ngân hàng Á Châu)" data-short="ACB" ${bankShortName eq 'ACB' ? 'selected' : ''}>ACB (Ngân hàng Á Châu)</option>
                            <option value="VPBank (Ngân hàng Việt Nam Thịnh Vượng)" data-short="VPB" ${bankShortName eq 'VPB' ? 'selected' : ''}>VPBank (Ngân hàng Việt Nam Thịnh Vượng)</option>
                            <option value="TPBank (Ngân hàng Tiên Phong)" data-short="TPB" ${bankShortName eq 'TPB' ? 'selected' : ''}>TPBank (Ngân hàng Tiên Phong)</option>
                        </select>
                    </div>

                    <div class="row g-2 mb-3">
                        <div class="col-6">
                            <label class="form-label fw-bold text-dark small">Mã viết tắt VietQR:</label>
                            <input type="text" name="bankShortName" id="bankShortInput" class="form-control text-uppercase font-monospace"
                                   value="${bankShortName}" required placeholder="VD: MB, VCB">
                        </div>
                        <div class="col-6">
                            <label class="form-label fw-bold text-dark small">Số tài khoản (STK):</label>
                            <input type="text" name="bankAccountNo" class="form-control font-monospace text-primary fw-bold"
                                   value="${bankAccountNo}" required placeholder="VD: 0988889999">
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-bold text-dark small">Tên chủ tài khoản (In hoa không dấu):</label>
                        <input type="text" name="bankAccountName" class="form-control text-uppercase fw-bold"
                               value="${bankAccountName}" required placeholder="VD: SHOE SHOP RUNMAX">
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-primary fw-bold px-4">
                        <i class="bi bi-check-circle-fill me-1"></i> Lưu cấu hình ngân hàng
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- MODAL THÊM / SỬA PHƯƠNG THỨC THANH TOÁN -->
<div class="modal fade" id="methodModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg">
            <form action="" method="post">
                <input type="hidden" name="action" value="save">
                <input type="hidden" name="id" id="modalId">

                <div class="modal-header bg-primary text-white py-2">
                    <h5 class="modal-title fw-bold" id="modalTitle">Thêm mới phương thức thanh toán</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4 bg-light">
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-dark">Mã phương thức <span class="text-danger">*</span>:</label>
                        <input type="text" name="maPhuongThuc" id="modalCode" class="form-control text-uppercase font-monospace" placeholder="VD: QR, PT01..." required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-bold small text-dark">Tên phương thức <span class="text-danger">*</span>:</label>
                        <input type="text" name="tenPhuongThuc" id="modalName" class="form-control" placeholder="VD: Quét mã QR (VietQR)" required>
                    </div>
                </div>
                <div class="modal-footer py-2 bg-white">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary fw-bold px-4">Lưu phương thức</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- TOAST SYSTEM (GÓC PHẢI DƯỚI) -->
<jsp:include page="/WEB-INF/views/admin/layout/toast.jsp"/>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const methodModal = new bootstrap.Modal(document.getElementById('methodModal'));
    const bankModal = new bootstrap.Modal(document.getElementById('bankModal'));

    function openBankModal() {
        bankModal.show();
    }

    function syncBankShortName(select) {
        const option = select.options[select.selectedIndex];
        const shortName = option.getAttribute('data-short');
        if (shortName) {
            document.getElementById('bankShortInput').value = shortName;
        }
    }

    function openCreateModal() {
        document.getElementById('modalTitle').innerText = 'Thêm mới phương thức';
        document.getElementById('modalId').value = '';
        document.getElementById('modalCode').value = '';
        document.getElementById('modalName').value = '';
        methodModal.show();
    }

    function openEditModal(id, code, name) {
        document.getElementById('modalTitle').innerText = 'Cập nhật phương thức';
        document.getElementById('modalId').value = id;
        document.getElementById('modalCode').value = code;
        document.getElementById('modalName').value = name;
        methodModal.show();
    }
</script>
</body>
</html>
