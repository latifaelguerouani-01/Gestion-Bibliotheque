<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${livre.titre}"/> | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=5">
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="livres"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <c:url var="urlRetour" value="/livres"><c:if test="${not empty livre.categorie}"><c:param name="categorie" value="${livre.categorie}"/></c:if></c:url>
        <a class="back-link" href="${urlRetour}">← Retour au catalogue<c:if test="${not empty livre.categorie}"> (<c:out value="${livre.categorie}"/>)</c:if></a>

        <c:if test="${param.success eq 'favorite'}"><div class="alert success">Le livre a été ajouté à vos favoris.</div></c:if>
        <c:if test="${param.success eq 'removed'}"><div class="alert success">Le livre a été retiré de vos favoris.</div></c:if>
        <c:if test="${param.error eq 'emprunt.livre.indisponible'}"><div class="alert error">Ce livre n'est actuellement pas disponible.</div></c:if>
        <c:if test="${param.error eq 'emprunt.deja.en.cours'}"><div class="alert error">Vous avez déjà ce livre dans votre panier de lecture.</div></c:if>
        <c:if test="${param.error eq 'emprunt.duree.invalide'}"><div class="alert error">Choisissez une durée comprise entre 1 et 90 jours.</div></c:if>
        <c:if test="${param.error eq 'emprunt.pdf.indisponible'}"><div class="alert error">Ce livre ne possède pas encore de fichier PDF accessible.</div></c:if>
        <c:if test="${param.error eq 'emprunt.operation.erreur' or param.error eq 'invalid'}"><div class="alert error">Impossible d'effectuer cette opération. Réessayez.</div></c:if>

        <article class="book-detail">
            <div class="book-detail-cover">
                <c:choose>
                    <c:when test="${not empty livre.couverture}">
                        <img src="${pageContext.request.contextPath}/uploads/${livre.couverture}" alt="<c:out value='${livre.titre}'/>">
                    </c:when>
                    <c:otherwise><div class="catalogue-no-cover"><small>VERDEA</small></div></c:otherwise>
                </c:choose>
            </div>

            <div class="book-detail-info">
                <span class="catalogue-category"><c:out value="${empty livre.categorie ? 'Non classé' : livre.categorie}"/></span>
                <h1><c:out value="${livre.titre}"/></h1>

                <p class="muted">Par
                    <c:choose>
                        <c:when test="${not empty livre.auteurs}">
                            <c:forEach items="${livre.auteurs}" var="a" varStatus="s"><c:out value="${a.prenom}"/> <c:out value="${a.nom}"/><c:if test="${!s.last}">, </c:if></c:forEach>
                        </c:when>
                        <c:otherwise>auteur inconnu</c:otherwise>
                    </c:choose>
                </p>

                <div class="book-detail-meta">
                    <c:choose>
                        <c:when test="${livre.disponible}"><span class="catalogue-badge available" style="position:static">Disponible</span></c:when>
                        <c:otherwise><span class="catalogue-badge unavailable" style="position:static">Indisponible</span></c:otherwise>
                    </c:choose>
                    <c:if test="${not empty livre.isbn}"><span>ISBN : <c:out value="${livre.isbn}"/></span></c:if>
                </div>

                <p class="book-detail-desc"><c:choose>
                    <c:when test="${not empty livre.description}"><c:out value="${livre.description}"/></c:when>
                    <c:otherwise>Aucune description disponible pour cet ouvrage.</c:otherwise>
                </c:choose></p>

                <div class="book-detail-actions">

                    <c:choose>
                        <c:when test="${sessionScope.role eq 'ADMIN'}">
                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/livres?edit=${livre.id}">Modifier</a>
                        </c:when>
                        <c:otherwise>
                            <c:choose>
                                <c:when test="${estFavori}">
                                    <a class="btn btn-danger" href="${pageContext.request.contextPath}/favoris?action=remove&livreId=${livre.id}&retour=detail">♥ Retirer des favoris</a>
                                </c:when>
                                <c:otherwise>
                                    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/favoris?action=add&livreId=${livre.id}&retour=detail">♡ Ajouter aux favoris</a>
                                </c:otherwise>
                            </c:choose>

                            <c:choose>
                                <c:when test="${not empty empruntActifId}">
                                    <a class="btn primary" href="${pageContext.request.contextPath}/lecture?empruntId=${empruntActifId}">Continuer la lecture</a>
                                </c:when>
                                <c:when test="${livre.disponible and not empty livre.pdfPath}">
                                    <form method="post" action="${pageContext.request.contextPath}/emprunts">
                                        <input type="hidden" name="action" value="emprunter">
                                        <input type="hidden" name="livreId" value="${livre.id}">
                                        <input type="hidden" name="retour" value="detail">
                                        <label><input type="number" name="duree" min="1" max="90" value="14" required> jours</label>
                                        <button class="btn primary" type="submit">Emprunter</button>
                                    </form>
                                </c:when>
                                <c:otherwise><span class="catalogue-unavailable-text">Emprunt impossible actuellement</span></c:otherwise>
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
