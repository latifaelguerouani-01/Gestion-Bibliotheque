package com.biblio.controller;

import com.biblio.dao.AnnotationDAO;
import com.biblio.entities.Annotation;
import com.biblio.entities.Emprunt;
import com.biblio.service.AvisService;
import com.biblio.service.EmpruntService;
import com.biblio.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.apache.pdfbox.rendering.ImageType;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;

/** Lecteur protégé : le navigateur reçoit des images de pages, jamais le PDF original. */
@WebServlet("/lecture/*")
public class LectureServlet extends HttpServlet {
    private final EmpruntService emprunts = new EmpruntService();
    private final AnnotationDAO annotations = new AnnotationDAO();
    private final AvisService avisService = new AvisService();

    private static final java.util.Set<String> STICKERS = java.util.Set.of(
            "star", "heart", "like", "idea", "question", "important");
    /** Sticker d'un pack déposé dans webapp/assets/stickers/<pack>/<fichier>. */
    private static final java.util.regex.Pattern STICKER_PACK = java.util.regex.Pattern.compile(
            "^[a-z0-9_-]{1,30}/[a-z0-9_-]{1,40}\\.(svg|png|webp|gif)$");
    private static final java.util.regex.Pattern COULEUR = java.util.regex.Pattern.compile("^#[0-9a-fA-F]{6}$");

    private boolean stickerValide(String v) {
        if (STICKERS.contains(v)) return true;
        if (!STICKER_PACK.matcher(v).matches()) return false;
        try { return getServletContext().getResource("/assets/stickers/" + v) != null; }
        catch (java.net.MalformedURLException e) { return false; }
    }

    private static String json(String s) {
        StringBuilder b = new StringBuilder("\"");
        for (char c : s.toCharArray()) {
            if (c == '"' || c == '\\') b.append('\\').append(c);
            else if (c < 0x20) b.append(' ');
            else b.append(c);
        }
        return b.append('"').toString();
    }

    private void listerAnnotations(Emprunt emprunt, HttpServletResponse resp) throws IOException {
        StringBuilder sb = new StringBuilder("[");
        boolean premier = true;
        for (Annotation a : annotations.listerParEmprunt(emprunt.getId())) {
            if (!premier) sb.append(',');
            premier = false;
            sb.append("{\"id\":").append(a.getId())
              .append(",\"page\":").append(a.getPage())
              .append(",\"type\":").append(json(a.getType()))
              .append(",\"x\":").append(a.getX()).append(",\"y\":").append(a.getY())
              .append(",\"w\":").append(a.getW()).append(",\"h\":").append(a.getH())
              .append(",\"valeur\":").append(json(a.getValeur() == null ? "" : a.getValeur())).append('}');
        }
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");
        resp.getWriter().write(sb.append(']').toString());
    }

    private static double pct(String v) {
        double d = Double.parseDouble(v);
        if (Double.isNaN(d) || Double.isInfinite(d)) throw new IllegalArgumentException();
        return Math.max(0, Math.min(100, d));
    }

