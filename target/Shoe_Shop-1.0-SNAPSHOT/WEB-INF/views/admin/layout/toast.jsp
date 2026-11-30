<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!-- ================================================================= -->
<!-- HỆ THỐNG TOAST GÓC DƯỚI BÊN PHẢI (2 GIÂY TỰ TẮT + THANH TIẾN TRÌNH) -->
<!-- ================================================================= -->
<style>
@keyframes toastProgressCountdown {
    0% {
        width: 100%;
    }
    100% {
        width: 0%;
    }
}
.toast-progress-bar {
    position: absolute;
    bottom: 0;
    left: 0;
    height: 3.5px;
    width: 100%;
    background: rgba(255, 255, 255, 0.75);
    animation: toastProgressCountdown 2s linear forwards;
    border-radius: 0 0 10px 10px;
    pointer-events: none;
    z-index: 10;
}
</style>

<div id="appToastContainer" class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 999999; width: auto; height: auto; pointer-events: none; bottom: 20px !important; right: 20px !important; top: auto !important; left: auto !important;">

    <!-- 1. THÀNH CÔNG: sessionScope.successMessage (Tự nhận diện hành động XÓA để đổi nền ĐỎ) -->
    <c:if test="${not empty sessionScope.successMessage}">
        <c:set var="isDel1" value="${fn:containsIgnoreCase(sessionScope.successMessage, 'xóa') or fn:containsIgnoreCase(sessionScope.successMessage, 'xoa') or fn:containsIgnoreCase(sessionScope.successMessage, 'hủy') or fn:containsIgnoreCase(sessionScope.successMessage, 'huy')}"/>
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: ${isDel1 ? 'linear-gradient(135deg, #dc2626 0%, #ef4444 100%)' : 'linear-gradient(135deg, #059669 0%, #10b981 100%)'} !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="${isDel1 ? 'fas fa-trash-alt' : 'fas fa-check'}" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">${isDel1 ? 'Đã xóa thành công!' : 'Thành công!'}</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${sessionScope.successMessage}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
        <c:remove var="successMessage" scope="session"/>
    </c:if>

    <!-- 2. THÀNH CÔNG: sessionScope.msgSuccess / msgSuccess (Tự nhận diện hành động XÓA để đổi nền ĐỎ) -->
    <c:if test="${not empty sessionScope.msgSuccess or not empty msgSuccess}">
        <c:set var="finalMsgSuccess" value="${not empty sessionScope.msgSuccess ? sessionScope.msgSuccess : msgSuccess}"/>
        <c:set var="isDel2" value="${fn:containsIgnoreCase(finalMsgSuccess, 'xóa') or fn:containsIgnoreCase(finalMsgSuccess, 'xoa') or fn:containsIgnoreCase(finalMsgSuccess, 'hủy') or fn:containsIgnoreCase(finalMsgSuccess, 'huy')}"/>
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: ${isDel2 ? 'linear-gradient(135deg, #dc2626 0%, #ef4444 100%)' : 'linear-gradient(135deg, #059669 0%, #10b981 100%)'} !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="${isDel2 ? 'fas fa-trash-alt' : 'fas fa-check'}" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">${isDel2 ? 'Đã xóa thành công!' : 'Thành công!'}</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${finalMsgSuccess}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
        <c:if test="${not empty sessionScope.msgSuccess}"><c:remove var="msgSuccess" scope="session"/></c:if>
    </c:if>

    <!-- 3. THÀNH CÔNG: param.success (Tự nhận diện hành động XÓA để đổi nền ĐỎ) -->
    <c:if test="${not empty param.success}">
        <c:set var="isDel3" value="${fn:containsIgnoreCase(param.success, 'xóa') or fn:containsIgnoreCase(param.success, 'xoa') or fn:containsIgnoreCase(param.success, 'hủy') or fn:containsIgnoreCase(param.success, 'huy')}"/>
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: ${isDel3 ? 'linear-gradient(135deg, #dc2626 0%, #ef4444 100%)' : 'linear-gradient(135deg, #059669 0%, #10b981 100%)'} !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="${isDel3 ? 'fas fa-trash-alt' : 'fas fa-check'}" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">${isDel3 ? 'Đã xóa thành công!' : 'Thành công!'}</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${param.success}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
    </c:if>

    <!-- 4. THÀNH CÔNG: param.notice (Danh mục / Thuộc tính: Brand, Color, Material, Size...) -->
    <c:if test="${param.notice eq 'saved'}">
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: linear-gradient(135deg, #059669 0%, #10b981 100%) !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="fas fa-check" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">Thành công!</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">Đã lưu và cập nhật dữ liệu thành công vào hệ thống.</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
    </c:if>

    <!-- 4B. XÓA THÀNH CÔNG: param.notice eq 'deleted' (NỀN ĐỎ THEO YÊU CẦU) -->
    <c:if test="${param.notice eq 'deleted'}">
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: linear-gradient(135deg, #dc2626 0%, #ef4444 100%) !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="fas fa-trash-alt" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">Đã xóa thành công!</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">Đã xóa / ngừng kinh doanh bản ghi thành công.</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
    </c:if>

    <!-- 5. LỖI: sessionScope.errorMessage -->
    <c:if test="${not empty sessionScope.errorMessage}">
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: linear-gradient(135deg, #e11d48 0%, #f43f5e 100%) !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="fas fa-exclamation-triangle" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">Có lỗi xảy ra!</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${sessionScope.errorMessage}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
        <c:remove var="errorMessage" scope="session"/>
    </c:if>

    <!-- 6. LỖI: sessionScope.msgError / msgError / errorMessage / error -->
    <c:if test="${not empty sessionScope.msgError or not empty msgError or not empty errorMessage or not empty error}">
        <c:set var="finalMsgError" value="${not empty sessionScope.msgError ? sessionScope.msgError : (not empty msgError ? msgError : (not empty errorMessage ? errorMessage : error))}"/>
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: linear-gradient(135deg, #e11d48 0%, #f43f5e 100%) !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="fas fa-exclamation-triangle" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">Có lỗi xảy ra!</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${finalMsgError}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
        <c:if test="${not empty sessionScope.msgError}"><c:remove var="msgError" scope="session"/></c:if>
    </c:if>

    <!-- 7. LỖI: param.error -->
    <c:if test="${not empty param.error}">
        <div class="toast align-items-center text-white border-0 shadow-lg mb-2" role="alert" aria-live="assertive" aria-atomic="true" style="background: linear-gradient(135deg, #e11d48 0%, #f43f5e 100%) !important; color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;">
            <div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">
                <div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">
                    <i class="fas fa-exclamation-triangle" style="font-size: 13px; color: #ffffff !important;"></i>
                </div>
                <div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">
                    <div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">Thông báo lỗi!</div>
                    <div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">${param.error}</div>
                </div>
                <button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>
            </div>
            <div class="toast-progress-bar"></div>
        </div>
    </c:if>

</div>

<!-- SCRIPT KHỞI CHẠY VÀ ĐIỀU KHIỂN TOAST (TỰ TẮT ĐÚNG 2 GIÂY = 2000MS) -->
<script>
    (function() {
        const TOAST_DURATION = 2000; // 2 giây

        // Hàm gọi Toast động từ Javascript - Tự huỷ sau 2 giây
        window.showAppToast = function(message, type) {
            type = type || 'success';
            var container = document.getElementById('appToastContainer');
            if (!container) {
                container = document.createElement('div');
                container.id = 'appToastContainer';
                container.className = 'toast-container position-fixed bottom-0 end-0 p-3';
                container.style.cssText = 'z-index: 999999; width: auto; height: auto; pointer-events: none; bottom: 20px !important; right: 20px !important; top: auto !important; left: auto !important;';
                document.body.appendChild(container);
            }

            var isDel = (type === 'delete') || (typeof message === 'string' && (message.toLowerCase().includes('xóa') || message.toLowerCase().includes('xoa') || message.toLowerCase().includes('hủy') || message.toLowerCase().includes('huy')));

            var bgStyle = 'background: linear-gradient(135deg, #059669 0%, #10b981 100%) !important;';
            var iconClass = 'fas fa-check';
            var title = 'Thành công!';

            if (isDel) {
                bgStyle = 'background: linear-gradient(135deg, #dc2626 0%, #ef4444 100%) !important;';
                iconClass = 'fas fa-trash-alt';
                title = 'Đã xóa thành công!';
            } else if (type === 'warning') {
                bgStyle = 'background: linear-gradient(135deg, #d97706 0%, #f59e0b 100%) !important;';
                iconClass = 'fas fa-exclamation';
                title = 'Cảnh báo!';
            } else if (type === 'info') {
                bgStyle = 'background: linear-gradient(135deg, #2563eb 0%, #3b82f6 100%) !important;';
                iconClass = 'fas fa-info';
                title = 'Thông báo!';
            } else if (type === 'danger' || type === 'error') {
                bgStyle = 'background: linear-gradient(135deg, #e11d48 0%, #f43f5e 100%) !important;';
                iconClass = 'fas fa-exclamation-triangle';
                title = 'Có lỗi xảy ra!';
            }

            var toastEl = document.createElement('div');
            toastEl.className = 'toast align-items-center text-white border-0 shadow-lg mb-2';
            toastEl.setAttribute('role', 'alert');
            toastEl.setAttribute('aria-live', 'assertive');
            toastEl.setAttribute('aria-atomic', 'true');
            toastEl.style.cssText = bgStyle + ' color: #ffffff !important; height: auto !important; min-height: 0 !important; width: 330px !important; max-width: 90vw !important; pointer-events: auto !important; border-radius: 10px !important; position: relative !important; overflow: hidden !important;';

            toastEl.innerHTML = 
                '<div class="d-flex align-items-center" style="padding: 12px 14px 15px 14px; background: transparent !important;">' +
                    '<div style="width: 32px; height: 32px; border-radius: 50%; background: rgba(255, 255, 255, 0.25); display: flex; align-items: center; justify-content: center; flex-shrink: 0; margin-right: 10px;">' +
                        '<i class="' + iconClass + '" style="font-size: 13px; color: #ffffff !important;"></i>' +
                    '</div>' +
                    '<div style="flex: 1 1 auto; background: transparent !important; min-height: auto !important; color: #ffffff !important;">' +
                        '<div style="font-weight: 700; font-size: 13.5px; color: #ffffff !important; line-height: 1.2; margin-bottom: 2px;">' + title + '</div>' +
                        '<div style="font-size: 12.5px; color: rgba(255, 255, 255, 0.95) !important; line-height: 1.3;">' + message + '</div>' +
                    '</div>' +
                    '<button type="button" class="btn-close btn-close-white ms-2 me-0" data-bs-dismiss="toast" aria-label="Close" style="font-size: 11px; flex-shrink: 0;"></button>' +
                '</div>' +
                '<div class="toast-progress-bar"></div>';

            container.appendChild(toastEl);

            if (typeof bootstrap !== 'undefined' && bootstrap.Toast) {
                var t = new bootstrap.Toast(toastEl, { delay: TOAST_DURATION, autohide: true });
                toastEl.addEventListener('hidden.bs.toast', function() { toastEl.remove(); });
                t.show();
            } else if (typeof $ !== 'undefined' && $.fn.toast) {
                $(toastEl).toast({ delay: TOAST_DURATION, autohide: true }).toast('show');
                $(toastEl).on('hidden.bs.toast', function() { $(toastEl).remove(); });
            } else {
                toastEl.classList.add('show');
                setTimeout(function() {
                    toastEl.classList.remove('show');
                    toastEl.remove();
                }, TOAST_DURATION);
            }
        };

        // Tự động kích hoạt các Toast có sẵn từ server khi trang nạp xong
        document.addEventListener('DOMContentLoaded', function() {
            var staticToasts = document.querySelectorAll('#appToastContainer .toast');
            staticToasts.forEach(function(el) {
                if (typeof bootstrap !== 'undefined' && bootstrap.Toast) {
                    var t = new bootstrap.Toast(el, { delay: TOAST_DURATION, autohide: true });
                    el.addEventListener('hidden.bs.toast', function() { el.remove(); });
                    t.show();
                } else if (typeof $ !== 'undefined' && $.fn.toast) {
                    $(el).toast({ delay: TOAST_DURATION, autohide: true }).toast('show');
                    $(el).on('hidden.bs.toast', function() { $(el).remove(); });
                } else {
                    el.classList.add('show');
                    setTimeout(function() {
                        el.classList.remove('show');
                        el.remove();
                    }, TOAST_DURATION);
                }
            });
        });
    })();
</script>
