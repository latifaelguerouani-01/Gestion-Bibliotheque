package com.biblio.controller;

import com.biblio.service.AvisService;
import com.biblio.service.EmpruntService;
import com.biblio.service.FavoriService;
import com.biblio.service.LivreService;
import com.biblio.service.UtilisateursService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/user/dashboard", "/admin/dashboard"})
public class DashboardServlet extends HttpServlet {

    private final LivreService livres = new LivreService();
    private final UtilisateursService utilisateurs = new UtilisateursService();
    private final EmpruntService emprunts = new EmpruntService();
    private final AvisService avis = new AvisService();
    private final FavoriService favoris = new FavoriService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("livres", livres.afficherLivres());
        boolean admin = "/admin/dashboard".equals(req.getServletPath());

        if (admin) {
            try {
                req.setAttribute("nbUtilisateurs", utilisateurs.afficherUtilisateurs().size());
            } catch (RuntimeException ignored) {}
            try {
                long enCours = emprunts.afficherEmprunts().stream()
                        .filter(e -> "EN_COURS".equalsIgnoreCase(String.valueOf(e.getStatut())))
                        .count();
                req.setAttribute("nbEmpruntsEnCours", enCours);
            } catch (RuntimeException ignored) {}
            try {
                req.setAttribute("nbAvis", avis.afficherAvis().size());
            } catch (RuntimeException ignored) {}
        } else {
            try {
                emprunts.retournerEmpruntsExpires();
                HttpSession session = req.getSession(false);
                Object idObj = (session != null) ? session.getAttribute("userId") : null;
                if (idObj != null) {
                    Long id = Long.parseLong(String.valueOf(idObj));
                    long actifs = emprunts.afficherEmpruntsUtilisateur(id).stream()
                            .filter(e -> "EN_COURS".equalsIgnoreCase(String.valueOf(e.getStatut())))
                            .count();
                    req.setAttribute("nbEmpruntsActifs", actifs);

                    List<Long> favorisIds = favoris.listerIdsFavoris(id);
                    session.setAttribute("favorisIds", favorisIds);
                    req.setAttribute("nbFavoris", favorisIds.size());
                }
                req.setAttribute("nbLivresDisponibles", livres.afficherLivres().stream()
                        .filter(l -> l.isDisponible()).count());
            } catch (RuntimeException ignored) {}
        }

        req.getRequestDispatcher(admin ? "/WEB-INF/views/admin-dashboard.jsp" : "/WEB-INF/views/user-dashboard.jsp")
                .forward(req, resp);
    }
}