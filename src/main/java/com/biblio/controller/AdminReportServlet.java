package com.biblio.controller;

import com.biblio.entities.*;
import com.biblio.service.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin/report")
public class AdminReportServlet extends HttpServlet {
    private final LivreService livres = new LivreService();
    private final AuteurService auteurs = new AuteurService();
    private final UtilisateursService users = new UtilisateursService();
    private final EmpruntService emprunts = new EmpruntService();
    private final AvisService avis = new AvisService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"ADMIN".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            emprunts.retournerEmpruntsExpires();
            List<String> lignes = construireRapport();
            byte[] pdf = genererPdf(lignes);
            resp.setContentType("application/pdf");
            resp.setCharacterEncoding("UTF-8");
            resp.setContentLength(pdf.length);
            resp.setHeader("Content-Disposition", "attachment; filename=verdea-rapport-" + LocalDate.now() + ".pdf");
            resp.getOutputStream().write(pdf);
        } catch (RuntimeException e) {
            getServletContext().log("Erreur de génération du rapport PDF", e);
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Impossible de générer le rapport PDF. Consultez les logs Tomcat.");
        }
    }

    private List<String> construireRapport() {
        List<String> l = new ArrayList<>();
        List<Livre> listeLivres = livres.afficherTousLesLivresPourRapport();
        List<Auteur> listeAuteurs = auteurs.afficherAuteurs();
        List<Utilisateurs> listeUsers = users.afficherUtilisateurs();
        List<Emprunt> listeEmprunts = emprunts.afficherEmprunts();
        List<Avis> listeAvis = avis.afficherAvis();

        l.add("VERDEA - RAPPORT GLOBAL DE LA BIBLIOTHEQUE");
        l.add("Genere le : " + LocalDateTime.now());
        l.add(" ");
        l.add("RESUME");
        l.add("Nombre de livres : " + listeLivres.size());
        l.add("Nombre d'auteurs : " + listeAuteurs.size());
        l.add("Nombre d'utilisateurs : " + listeUsers.size());
        l.add("Nombre d'emprunts : " + listeEmprunts.size());
        l.add("Nombre d'avis : " + listeAvis.size());

        l.add(" "); l.add("1. CATALOGUE DES LIVRES");
        for (Livre b : listeLivres) {
            String noms = b.getAuteurs() == null ? "" : b.getAuteurs().stream()
                    .map(a -> ((a.getPrenom() == null ? "" : a.getPrenom() + " ") + a.getNom()).trim())
                    .reduce((x, y) -> x + ", " + y).orElse("");
            l.add("Livre #" + b.getId() + " | " + val(b.getTitre()) + " | ISBN: " + val(b.getIsbn())
                    + " | Categorie: " + val(b.getCategorie()) + " | "
                    + (b.isArchive() ? "Archive" : (b.isDisponible() ? "Disponible" : "Indisponible")) + " | Auteurs: " + noms);
        }

        l.add(" "); l.add("2. AUTEURS");
        for (Auteur a : listeAuteurs) {
            l.add("Auteur #" + a.getId() + " | " + val(a.getPrenom()) + " " + val(a.getNom())
                    + " | Biographie: " + val(a.getBiographie()));
        }

        l.add(" "); l.add("3. UTILISATEURS");
        for (Utilisateurs u : listeUsers) {
            l.add("Utilisateur #" + u.getId() + " | " + val(u.getPrenom()) + " " + val(u.getNom())
                    + " | Email: " + val(u.getEmail()) + " | Role: " + u.getRole()
                    + " | Compte: " + (u.isActif() ? "Actif" : "Desactive"));
        }

        l.add(" "); l.add("4. EMPRUNTS ET RETOURS");
        for (Emprunt e : listeEmprunts) {
            l.add("Emprunt #" + e.getId() + " | Lecteur: " + val(e.getUtilisateur().getPrenom()) + " "
                    + val(e.getUtilisateur().getNom()) + " | Email: " + val(e.getUtilisateur().getEmail())
                    + " | Livre: " + val(e.getLivre().getTitre()) + " | Emprunt: " + e.getDateEmprunt()
                    + " | Retour prevu: " + e.getDateRetourPrevue() + " | Retour effectif: "
                    + e.getDateRetourEffective() + " | Statut: " + e.getStatut()
                    + " | Derniere page: " + e.getDernierePage());
        }

        l.add(" "); l.add("5. AVIS ET EVALUATIONS");
        for (Avis a : listeAvis) {
            l.add("Avis #" + a.getId() + " | Lecteur: " + val(a.getUtilisateur().getPrenom()) + " "
                    + val(a.getUtilisateur().getNom()) + " | Livre: " + val(a.getLivre().getTitre())
                    + " | Note: " + a.getNote() + "/5 | Commentaire: " + val(a.getCommentaire())
                    + " | Date: " + a.getDateCreation());
        }
        return l;
    }

    private byte[] genererPdf(List<String> lignes) throws IOException {
        try (PDDocument document = new PDDocument(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PDType1Font regular = new PDType1Font(Standard14Fonts.FontName.HELVETICA);
            PDType1Font bold = new PDType1Font(Standard14Fonts.FontName.HELVETICA_BOLD);
            PDPage page = new PDPage();
            document.addPage(page);
            PDPageContentStream stream = new PDPageContentStream(document, page);
            float y = 755;
            for (String ligne : lignes) {
                boolean titre = ligne.startsWith("VERDEA") || ligne.matches("[1-5]\\. .*" )
                        || ligne.equals("RESUME");
                PDType1Font font = titre ? bold : regular;
                float size = ligne.startsWith("VERDEA") ? 16 : (titre ? 11 : 9);
                List<String> morceaux = couper(ligne, 112);
                for (String morceau : morceaux) {
                    if (y < 48) {
                        stream.close();
                        page = new PDPage();
                        document.addPage(page);
                        stream = new PDPageContentStream(document, page);
                        y = 755;
                    }
                    stream.beginText();
                    stream.setFont(font, size);
                    stream.newLineAtOffset(42, y);
                    stream.showText(nettoyer(morceau));
                    stream.endText();
                    y -= (titre ? 18 : 14);
                }
                if (ligne.isBlank()) y -= 5;
            }
            stream.close();
            document.save(out);
            return out.toByteArray();
        }
    }

    private List<String> couper(String texte, int max) {
        List<String> morceaux = new ArrayList<>();
        String t = texte == null ? "" : texte;
        while (t.length() > max) {
            int pos = t.lastIndexOf(' ', max);
            if (pos < 1) pos = max;
            morceaux.add(t.substring(0, pos));
            t = "   " + t.substring(pos).stripLeading();
        }
        morceaux.add(t);
        return morceaux;
    }

    private String nettoyer(String texte) {
        String normalise = texte.replace('’', '\'').replace('–', '-').replace('—', '-')
                .replace('…', '.').replace('\u00a0', ' ');
        StringBuilder resultat = new StringBuilder(normalise.length());
        for (int i = 0; i < normalise.length(); i++) {
            char c = normalise.charAt(i);
            resultat.append((c >= 32 && c <= 255) ? c : '?');
        }
        return resultat.toString();
    }

    private String val(String s) { return s == null || s.isBlank() ? "-" : s.replace('\n', ' ').replace('\r', ' '); }
}
