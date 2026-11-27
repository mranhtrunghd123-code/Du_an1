<%@ page contentType="text/html;charset=UTF-8" %>

<h1>TRANG NHÂN VIÊN</h1>

<p>Xin chào: ${sessionScope.username}</p>
<p>Vai trò: ${sessionScope.roleName}</p>

<form action="${pageContext.request.contextPath}/logout"
      method="post">
    <button type="submit">Đăng xuất</button>
</form>