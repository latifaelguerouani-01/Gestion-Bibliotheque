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
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.ImageType;
import org.apache.pdfbox.rendering.PDFRenderer;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

/**
 * Aperçu gratuit : seules les premières pages d'un livre sont servies (en images),
 * sans emprunt préalable. Le PDF original n'est jamais transmis.
 */
@WebServlet("/apercu/*")
public class ApercuServlet extends HttpServlet {

    public static final int NB_PAGES_APERCU = 10;

    private final LivreService livres = new LivreService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        Livre livre;
        try {
            livre = livres.rechercherLivre(Long.valueOf(req.getParameter("livreId")));
        } catch (RuntimeException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        if (livre == null || livre.isArchive()) {
            resp.sendRedirect(req.getContextPath() + "/livres?error=notfound");
            return;
        }
        // L'aperçu n'est accessible que depuis les favoris de l'utilisateur.
        if (!isFavori(session, livre.getId())) {
            resp.sendRedirect(req.getContextPath() + "/favoris");
            return;
        }
        File pdf = UploadUtil.obtenirPdfPrive(livre.getPdfPath());
        if (pdf == null) {
            resp.sendRedirect(req.getContextPath() + "/livre?id=" + livre.getId() + "&error=emprunt.pdf.indisponible");
            return;
        }

        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        resp.setHeader("Pragma", "no-cache");
        resp.setHeader("X-Content-Type-Options", "nosniff");

        String path = req.getPathInfo();
        if ("/page".equals(path)) {
            int page;
            try { page = Integer.parseInt(req.getParameter("page")); }
            catch (Exception e) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST); return; }
            try (PDDocument document = Loader.loadPDF(pdf)) {
                int limite = Math.min(NB_PAGES_APERCU, document.getNumberOfPages());
                if (page < 1 || page > limite) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Aperçu limité aux premières pages.");
                    return;
                }
                BufferedImage image = new PDFRenderer(document).renderImageWithDPI(page - 1, 110, ImageType.RGB);
                resp.setContentType("image/jpeg");
                ImageIO.write(image, "jpg", resp.getOutputStream());
            } catch (IOException e) {
                if (!resp.isCommitted()) resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            }
            return;
        }

        if (path != null && !path.isBlank() && !"/".equals(path)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        try (PDDocument document = Loader.loadPDF(pdf)) {
            int total = Math.min(NB_PAGES_APERCU, document.getNumberOfPages());
            req.setAttribute("apercu", true);
            req.setAttribute("livre", livre);
            req.setAttribute("totalPages", total);
            req.setAttribute("currentPage", 1);
            req.setAttribute("estFavori", isFavori(session, livre.getId()));
            req.setAttribute("peutEmprunter", "USER".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))
                    && livre.isDisponible());
            req.getRequestDispatcher("/WEB-INF/views/lecteur.jsp").forward(req, resp);
        }
    }

    private boolean isFavori(HttpSession session, Long id) {
        Object ids = session.getAttribute("favorisIds");
        return ids instanceof java.util.List<?> l && l.contains(id);
    }
}
