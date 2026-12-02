package com.biblio.filter;

import com.biblio.entities.Utilisateurs;
import com.biblio.service.UtilisateursService;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter(urlPatterns = {"/user/*", "/admin/*", "/livres", "/livre", "/profil", "/apercu/*", "/auteurs", "/emprunts", "/avis", "/favoris", "/quiz"})
public class RoleFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        // Force l'encodage des paramètres en UTF-8
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        Object userId = (session != null) ? session.getAttribute("userId") : null;

        // Redirection vers login si non authentifié
        if (session == null || userId == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Revalider le compte à chaque requête protégée : une désactivation ou
        // un changement de rôle prend effet même si l'utilisateur garde sa session ouverte.
        Utilisateurs compte;
        try {
            compte = new UtilisateursService().rechercherUtilisateur(Long.valueOf(String.valueOf(userId)));
        } catch (RuntimeException ex) {
            compte = null;
        }
        if (compte == null || !compte.isActif()) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?disabled=1");
            return;
        }
        String role = String.valueOf(compte.getRole());
        session.setAttribute("role", role);
        String path = req.getRequestURI().substring(req.getContextPath().length());

        // Restriction ADMIN : seul ADMIN peut entrer dans /admin/*
        if (path.startsWith("/admin") && !"ADMIN".equalsIgnoreCase(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Accès réservé à l'administrateur.");
            return;
        }

        // Si l'utilisateur standard essaie d'accéder à une ressource restreinte
        // (Un ADMIN a le droit d'accéder aux routes /user/*)
        if (path.startsWith("/user") && !"USER".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Accès non autorisé.");
            return;
        }

        chain.doFilter(request, response);
    }
}