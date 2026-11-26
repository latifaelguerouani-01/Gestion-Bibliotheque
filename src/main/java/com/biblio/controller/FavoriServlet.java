package com.biblio.controller;

import com.biblio.entities.Livre;
import com.biblio.service.LivreService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/favoris")
public class FavoriServlet extends HttpServlet {

    private final LivreService livreService = new LivreService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession session = req.getSession(true);

        @SuppressWarnings("unchecked")
        List<Long> favorisIds = (List<Long>) session.getAttribute("favorisIds");
        if (favorisIds == null) {
            favorisIds = new ArrayList<>();
            session.setAttribute("favorisIds", favorisIds);
        }

        // Action d'ajout
        if ("add".equalsIgnoreCase(action)) {
            String livreIdStr = req.getParameter("livreId");
            if (livreIdStr != null && !livreIdStr.isBlank()) {
                Long id = Long.parseLong(livreIdStr);
                if (!favorisIds.contains(id)) {
                    favorisIds.add(id);
                }
            }
            session.setAttribute("nbFavoris", favorisIds.size());
            resp.sendRedirect(retourUrl(req, "success=favorite", "/livres"));
            return;
        }

        // Action de retrait
        if ("remove".equalsIgnoreCase(action)) {
            String livreIdStr = req.getParameter("livreId");
            if (livreIdStr != null && !livreIdStr.isBlank()) {
                favorisIds.remove(Long.parseLong(livreIdStr));
            }
            session.setAttribute("nbFavoris", favorisIds.size());
            resp.sendRedirect(retourUrl(req, "success=removed", "/favoris"));
            return;
        }

        // Récupération des entités livres complètes pour l'affichage
        List<Livre> favorisLivres = new ArrayList<>();
        for (Long id : favorisIds) {
            Livre livre = livreService.rechercherLivre(id);
            if (livre != null) {
                favorisLivres.add(livre);
            }
        }

        req.setAttribute("favorisLivres", favorisLivres);
        // Cible le fichier à la bonne racine
        req.getRequestDispatcher("/Favoris/favoris.jsp").forward(req, resp);
    }

    /** Redirige vers la page d'origine (liste catalogue, détail du livre) ; valeurs en liste blanche. */
    private String retourUrl(HttpServletRequest req, String message, String defaut) {
        String ctx = req.getContextPath();
        String retour = req.getParameter("retour");
        String livreId = req.getParameter("livreId");
        if ("detail".equals(retour) && livreId != null && livreId.matches("\\d+")) {
            return ctx + "/livre?id=" + livreId + "&" + message;
        }
        if ("catalogue".equals(retour)) return ctx + "/livres?" + message;
        return ctx + defaut + "?" + message;
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doGet(req, resp);
    }
}