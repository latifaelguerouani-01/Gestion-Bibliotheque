<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['catalogue.title']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
<script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="livres"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <header class="page-intro">
            <p class="eyebrow">${t['catalogue.eyebrow']}</p>
            <h1>${t['catalogue.title']}</h1>
            <p>${t['catalogue.intro']}</p>
        </header>

        <div class="page-toolbar">
            <form class="search-form" method="get" action="${pageContext.request.contextPath}/livres">
                <input name="q" value="<c:out value='${q}'/>" placeholder="${t['catalogue.search.placeholder']}">
                <button class="btn primary" type="submit">${t['catalogue.search']}</button>
            </form>
            <span class="status-pill">${empty livres ? 0 : livres.size()} ${t['catalogue.count']}</span>
        </div>

        <c:if test="${not empty erreur}"><div class="alert error"><c:out value="${erreur}"/></div></c:if>
        <c:if test="${param.success eq 'saved'}"><div class="alert success">${t['catalogue.saved']}</div></c:if>
        <c:if test="${param.success eq 'deleted'}"><div class="alert success">${t['catalogue.deleted']}</div></c:if>
        <c:if test="${param.success eq 'archived'}"><div class="alert success">${t['catalogue.archived']}</div></c:if>
        <c:if test="${not empty param.error and param.error ne 'livre.fichier.trop.gros' and param.error ne 'notfound' and param.error ne 'emprunt.livre.indisponible' and param.error ne 'emprunt.deja.en.cours' and param.error ne 'emprunt.duree.invalide' and param.error ne 'emprunt.pdf.indisponible' and param.error ne 'invalid'}"><div class="alert error"><c:out value="${param.error}"/></div></c:if>
        <c:if test="${param.success eq 'favorite'}"><div class="alert success">${t['catalogue.favorite.added']}</div></c:if>
        <c:if test="${param.success eq 'borrowed'}"><div class="alert success">${t['catalogue.borrowed']}</div></c:if>
        <c:if test="${param.error eq 'livre.fichier.trop.gros'}"><div class="alert error">${t['catalogue.file.large']}</div></c:if>
        <c:if test="${param.error eq 'notfound'}"><div class="alert error">${t['catalogue.notfound']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.livre.indisponible'}"><div class="alert error">${t['catalogue.borrow.unavailable']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.deja.en.cours'}"><div class="alert error">${t['catalogue.borrow.duplicate']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.duree.invalide'}"><div class="alert error">${t['catalogue.borrow.duration']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.pdf.indisponible'}"><div class="alert error">${t['catalogue.borrow.no.pdf']}</div></c:if>
        <c:if test="${param.error eq 'emprunt.operation.erreur' or param.error eq 'invalid'}"><div class="alert error">${t['catalogue.operation.failed']}</div></c:if>

        <c:if test="${sessionScope.role eq 'ADMIN'}">
            <section class="panel">
                <h2><c:choose><c:when test="${not empty livreEdition}">${t['book.form.edit']}</c:when><c:otherwise>${t['book.form.add']}</c:otherwise></c:choose></h2>
                <form method="post" enctype="multipart/form-data" action="${pageContext.request.contextPath}/livres">
                    <input type="hidden" name="action" value="${not empty livreEdition ? 'update' : 'add'}">
                    <c:if test="${not empty livreEdition}">
                        <input type="hidden" name="id" value="${livreEdition.id}">
                    </c:if>
                    <div class="grid">
                        <label>${t['book.title']} *
                            <input name="titre" required maxlength="200" value="<c:out value='${livreEdition.titre}'/>" placeholder="${t['book.title']}">
                        </label>
                        <label>${t['book.isbn']}
                            <input name="isbn" maxlength="30" value="<c:out value='${livreEdition.isbn}'/>" placeholder="${t['book.isbn.placeholder']}">
                        </label>
                        <label>${t['book.category']}
                            <input name="categorie" list="categories-livres" maxlength="100" value="<c:out value='${livreEdition.categorie}'/>" placeholder="${t['book.category.placeholder']}">
                            <datalist id="categories-livres"><option value="Informatique"><option value="Science"><option value="Développement personnel"><option value="Roman"><option value="Histoire"><option value="Économie"><option value="Biographie"><option value="Littérature"><option value="Jeunesse"></datalist>
                            <small>${t['book.category.help']}</small>
                        </label>
                        <label>${t['book.pdf']} ${empty livreEdition ? '*' : ''}
                            <input type="file" name="pdfFile" accept="application/pdf,.pdf" ${empty livreEdition ? 'required' : ''}>
                            <small>
                                <c:if test="${not empty livreEdition and not empty livreEdition.pdfPath}">${t['book.pdf.keep']} </c:if>
                                Taille max : 50 Mo.
                            </small>
                        </label>
                        <label>${t['book.cover']}
                            <input type="file" name="couvertureFile" accept="image/png,image/jpeg,image/gif,image/webp">
                            <small>${t['book.cover.help']}
                                <c:if test="${not empty livreEdition and not empty livreEdition.couverture}"> ${t['book.cover.keep']}</c:if>
                            </small>
                        </label>
                        <label class="wide">${t['book.description']}
                            <textarea name="description" rows="3" placeholder="${t['book.summary.placeholder']}"><c:out value="${livreEdition.description}"/></textarea>
                        </label>
                        <label>${t['book.title.fr']}
                            <input name="titreFr" maxlength="200" value="<c:out value='${livreEdition.traductions.fr.titre}'/>" placeholder="${t['book.title.fr.placeholder']}">
                        </label>
                        <label>${t['book.title.en']}
                            <input name="titreEn" maxlength="200" value="<c:out value='${livreEdition.traductions.en.titre}'/>" placeholder="${t['book.title.en.placeholder']}">
                        </label>
                        <label>${t['book.title.ar']}
                            <input name="titreAr" maxlength="200" lang="ar" dir="rtl" value="<c:out value='${livreEdition.traductions.ar.titre}'/>" placeholder="${t['book.title.ar.placeholder']}">
                        </label>
                        <label class="wide">${t['book.description.fr']}
                            <textarea name="descriptionFr" rows="3" placeholder="${t['book.summary.fr']}"><c:out value="${livreEdition.traductions['fr'].description}"/></textarea>
                        </label>
                        <label class="wide">${t['book.description.en']}
                            <textarea name="descriptionEn" rows="3" placeholder="${t['book.summary.en']}"><c:out value="${livreEdition.traductions['en'].description}"/></textarea>
                        </label>
                        <label class="wide">${t['book.description.ar']}
                            <textarea name="descriptionAr" rows="3" lang="ar" dir="rtl" placeholder="${t['book.summary.ar']}"><c:out value="${livreEdition.traductions['ar'].description}"/></textarea>
                        </label>

                        <label class="wide">${t['book.authors']}
                            <input type="text" name="auteursNoms" placeholder="${t['book.authors.placeholder']}"
                                   value="<c:forEach items='${livreEdition.auteurs}' var='a' varStatus='s'><c:out value='${a.prenom}'/> <c:out value='${a.nom}'/><c:if test='${!s.last}'>, </c:if></c:forEach>">
                            <small>${t['book.authors.help']}</small>
                        </label>

                        <label>${t['book.availability']}
                            <select name="disponible">
                                <option value="true">${t['book.available']}</option>
                                <option value="false" ${not empty livreEdition and not livreEdition.disponible ? 'selected' : ''}>${t['book.unavailable']}</option>
                            </select>
                        </label>
                    </div>
                    <div class="form-actions">
                        <button class="btn primary" type="submit">${t['book.save']}</button>
                        <c:if test="${not empty livreEdition}">
                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/livres">${t['book.cancel']}</a>
                        </c:if>
                    </div>
                </form>
            </section>
        </c:if>


<section class="catalogue-section">
    <div class="catalogue-heading">
        <div>
            <p class="eyebrow">${t['catalogue.collection']}</p>
            <h2>${t['catalogue.explore']}</h2>
            <p class="catalogue-subtitle">
                ${t['catalogue.subtitle']}
            </p>
        </div>
        <span class="status-pill">
            ${empty livres ? 0 : livres.size()} ${t['catalogue.count']}
        </span>
    </div>

    <c:if test="${not empty categories}">
        <div class="category-chips">
            <a class="chip ${empty categorieActive ? 'active' : ''}" href="${pageContext.request.contextPath}/livres">${t['catalogue.all']}</a>
            <c:forEach items="${categories}" var="cat">
                <c:url var="urlCat" value="/livres"><c:param name="categorie" value="${cat}"/></c:url>
                <a class="chip ${categorieActive eq cat ? 'active' : ''}" href="${urlCat}"><c:out value="${cat}"/></a>
            </c:forEach>
        </div>
    </c:if>

    <div class="catalogue-grid">
        <c:forEach items="${livres}" var="l">
            <article class="catalogue-card">

                <a class="catalogue-cover" href="${pageContext.request.contextPath}/livre?id=${l.id}" aria-label="${t['catalogue.see.details']}">
                    <c:choose>
                        <c:when test="${not empty l.couverture}">
                            <img
                                src="${pageContext.request.contextPath}/uploads/${l.couverture}"
                                alt="<c:out value='${l.titreAffiche}'/>">
                        </c:when>
                        <c:otherwise>
                            <div class="catalogue-no-cover">
                                <small>VERDEA</small>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${l.disponible}">
                            <span class="catalogue-badge available">${t['book.available']}</span>
                        </c:when>
                        <c:otherwise>
                            <span class="catalogue-badge unavailable">${t['book.unavailable']}</span>
                        </c:otherwise>
                    </c:choose>
                </a>

                <div class="catalogue-card-body">

                    <span class="catalogue-category">
                        <c:choose>
                            <c:when test="${not empty l.categorie}">
                                <c:out value="${l.categorie}"/>
                            </c:when>
                            <c:otherwise>${t['catalogue.uncategorized']}</c:otherwise>
                        </c:choose>
                    </span>

                    <h3><a class="catalogue-title-link" href="${pageContext.request.contextPath}/livre?id=${l.id}"><c:out value="${l.titreAffiche}"/></a></h3>

                    <div class="catalogue-authors">
                        <span>${t['book.by']} </span>
                        <c:choose>
                            <c:when test="${not empty l.auteurs}">
                                <c:forEach items="${l.auteurs}" var="a" varStatus="s">
                                    <c:out value="${a.prenom}"/> <c:out value="${a.nom}"/><c:if test="${!s.last}">, </c:if>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>${t['book.unknown.author']}</c:otherwise>
                        </c:choose>
                    </div>

                    <p class="catalogue-description">
                        <c:choose>
                            <c:when test="${not empty l.descriptionAffiche}">
                                <c:out value="${l.descriptionHtmlAffiche}" escapeXml="false"/>
                            </c:when>
                            <c:otherwise>${t['catalogue.no.description']}</c:otherwise>
                        </c:choose>
                    </p>

                    <c:if test="${not empty l.isbn}">
                        <p class="catalogue-isbn">
                            ${t['catalogue.isbn.label']} <c:out value="${l.isbn}"/>
                        </p>
                    </c:if>

                    <div class="catalogue-card-actions">
                        <c:choose>
                            <c:when test="${sessionScope.role eq 'ADMIN'}">
                                <a class="btn btn-secondary"
                                   href="${pageContext.request.contextPath}/livres?edit=${l.id}">
                                    ${t['catalogue.edit']}
                                </a>

                                <form method="post"
                                      action="${pageContext.request.contextPath}/livres/delete"
                                      onsubmit="return confirm('${t['catalogue.remove.confirm']}');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${l.id}">
                                    <button class="btn btn-danger" type="submit">
                                        ${t['catalogue.remove']}
                                    </button>
                                </form>
                            </c:when>

                            <c:otherwise>
                                <a class="btn primary"
                                   href="${pageContext.request.contextPath}/livre?id=${l.id}">
                                    ${t['catalogue.see.details']}
                                </a>
                                <c:choose>
                                    <c:when test="${sessionScope.favorisIds.contains(l.id)}">
                                        <a class="btn btn-danger"
                                           href="${pageContext.request.contextPath}/favoris?action=remove&livreId=${l.id}&retour=catalogue">
                                            <svg class="btn-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/></svg> ${t['catalogue.remove.favorites']}
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="btn btn-secondary"
                                           href="${pageContext.request.contextPath}/favoris?action=add&livreId=${l.id}&retour=catalogue">
                                            <svg class="btn-icon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/></svg> ${t['catalogue.favorites']}
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </c:otherwise>
                        </c:choose>
                    </div>

                </div>
            </article>
        </c:forEach>

        <c:if test="${empty livres}">
            <div class="catalogue-empty">
                <h3>${t['catalogue.empty.title']}</h3>
                <p>${t['catalogue.empty.hint']}</p>
            </div>
        </c:if>
    </div>
</section>
    </main>
</div>
</body>
</html>
