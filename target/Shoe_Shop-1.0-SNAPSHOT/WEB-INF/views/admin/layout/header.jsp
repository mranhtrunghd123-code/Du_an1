
<%@ page contentType="text/html;charset=UTF-8" %>

<nav class="navbar navbar-expand-lg bg-white border-bottom px-4 py-3">

    <div class="container-fluid">

        <div>
            <h5 class="mb-1 fw-bold">Hệ thống quản lý</h5>
            <small class="text-secondary">
                Quản lý hoạt động cửa hàng giày
            </small>
        </div>

        <div class="d-flex align-items-center gap-3">

            <div class="text-end d-none d-md-block">
                <div class="fw-semibold">
                    ${sessionScope.username}
                </div>

                <small class="text-secondary">
                    ${sessionScope.roleName}
                </small>
            </div>

            <div class="rounded-circle bg-dark text-white
                        d-flex align-items-center justify-content-center"
                 style="width: 42px; height: 42px;">

                <i class="bi bi-person-fill fs-5"></i>

            </div>

            <form action="${pageContext.request.contextPath}/logout"
                  method="post">

                <button type="submit"
                        class="btn btn-outline-danger btn-sm">

                    <i class="bi bi-box-arrow-right me-1"></i>
                    Đăng xuất

                </button>

            </form>

        </div>

    </div>

</nav>
