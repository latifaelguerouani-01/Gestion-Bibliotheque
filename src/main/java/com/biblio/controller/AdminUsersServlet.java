package com.biblio.controller;

import com.biblio.entities.Role;
import com.biblio.entities.Utilisateurs;
import com.biblio.service.UtilisateursService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/users")
public class AdminUsersServlet extends HttpServlet {
    private final UtilisateursService service = new UtilisateursService();

    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"ADMIN".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        req.setAttribute("utilisateurs", service.afficherUtilisateurs().stream()
                .filter(u -> u.getRole() == Role.USER)
                .toList());
        req.getRequestDispatcher("/WEB-INF/views/admin-users.jsp").forward(req, resp);
    }

    @Override protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"ADMIN".equals(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(403); return;
        }
        try {
            Long id = Long.valueOf(req.getParameter("id"));
            Utilisateurs cible = service.rechercherUtilisateur(id);
            if (cible == null || cible.getRole() != Role.USER)
                throw new IllegalArgumentException("Utilisateur standard introuvable.");
            String action = req.getParameter("action");
            if ("toggle".equals(action)) {
                if (id.equals(Long.valueOf(String.valueOf(session.getAttribute("userId")))))
                    throw new IllegalArgumentException("Vous ne pouvez pas désactiver votre propre compte.");
                cible.setActif(!cible.isActif());
            } else throw new IllegalArgumentException("Action inconnue.");
            service.modifierUtilisateur(cible);
            resp.sendRedirect(req.getContextPath() + "/admin/users?success=1");
        } catch (RuntimeException e) {
            String message = e.getMessage() == null ? "Une erreur est survenue." : e.getMessage();
            resp.sendRedirect(req.getContextPath() + "/admin/users?error=" + java.net.URLEncoder.encode(message, java.nio.charset.StandardCharsets.UTF_8));
        }
    }
}
