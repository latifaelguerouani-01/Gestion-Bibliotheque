<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${livre.titreAffiche}"/> | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="livres"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <c:url var="urlRetour" value="/livres"><c:if test="${not empty livre.categorie}"><c:param name="categorie" value="${livre.categorie}"/></c:if></c:url>
        <a class="back-link" href="${urlRetour}">← ${t['detail.back']}<c:if test="${not empty livre.categorie}"> (<c:out value="${livre.categorie}"/>)</c:if></a>

        <c:if test="${param.success eq 'favorite'}"><div class="alert success">${t['catalogue.favorite.added']}</div></c:if>
        <c:if test="${param.success eq 'removed'}"><div class="alert success">${t['detail.favorite.removed']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.livre.indisponible'}"><div class="alert error">${t['catalogue.borrow.unavailable']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.deja.en.cours'}"><div class="alert error">${t['catalogue.borrow.duplicate']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.duree.invalide'}"><div class="alert error">${t['catalogue.borrow.duration']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.pdf.indisponible'}"><div class="alert error">${t['catalogue.borrow.no.pdf']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.operation.erreur' or param.error eq 'invalid'}"><div class="alert error">${t['catalogue.operation.failed']}</div></c:if>

        <article class="book-detail">
            <div class="book-detail-cover">
                <c:choose>
                    <c:when test="${not empty livre.couverture}">
                        <img src="${pageContext.request.contextPath}/uploads/${livre.couverture}" alt="<c:out value='${livre.titreAffiche}'/>">
                    </c:when>
                    <c:otherwise><div class="catalogue-no-cover"><small>VERDEA</small></div></c:otherwise>
                </c:choose>
            </div>

            <div class="book-detail-info">
                <span class="catalogue-category"><c:out value="${empty livre.categorie ? t['catalogue.uncategorized'] : livre.categorie}"/></span>
                <h1><c:out value="${livre.titreAffiche}"/></h1>

                <p class="muted">${t['book.by']}
                    <c:choose>
                        <c:when test="${not empty livre.auteurs}">
                            <c:forEach items="${livre.auteurs}" var="a" varStatus="s"><c:out value="${a.prenom}"/> <c:out value="${a.nom}"/><c:if test="${!s.last}">, </c:if></c:forEach>
                        </c:when>
                        <c:otherwise>${t['book.unknown.author']}</c:otherwise>
                    </c:choose>
                </p>

                <div class="book-detail-meta">
                    <c:choose>
                        <c:when test="${livre.disponible}"><span class="catalogue-badge available" style="position:static">${t['book.available']}</span></c:when>
                        <c:otherwise><span class="catalogue-badge unavailable" style="position:static">${t['book.unavailable']}</span></c:otherwise>
                    </c:choose>
                    <c:if test="${not empty livre.isbn}"><span>${t['catalogue.isbn.label']} <c:out value="${livre.isbn}"/></span></c:if>
                </div>

                <p class="book-detail-desc"><c:choose>
                    <c:when test="${not empty livre.descriptionAffiche}"><c:out value="${livre.descriptionHtmlAffiche}" escapeXml="false"/></c:when>
                    <c:otherwise>${t['detail.description.none']}</c:otherwise>
                </c:choose></p>

                <div class="book-detail-actions">

                    <c:choose>
                        <c:when test="${sessionScope.role eq 'ADMIN'}">
                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/livres?edit=${livre.id}">${t['detail.edit']}</a>
                        </c:when>
                        <c:otherwise>
                            <c:choose>
                                <c:when test="${estFavori}">
                                    <a class="btn btn-danger" href="${pageContext.request.contextPath}/favoris?action=remove&livreId=${livre.id}&retour=detail"><svg class="btn-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/></svg> ${t['detail.favorite.remove']}</a>
                                </c:when>
                                <c:otherwise>
                                    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/favoris?action=add&livreId=${livre.id}&retour=detail"><svg class="btn-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/></svg> ${t['detail.favorite.add']}</a>
                                </c:otherwise>
                            </c:choose>

                            <c:choose>
                                <c:when test="${not empty empruntActifId}">
                                    <a class="btn primary" href="${pageContext.request.contextPath}/lecture?empruntId=${empruntActifId}">${t['detail.continue']}</a>
                                </c:when>
                                <c:when test="${livre.disponible and not empty livre.pdfPath}">
                                    <form method="post" action="${pageContext.request.contextPath}/emprunts">
                                        <input type="hidden" name="action" value="emprunter">
                                        <input type="hidden" name="livreId" value="${livre.id}">
                                        <input type="hidden" name="retour" value="detail">
                                        <label>${t['detail.borrow.duration']} <input type="number" name="duree" min="1" max="90" value="14" required> ${t['detail.borrow.unit']}</label>
                                        <button class="btn primary" type="submit">${t['detail.borrow.submit']}</button>
                                    </form>
                                </c:when>
                                <c:otherwise><span class="catalogue-unavailable-text">${t['detail.borrow.impossible']}</span></c:otherwise>
                            </c:choose>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </article>

        <section class="panel reviews-panel">
            <h2>${t['avis.list.title']}<c:if test="${not empty avisLivre}"> <span class="muted" style="font-size:.9rem;font-weight:500">· &#9733; ${noteMoyenne}/5 (${avisLivre.size()})</span></c:if></h2>
            <c:forEach items="${avisLivre}" var="a">
                <div class="review-item">
                    <strong><c:out value="${a.utilisateur.prenom}"/> <c:out value="${a.utilisateur.nom}"/></strong>
                    <span class="stars" aria-label="${a.note}/5"><c:forEach begin="1" end="5" var="i">${i <= a.note ? '&#9733;' : '&#9734;'}</c:forEach></span>
                    <c:if test="${not empty a.commentaire}"><p><c:out value="${a.commentaire}"/></p></c:if>
                </div>
            </c:forEach>
            <c:if test="${empty avisLivre}"><p class="muted">${t['avis.none']}</p></c:if>
        </section>
    </main>
</div>
</body>
</html>
