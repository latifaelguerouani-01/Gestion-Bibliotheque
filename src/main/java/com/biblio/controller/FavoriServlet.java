package com.biblio.controller;

import com.biblio.entities.Livre;
import com.biblio.service.FavoriService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/favoris")
public class FavoriServlet extends HttpServlet {

    private final FavoriService favoriService = new FavoriService();

    private Long userId(HttpSession session) {
        if (session == null || session.getAttribute("userId") == null) return null;
        try { return Long.valueOf(String.valueOf(session.getAttribute("userId"))); }
        catch (NumberFormatException e) { return null; }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Long uid = userId(session);
        if (uid == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        if (!"USER".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = req.getParameter("action");

        if ("add".equalsIgnoreCase(action)) {
            String livreIdStr = req.getParameter("livreId");
            if (livreIdStr != null && livreIdStr.matches("\\d+")) {
                favoriService.ajouterFavori(uid, Long.parseLong(livreIdStr));
            }
            List<Long> ids = favoriService.listerIdsFavoris(uid);
            session.setAttribute("favorisIds", ids);
            session.setAttribute("nbFavoris", ids.size());
            resp.sendRedirect(retourUrl(req, "success=favorite", "/livres"));
            return;
        }

        if ("remove".equalsIgnoreCase(action)) {
            String livreIdStr = req.getParameter("livreId");
            if (livreIdStr != null && livreIdStr.matches("\\d+")) {
                favoriService.retirerFavori(uid, Long.parseLong(livreIdStr));
            }
            List<Long> ids = favoriService.listerIdsFavoris(uid);
            session.setAttribute("favorisIds", ids);
            session.setAttribute("nbFavoris", ids.size());
            resp.sendRedirect(retourUrl(req, "success=removed", "/favoris"));
            return;
        }

        List<Livre> favorisLivres = favoriService.afficherFavoris(uid);
        List<Long> ids = favorisLivres.stream().map(Livre::getId).toList();
        session.setAttribute("favorisIds", ids);
        session.setAttribute("nbFavoris", ids.size());

        req.setAttribute("favorisLivres", favorisLivres);
        req.getRequestDispatcher("/Favoris/favoris.jsp").forward(req, resp);
    }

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