<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['auth.login.title']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
<script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body class="auth-page">
<section class="auth-brand auth-brand--login">
    <img class="logo-symbol logo-light" src="${pageContext.request.contextPath}/assets/verdea-logo.svg" alt="Verdea"><img class="logo-symbol logo-dark" src="${pageContext.request.contextPath}/assets/verdea-logo-dark.svg" alt="" aria-hidden="true">
    <div class="tagline"><span>${t['auth.tagline.read']}</span><span>${t['auth.tagline.learn']}</span><span>${t['auth.tagline.grow']}</span></div>
    <h2>${t['auth.brand.login.title']}</h2>
    <p>${t['auth.brand.login.text']}</p>
    <div class="brand-decoration"></div>
</section>

<main class="auth-card">
    <div class="logo-lockup"><img class="logo-symbol logo-light" src="${pageContext.request.contextPath}/assets/verdea-logo.svg" alt="Verdea"><img class="logo-symbol logo-dark" src="${pageContext.request.contextPath}/assets/verdea-logo-dark.svg" alt="" aria-hidden="true"></div>
    <p class="eyebrow">${t['auth.login.eyebrow']}</p>
    <h1>${t['auth.login.title']}</h1>
    <p class="muted">${t['auth.login.intro']}</p>

    <c:if test="${not empty erreur}"><div class="alert error" role="alert"><c:out value="${erreur}"/></div></c:if>
    <c:if test="${param.logout ne null}"><div class="alert success">${t['auth.logout.message']}</div></c:if>
    <c:if test="${param.inscription ne null}"><div class="alert success">${t['auth.register.success']}</div></c:if>

    <form method="post" action="${pageContext.request.contextPath}/login">
        <c:choose>
            <c:when test="${choixLangueInitial}">
                <label for="lang">${t['auth.language']}</label>
                <select id="lang" name="lang" class="language-select">
                    <option value="fr" ${sessionScope.langue eq 'fr' or empty sessionScope.langue ? 'selected' : ''}>Français</option>
                    <option value="en" ${sessionScope.langue eq 'en' ? 'selected' : ''}>English</option>
                    <option value="ar" ${sessionScope.langue eq 'ar' ? 'selected' : ''}>العربية</option>
                </select>
            </c:when>
            <c:otherwise>
                <input type="hidden" name="lang" value="${sessionScope.langue}">
            </c:otherwise>
        </c:choose>

        <label for="identifiant">${t['auth.email']}</label>
        <input id="identifiant" type="text" name="identifiant" required autocomplete="username" inputmode="email"
               value="<c:out value='${identifiant}'/>" placeholder="${t['auth.email.placeholder']}">

        <label for="password">${t['auth.password']}</label>
        <input id="password" type="password" name="password" required autocomplete="current-password" placeholder="${t['auth.password.placeholder']}">

        <button class="btn primary full" type="submit">${t['auth.login.submit']}</button>
    </form>
    <p class="auth-foot">${t['auth.login.new']} <a href="${pageContext.request.contextPath}/inscription">${t['auth.register.link']}</a></p>
</main>
</body>
</html>
