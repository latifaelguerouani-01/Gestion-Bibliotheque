<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['loans.title']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="emprunts"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <header class="page-intro">
            <p class="eyebrow">${t['loans.eyebrow']}</p>
            <h1><c:choose>
                <c:when test="${sessionScope.role eq 'ADMIN'}">${t['loans.admin.title']}</c:when>
                <c:otherwise>${t['loans.title']}</c:otherwise>
            </c:choose></h1>
            <p><c:choose>
                <c:when test="${sessionScope.role eq 'ADMIN'}">${t['loans.admin.intro']}</c:when>
                <c:otherwise>${t['loans.user.intro']}</c:otherwise>
            </c:choose></p>
        </header>

        <c:if test="${param.success eq 'avis'}"><div class="alert success">${t['avis.thanks']}</div></c:if>
        <c:if test="${param.error eq 'avis'}"><div class="alert error">${t['avis.erreur']}</div></c:if>
        <c:if test="${param.success eq 'borrowed'}"><div class="alert success">${t['catalogue.borrowed']}</div></c:if>
        <c:if test="${param.success eq 'returned'}"><div class="alert success">${t['loans.returned.message']}</div></c:if>
        <c:if test="${param.error eq 'invalid'}"><div class="alert error">${t['loans.operation.failed']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.deja.retourne'}"><div class="alert error">${t['loans.already.returned']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.introuvable'}"><div class="alert error">${t['loans.notfound']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.operation.erreur'}"><div class="alert error">${t['loans.error']}</div></c:if>

        <section class="panel">
            <div class="section-head">
                <div>
                    <p class="eyebrow"><c:choose><c:when test="${sessionScope.role eq 'ADMIN'}">${t['loans.overview']}</c:when><c:otherwise>${t['loans.my.library']}</c:otherwise></c:choose></p>
                    <h2><c:choose><c:when test="${sessionScope.role eq 'ADMIN'}">${t['loans.all']}</c:when><c:otherwise>${t['loans.my.books']}</c:otherwise></c:choose></h2>
                </div>
                <span class="status-pill"><c:out value="${empty emprunts ? 0 : emprunts.size()}"/> ${t['loans.count']}</span>
            </div>

            <c:choose>
                <c:when test="${not empty emprunts}">
                    <div class="loan-list">
                        <c:forEach items="${emprunts}" var="e">
                            <article class="loan-card">
                                <div class="loan-cover" style="width: 100px; height: 140px; flex-shrink: 0; border-radius: 6px; overflow: hidden; background: #f1f5f9; display: flex; align-items: center; justify-content: center; border: 1px solid #e2e8f0;">
                                    <c:choose>
                                        <c:when test="${not empty e.livre.couverture}">
                                            <img src="${pageContext.request.contextPath}/uploads/${e.livre.couverture}"
                                                 alt="Couverture de <c:out value='${e.livre.titreAffiche}'/>"
                                                 style="width: 100%; height: 100%; object-fit: cover; display: block;">
                                        </c:when>
                                        <c:otherwise>
                                            <svg viewBox="0 0 24 24" style="width: 32px; height: 32px; fill: #94a3b8;" aria-hidden="true">
                                                <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/>
                                            </svg>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="loan-details">
                                    <c:if test="${sessionScope.role eq 'ADMIN'}">
                                        <p class="loan-reader"><c:out value="${e.utilisateur.prenom}"/> <c:out value="${e.utilisateur.nom}"/></p>
                                    </c:if>
                                    <h3><c:out value="${e.livre.titreAffiche}"/></h3>
                                    <p class="loan-meta">${t['loans.borrowed']} <strong><c:out value="${e.dateEmprunt}"/></strong></p>
                                    <p class="loan-meta">${t['loans.due']} <strong><c:out value="${e.dateRetourPrevue}"/></strong></p>
                                    <c:if test="${not empty e.dateRetourEffective}">
                                        <p class="loan-meta">${t['loans.returned']} <strong><c:out value="${e.dateRetourEffective}"/></strong></p>
                                    </c:if>
                                    <div class="loan-bottom">
                                        <c:choose>
                                            <c:when test="${e.statut eq 'EN_COURS'}"><span class="status-pill">${t['loans.status.active']}</span></c:when>
                                            <c:when test="${e.statut eq 'RETOURNE'}"><span class="availability">${t['loans.status.returned']}</span></c:when>
                                            <c:otherwise><span class="status-pill is-off"><c:out value="${e.statut}"/></span></c:otherwise>
                                        </c:choose>
                                        <c:if test="${sessionScope.role eq 'USER'}">
                                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/avis?livreId=${e.livre.id}">&#9733; ${t['avis.give']}</a>
                                        </c:if>
                                        <c:if test="${sessionScope.role eq 'USER' and e.statut eq 'EN_COURS'}">
                                            <div class="loan-actions">
                                                <c:if test="${not empty e.livre.pdfPath}">
                                                    <a class="btn primary" href="${pageContext.request.contextPath}/lecture?empruntId=${e.id}">${t['detail.continue']}</a>
                                                </c:if>
                                                <form method="post" action="${pageContext.request.contextPath}/emprunts" onsubmit="return confirm('${t['loans.return.confirm']}');" style="margin: 0;">
                                                    <input type="hidden" name="action" value="retourner">
                                                    <input type="hidden" name="empruntId" value="${e.id}">
                                                    <button class="btn btn-secondary" type="submit">${t['loans.return']}</button>
                                                </form>
                                            </div>
                                        </c:if>
                                    </div>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-favorites">
                        <div class="empty-favorites-icon">
                            <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/></svg>
                        </div>
                        <c:choose>
                            <c:when test="${sessionScope.role eq 'ADMIN'}">
                                <h2>${t['loans.empty.admin.title']}</h2>
                                <p>${t['loans.empty.admin.text']}</p>
                                <a class="btn primary" href="${pageContext.request.contextPath}/livres">${t['dashboard.admin.manage.books']}</a>
                            </c:when>
                            <c:otherwise>
                                <h2>${t['loans.empty.user.title']}</h2>
                                <p>${t['loans.empty.user.text']}</p>
                                <a class="btn primary" href="${pageContext.request.contextPath}/livres">${t['dashboard.explore']}</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</div>
</body>
</html>
