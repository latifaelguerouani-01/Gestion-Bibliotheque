<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['dashboard.admin.area']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9-admin2">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body class="admin-dashboard-page">
<div class="app-shell">
    <c:set var="activePage" value="dashboard"/>
    <%@ include file="partials/sidebar.jsp" %>
    <main class="main-content">
        <header class="topbar">
            <div>
                <p class="eyebrow">${t['dashboard.admin.area']}</p>
                <h1 class="greeting">${t['dashboard.hello']} <span class="greeting-name"><c:out value="${sessionScope.userNom}"/></span></h1>
                <p class="muted">${t['dashboard.admin.overview']}</p>
            </div>
            <div class="topbar-actions">
                <div class="avatar admin-avatar"><c:out value="${empty sessionScope.userNom ? 'V' : sessionScope.userNom.substring(0,1).toUpperCase()}"/></div>
            </div>
        </header>

        <section class="stat-grid admin-stats">
            <article class="stat-card">
                <div class="stat-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/></svg></div>
                <p>${t['dashboard.admin.total']}</p><strong>${empty livres ? 0 : livres.size()}</strong>
            </article>
            <article class="stat-card">
                <div class="stat-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg></div>
                <p>${t['dashboard.admin.loans']}</p><strong>${empty nbEmpruntsEnCours ? '—' : nbEmpruntsEnCours}</strong>
            </article>
            <article class="stat-card">
                <div class="stat-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.6l6.2-.9Z"/></svg></div>
                <p>${t['dashboard.admin.reviews']}</p><strong>${empty nbAvis ? '—' : nbAvis}</strong>
            </article>
            <article class="stat-card">
                <div class="stat-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM20 8v6M23 11h-6"/></svg></div>
                <p>${t['dashboard.admin.users']}</p><strong>${empty nbUtilisateurs ? '—' : nbUtilisateurs}</strong>
            </article>
        </section>

        <section class="admin-quick-grid admin-actions-grid">
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/livres"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg></span><strong>${t['dashboard.admin.manage.catalogue']}</strong><small>${t['dashboard.admin.manage.catalogue.help']}</small></a>
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/auteurs"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m15 5 4 4M4 20l4.5-1 10-10a2.1 2.1 0 0 0-3-3l-10 10L4 20Z"/></svg></span><strong>${t['dashboard.admin.manage.authors']}</strong><small>${t['dashboard.admin.manage.authors.help']}</small></a>
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/admin/users"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM20 8v6M23 11h-6"/></svg></span><strong>${t['dashboard.admin.manage.users']}</strong><small>${t['dashboard.admin.manage.users.help']}</small></a>
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/admin/avis"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2-5.6-3-5.6 3 1.1-6.2L3 9.6l6.2-.9Z"/></svg></span><strong>${t['dashboard.admin.moderate']}</strong><small>${t['dashboard.admin.moderate.help']}</small></a>
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/emprunts"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M20 7v5h-5M4 17v-5h5"/><path d="M5.6 9A7 7 0 0 1 18 6l2 6M4 12l2 6a7 7 0 0 0 12.4-3"/></svg></span><strong>${t['dashboard.admin.manage.loans']}</strong><small>${t['dashboard.admin.manage.loans.help']}</small></a>
            <a class="admin-quick-card admin-action-card" href="${pageContext.request.contextPath}/admin/report"><span class="quick-icon admin-action-icon"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3v12m-5-5 5 5 5-5M5 21h14"/></svg></span><strong>${t['dashboard.admin.export']}</strong><small>${t['dashboard.admin.export.help']}</small></a>
        </section>

        <section class="section-head">
            <div><p class="eyebrow">${t['dashboard.admin.catalogue']}</p><h2>${t['dashboard.admin.recent']}</h2></div>
            <a href="${pageContext.request.contextPath}/livres">${t['dashboard.admin.manage.books']}</a>
        </section>

        <div class="book-grid">
            <c:forEach items="${livres}" var="livre">
                <article class="book-card">
                    <c:choose>
                        <c:when test="${not empty livre.couverture}">
                            <div class="cover-image" style="width: 100%; height: 180px; overflow: hidden; border-radius: 8px; margin-bottom: 12px; background: #f8fafc; border: 1px solid #e2e8f0;">
                                <img src="${pageContext.request.contextPath}/uploads/${livre.couverture}"
                                     alt="${livre.titreAffiche}"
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

                    <c:choose>
                        <c:when test="${livre.disponible}"><span class="availability">${t['book.available']}</span></c:when>
                        <c:otherwise><span class="status-pill is-off">${t['book.unavailable']}</span></c:otherwise>
                    </c:choose>
                </article>
            </c:forEach>
            <c:if test="${empty livres}"><p class="muted">${t['dashboard.admin.no.books']}</p></c:if>
        </div>
    </main>
</div>
</body>
</html>
