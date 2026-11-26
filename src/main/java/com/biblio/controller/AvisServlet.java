package com.biblio.controller;

import com.biblio.entities.Emprunt;
import com.biblio.entities.Livre;
import com.biblio.service.AvisService;
import com.biblio.service.EmpruntService;
import com.biblio.service.LivreService;
import com.biblio.util.MessageUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/** Avis d'un lecteur sur un livre qu'il a emprunté. Les admins les consultent dans /admin/avis. */
@WebServlet("/avis")
public class AvisServlet extends HttpServlet {

    private final AvisService avis = new AvisService();
    private final EmpruntService emprunts = new EmpruntService();
    private final LivreService livres = new LivreService();

    private Long userId(HttpSession s) {
        try { return Long.valueOf(String.valueOf(s.getAttribute("userId"))); }
        catch (RuntimeException e) { return null; }
    }

    /** Le lecteur doit avoir (ou avoir eu) ce livre dans son panier. */
    private boolean aEmprunte(Long uid, Long livreId) {
        for (Emprunt e : emprunts.afficherEmpruntsUtilisateur(uid)) {
            if (e.getLivre() != null && livreId.equals(e.getLivre().getId())) return true;
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (!"USER".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        Long uid = userId(session);
        Livre livre = null;
        try { livre = livres.rechercherLivre(Long.valueOf(req.getParameter("livreId"))); } catch (RuntimeException ignored) {}
        if (livre == null || !aEmprunte(uid, livre.getId())) {
            resp.sendRedirect(req.getContextPath() + "/emprunts");
            return;
        }
        req.setAttribute("livre", livre);
        req.setAttribute("monAvis", avis.avisDuLecteur(uid, livre.getId()));
        req.setAttribute("activePage", "emprunts");
        req.getRequestDispatcher("/WEB-INF/views/avis-form.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        if (!"USER".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        Long uid = userId(session);
        String ctx = req.getContextPath();
        String empruntId = req.getParameter("empruntId");
        boolean depuisLecture = "lecture".equals(req.getParameter("retour")) && empruntId != null && empruntId.matches("\\d+");
        try {
            Long livreId = Long.valueOf(req.getParameter("livreId"));
            if (!aEmprunte(uid, livreId)) {
                resp.sendRedirect(ctx + "/emprunts?error=avis");
                return;
            }
            avis.enregistrerAvis(uid, livreId, Integer.parseInt(req.getParameter("note")), req.getParameter("commentaire"));
            resp.sendRedirect(depuisLecture ? ctx + "/lecture?empruntId=" + empruntId + "&avis=ok"
                                            : ctx + "/emprunts?success=avis");
        } catch (RuntimeException e) {
            resp.sendRedirect(depuisLecture ? ctx + "/lecture?empruntId=" + empruntId + "&avis=erreur"
                                            : ctx + "/emprunts?error=avis");
        }
    }
}
