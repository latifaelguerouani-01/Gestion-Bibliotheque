<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${t['avis.title']} | Verdea</title>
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
    <p class="eyebrow">${t['avis.eyebrow']}</p>
    <h1><c:out value="${livre.titreAffiche}"/></h1>
    <p>${t['avis.about']}</p>
  </header>
  <section class="panel profile-panel">
    <form method="post" action="${pageContext.request.contextPath}/avis">
      <input type="hidden" name="livreId" value="${livre.id}">
      <p><strong>${t['avis.note']}</strong></p>
      <div class="star-rating">
        <c:forEach begin="1" end="5" var="i">
          <c:set var="n" value="${6 - i}"/>
          <input type="radio" id="star${n}" name="note" value="${n}" ${monAvis.note eq n ? 'checked' : ''} ${n eq 1 ? 'required' : ''}>
          <label for="star${n}" title="${n}/5">&#9733;</label>
        </c:forEach>
      </div>
      <label class="wide" style="display:block;margin-top:14px"><strong>${t['avis.commentaire']}</strong>
        <textarea name="commentaire" rows="5" maxlength="2000" placeholder="${t['avis.placeholder']}" style="width:100%;margin-top:6px"><c:out value="${monAvis.commentaire}"/></textarea>
      </label>
      <div class="form-actions">
        <button class="btn primary" type="submit">${empty monAvis ? t['avis.send'] : t['avis.update']}</button>
        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/emprunts">${t['avis.cancel']}</a>
      </div>
    </form>
  </section>
</main>
</div>
</body>
</html>
