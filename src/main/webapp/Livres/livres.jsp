<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Catalogue | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=4">
</head>
<body>
<div class="app-shell">
    <c:set var="activePage" value="livres"/>
    <%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
    <main class="main-content">
        <header class="page-intro">
            <p class="eyebrow">BIBLIOTHÈQUE NUMÉRIQUE</p>
            <h1>Catalogue des livres</h1>
            <p>Recherchez, explorez et gérez les ouvrages de votre bibliothèque.</p>
        </header>

        <div class="page-toolbar">
            <form class="search-form" method="get" action="${pageContext.request.contextPath}/livres">
                <input name="q" value="<c:out value='${q}'/>" placeholder="Rechercher par titre, ISBN ou description">
                <button class="btn primary" type="submit">Rechercher</button>
            </form>
            <span class="status-pill">${empty livres ? 0 : livres.size()} livre(s)</span>
        </div>

        <c:if test="${not empty erreur}"><div class="alert error"><c:out value="${erreur}"/></div></c:if>
        <c:if test="${param.success eq 'saved'}"><div class="alert success">Livre enregistré avec succès.</div></c:if>
        <c:if test="${param.success eq 'deleted'}"><div class="alert success">Livre supprimé définitivement.</div></c:if>
        <c:if test="${param.success eq 'archived'}"><div class="alert success">Livre retiré du catalogue. Son historique d'emprunts est conservé dans les rapports.</div></c:if>
        <c:if test="${not empty param.error and param.error ne 'livre.fichier.trop.gros' and param.error ne 'notfound' and param.error ne 'emprunt.livre.indisponible' and param.error ne 'emprunt.deja.en.cours' and param.error ne 'emprunt.duree.invalide' and param.error ne 'emprunt.pdf.indisponible' and param.error ne 'invalid'}"><div class="alert error"><c:out value="${param.error}"/></div></c:if>
        <c:if test="${param.success eq 'favorite'}"><div class="alert success">Le livre a été ajouté à vos favoris.</div></c:if>
        <c:if test="${param.success eq 'borrowed'}"><div class="alert success">Le livre a été ajouté à votre panier de lecture.</div></c:if>
        <c:if test="${param.error eq 'livre.fichier.trop.gros'}"><div class="alert error">Fichier trop volumineux (PDF : 50 Mo maximum, couverture : 5 Mo maximum).</div></c:if>
        <c:if test="${param.error eq 'notfound'}"><div class="alert error">Ce livre n’existe plus ou a déjà été supprimé.</div></c:if>
        <c:if test="${param.error eq 'emprunt.livre.indisponible'}"><div class="alert error">Ce livre n'est actuellement pas disponible.</div></c:if>
        <c:if test="${param.error eq 'emprunt.deja.en.cours'}"><div class="alert error">Vous avez déjà ce livre dans votre panier de lecture.</div></c:if>
        <c:if test="${param.error eq 'emprunt.duree.invalide'}"><div class="alert error">Choisissez une durée comprise entre 1 et 90 jours.</div></c:if>
        <c:if test="${param.error eq 'emprunt.pdf.indisponible'}"><div class="alert error">Ce livre ne possède pas encore de fichier PDF accessible.</div></c:if>
        <c:if test="${param.error eq 'emprunt.operation.erreur' or param.error eq 'invalid'}"><div class="alert error">Impossible d'effectuer cette opération. Vérifiez les informations et réessayez.</div></c:if>

        <c:if test="${sessionScope.role eq 'ADMIN'}">
            <section class="panel">
                <h2><c:choose><c:when test="${not empty livreEdition}">Modifier un livre</c:when><c:otherwise>Ajouter un livre</c:otherwise></c:choose></h2>
                <form method="post" enctype="multipart/form-data" action="${pageContext.request.contextPath}/livres">
                    <input type="hidden" name="action" value="${not empty livreEdition ? 'update' : 'add'}">
                    <c:if test="${not empty livreEdition}">
                        <input type="hidden" name="id" value="${livreEdition.id}">
                    </c:if>
                    <div class="grid">
                        <label>Titre *
                            <input name="titre" required maxlength="200" value="<c:out value='${livreEdition.titre}'/>" placeholder="Titre du livre">
                        </label>
                        <label>ISBN
                            <input name="isbn" maxlength="30" value="<c:out value='${livreEdition.isbn}'/>" placeholder="ISBN">
                        </label>
                        <label>Catégorie / Genre
                            <input name="categorie" list="categories-livres" maxlength="100" value="<c:out value='${livreEdition.categorie}'/>" placeholder="Ex : Informatique, Science, Roman...">
                            <datalist id="categories-livres"><option value="Informatique"><option value="Science"><option value="Développement personnel"><option value="Roman"><option value="Histoire"><option value="Économie"><option value="Biographie"><option value="Littérature"><option value="Jeunesse"></datalist>
                            <small>Cette catégorie sera utilisée pour classer les livres dans le catalogue.</small>
                        </label>
                        <label>Fichier PDF du livre ${empty livreEdition ? '*' : ''}
                            <input type="file" name="pdfFile" accept="application/pdf,.pdf" ${empty livreEdition ? 'required' : ''}>
                            <small>
                                <c:if test="${not empty livreEdition and not empty livreEdition.pdfPath}">PDF actuel conservé si aucun nouveau fichier n'est choisi. </c:if>
                                Taille max : 50 Mo.
                            </small>
                        </label>
                        <label>Image de couverture
                            <input type="file" name="couvertureFile" accept="image/png,image/jpeg,image/gif,image/webp">
                            <small>PNG, JPG, GIF ou WebP (5 Mo max).
                                <c:if test="${not empty livreEdition and not empty livreEdition.couverture}"> Couverture actuelle conservée si aucun fichier n'est choisi.</c:if>
                            </small>
                        </label>
                        <label class="wide">Description
                            <textarea name="description" rows="3" placeholder="Résumé de l'ouvrage"><c:out value="${livreEdition.description}"/></textarea>
                        </label>

                        <label class="wide">Auteur(s)
                            <input type="text" name="auteursNoms" placeholder="Ex: Eckhart Tolle, Robert C. Martin"
                                   value="<c:forEach items='${livreEdition.auteurs}' var='a' varStatus='s'><c:out value='${a.prenom}'/> <c:out value='${a.nom}'/><c:if test='${!s.last}'>, </c:if></c:forEach>">
                            <small>Saisissez les noms d'auteurs séparés par une virgule s'il y en a plusieurs.</small>
                        </label>

                        <label>Disponibilité
                            <select name="disponible">
                                <option value="true">Disponible</option>
                                <option value="false" ${not empty livreEdition and not livreEdition.disponible ? 'selected' : ''}>Indisponible</option>
                            </select>
                        </label>
                    </div>
                    <div class="form-actions">
                        <button class="btn primary" type="submit">Enregistrer</button>
                        <c:if test="${not empty livreEdition}">
                            <a class="btn btn-secondary" href="${pageContext.request.contextPath}/livres">Annuler</a>
                        </c:if>
                    </div>
                </form>
            </section>
        </c:if>


