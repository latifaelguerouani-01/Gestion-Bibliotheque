package com.biblio.controller;

import com.biblio.entities.Emprunt;
import com.biblio.entities.Livre;
import com.biblio.service.AvisService;
import com.biblio.service.EmpruntService;
import com.biblio.service.LivreService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

/** Page de détail d'un livre : infos, favoris, emprunt et aperçu des premières pages. */
@WebServlet("/livre")
public class LivreDetailServlet extends HttpServlet {

    private final LivreService livres = new LivreService();
    private final EmpruntService emprunts = new EmpruntService();
    private final AvisService avisService = new AvisService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Livre livre = null;
        try {
            livre = livres.rechercherLivre(Long.valueOf(req.getParameter("id")));
        } catch (RuntimeException ignored) {}

        if (livre == null || livre.isArchive()) {
            resp.sendRedirect(req.getContextPath() + "/livres?error=notfound");
            return;
        }

        HttpSession session = req.getSession(false);
        boolean admin = "ADMIN".equalsIgnoreCase(String.valueOf(session.getAttribute("role")));

        boolean favori = false;
        Long empruntActifId = null;
        if (!admin) {
            Object ids = session.getAttribute("favorisIds");
            favori = (ids instanceof List<?> l) && l.contains(livre.getId());
            try {
                Long uid = Long.valueOf(String.valueOf(session.getAttribute("userId")));
                for (Emprunt e : emprunts.afficherEmpruntsUtilisateur(uid)) {
                    if ("EN_COURS".equalsIgnoreCase(String.valueOf(e.getStatut()))
                            && e.getLivre() != null && livre.getId().equals(e.getLivre().getId())) {
                        empruntActifId = e.getId();
                        break;
                    }
                }
            } catch (RuntimeException ignored) {}
        }

        java.util.List<com.biblio.entities.Avis> avisLivre = avisService.avisDuLivre(livre.getId());
        req.setAttribute("avisLivre", avisLivre);
        req.setAttribute("noteMoyenne", avisLivre.isEmpty() ? 0.0
                : Math.round(avisLivre.stream().mapToInt(com.biblio.entities.Avis::getNote).average().orElse(0) * 10) / 10.0);
        req.setAttribute("livre", livre);
        req.setAttribute("estFavori", favori);
        req.setAttribute("empruntActifId", empruntActifId);
        req.setAttribute("apercuPages", ApercuServlet.NB_PAGES_APERCU);
        req.setAttribute("activePage", "livres");
        req.getRequestDispatcher("/Livres/detail.jsp").forward(req, resp);
    }
}
