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
                    List<com.biblio.entities.Emprunt> empruntsUtilisateur = emprunts.afficherEmpruntsUtilisateur(id);
                    long actifs = empruntsUtilisateur.stream()
                            .filter(e -> "EN_COURS".equalsIgnoreCase(String.valueOf(e.getStatut())))
                            .count();
                    req.setAttribute("nbEmpruntsActifs", actifs);
                    long totalSecondes = empruntsUtilisateur.stream().mapToLong(com.biblio.entities.Emprunt::getTempsLectureSecondes).sum();
                    long totalSessions = empruntsUtilisateur.stream().mapToLong(com.biblio.entities.Emprunt::getSessionsLecture).sum();
                    long moyenne = totalSessions == 0 ? 0 : totalSecondes / totalSessions;
                    req.setAttribute("tempsMoyenLecture", moyenne < 60 ? moyenne + " s" : (moyenne / 60) + " min");
                    req.setAttribute("statsLectureJson", statsLecture(empruntsUtilisateur));
                    req.setAttribute("nbLivresLus", empruntsUtilisateur.stream()
                            .filter(e -> "RETOURNE".equalsIgnoreCase(String.valueOf(e.getStatut())))
                            .map(e -> e.getLivre().getId()).distinct().count());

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

    private static String jsonStr(String s) {
        StringBuilder b = new StringBuilder("\"");
        for (char c : (s == null ? "" : s).toCharArray()) {
            if (c == '"' || c == '\\') b.append('\\').append(c);
            else if (c < 0x20) b.append(' ');
            else if (c == '<') b.append("\\u003c");
            else b.append(c);
        }
        return b.append('"').toString();
    }

    /** Données des graphiques de lecture : minutes totales et durée moyenne d'une session, par livre. */
    private static String statsLecture(List<com.biblio.entities.Emprunt> liste) {
        java.util.Map<String, long[]> parLivre = new java.util.LinkedHashMap<>(); // {secondes, sessions}
        for (com.biblio.entities.Emprunt e : liste) {
            if (e.getLivre() == null || e.getTempsLectureSecondes() <= 0) continue;
            long[] v = parLivre.computeIfAbsent(e.getLivre().getTitre(), k -> new long[2]);
            v[0] += e.getTempsLectureSecondes();
            v[1] += Math.max(1, e.getSessionsLecture());
        }
        StringBuilder labels = new StringBuilder(), total = new StringBuilder(), moy = new StringBuilder();
        for (java.util.Map.Entry<String, long[]> en : parLivre.entrySet()) {
            if (labels.length() > 0) { labels.append(','); total.append(','); moy.append(','); }
            String t = en.getKey() == null ? "" : en.getKey();
            labels.append(jsonStr(t.length() > 22 ? t.substring(0, 21) + "…" : t));
            total.append(Math.round(en.getValue()[0] / 6.0) / 10.0);
            moy.append(Math.round(en.getValue()[0] / (double) en.getValue()[1] / 6.0) / 10.0);
        }
        return "{\"temps\":{\"labels\":[" + labels + "],\"values\":[" + total + "]},"
             + "\"moyenne\":{\"labels\":[" + labels + "],\"values\":[" + moy + "]}}";
    }
}