<section class="catalogue-section">
    <div class="catalogue-heading">
        <div>
            <p class="eyebrow">COLLECTION VERDEA</p>
            <h2>Explorez notre bibliothèque</h2>
            <p class="catalogue-subtitle">
                Découvrez notre sélection d'ouvrages et trouvez votre prochaine lecture.
            </p>
        </div>
        <span class="status-pill">
            ${empty livres ? 0 : livres.size()} livre(s)
        </span>
    </div>

    <c:if test="${not empty categories}">
        <div class="category-chips">
            <a class="chip ${empty categorieActive ? 'active' : ''}" href="${pageContext.request.contextPath}/livres">Toutes</a>
            <c:forEach items="${categories}" var="cat">
                <c:url var="urlCat" value="/livres"><c:param name="categorie" value="${cat}"/></c:url>
                <a class="chip ${categorieActive eq cat ? 'active' : ''}" href="${urlCat}"><c:out value="${cat}"/></a>
            </c:forEach>
        </div>
    </c:if>

    <div class="catalogue-grid">
        <c:forEach items="${livres}" var="l">
            <article class="catalogue-card">

                <a class="catalogue-cover" href="${pageContext.request.contextPath}/livre?id=${l.id}" aria-label="Voir les détails">
                    <c:choose>
                        <c:when test="${not empty l.couverture}">
                            <img
                                src="${pageContext.request.contextPath}/uploads/${l.couverture}"
                                alt="<c:out value='${l.titre}'/>">
                        </c:when>
                        <c:otherwise>
                            <div class="catalogue-no-cover">
                                <small>VERDEA</small>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${l.disponible}">
                            <span class="catalogue-badge available">Disponible</span>
                        </c:when>
                        <c:otherwise>
                            <span class="catalogue-badge unavailable">Indisponible</span>
                        </c:otherwise>
                    </c:choose>
                </a>

                <div class="catalogue-card-body">

                    <span class="catalogue-category">
                        <c:choose>
                            <c:when test="${not empty l.categorie}">
                                <c:out value="${l.categorie}"/>
                            </c:when>
                            <c:otherwise>Non classé</c:otherwise>
                        </c:choose>
                    </span>

                    <h3><a class="catalogue-title-link" href="${pageContext.request.contextPath}/livre?id=${l.id}"><c:out value="${l.titre}"/></a></h3>

                    <div class="catalogue-authors">
                        <span>Par </span>
                        <c:choose>
                            <c:when test="${not empty l.auteurs}">
                                <c:forEach items="${l.auteurs}" var="a" varStatus="s">
                                    <c:out value="${a.prenom}"/> <c:out value="${a.nom}"/><c:if test="${!s.last}">, </c:if>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>Auteur inconnu</c:otherwise>
                        </c:choose>
                    </div>

                    <p class="catalogue-description">
                        <c:choose>
                            <c:when test="${not empty l.description}">
                                <c:out value="${l.description}"/>
                            </c:when>
                            <c:otherwise>Aucune description disponible pour cet ouvrage.</c:otherwise>
                        </c:choose>
                    </p>

                    <c:if test="${not empty l.isbn}">
                        <p class="catalogue-isbn">
                            ISBN : <c:out value="${l.isbn}"/>
                        </p>
                    </c:if>

                    <div class="catalogue-card-actions">
                        <c:choose>
                            <c:when test="${sessionScope.role eq 'ADMIN'}">
                                <a class="btn btn-secondary"
                                   href="${pageContext.request.contextPath}/livres?edit=${l.id}">
                                    Modifier
                                </a>

                                <form method="post"
                                      action="${pageContext.request.contextPath}/livres/delete"
                                      onsubmit="return confirm('Supprimer ce livre ?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${l.id}">
                                    <button class="btn btn-danger" type="submit">
                                        Supprimer
                                    </button>
                                </form>
                            </c:when>

                            <c:otherwise>
                                <a class="btn primary"
                                   href="${pageContext.request.contextPath}/livre?id=${l.id}">
                                    Voir détails
                                </a>
                                <c:choose>
                                    <c:when test="${sessionScope.favorisIds.contains(l.id)}">
                                        <a class="btn btn-danger"
                                           href="${pageContext.request.contextPath}/favoris?action=remove&livreId=${l.id}&retour=catalogue">
                                            ♥ Retirer des favoris
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <a class="btn btn-secondary"
                                           href="${pageContext.request.contextPath}/favoris?action=add&livreId=${l.id}&retour=catalogue">
                                            ♡ Favoris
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
                <h3>Aucun livre trouvé</h3>
                <p>Essayez une autre recherche ou ajoutez un nouvel ouvrage.</p>
            </div>
        </c:if>
    </div>
</section>
    </main>
</div>
</body>
</html>