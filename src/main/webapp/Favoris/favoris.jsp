<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['favorites.title']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="favoris"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <header class="page-intro">
            <p class="eyebrow">${t['favorites.eyebrow']}</p>
            <h1>${t['favorites.title']}</h1>
            <p>${t['favorites.intro']}</p>
        </header>

        <c:if test="${not empty param.error}"><div class="alert error">${t['favorites.borrow.failed']}</div></c:if>
        <c:if test="${param.success eq 'removed'}">
            <div class="alert success">${t['favorites.removed']}</div>
        </c:if>

        <div class="book-grid">
            <c:forEach items="${favorisLivres}" var="livre">
                <article class="book-card">
                    <c:choose>
                        <c:when test="${not empty livre.couverture}">
                            <div class="cover-image" style="width: 100%; height: 180px; overflow: hidden; border-radius: 8px; margin-bottom: 12px; background: #f8fafc; border: 1px solid #e2e8f0;">
                                <img src="${pageContext.request.contextPath}/uploads/${livre.couverture}"
                                     alt="<c:out value='${livre.titreAffiche}'/>"
                                     style="width: 100%; height: 100%; object-fit: cover; display: block;">
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="cover-placeholder" style="width: 100%; height: 180px; margin-bottom: 12px;">
                                <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/></svg>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <h3><c:out value="${livre.titreAffiche}"/></h3>

                    <p class="muted" style="font-size: 0.85rem; margin: 4px 0;">
                        <c:forEach items="${livre.auteurs}" var="auteur" varStatus="status">
                            <c:out value="${auteur.nom}"/><c:if test="${!status.last}">, </c:if>
                        </c:forEach>
                        <c:if test="${empty livre.auteurs}"><em>—</em></c:if>
                    </p>

                    <p><c:out value="${livre.isbn}"/></p>

                    <div style="margin-top: 10px; display: flex; gap: 8px; align-items: center; flex-wrap: wrap;">
                        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/livre?id=${livre.id}">${t['favorites.details']}</a>
                        <c:if test="${not empty livre.pdfPath}">
                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/apercu?livreId=${livre.id}">${t['favorites.preview']}</a>
                        </c:if>
                        <a class="btn btn-danger" href="${pageContext.request.contextPath}/favoris?action=remove&livreId=${livre.id}">${t['favorites.remove']}</a>
                    </div>
                    <c:if test="${livre.disponible and not empty livre.pdfPath}">
                        <form method="post" action="${pageContext.request.contextPath}/emprunts" style="margin-top:10px;display:flex;gap:8px;align-items:center;">
                            <input type="hidden" name="action" value="emprunter">
                            <input type="hidden" name="livreId" value="${livre.id}">
                            <input type="hidden" name="retour" value="favoris">
                            <label style="display:flex;gap:6px;align-items:center;">${t['detail.borrow.duration']} <input type="number" name="duree" min="1" max="90" value="14" required style="width:64px"> ${t['detail.borrow.unit']}</label>
                            <button class="btn primary" type="submit">${t['favorites.borrow']}</button>
                        </form>
                    </c:if>
                </article>
            </c:forEach>
            <c:if test="${empty favorisLivres}">
                <p class="muted">${t['favorites.no.saved']} <a href="${pageContext.request.contextPath}/livres">${t['catalogue.title']}</a></p>
            </c:if>
        </div>
    </main>
</div>
</body>
</html>
