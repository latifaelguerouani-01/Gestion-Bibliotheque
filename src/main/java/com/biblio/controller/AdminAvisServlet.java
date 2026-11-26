package com.biblio.controller;

import com.biblio.service.AvisService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/admin/avis")
public class AdminAvisServlet extends HttpServlet {
    private final AvisService service = new AvisService();
    @Override protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("avis", service.afficherAvis());
        req.getRequestDispatcher("/WEB-INF/views/admin-avis.jsp").forward(req, resp);
    }
    @Override protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null || !"ADMIN".equals(String.valueOf(s.getAttribute("role")))) { resp.sendError(403); return; }
        try { service.supprimerAvis(Long.valueOf(req.getParameter("id"))); resp.sendRedirect(req.getContextPath()+"/admin/avis?success=1"); }
        catch (RuntimeException e) { resp.sendRedirect(req.getContextPath()+"/admin/avis?error=1"); }
    }
}
