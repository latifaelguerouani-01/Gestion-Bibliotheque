<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${t['auth.register.title']} | Verdea</title>
    <link rel="icon" type="image/x-icon" href="${pageContext.request.contextPath}/favicon.ico">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/app.css?v=9">
    <script src="${pageContext.request.contextPath}/assets/verdea-ui.js?v=9" defer></script>
</head>
<body class="auth-page">
<section class="auth-brand">
    <img class="logo-symbol logo-light" src="${pageContext.request.contextPath}/assets/verdea-logo.svg" alt="Verdea"><img class="logo-symbol logo-dark" src="${pageContext.request.contextPath}/assets/verdea-logo-dark.svg" alt="" aria-hidden="true">
    <div class="tagline"><span>${t['auth.tagline.read']}</span><span>${t['auth.tagline.learn']}</span><span>${t['auth.tagline.grow']}</span></div>
    <h2>${t['auth.brand.register.title']}</h2>
    <p>${t['auth.brand.register.text']}</p>
    <div class="brand-decoration"></div>
</section>

<main class="auth-card">
    <div class="logo-lockup"><img class="logo-symbol logo-light" src="${pageContext.request.contextPath}/assets/verdea-logo.svg" alt="Verdea"><img class="logo-symbol logo-dark" src="${pageContext.request.contextPath}/assets/verdea-logo-dark.svg" alt="" aria-hidden="true"></div>
    <p class="eyebrow">${t['auth.register.eyebrow']}</p>
    <h1>${t['auth.register.title']}</h1>
    <p class="muted">${t['auth.register.intro']}</p>

    <c:if test="${not empty erreur}"><div class="alert error" role="alert"><c:out value="${erreur}"/></div></c:if>

    <form method="post" action="${pageContext.request.contextPath}/inscription" id="registrationForm" data-password-mismatch="${t['auth.password.confirm.error']}">
        <div class="name-row">
            <div>
                <label for="nom">${t['auth.register.name']}</label>
                <input id="nom" name="nom" required maxlength="100" autocomplete="family-name"
                       value="<c:out value='${nom}'/>" placeholder="${t['auth.last.placeholder']}">
            </div>
            <div>
                <label for="prenom">${t['auth.first']}</label>
                <input id="prenom" name="prenom" required maxlength="100" autocomplete="given-name"
                       value="<c:out value='${prenom}'/>" placeholder="${t['auth.first.placeholder']}">
            </div>
        </div>

        <label for="email">${t['auth.register.email']}</label>
        <input id="email" type="text" name="email" required maxlength="150" inputmode="email" autocomplete="email"
               value="<c:out value='${email}'/>" placeholder="${t['auth.register.email.placeholder']}">

        <label for="password">${t['auth.password.minimum']}</label>
        <input id="password" type="password" name="password" minlength="8" required autocomplete="new-password" placeholder="${t['auth.password.create']}">

        <label for="confirmPassword">${t['auth.register.password.confirm']}</label>
        <input id="confirmPassword" type="password" name="confirmPassword" minlength="8" required autocomplete="new-password" placeholder="${t['auth.password.confirm.placeholder']}">

        <div id="adminActivation" class="activation-field" hidden>
            <label for="codeActivation">${t['auth.register.code']}</label>
            <input id="codeActivation" type="password" name="codeActivation" autocomplete="off" placeholder="${t['auth.register.code.placeholder']}">
            <p class="muted activation-help">${t['auth.register.code.help']}</p>
        </div>

        <button class="btn primary full" type="submit">${t['auth.register.submit']}</button>
    </form>
    <p class="auth-foot">${t['auth.register.existing']} <a href="${pageContext.request.contextPath}/login">${t['auth.login.submit']}</a></p>
</main>

<script>
(function () {
    var email = document.getElementById('email');
    var activation = document.getElementById('adminActivation');
    var code = document.getElementById('codeActivation');
    var password = document.getElementById('password');
    var confirmation = document.getElementById('confirmPassword');
    var adminEmails = ['latifa@verdea', 'anas@verdea'];

    // Affichage du champ de code uniquement pour les deux adresses administrateur.
    // Le rôle réel est toujours décidé par le serveur, jamais par ce script.
    function updateActivationField() {
        var isAdmin = adminEmails.indexOf(email.value.trim().toLowerCase()) !== -1;
        activation.hidden = !isAdmin;
        code.required = isAdmin;
        if (!isAdmin) code.value = '';
    }

    function checkConfirmation() {
        confirmation.setCustomValidity(
            confirmation.value && confirmation.value !== password.value
                ? document.getElementById('registrationForm').dataset.passwordMismatch : '');
    }

    email.addEventListener('input', updateActivationField);
    password.addEventListener('input', checkConfirmation);
    confirmation.addEventListener('input', checkConfirmation);
    updateActivationField();
})();
</script>
</body>
</html>
