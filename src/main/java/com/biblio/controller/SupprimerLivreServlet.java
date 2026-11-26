package com.biblio.controller;

import com.biblio.entities.Livre;
import com.biblio.service.LivreService;
import com.biblio.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/** Endpoint séparé sans MultipartConfig : la suppression ne doit jamais parser un upload. */
@WebServlet("/livres/delete")
public class SupprimerLivreServlet extends HttpServlet {
    private final LivreService livres = new LivreService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"ADMIN".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Action réservée à l'administrateur.");
            return;
        }

        try {
            long id = Long.parseLong(req.getParameter("id"));
            Livre livre = livres.rechercherLivre(id);
            if (livre == null) {
                resp.sendRedirect(req.getContextPath() + "/livres?error=notfound");
                return;
            }
            boolean suppressionPhysique = livres.supprimerLivre(id);
            if (suppressionPhysique) {
                UploadUtil.supprimer(livre.getPdfPath());
                UploadUtil.supprimer(livre.getCouverture());
                resp.sendRedirect(req.getContextPath() + "/livres?success=deleted");
            } else {
                // Le livre quitte le catalogue, mais son PDF et son historique sont conservés.
                resp.sendRedirect(req.getContextPath() + "/livres?success=archived");
            }
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/livres?error=invalid");
        } catch (IllegalArgumentException e) {
            String message = e.getMessage() == null ? "Suppression impossible." : e.getMessage();
            resp.sendRedirect(req.getContextPath() + "/livres?error=" +
                    java.net.URLEncoder.encode(message, java.nio.charset.StandardCharsets.UTF_8));
        } catch (RuntimeException e) {
            getServletContext().log("Erreur lors de la suppression du livre id=" + req.getParameter("id"), e);
            resp.sendRedirect(req.getContextPath() + "/livres?error=" +
                    java.net.URLEncoder.encode("Erreur technique pendant la suppression. Consultez les logs Tomcat.", java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
