<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:set var="isAdmin" value="${sessionScope.role eq 'ADMIN'}"/>
<c:set var="homeUrl" value="${pageContext.request.contextPath}${isAdmin ? '/admin/dashboard' : '/user/dashboard'}"/>

<aside class="sidebar">
  <a class="brand" href="${homeUrl}" aria-label="Verdea - ${t['nav.home']}" title="Verdea - ${t['nav.home']}">
    <img class="brand-logo logo-light" src="${pageContext.request.contextPath}/assets/verdea-logo.svg" alt="Verdea">
    <img class="brand-logo logo-dark" src="${pageContext.request.contextPath}/assets/verdea-logo-dark.svg" alt="" aria-hidden="true">
  </a>

  <nav>
    <a class="${activePage eq 'dashboard' ? 'active' : ''}" href="${homeUrl}">
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/>
      </svg>
      <span>${t['nav.dashboard']}</span>
    </a>

    <a class="${activePage eq 'livres' ? 'active' : ''}" href="${pageContext.request.contextPath}/livres">
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/>
      </svg>
      <span>${t['nav.catalogue']}</span>
    </a>

    <c:if test="${isAdmin}">
      <a class="${activePage eq 'users' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/users">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM20 8v6M23 11h-6"/></svg><span>${t['nav.users']}</span>
      </a>
      <a class="${activePage eq 'avis' ? 'active' : ''}" href="${pageContext.request.contextPath}/admin/avis">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M21 11.5a8.4 8.4 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.4 8.4 0 0 1-3.8-.9L3 21l1.9-5.7a8.4 8.4 0 0 1-.9-3.8A8.5 8.5 0 0 1 8.7 3.9a8.4 8.4 0 0 1 3.8-.9h.5a8.5 8.5 0 0 1 8 8z"/></svg><span>${t['nav.avis']}</span>
      </a>
      <a href="${pageContext.request.contextPath}/admin/report">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6M8 13h8M8 17h8"/></svg><span>${t['nav.report']}</span>
      </a>
    </c:if>

    <c:if test="${isAdmin}">
      <a class="${activePage eq 'auteurs' ? 'active' : ''}" href="${pageContext.request.contextPath}/auteurs">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path d="M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4Z"/>
        </svg>
        <span>${t['nav.authors']}</span>
      </a>
    </c:if>

    <c:if test="${not isAdmin}">
      <a class="${activePage eq 'favoris' ? 'active' : ''}" href="${pageContext.request.contextPath}/favoris">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1.1L12 21l7.8-7.5 1.1-1.1a5.5 5.5 0 0 0-.1-7.8Z"/>
        </svg>
        <span>${t['nav.favoris']}</span>
      </a>
      <a class="${activePage eq 'quiz' ? 'active' : ''}" href="${pageContext.request.contextPath}/quiz">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9.5 9a2.6 2.6 0 1 1 4.8 1.4c-1 1.2-2.3 1.5-2.3 3.1M12 17.5h.01"/><circle cx="12" cy="12" r="9"/></svg>
        <span>${t['nav.quiz']}</span>
      </a>
    </c:if>

    <a class="${activePage eq 'emprunts' ? 'active' : ''}" href="${pageContext.request.contextPath}/emprunts">
      <svg viewBox="0 0 24 24" aria-hidden="true">
        <circle cx="12" cy="12" r="9"/>
        <path d="M12 7v5l3 2"/>
      </svg>
      <span>${isAdmin ? t['nav.emprunts'] : t['nav.panier']}</span>
    </a>

    <a class="${activePage eq 'profil' ? 'active' : ''}" href="${pageContext.request.contextPath}/profil">
      <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg>
      <span>${t['nav.profil']}</span>
    </a>
    <a class="logout" href="${pageContext.request.contextPath}/logout">
        <svg viewBox="0 0 24 24" aria-hidden="true">
            <path d="M10 17l5-5-5-5M15 12H3M21 19V5a2 2 0 0 1-2-2h-6"/>
        </svg>
        <span>${t['nav.logout']}</span>
    </a>
  </nav>

  <div class="sidebar-bottom">
    <a class="user-chip ${isAdmin ? 'is-admin' : ''}" href="${pageContext.request.contextPath}/profil" style="text-decoration:none">
      <div class="user-avatar">
        <c:choose>
          <c:when test="${not empty sessionScope.userPhoto}"><img src="${pageContext.request.contextPath}/avatar/${sessionScope.userPhoto}" alt=""></c:when>
          <c:otherwise><c:out value="${empty sessionScope.userNom ? 'U' : sessionScope.userNom.substring(0,1).toUpperCase()}"/></c:otherwise>
        </c:choose>
      </div>
      <div class="user-meta">
        <strong><c:out value="${sessionScope.userNom}"/></strong>
        <span>${isAdmin ? t['role.admin'] : t['role.user']}</span>
      </div>
    </a>
  </div>
</aside>