    private void modifierAnnotation(HttpServletRequest req, HttpServletResponse resp, Emprunt emprunt) throws IOException {
        String op = req.getParameter("op");
        if ("delete".equals(op)) {
            annotations.supprimer(Long.valueOf(req.getParameter("id")), emprunt.getId());
            resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
            return;
        }
        if (!"add".equals(op)) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST); return; }
        String type = req.getParameter("type");
        String valeur = req.getParameter("valeur");
        Annotation a = new Annotation();
        a.setEmpruntId(emprunt.getId());
        a.setPage(Integer.parseInt(req.getParameter("page")));
        if (a.getPage() < 1 || a.getPage() > 100000) throw new IllegalArgumentException();
        if ("HIGHLIGHT".equals(type) && valeur != null && COULEUR.matcher(valeur).matches()) {
            a.setW(pct(req.getParameter("w")));
            a.setH(pct(req.getParameter("h")));
            if (a.getW() < 0.5 || a.getH() < 0.3) throw new IllegalArgumentException();
        } else if ("STICKER".equals(type) && valeur != null && stickerValide(valeur)) {
            a.setW(0); a.setH(0);
        } else { resp.sendError(HttpServletResponse.SC_BAD_REQUEST); return; }
        a.setType(type);
        a.setValeur(valeur);
        a.setX(pct(req.getParameter("x")));
        a.setY(pct(req.getParameter("y")));
        Annotation saved = annotations.ajouter(a);
        if (saved == null) { resp.sendError(HttpServletResponse.SC_CONFLICT, "Limite d'annotations atteinte."); return; }
        resp.setContentType("application/json");
        resp.getWriter().write("{\"id\":" + saved.getId() + "}");
    }

    private Long userId(HttpSession session) {
        if (session == null || session.getAttribute("userId") == null) return null;
        try { return Long.valueOf(String.valueOf(session.getAttribute("userId"))); }
        catch (NumberFormatException e) { return null; }
    }

    private Emprunt empruntAutorise(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        Long uid = userId(session);
        if (uid == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return null;
        }
        if (!"USER".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return null;
        }
        try {
            Long id = Long.valueOf(req.getParameter("empruntId"));
            Emprunt emprunt = emprunts.rechercherEmpruntActif(id, uid);
            if (emprunt == null || emprunt.getLivre() == null) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Emprunt inactif ou non autorisé.");
                return null;
            }
            return emprunt;
        } catch (RuntimeException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo();
        emprunts.retournerEmpruntsExpires();
        Emprunt emprunt = empruntAutorise(req, resp);
        if (emprunt == null) return;
        if ("/annotations".equals(path)) {
            resp.setHeader("Cache-Control", "no-store");
            listerAnnotations(emprunt, resp);
            return;
        }
        if (path == null || path.isBlank() || "/".equals(path)) {
            HttpSession session = req.getSession(false);
            if (session != null) session.setAttribute("activeReadingLoanId", emprunt.getId());
            String marker = "lecture-active-" + emprunt.getId();
            if (session != null && session.getAttribute(marker) == null) {
                emprunts.enregistrerSessionLecture(emprunt.getId(), userId(session));
                session.setAttribute(marker, Boolean.TRUE);
            }
        }
        File pdf = UploadUtil.obtenirPdfPrive(emprunt.getLivre().getPdfPath());
        if (pdf == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Le fichier de lecture doit être réimporté par l'administration.");
            return;
        }

        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        resp.setHeader("Pragma", "no-cache");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setHeader("Referrer-Policy", "same-origin");

        if ("/page".equals(path)) {
            int page;
            try { page = Integer.parseInt(req.getParameter("page")); }
            catch (Exception e) { resp.sendError(HttpServletResponse.SC_BAD_REQUEST); return; }
            try (PDDocument document = Loader.loadPDF(pdf)) {
                if (page < 1 || page > document.getNumberOfPages()) {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
                BufferedImage image = new PDFRenderer(document).renderImageWithDPI(page - 1, 110, ImageType.RGB);
                resp.setContentType("image/jpeg");
                resp.setHeader("Content-Disposition", "inline; filename=page.jpg");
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
            int total = document.getNumberOfPages();
            int current = emprunt.getDernierePage() == null ? 1 : emprunt.getDernierePage();
            current = Math.max(1, Math.min(current, total));
            req.setAttribute("emprunt", emprunt);
            req.setAttribute("monAvis", avisService.avisDuLecteur(userId(req.getSession(false)), emprunt.getLivre().getId()));
            req.setAttribute("totalPages", total);
            req.setAttribute("currentPage", current);
            req.getRequestDispatcher("/WEB-INF/views/lecteur.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        emprunts.retournerEmpruntsExpires();
        Emprunt emprunt = empruntAutorise(req, resp);
        if (emprunt == null) return;
        try {
            if ("/temps".equals(req.getPathInfo())) {
                String action = req.getParameter("action");
                HttpSession session = req.getSession(false);
                String marker = "lecture-active-" + emprunt.getId();
                if ("tick".equals(action)) {
                    int seconds = Integer.parseInt(req.getParameter("seconds"));
                    emprunts.ajouterTempsLecture(emprunt.getId(), userId(session), seconds);
                } else if ("end".equals(action)) {
                    if (session != null) {
                        session.removeAttribute(marker);
                        if (String.valueOf(emprunt.getId()).equals(String.valueOf(session.getAttribute("activeReadingLoanId"))))
                            session.removeAttribute("activeReadingLoanId");
                    }
                } else if (!"begin".equals(action)) {
                    resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }
                resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
                return;
            }
            if ("/annotations".equals(req.getPathInfo())) {
                modifierAnnotation(req, resp, emprunt);
                return;
            }
            int page = Integer.parseInt(req.getParameter("page"));
            Long uid = userId(req.getSession(false));
            emprunts.enregistrerPage(emprunt.getId(), uid, page);
            resp.setStatus(HttpServletResponse.SC_NO_CONTENT);
        } catch (RuntimeException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
