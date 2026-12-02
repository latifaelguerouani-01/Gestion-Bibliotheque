package com.biblio.controller;

import com.biblio.entities.Utilisateurs;
import com.biblio.service.FavoriService;
import com.biblio.service.UtilisateursService;
import com.biblio.util.MessageUtil;
import com.biblio.util.LangueCookie;
import com.biblio.util.LangueCourante;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/login", "/inscription", "/logout"})
public class AuthServlet extends HttpServlet {

    private final UtilisateursService service = new UtilisateursService();
    private final FavoriService favoris = new FavoriService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        appliquerLangue(req);
        req.setAttribute("choixLangueInitial", LangueCookie.lire(req) == null);
        String path = req.getServletPath();

        if ("/logout".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login?logout=1");
            return;
        }

        String page = "/login".equals(path) ? "/login.jsp" : "/inscription.jsp";
        req.getRequestDispatcher(page).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        appliquerLangue(req);
        req.setAttribute("choixLangueInitial", LangueCookie.lire(req) == null);
        String path = req.getServletPath();

        if ("/login".equals(path)) {
            connecter(req, resp);
        } else if ("/inscription".equals(path)) {
            inscrire(req, resp);
        } else {
            resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
        }
    }

    private void connecter(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String identifiant = req.getParameter("identifiant");
        String password = req.getParameter("password");
        Utilisateurs user = service.authentifier(identifiant, password);

        if (user == null) {
            req.setAttribute("identifiant", identifiant == null ? "" : identifiant.trim());
            req.setAttribute("erreur", MessageUtil.get(req.getSession(), "auth.echec"));
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        HttpSession ancienneSession = req.getSession(false);
        Object langue = (ancienneSession == null) ? null : ancienneSession.getAttribute("langue");
        String langueChoisie = langue == null ? LangueCookie.lire(req) : String.valueOf(langue);
        if (ancienneSession != null) {
            ancienneSession.invalidate();
        }

        HttpSession session = req.getSession(true);
        String langueCompte = user.getLangue();
        String langueFinale;
        if (LangueCourante.estValide(langueCompte)) {
            langueFinale = langueCompte;
        } else {
            langueFinale = LangueCourante.normaliser(langueChoisie);
            service.definirLangueInitiale(user.getId(), langueFinale);
        }
        session.setAttribute("langue", langueFinale);
        LangueCookie.enregistrer(req, resp, langueFinale);
        session.setAttribute("theme", (user.getTheme() == null || user.getTheme().isBlank()) ? "light" : user.getTheme());
        session.setAttribute("userPhoto", user.getPhoto());
        session.setAttribute("userId", user.getId());

        String prenom = user.getPrenom();
        session.setAttribute("userNom", (prenom == null || prenom.isBlank()) ? user.getNom() : prenom + " " + user.getNom());

        String roleStr = String.valueOf(user.getRole());
        session.setAttribute("role", roleStr);

        boolean admin = UtilisateursService.ROLE_ADMIN.equalsIgnoreCase(roleStr);
        if (!admin) {
            List<Long> favorisIds = favoris.listerIdsFavoris(user.getId());
            session.setAttribute("favorisIds", favorisIds);
            session.setAttribute("nbFavoris", favorisIds.size());
        }

        resp.sendRedirect(req.getContextPath() + (admin ? "/admin/dashboard" : "/user/dashboard"));
    }

    private void inscrire(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String nom = valeur(req, "nom");
        String prenom = valeur(req, "prenom");
        String email = valeur(req, "email");

        req.setAttribute("nom", nom);
        req.setAttribute("prenom", prenom);
        req.setAttribute("email", email);

        String password = req.getParameter("password");
        String confirmation = req.getParameter("confirmPassword");

        if (password == null || !password.equals(confirmation)) {
            req.setAttribute("erreur", MessageUtil.get(req.getSession(), "auth.password.confirmation"));
            req.getRequestDispatcher("/inscription.jsp").forward(req, resp);
            return;
        }

        Utilisateurs user = new Utilisateurs();
        user.setNom(nom);
        user.setPrenom(prenom);
        user.setEmail(email);
        user.setMotDePasse(password);

        try {
            service.inscrire(user, req.getParameter("codeActivation"));
            resp.sendRedirect(req.getContextPath() + "/login?inscription=1");
        } catch (IllegalArgumentException e) {
            req.setAttribute("erreur", MessageUtil.get(req.getSession(), e.getMessage()));
            req.getRequestDispatcher("/inscription.jsp").forward(req, resp);
        } catch (IllegalStateException e) {
            req.setAttribute("erreur", MessageUtil.get(req.getSession(), "operation.erreur"));
            req.getRequestDispatcher("/inscription.jsp").forward(req, resp);
        }
    }

    private static String valeur(HttpServletRequest req, String nom) {
        String v = req.getParameter(nom);
        return (v == null) ? "" : v.trim();
    }

    private static void appliquerLangue(HttpServletRequest req) {
        String langue = req.getParameter("lang");
        if (!LangueCourante.estValide(langue)) langue = LangueCookie.lire(req);
        if (LangueCourante.estValide(langue)) req.getSession(true).setAttribute("langue", langue);
        if (!LangueCourante.estValide(langue)) {
            HttpSession session = req.getSession(false);
            Object sessionLanguage = session == null ? null : session.getAttribute("langue");
            langue = LangueCourante.estValide(String.valueOf(sessionLanguage))
                    ? String.valueOf(sessionLanguage) : "fr";
        }
        // The login and registration JSPs are also reached through direct links in
        // existing bookmarks. Populate translations here as well as in I18nFilter
        // so authentication forwards never render a translation key as page text.
        req.setAttribute("t", MessageUtil.toutes(langue));
    }
}
