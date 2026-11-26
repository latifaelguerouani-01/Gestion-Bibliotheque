<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
    <c:when test="${sessionScope.role eq 'ADMIN'}">
        <c:redirect url="/admin/dashboard"/>
    </c:when>
    <c:when test="${not empty sessionScope.role}">
        <c:redirect url="/user/dashboard"/>
    </c:when>
    <c:otherwise>
        <c:redirect url="/login.jsp"/>
    </c:otherwise>
</c:choose>