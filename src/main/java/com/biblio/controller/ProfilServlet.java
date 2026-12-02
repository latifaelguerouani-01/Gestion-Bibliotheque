package com.biblio.controller;

import com.biblio.entities.Utilisateurs;
import com.biblio.service.UtilisateursService;
import com.biblio.util.MessageUtil;
import com.biblio.util.LangueCookie;
import com.biblio.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/** Profil et paramètres : photo, nom, mot de passe, langue et thème. Ouvert aux lecteurs et aux admins. */
@WebServlet("/profil")
@MultipartConfig(fileSizeThreshold = 512 * 1024, maxFileSize = 3L * 1024 * 1024, maxRequestSize = 4L * 1024 * 1024)
public class ProfilServlet extends HttpServlet {

    private final UtilisateursService service = new UtilisateursService();

    private Long userId(HttpSession s) {
        try { return Long.valueOf(String.valueOf(s.getAttribute("userId"))); }
        catch (RuntimeException e) { return null; }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        afficher(req, resp, null);
    }

    private void afficher(HttpServletRequest req, HttpServletResponse resp, String erreurCle)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Utilisateurs u = service.rechercherUtilisateur(userId(session));
        req.setAttribute("compte", u);
        req.setAttribute("activePage", "profil");
        if (erreurCle != null) req.setAttribute("erreur", MessageUtil.get(session, erreurCle));
        req.getRequestDispatcher("/WEB-INF/views/profil.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        Long id = userId(session);
        String action = req.getParameter("action");
        String nouvellePhoto = null;
        boolean ok = false;
        try {
            if ("profil".equals(action)) {
                Utilisateurs avant = service.rechercherUtilisateur(id);
                nouvellePhoto = UploadUtil.enregistrerAvatar(req.getPart("photoFile"));
                String photo = null; // inchangée
                if (nouvellePhoto != null) photo = nouvellePhoto;
                else if ("1".equals(req.getParameter("supprimerPhoto"))) photo = "";
                service.modifierProfil(id, req.getParameter("prenom"), req.getParameter("nom"), photo);
                if (photo != null && avant.getPhoto() != null) UploadUtil.supprimerAvatar(avant.getPhoto());
                Utilisateurs apres = service.rechercherUtilisateur(id);
                String prenom = apres.getPrenom();
                session.setAttribute("userNom", (prenom == null || prenom.isBlank()) ? apres.getNom() : prenom + " " + apres.getNom());
                session.setAttribute("userPhoto", apres.getPhoto());
                ok = true;
                resp.sendRedirect(req.getContextPath() + "/profil?success=profil");
            } else if ("password".equals(action)) {
                service.changerMotDePasse(id, req.getParameter("actuel"),
                        req.getParameter("nouveau"), req.getParameter("confirmation"));
                ok = true;
                resp.sendRedirect(req.getContextPath() + "/profil?success=password");
            } else if ("prefs".equals(action)) {
                String langue = req.getParameter("langue"), theme = req.getParameter("theme");
                service.modifierPreferences(id, langue, theme);
                session.setAttribute("langue", langue);
                session.setAttribute("theme", theme);
                LangueCookie.enregistrer(req, resp, langue);
                ok = true;
                resp.sendRedirect(req.getContextPath() + "/profil?success=prefs");
            } else {
                resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (IllegalStateException e) { // fichier trop gros pour le conteneur
            afficher(req, resp, "profil.photo.trop.grosse");
        } catch (IllegalArgumentException e) {
            afficher(req, resp, e.getMessage());
        } finally {
            if (!ok && nouvellePhoto != null) UploadUtil.supprimerAvatar(nouvellePhoto);
        }
    }
}
