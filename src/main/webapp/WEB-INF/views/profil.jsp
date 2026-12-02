<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${t['profil.title']} | Verdea</title>
<link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=12">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=12" defer></script>
</head>
<body>
<div class="app-shell">
<c:set var="activePage" value="profil"/>
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="main-content">
  <header class="page-intro">
    <p class="eyebrow">${t['profil.eyebrow']}</p>
    <h1>${t['profil.title']}</h1>
    <p>${t['profil.intro']}</p>
  </header>

  <c:if test="${param.success eq 'profil'}"><div class="alert success">${t['profil.saved.profil']}</div></c:if>
  <c:if test="${param.success eq 'password'}"><div class="alert success">${t['profil.saved.password']}</div></c:if>
  <c:if test="${param.success eq 'prefs'}"><div class="alert success">${t['profil.saved.prefs']}</div></c:if>
  <c:if test="${not empty erreur}"><div class="alert error"><c:out value="${erreur}"/></div></c:if>

  <section class="panel profile-panel">
    <h2>${t['profil.section.info']}</h2>
    <form method="post" enctype="multipart/form-data" action="${pageContext.request.contextPath}/profil">
      <input type="hidden" name="action" value="profil">
      <div class="profile-photo-row">
        <div class="profile-photo" id="photoPreview">
          <c:choose>
            <c:when test="${not empty compte.photo}"><img src="${pageContext.request.contextPath}/avatar/${compte.photo}" alt=""></c:when>
            <c:otherwise><span><c:out value="${empty compte.prenom ? compte.nom.substring(0,1).toUpperCase() : compte.prenom.substring(0,1).toUpperCase()}"/></span></c:otherwise>
          </c:choose>
        </div>
        <div>
          <label for="photoFile"><strong>${t['profil.photo']}</strong></label><br>
          <input type="file" id="photoFile" name="photoFile" accept="image/png,image/jpeg,image/gif,image/webp">
          <p class="muted" style="font-size:.8rem;margin:6px 0">${t['profil.photo.hint']}</p>
          <c:if test="${not empty compte.photo}">
            <label style="font-size:.85rem"><input type="checkbox" name="supprimerPhoto" value="1"> ${t['profil.photo.remove']}</label>
          </c:if>
        </div>
      </div>
      <div class="grid">
        <label>${t['profil.prenom']} *<input name="prenom" required maxlength="100" value="<c:out value='${compte.prenom}'/>"></label>
        <label>${t['profil.nom']} *<input name="nom" required maxlength="100" value="<c:out value='${compte.nom}'/>"></label>
        <label class="wide">${t['profil.email']}<input value="<c:out value='${compte.email}'/>" disabled></label>
      </div>
      <div class="form-actions"><button class="btn primary" type="submit">${t['profil.save']}</button></div>
    </form>
  </section>

  <section class="panel profile-panel">
    <h2>${t['profil.section.password']}</h2>
    <form method="post" action="${pageContext.request.contextPath}/profil" autocomplete="off">
      <input type="hidden" name="action" value="password">
      <div class="grid">
        <label class="wide">${t['profil.mdp.actuel']}<input type="password" name="actuel" required autocomplete="current-password"></label>
        <label>${t['profil.mdp.nouveau']}<input type="password" name="nouveau" required minlength="8" autocomplete="new-password"></label>
        <label>${t['profil.mdp.confirm']}<input type="password" name="confirmation" required minlength="8" autocomplete="new-password"></label>
      </div>
      <div class="form-actions"><button class="btn primary" type="submit">${t['profil.mdp.change']}</button></div>
    </form>
  </section>

  <section class="panel profile-panel">
    <h2>${t['profil.section.prefs']}</h2>
    <form method="post" action="${pageContext.request.contextPath}/profil">
      <input type="hidden" name="action" value="prefs">
      <div class="grid">
        <div class="pref-select-field">
          <span id="pref-language-label" class="pref-field-label">${t['profil.langue']}</span>
          <span class="pref-select-wrap"><select id="pref-language" name="langue" class="pref-select" aria-labelledby="pref-language-label">
            <option value="fr" ${sessionScope.langue eq 'fr' or empty sessionScope.langue ? 'selected' : ''}>Français</option>
            <option value="en" ${sessionScope.langue eq 'en' ? 'selected' : ''}>English</option>
            <option value="ar" ${sessionScope.langue eq 'ar' ? 'selected' : ''}>العربية</option>
          </select></span>
        </div>
        <div class="pref-select-field">
          <span id="pref-theme-label" class="pref-field-label">${t['profil.theme']}</span>
          <span class="pref-select-wrap pref-theme"><select id="pref-theme" name="theme" class="pref-select" aria-labelledby="pref-theme-label">
            <option value="light" data-icon="sun" ${sessionScope.theme ne 'dark' ? 'selected' : ''}>${t['profil.theme.light']}</option>
            <option value="dark" data-icon="moon" ${sessionScope.theme eq 'dark' ? 'selected' : ''}>${t['profil.theme.dark']}</option>
          </select></span>
        </div>
      </div>
      <div class="form-actions"><button class="btn primary" type="submit">${t['profil.prefs.save']}</button></div>
    </form>
  </section>
</main>
</div>
<script>
 const f=document.getElementById('photoFile');
 if(f) f.addEventListener('change',()=>{const file=f.files[0]; if(!file) return;
   const box=document.getElementById('photoPreview'); box.textContent='';
   const im=document.createElement('img'); im.src=URL.createObjectURL(file); box.appendChild(im);});
</script>
</body>
</html>
